import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:office_archiving/cubit/item_section_cubit/item_section_cubit.dart';
import 'package:office_archiving/cubit/locale_cubit/locale_cubit.dart';
import 'package:office_archiving/cubit/section_cubit/section_cubit.dart';
import 'package:office_archiving/cubit/theme_cubit/theme_cubit.dart';
import 'package:office_archiving/l10n/app_localizations.dart';
import 'package:office_archiving/services/sqlite_service.dart';

import 'mocks.dart';

/// Pump a widget wrapped with all required providers and localizations.
///
/// [locale] defaults to English. Pass `const Locale('ar')` for RTL tests.
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    Locale locale = const Locale('en'),
    AppTheme theme = AppTheme.light,
    DatabaseService? db,
  }) async {
    final mockDb = db ?? MockDatabaseService();
    if (db == null) {
      _stubDefaultMocks(mockDb as MockDatabaseService);
    }

    await pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(initial: theme)),
          BlocProvider(create: (_) => LocaleCubit(initial: locale)),
          BlocProvider(create: (_) => SectionCubit(mockDb)),
          BlocProvider(create: (_) => ItemSectionCubit(mockDb)),
        ],
        child: BlocBuilder<ThemeCubit, AppTheme>(
          builder: (context, appTheme) => MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: ThemeData.light(),
            darkTheme: ThemeData.dark(),
            home: Scaffold(body: widget),
          ),
        ),
      ),
    );

    await pump();
  }
}

void _stubDefaultMocks(MockDatabaseService mock) {
  when(() => mock.getAllSections()).thenAnswer((_) async => []);
  when(() => mock.getItemsBySectionId(any())).thenAnswer((_) async => []);
  when(() => mock.changes).thenAnswer((_) => const Stream.empty());
}
