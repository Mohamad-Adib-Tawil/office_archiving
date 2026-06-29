import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:office_archiving/cubit/item_section_cubit/item_section_cubit.dart';
import 'package:office_archiving/models/item.dart';
import 'package:office_archiving/theme/app_icons.dart';
import 'package:office_archiving/widgets/empty_state.dart';
import 'package:office_archiving/widgets/grid_view_items_success.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

void main() {
  late MockDatabaseService mockDb;
  late ItemSectionCubit cubit;

  setUp(() {
    mockDb = MockDatabaseService();
    when(() => mockDb.getItemsBySectionId(any())).thenAnswer((_) async => []);
    cubit = ItemSectionCubit(mockDb);
  });

  tearDown(() => cubit.close());

  ItemSection makeItem({
    int id = 1,
    String name = 'Test File',
    String fileType = 'pdf',
    String filePath = '/fake/path.pdf',
    int sectionId = 1,
  }) =>
      ItemSection(id: id, name: name, fileType: fileType, filePath: filePath, idSection: sectionId);

  group('GridViewItemsSuccess', () {
    testWidgets('shows EmptyState when items list is empty', (tester) async {
      await tester.pumpApp(
        GridViewItemsSuccess(items: const [], itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.byType(EmptyState), findsOneWidget);
    });

    testWidgets('shows GridView when items are provided', (tester) async {
      final items = [
        makeItem(id: 1, name: 'Invoice.pdf'),
        makeItem(id: 2, name: 'Report.pdf'),
      ];
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('displays item names in grid', (tester) async {
      final items = [makeItem(name: 'Invoice.pdf', fileType: 'pdf')];
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.text('Invoice.pdf'), findsOneWidget);
    });

    testWidgets('displays PDF icon for pdf fileType', (tester) async {
      final items = [makeItem(fileType: 'pdf')];
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.byIcon(AppIcons.pdf), findsWidgets);
    });

    testWidgets('displays file type label in uppercase', (tester) async {
      final items = [makeItem(fileType: 'docx')];
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.text('DOCX'), findsOneWidget);
    });

    testWidgets('renders correctly in Arabic locale', (tester) async {
      final items = [makeItem(name: 'فاتورة', fileType: 'pdf')];
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
        locale: const Locale('ar'),
      );
      await tester.pump();
      expect(find.text('فاتورة'), findsOneWidget);
    });

    testWidgets('shows multiple items in grid correctly', (tester) async {
      final items = List.generate(
        4,
        (i) => makeItem(id: i + 1, name: 'File $i', fileType: 'pdf'),
      );
      await tester.pumpApp(
        GridViewItemsSuccess(items: items, itemSectionCubit: cubit),
      );
      await tester.pump();
      expect(find.byType(GridView), findsOneWidget);
      // At least some items should be visible
      expect(find.text('File 0'), findsWidgets);
    });
  });
}
