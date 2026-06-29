import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:office_archiving/cubit/item_section_cubit/item_section_cubit.dart';

import '../helpers/mocks.dart';

void main() {
  late MockDatabaseService mockDb;

  const sectionId = 1;
  const rawItems = [
    {
      'id': 1,
      'name': 'Invoice.pdf',
      'filePath': '/docs/invoice.pdf',
      'fileType': 'pdf',
      'sectionId': 1,
    },
    {
      'id': 2,
      'name': 'Report.docx',
      'filePath': '/docs/report.docx',
      'fileType': 'docx',
      'sectionId': 1,
    },
  ];

  setUp(() {
    mockDb = MockDatabaseService();
  });

  group('ItemSectionCubit - fetchItemsBySectionId', () {
    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits [Loading, Loaded] with correct items',
      build: () {
        when(() => mockDb.getItemsBySectionId(sectionId))
            .thenAnswer((_) async => rawItems);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.fetchItemsBySectionId(sectionId),
      expect: () => [
        isA<ItemSectionLoading>(),
        isA<ItemSectionLoaded>().having(
          (s) => s.items.length,
          'items count',
          2,
        ),
      ],
    );

    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits [Loading, Error] when DB throws',
      build: () {
        when(() => mockDb.getItemsBySectionId(any()))
            .thenThrow(Exception('DB error'));
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.fetchItemsBySectionId(sectionId),
      expect: () => [isA<ItemSectionLoading>(), isA<ItemSectionError>()],
    );

    blocTest<ItemSectionCubit, ItemSectionState>(
      'refreshItems does not emit Loading state',
      build: () {
        when(() => mockDb.getItemsBySectionId(sectionId))
            .thenAnswer((_) async => rawItems);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.refreshItems(sectionId),
      expect: () => [
        isA<ItemSectionLoaded>().having((s) => s.items.length, 'count', 2),
      ],
    );
  });

  group('ItemSectionCubit - addItem', () {
    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits ItemAdded then ItemSectionLoaded after successful insert',
      build: () {
        when(() => mockDb.insertItem(any(), any(), any(), any()))
            .thenAnswer((_) async => 99);
        when(() => mockDb.getItemsBySectionId(sectionId))
            .thenAnswer((_) async => [
                  {
                    'id': 99,
                    'name': 'New.pdf',
                    'filePath': '/new.pdf',
                    'fileType': 'pdf',
                    'sectionId': sectionId,
                  }
                ]);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.addItem('New.pdf', '/new.pdf', 'pdf', sectionId),
      expect: () => [
        isA<ItemAdded>().having((s) => s.itemId.id, 'new item id', 99),
        isA<ItemSectionLoading>(),
        isA<ItemSectionLoaded>(),
      ],
    );

    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits ItemSectionError when insertItem throws',
      build: () {
        when(() => mockDb.insertItem(any(), any(), any(), any()))
            .thenThrow(Exception('insert failed'));
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.addItem('Doc', '/doc.pdf', 'pdf', sectionId),
      expect: () => [isA<ItemSectionError>()],
    );
  });

  group('ItemSectionCubit - deleteItem', () {
    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits ItemDeleted then reloads items',
      build: () {
        when(() => mockDb.deleteItemWithFile(any())).thenAnswer((_) async {});
        when(() => mockDb.getItemsBySectionId(sectionId))
            .thenAnswer((_) async => []);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.deleteItem(1, sectionId),
      expect: () => [
        isA<ItemDeleted>().having((s) => s.itemId, 'deleted id', 1),
        isA<ItemSectionLoading>(),
        isA<ItemSectionLoaded>(),
      ],
      verify: (_) => verify(() => mockDb.deleteItemWithFile(1)).called(1),
    );
  });

  group('ItemSectionCubit - updateItemName', () {
    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits ItemNameUpdated then reloads',
      build: () {
        when(() => mockDb.updateItemName(any(), any())).thenAnswer((_) async {});
        when(() => mockDb.getItemsBySectionId(sectionId))
            .thenAnswer((_) async => []);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.updateItemName(1, 'Renamed', sectionId),
      expect: () => [
        isA<ItemNameUpdated>()
            .having((s) => s.newName, 'new name', 'Renamed')
            .having((s) => s.itemId, 'item id', 1),
        isA<ItemSectionLoading>(),
        isA<ItemSectionLoaded>(),
      ],
    );
  });

  group('ItemSectionCubit - searchItems', () {
    blocTest<ItemSectionCubit, ItemSectionState>(
      'emits [Loading, Loaded] with search results',
      build: () {
        when(() => mockDb.searchByNameOrOcrInSection(any(), any()))
            .thenAnswer((_) async => [rawItems.first]);
        return ItemSectionCubit(mockDb);
      },
      act: (cubit) => cubit.searchItems('Invoice', sectionId),
      expect: () => [
        isA<ItemSectionLoading>(),
        isA<ItemSectionLoaded>()
            .having((s) => s.items.length, 'result count', 1),
      ],
      verify: (_) =>
          verify(() => mockDb.searchByNameOrOcrInSection('Invoice', sectionId))
              .called(1),
    );
  });
}
