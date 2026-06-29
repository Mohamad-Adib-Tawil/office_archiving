import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/l10n/app_localizations.dart';

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.name, this.itemCount = 0});
  final String name;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: 160,
      height: 160,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_rounded, size: 56, color: scheme.primary),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: scheme.onSurface),
            ),
          ),
          if (itemCount > 0) ...[
            const SizedBox(height: 4),
            Text('$itemCount items', style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

Widget _wrap(Widget child, {Locale locale = const Locale('en'), Brightness brightness = Brightness.light}) {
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
        textDirection: locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  );
}

void main() {
  group('SectionCard golden', () {
    goldenTest(
      'renders correctly across locales and themes',
      fileName: 'section_card',
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'en-light',
            child: _wrap(const _SectionCard(name: 'HR Documents', itemCount: 5)),
          ),
          GoldenTestScenario(
            name: 'en-dark',
            child: _wrap(const _SectionCard(name: 'HR Documents', itemCount: 5), brightness: Brightness.dark),
          ),
          GoldenTestScenario(
            name: 'ar-light',
            child: _wrap(const _SectionCard(name: 'مستندات الموارد البشرية', itemCount: 3), locale: const Locale('ar')),
          ),
          GoldenTestScenario(
            name: 'ar-dark',
            child: _wrap(
              const _SectionCard(name: 'مستندات الموارد البشرية', itemCount: 3),
              locale: const Locale('ar'),
              brightness: Brightness.dark,
            ),
          ),
          GoldenTestScenario(
            name: 'no-items',
            child: _wrap(const _SectionCard(name: 'Empty Section')),
          ),
        ],
      ),
    );
  });
}
