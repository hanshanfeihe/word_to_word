#!/usr/bin/env python3
"""Build a SQLite dictionary from ECDICT CSV.

Usage:
  python scripts/build_ecdict_db.py --csv path/to/ecdict.csv --out assets/database/app_dictionary.db
"""

from __future__ import annotations

import argparse
import csv
import sqlite3
from dataclasses import dataclass
from pathlib import Path
from typing import Dict, Iterable, Tuple


@dataclass(frozen=True)
class CsvToDbPipelineConfig:
    source_path: Path
    output_db_path: Path
    tag_mappings: Dict[str, str]
    min_fields: int = 2


DEFAULT_TAG_MAPPINGS = {
    "zk": "中考",
    "gk": "高考",
    "cet4": "四级",
    "cet6": "六级",
    "ky": "考研",
    "toefl": "托福",
    "ielts": "雅思",
}


def map_deck(tags: str, mapping: Dict[str, str]) -> str:
    lowered = (tags or "").lower()
    for key, name in mapping.items():
        if key in lowered:
            return name
    return "通用"


def ensure_schema(conn: sqlite3.Connection) -> None:
    conn.executescript(
        """
        DROP TABLE IF EXISTS decks;
        DROP TABLE IF EXISTS words;

        CREATE TABLE decks (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL UNIQUE,
          source_tag TEXT NOT NULL,
          sort_order INTEGER NOT NULL
        );

        CREATE TABLE words (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          word TEXT NOT NULL,
          phonetic TEXT,
          meaning TEXT NOT NULL,
          example TEXT,
          tags TEXT,
          deck_id INTEGER NOT NULL,
          FOREIGN KEY(deck_id) REFERENCES decks(id)
        );

        CREATE INDEX idx_words_deck_id ON words(deck_id);
        CREATE INDEX idx_words_word ON words(word);
        """
    )


def iter_rows(csv_path: Path) -> Iterable[dict]:
    with csv_path.open("r", encoding="utf-8", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            yield row


def build(config: CsvToDbPipelineConfig) -> Tuple[int, int]:
    config.output_db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(config.output_db_path)

    try:
        ensure_schema(conn)

        deck_ids: Dict[str, int] = {}
        deck_order = 0
        inserted = 0

        for row in iter_rows(config.source_path):
            word = (row.get("word") or "").strip()
            meaning = (row.get("translation") or row.get("meaning") or "").strip()
            if not word or not meaning:
                continue

            tags = (row.get("tag") or row.get("tags") or "").strip()
            deck_name = map_deck(tags, config.tag_mappings)
            if deck_name not in deck_ids:
                deck_order += 1
                cursor = conn.execute(
                    "INSERT INTO decks(name, source_tag, sort_order) VALUES (?, ?, ?)",
                    (deck_name, tags or "general", deck_order),
                )
                deck_ids[deck_name] = int(cursor.lastrowid)

            phonetic = (row.get("phonetic") or "").strip()
            example = (row.get("definition") or row.get("example") or "").strip()
            conn.execute(
                """
                INSERT INTO words(word, phonetic, meaning, example, tags, deck_id)
                VALUES (?, ?, ?, ?, ?, ?)
                """,
                (word, phonetic, meaning, example, tags, deck_ids[deck_name]),
            )
            inserted += 1

        conn.commit()
        return inserted, len(deck_ids)
    finally:
        conn.close()


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Build SQLite dictionary from ECDICT CSV")
    parser.add_argument("--csv", required=True, type=Path, help="Path to ECDICT CSV file")
    parser.add_argument("--out", required=True, type=Path, help="Output SQLite path")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    config = CsvToDbPipelineConfig(
        source_path=args.csv,
        output_db_path=args.out,
        tag_mappings=DEFAULT_TAG_MAPPINGS,
    )
    inserted, deck_count = build(config)
    print(f"done: inserted_words={inserted}, decks={deck_count}, db={args.out}")


if __name__ == "__main__":
    main()
