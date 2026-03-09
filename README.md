# Word to Word

A Flutter MVP for Anki-like vocabulary study with smooth flashcard animation, simplified SM-2 scheduling, and offline SQLite dictionary.

## Features

- Exam-level decks from tags (中考 / 高考 / 四级 / 六级 / 考研)
- Flashcard learning flow with:
  - 3D tap-to-flip card
  - Swipe left/right quick grading
  - Again / Hard / Good / Easy scoring
- Simplified SM-2 review scheduler
- Local-first SQLite storage
- Daily progress panel

## Run

```bash
flutter pub get
flutter run
```

## Build dictionary DB from ECDICT CSV

1. Download CSV from [ECDICT](https://github.com/skywind3000/ECDICT).
2. Build SQLite database:

```bash
python scripts/build_ecdict_db.py --csv path/to/ecdict.csv --out assets/database/app_dictionary.db
```

3. Rebuild app.

## Database schema

- `decks(id, name, source_tag, sort_order)`
- `words(id, word, phonetic, meaning, example, tags, deck_id)`
- `review_cards(word_id, due_at, interval_days, ease_factor, repetitions, lapses, state)`
- `review_logs(id, word_id, reviewed_at, grade, response_ms)`

## Tests

```bash
flutter test
```
