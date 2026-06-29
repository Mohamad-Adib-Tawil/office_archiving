import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:office_archiving/cubit/section_cubit/section_cubit.dart';
import 'package:office_archiving/l10n/app_localizations.dart';
import 'package:office_archiving/models/section.dart';

import '../helpers/mocks.dart';

void main() {
  late MockDatabaseService mockDb;

  setUp(() {
    mockDb = MockDatabaseService();
    when(() => mockDb.changes).thenAnswer((_) => const Stream.empty());
  });

  group('SectionCubit - loadSections', () {
    blocTest<SectionCubit, SectionState>(
      'emits SectionLoaded with mapped sections on success',
      build: () {
        when(() => mockDb.getAllSections()).thenAnswer((_) async => [
              {'id': 1, 'name': 'HR', 'coverPath': null},
              {'id': 2, 'name': 'Finance', 'coverPath': '/img.jpg'},
            ]);
        return SectionCubit(mockDb);
      },
      act: (cubit) => cubit.loadSections(),
      expect: () => [
        isA<SectionLoaded>().having(
          (s) => s.sections.map((e) => e.name).toList(),
          'names',
          ['HR', 'Finance'],
        ),
      ],
    );

    blocTest<SectionCubit, SectionState>(
      'emits SectionError when getAllSections throws',
      build: () {
        when(() => mockDb.getAllSections()).thenThrow(Exception('DB error'));
        return SectionCubit(mockDb);
      },
      act: (cubit) => cubit.loadSections(),
      expect: () => [isA<SectionError>()],
    );
  });

  group('SectionCubit - addSection (success path via blocTest)', () {
    blocTest<SectionCubit, SectionState>(
      'calls insertSection and emits SectionLoaded with new section',
      build: () {
        // First call from _checkSectionNameUnique — name is unique
        when(() => mockDb.getAllSections()).thenAnswer((_) async => [
              {'id': 1, 'name': 'HR', 'coverPath': null},
            ]);
        when(() => mockDb.insertSection('Legal')).thenAnswer((_) async => 2);
        return SectionCubit(mockDb)
          ..emit(SectionLoaded([Section(id: 1, name: 'HR')]));
      },
      act: (cubit) async {
        // Context is only used on error paths; success path never touches it.
        await cubit.addSection('Legal', _FakeContext());
      },
      expect: () => [
        isA<SectionLoaded>().having(
          (s) => s.sections.length,
          'length',
          2,
        ),
      ],
      verify: (_) => verify(() => mockDb.insertSection('Legal')).called(1),
    );

    blocTest<SectionCubit, SectionState>(
      'does not call insertSection when name is duplicate',
      build: () {
        when(() => mockDb.getAllSections()).thenAnswer((_) async => [
              {'id': 1, 'name': 'HR', 'coverPath': null},
            ]);
        return SectionCubit(mockDb)
          ..emit(SectionLoaded([Section(id: 1, name: 'HR')]));
      },
      act: (cubit) async {
        // Duplicate name — _checkSectionNameUnique returns false.
        // context.mounted is false for _FakeContext → returns fallback string.
        await cubit.addSection('HR', _FakeContext());
      },
      expect: () => [],
      verify: (_) => verifyNever(() => mockDb.insertSection(any())),
    );
  });

  group('SectionCubit - addSection (context-dependent paths)', () {
    testWidgets('returns non-null error string for empty name', (tester) async {
      when(() => mockDb.getAllSections()).thenAnswer((_) async => []);

      final cubit = SectionCubit(mockDb);
      String? result;

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(builder: (ctx) {
              return ElevatedButton(
                onPressed: () async {
                  result = await cubit.addSection('', ctx);
                },
                child: const Text('tap'),
              );
            }),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result, isA<String>());

      cubit.close();
    });
  });

  group('SectionCubit - updateSectionName', () {
    blocTest<SectionCubit, SectionState>(
      'calls updateSectionName on DB and emits updated SectionLoaded',
      build: () {
        when(() => mockDb.updateSectionName(any(), any())).thenAnswer((_) async {});
        return SectionCubit(mockDb)
          ..emit(SectionLoaded([Section(id: 1, name: 'Old Name')]));
      },
      act: (cubit) => cubit.updateSectionName(1, 'New Name'),
      expect: () => [
        isA<SectionLoaded>().having(
          (s) => s.sections.first.name,
          'updated name',
          'New Name',
        ),
      ],
      verify: (_) => verify(() => mockDb.updateSectionName(1, 'New Name')).called(1),
    );

    blocTest<SectionCubit, SectionState>(
      'emits SectionError when updateSectionName throws',
      build: () {
        when(() => mockDb.updateSectionName(any(), any())).thenThrow(Exception('fail'));
        return SectionCubit(mockDb)
          ..emit(SectionLoaded([Section(id: 1, name: 'Old')]));
      },
      act: (cubit) => cubit.updateSectionName(1, 'New'),
      expect: () => [isA<SectionError>()],
    );
  });

  group('SectionCubit - deleteSection', () {
    blocTest<SectionCubit, SectionState>(
      'calls deleteSection on DB then reloads',
      build: () {
        when(() => mockDb.deleteSection(any())).thenAnswer((_) async {});
        when(() => mockDb.getAllSections()).thenAnswer((_) async => []);
        return SectionCubit(mockDb);
      },
      act: (cubit) => cubit.deleteSection(1),
      verify: (_) {
        verify(() => mockDb.deleteSection(1)).called(1);
        verify(() => mockDb.getAllSections()).called(greaterThanOrEqualTo(1));
      },
    );
  });

  group('SectionCubit - updateSectionCover', () {
    blocTest<SectionCubit, SectionState>(
      'updates cover in state when section is found',
      build: () {
        when(() => mockDb.updateSectionCover(any(), any())).thenAnswer((_) async {});
        when(() => mockDb.getAllSections()).thenAnswer((_) async => []);
        return SectionCubit(mockDb)
          ..emit(SectionLoaded([Section(id: 1, name: 'HR', coverPath: null)]));
      },
      act: (cubit) => cubit.updateSectionCover(1, '/new_cover.jpg'),
      expect: () => [
        isA<SectionLoaded>().having(
          (s) => s.sections.first.coverPath,
          'coverPath',
          '/new_cover.jpg',
        ),
      ],
    );
  });
}

/// Fake BuildContext: context.mounted returns false, so addSection falls back
/// to the non-context error string for duplicate names.
class _FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => false;
}
