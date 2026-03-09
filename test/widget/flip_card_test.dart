import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_to_word/src/ui/widgets/flip_card.dart';

void main() {
  testWidgets('flip card changes side after tap', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FlipCard(
            front: Text('front'),
            back: Text('back'),
          ),
        ),
      ),
    );

    expect(find.text('front'), findsOneWidget);
    await tester.tap(find.byType(FlipCard));
    await tester.pumpAndSettle();
    expect(find.text('back'), findsOneWidget);
  });
}
