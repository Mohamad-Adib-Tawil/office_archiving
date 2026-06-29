import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/widgets/empty_state.dart';

import '../helpers/pump_app.dart';

void main() {
  group('EmptyState widget', () {
    testWidgets('shows message text', (tester) async {
      await tester.pumpApp(
        const EmptyState(message: 'Nothing here yet'),
      );
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('shows title when provided', (tester) async {
      await tester.pumpApp(
        const EmptyState(message: 'msg', title: 'No Data'),
      );
      expect(find.text('No Data'), findsOneWidget);
    });

    testWidgets('does not show title when omitted', (tester) async {
      await tester.pumpApp(
        const EmptyState(message: 'msg'),
      );
      expect(find.byType(EmptyState), findsOneWidget);
      // title is null — only message Text should appear
      expect(find.text('msg'), findsOneWidget);
    });

    testWidgets('shows action button when actionLabel and onAction provided', (tester) async {
      bool tapped = false;
      await tester.pumpApp(
        EmptyState(
          message: 'Empty',
          actionLabel: 'Add',
          onAction: () => tapped = true,
        ),
      );
      expect(find.byType(FilledButton), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(tapped, isTrue);
    });

    testWidgets('does not show action button when actionLabel is null', (tester) async {
      await tester.pumpApp(
        const EmptyState(message: 'Empty'),
      );
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders correctly in Arabic locale (RTL)', (tester) async {
      await tester.pumpApp(
        const EmptyState(message: 'لا يوجد عناصر بعد'),
        locale: const Locale('ar'),
      );
      expect(find.text('لا يوجد عناصر بعد'), findsOneWidget);
    });
  });
}
