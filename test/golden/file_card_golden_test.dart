import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:office_archiving/l10n/app_localizations.dart';
import 'package:office_archiving/theme/app_icons.dart';

class _FileCard extends StatelessWidget {
  const _FileCard({required this.name, required this.fileType});
  final String name;
  final String fileType;

  static const _iconMap = {
    'pdf': AppIcons.pdf,
    'docx': AppIcons.document,
    'doc': AppIcons.document,
    'txt': AppIcons.text,
    'xlsx': AppIcons.spreadsheet,
    'jpg': AppIcons.image,
    'png': AppIcons.image,
    'mp4': AppIcons.video,
    'mp3': AppIcons.audio,
  };

  static const _colorMap = {
    'pdf': Colors.red,
    'txt': Colors.blue,
    'xlsx': Colors.green,
    'jpg': Colors.amber,
    'png': Colors.amber,
    'mp4': Colors.purple,
    'mp3': Colors.orange,
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = _iconMap[fileType] ?? AppIcons.file;
    final color = _colorMap[fileType] ?? Colors.blue;

    return Container(
      width: 160,
      height: 180,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: scheme.shadow.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 110,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              child: Container(
                color: scheme.surfaceContainerHighest,
                child: Center(child: Icon(icon, size: 56, color: color)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(children: [
              Text(name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: scheme.onSurface)),
              const SizedBox(height: 4),
              Text(fileType.toUpperCase(),
                  style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600)),
            ]),
          ),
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
  group('FileCard golden', () {
    goldenTest(
      'renders file types across locales and themes',
      fileName: 'file_card',
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'pdf-en-light',
            child: _wrap(const _FileCard(name: 'Invoice 2026.pdf', fileType: 'pdf')),
          ),
          GoldenTestScenario(
            name: 'pdf-en-dark',
            child: _wrap(const _FileCard(name: 'Invoice 2026.pdf', fileType: 'pdf'), brightness: Brightness.dark),
          ),
          GoldenTestScenario(
            name: 'docx-ar-light',
            child: _wrap(const _FileCard(name: 'تقرير سنوي', fileType: 'docx'), locale: const Locale('ar')),
          ),
          GoldenTestScenario(
            name: 'docx-ar-dark',
            child: _wrap(const _FileCard(name: 'تقرير سنوي', fileType: 'docx'), locale: const Locale('ar'), brightness: Brightness.dark),
          ),
          GoldenTestScenario(
            name: 'image-jpg',
            child: _wrap(const _FileCard(name: 'photo.jpg', fileType: 'jpg')),
          ),
          GoldenTestScenario(
            name: 'xlsx-sheet',
            child: _wrap(const _FileCard(name: 'Data.xlsx', fileType: 'xlsx')),
          ),
          GoldenTestScenario(
            name: 'video-mp4',
            child: _wrap(const _FileCard(name: 'Meeting.mp4', fileType: 'mp4')),
          ),
        ],
      ),
    );
  });
}
