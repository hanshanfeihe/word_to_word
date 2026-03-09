import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../data/models/review_enums.dart';
import '../widgets/flip_card.dart';
import '../widgets/swipe_card_frame.dart';

class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({
    super.key,
    required this.deckId,
    required this.deckName,
  });

  final int deckId;
  final String deckName;

  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  int _cardKey = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(studySessionProvider.notifier).loadDeck(widget.deckId));
  }

  Future<void> _grade(ReviewGrade grade) async {
    await ref.read(studySessionProvider.notifier).gradeCurrent(grade);
    setState(() {
      _cardKey += 1;
    });
    ref.invalidate(deckDueCountProvider(widget.deckId));
    ref.invalidate(todayDoneProvider);
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(studySessionProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.deckName)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: sessionAsync.when(
            data: (session) {
              if (session.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (session.isFinished) {
                return _FinishedPanel(completed: session.completed);
              }

              final word = session.current!;
              return Column(
                children: [
                  Row(
                    children: [
                      Text('进度 ${session.completed}/${session.words.length}'),
                      const Spacer(),
                      Text('剩余 ${session.words.length - session.index}'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 340),
                      transitionBuilder: (child, animation) {
                        final offset = Tween<Offset>(
                          begin: const Offset(0.08, 0),
                          end: Offset.zero,
                        ).animate(animation);
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(position: offset, child: child),
                        );
                      },
                      child: SwipeCardFrame(
                        key: ValueKey(_cardKey),
                        onSwipeLeft: () => _grade(ReviewGrade.again),
                        onSwipeRight: () => _grade(ReviewGrade.good),
                        child: FlipCard(
                          front: _WordFace(
                            title: word.word,
                            subtitle: word.phonetic.isEmpty ? '点击翻卡查看释义' : word.phonetic,
                            hint: '点击翻卡 / 左滑 Again / 右滑 Good',
                          ),
                          back: _WordFace(
                            title: word.meaning,
                            subtitle: word.example.isEmpty ? '暂无例句' : word.example,
                            hint: '继续评分进入下一张',
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      _gradeButton('Again', const Color(0xFFDC2626), () => _grade(ReviewGrade.again)),
                      _gradeButton('Hard', const Color(0xFFF97316), () => _grade(ReviewGrade.hard)),
                      _gradeButton('Good', const Color(0xFF16A34A), () => _grade(ReviewGrade.good)),
                      _gradeButton('Easy', const Color(0xFF0284C7), () => _grade(ReviewGrade.easy)),
                    ],
                  ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(child: Text('学习加载失败: $error')),
          ),
        ),
      ),
    );
  }

  Widget _gradeButton(String text, Color color, VoidCallback onTap) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 180),
      tween: Tween(begin: 1, end: 1),
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: onTap,
        child: Text(text),
      ),
    );
  }
}

class _WordFace extends StatelessWidget {
  const _WordFace({required this.title, required this.subtitle, required this.hint});

  final String title;
  final String subtitle;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF3F8F7)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
            ),
            const SizedBox(height: 14),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.black87,
                    height: 1.4,
                  ),
            ),
            const Spacer(),
            Text(hint, style: const TextStyle(color: Colors.black45)),
          ],
        ),
      ),
    );
  }
}

class _FinishedPanel extends StatelessWidget {
  const _FinishedPanel({required this.completed});

  final int completed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.celebration_rounded, size: 54, color: Color(0xFFEA580C)),
          const SizedBox(height: 10),
          Text('今日该牌组完成', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('你已完成 $completed 张复习'),
        ],
      ),
    );
  }
}
