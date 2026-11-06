import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:devlife/widgets/smooth_pill_bar.dart';

void main() {
  testWidgets(
    'SmoothPillBar renders items and responds to taps with liquid transition',
    (WidgetTester tester) async {
      String selected = 'All';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                return SmoothPillBar(
                  items: const [
                    'All',
                    'Vercel',
                    'Render',
                    'Supabase',
                    'GitHub',
                  ],
                  selectedItem: selected,
                  onSelected: (val) {
                    setState(() => selected = val);
                  },
                );
              },
            ),
          ),
        ),
      );

      // Initial state
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Vercel'), findsOneWidget);
      expect(find.text('Render'), findsOneWidget);

      // Tap 'Render'
      await tester.tap(find.text('Render'));
      await tester.pump(); // Start animation
      await tester.pump(
        const Duration(milliseconds: 160),
      ); // Mid-flight (liquid stretch)
      await tester.pump(const Duration(milliseconds: 200)); // Finish settle

      expect(selected, 'Render');
    },
  );

  testWidgets('SmoothPillBar scrollable mode functions properly', (
    WidgetTester tester,
  ) async {
    String selected = 'Tools';

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SmoothPillBar(
                isExpanded: false,
                items: const [
                  'All',
                  'Frontend',
                  'Backend',
                  'Database',
                  'AI',
                  'Tools',
                ],
                selectedItem: selected,
                onSelected: (val) {
                  setState(() => selected = val);
                },
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('Tools'), findsOneWidget);
    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();
    expect(selected, 'AI');
  });

  testWidgets(
    'SmoothPillBar text labels are vertically centered with the bar',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 400,
                child: SmoothPillBar(
                  items: const ['All', 'Vercel', 'Render', 'Supabase'],
                  selectedItem: 'All',
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      final barCenter = tester.getCenter(find.byType(SmoothPillBar));
      final allTextCenter = tester.getCenter(find.text('All'));
      final vercelTextCenter = tester.getCenter(find.text('Vercel'));

      // Verify text labels have vertical center matching the pill bar container center
      expect((allTextCenter.dy - barCenter.dy).abs(), lessThan(1.5));
      expect((vercelTextCenter.dy - barCenter.dy).abs(), lessThan(1.5));
    },
  );
}
