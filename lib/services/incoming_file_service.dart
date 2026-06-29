import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:open_file/open_file.dart';

import 'package:office_archiving/cubit/section_cubit/section_cubit.dart';
import 'package:office_archiving/helper/docx_viewer_page.dart';
import 'package:office_archiving/helper/image_viewer_page.dart';
import 'package:office_archiving/helper/pdf_viewer.dart';
import 'package:office_archiving/helper/xlsx_viewer_page.dart';
import 'package:office_archiving/pages/rich_text_editor_page.dart';
import 'package:office_archiving/services/document_storage_service.dart';
import 'package:office_archiving/services/sqlite_service.dart';

/// يعالج فتح ملف خارجي (من تطبيق آخر / مدير الملفات).
///
/// التدفّق: ملف وارد → نسخة ثابتة داخل التخزين → إنشاء قسم باسم الملف
/// (أو إعادة استخدام قسم بنفس الاسم) → إضافة الملف كعنصر → فتح العارض
/// المناسب **مباشرةً** فوق الشاشة الرئيسية دون أن يرى المستخدم شاشة القسم.
///
/// يعتمد نمطاً هجيناً (pull + push) لتفادي سباقات الإقلاع البارد:
/// - الإقلاع البارد: Dart يسحب الملف الأولي عبر `getInitialFile`.
/// - التطبيق يعمل بالفعل: native يدفع `openFile`.
class IncomingFileService {
  IncomingFileService._();

  static final IncomingFileService instance = IncomingFileService._();

  static const MethodChannel _channel =
      MethodChannel('com.werewolf.office_archiving/open_file');

  GlobalKey<NavigatorState>? _navigatorKey;
  bool _homeReady = false;
  bool _busy = false;
  String? _pendingPath;
  String? _lastHandledPath;
  DateTime? _lastHandledAt;

  /// يُستدعى مرة واحدة من `main` عند تهيئة التطبيق.
  void init(GlobalKey<NavigatorState> navigatorKey) {
    _navigatorKey = navigatorKey;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openFile') {
        final path = call.arguments as String?;
        if (path != null && path.isNotEmpty) {
          _enqueue(path);
        }
      }
      return null;
    });
    _pullInitialFile();
  }

  /// يُستدعى من `HomeScreen` بعد أول إطار — يفتح أي ملف معلّق.
  void markHomeReady() {
    _homeReady = true;
    _drain();
  }

  Future<void> _pullInitialFile() async {
    try {
      final path = await _channel.invokeMethod<String>('getInitialFile');
      if (path != null && path.isNotEmpty) {
        _enqueue(path);
      }
    } catch (e) {
      log('IncomingFileService.getInitialFile error: $e');
    }
  }

  void _enqueue(String path) {
    _pendingPath = path;
    _drain();
  }

  Future<void> _drain() async {
    if (_busy || !_homeReady) return;
    if (_navigatorKey?.currentState == null) return;
    final path = _pendingPath;
    if (path == null) return;

    // منع المعالجة المزدوجة لنفس الملف (سحب + دفع) خلال نافذة قصيرة.
    final now = DateTime.now();
    if (_lastHandledPath == path &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!).inSeconds < 2) {
      _pendingPath = null;
      return;
    }

    _busy = true;
    _pendingPath = null;
    _lastHandledPath = path;
    _lastHandledAt = now;
    try {
      await _handle(path);
    } catch (e) {
      log('IncomingFileService handle error: $e');
    } finally {
      _busy = false;
      if (_pendingPath != null) {
        _drain();
      }
    }
  }

  Future<void> _handle(String sourcePath) async {
    final storage = DocumentStorageService.instance;
    final db = DatabaseService.instance;

    // 1) نسخة ثابتة داخل مجلد imports (نسخة الكاش قد تُحذف).
    final stem = storage.fileNameStem(sourcePath);
    final displayName = stem.trim().isEmpty ? 'document' : stem.trim();
    final persisted = await storage.persistFile(
      sourcePath: sourcePath,
      directory: ManagedDirectory.imports,
      preferredName: displayName,
      prefix: 'import',
    );
    final filePath = persisted.path;
    final fileType = storage.extensionOf(filePath);

    // 2) قسم باسم الملف (إعادة استخدام إن وُجد).
    final sectionId = await _getOrCreateSection(db, displayName);
    if (sectionId == -1) return;

    // 3) إضافة العنصر إن لم يكن موجوداً بالاسم نفسه داخل القسم.
    final existing = await db.getItemsBySectionId(sectionId);
    final already = existing.any((row) =>
        (row['name'] as String?)?.toLowerCase() == displayName.toLowerCase());
    if (!already) {
      await db.insertItem(displayName, filePath, fileType, sectionId);
    }

    // 4) تحديث قائمة الأقسام في الرئيسية كي يظهر القسم الجديد عند الرجوع.
    final ctx = _navigatorKey?.currentContext;
    if (ctx != null && ctx.mounted) {
      try {
        ctx.read<SectionCubit>().loadSections();
      } catch (_) {}
    }

    // 5) فتح العارض المناسب مباشرة.
    _openViewer(filePath, fileType);
  }

  Future<int> _getOrCreateSection(DatabaseService db, String name) async {
    final sections = await db.getAllSections();
    for (final s in sections) {
      if ((s['name'] as String?) == name) {
        return s['id'] as int;
      }
    }
    final id = await db.insertSection(name);
    if (id == -1) {
      // سباق نادر: أُنشئ القسم بين الفحص والإدراج.
      final after = await db.getAllSections();
      final match = after.firstWhere(
        (s) => s['name'] == name,
        orElse: () => <String, dynamic>{'id': -1},
      );
      return match['id'] as int;
    }
    return id;
  }

  void _openViewer(String filePath, String fileType) {
    final navState = _navigatorKey?.currentState;
    if (navState == null) return;

    final type = fileType.toLowerCase();
    Widget? page;
    if (type == 'pdf') {
      page = MyPdfViewer(filePath: filePath);
    } else if (type == 'txt') {
      page = RichTextEditorPage(existingPath: filePath, fileType: 'txt');
    } else if (DocumentStorageService.imageExtensions.contains(type)) {
      page = ImageViewerPage(filePath: filePath);
    } else if (type == 'docx') {
      page = DocxViewerPage(filePath: filePath);
    } else if (type == 'xlsx') {
      page = XlsxViewerPage(filePath: filePath);
    }

    if (page != null) {
      final route = page;
      navState.push(MaterialPageRoute(builder: (_) => route));
    } else {
      OpenFile.open(filePath);
    }
  }
}
