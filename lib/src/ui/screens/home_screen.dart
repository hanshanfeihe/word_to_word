import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../application/providers.dart';
import '../../data/models/deck.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final decksAsync = ref.watch(deckListProvider);
    final todayDoneAsync = ref.watch(todayDoneProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Word to Word')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TodayPanel(todayDoneAsync: todayDoneAsync),
              const SizedBox(height: 20),
              Text(
                '选择牌组开始学习',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: decksAsync.when(
                  data: (decks) {
                    if (decks.isEmpty) {
                      return const Center(child: Text('没有可用牌组'));
                    }
                    return ListView.separated(
                      itemCount: decks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => _DeckTile(deck: decks[index]),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(child: Text('加载失败: $error')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayPanel extends StatelessWidget {
  const _TodayPanel({required this.todayDoneAsync});

  final AsyncValue<int> todayDoneAsync;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Color(0xFFE2F3EE), Color(0xFFF2F8E7)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '今日进度',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          todayDoneAsync.when(
            data: (value) => Text(
              '已完成 $value 张',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            loading: () => const Text('统计中...'),
            error: (_, __) => const Text('统计失败'),
          ),
        ],
      ),
    );
  }
}

class _DeckTile extends ConsumerWidget {
  const _DeckTile({required this.deck});

  final Deck deck;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueAsync = ref.watch(deckDueCountProvider(deck.id));

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          context.push('/study/${deck.id}?name=${Uri.encodeComponent(deck.name)}');
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFEAF3FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.auto_stories_rounded, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(deck.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('标签: ${deck.sourceTag}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  ],
                ),
              ),
              dueAsync.when(
                data: (count) => Text('$count', style: const TextStyle(fontWeight: FontWeight.w800)),
                loading: () => const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                error: (_, __) => const Text('-'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
