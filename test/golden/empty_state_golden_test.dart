import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/l10n/app_localizations.dart';
import 'package:office_archiving/widgets/empty_state.dart';

/// Wraps a widget with Theme + Localizations WITHOUT a nested MaterialApp
/// (Alchemist already provides the outer MaterialApp).
Widget _wrap(
  Widget child, {
  Locale locale = const Locale('en'),
  Brightness brightness = Brightness.light,
}) {
  return Theme(
    data: ThemeData(brightness: brightness, useMaterial3: true),
    child: Localizations(
      locale: locale,
      delegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      child: Directionality(
        textDirection: locale.languageCode == 'ar'
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: SizedBox(width: 360, height: 400, child: child),
      ),
    ),
  );
}

void main() {
  group('EmptyState golden', () {
    goldenTest(
      'renders correctly across locales and themes',
      fileName: 'empty_state',
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'en-light',
            child: _wrap(
              const EmptyState(message: 'No items yet', title: 'Empty'),
            ),
          ),
          GoldenTestScenario(
            name: 'en-dark',
            child: _wrap(
              const EmptyState(message: 'No items yet', title: 'Empty'),
              brightness: Brightness.dark,
            ),
          ),
          GoldenTestScenario(
            name: 'ar-light',
            child: _wrap(
              const EmptyState(message: 'لا يوجد عناصر', title: 'فارغ'),
              locale: const Locale('ar'),
            ),
          ),
          GoldenTestScenario(
            name: 'ar-dark',
            child: _wrap(
              const EmptyState(message: 'لا يوجد عناصر', title: 'فارغ'),
              locale: const Locale('ar'),
              brightness: Brightness.dark,
            ),
          ),
          GoldenTestScenario(
            name: 'with-action',
            child: _wrap(
              EmptyState(
                message: 'Add your first item',
                actionLabel: 'Add',
                onAction: () {},
              ),
            ),
          ),
        ],
      ),
    );
  });
}
