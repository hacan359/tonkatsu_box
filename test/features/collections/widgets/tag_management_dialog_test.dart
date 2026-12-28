import 'package:core/models/tag.dart';
import 'package:core/models/tag_folder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/features/collections/widgets/tag_management_dialog.dart';

import '../../../helpers/test_helpers.dart';

void main() {
  late MockGlobalTagDao mockDao;

  setUpAll(registerAllFallbacks);

  setUp(() {
    mockDao = MockGlobalTagDao();
    when(() => mockDao.getAll()).thenAnswer(
      (_) async => <Tag>[
        createTestTag(id: 1, name: 'Alpha'),
        createTestTag(id: 2, name: 'Beta', sortOrder: 1),
      ],
    );
    when(() => mockDao.getFolders()).thenAnswer((_) async => <TagFolder>[]);
    when(() => mockDao.getAllItemTags()).thenAnswer(
      (_) async => <int, List<int>>{
        10: <int>[1],
        11: <int>[1],
      },
    );
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpApp(
      const TagManagementDialog(),
      overrides: <Override>[
        globalTagDaoProvider.overrideWithValue(mockDao),
      ],
    );
  }

  group('TagManagementDialog folders', () {
    void stubFolder() {
      when(() => mockDao.getAll()).thenAnswer(
        (_) async => <Tag>[
          createTestTag(id: 1, name: 'Alpha'),
          createTestTag(id: 2, name: 'Beta', sortOrder: 1, folderId: 7),
        ],
      );
      when(() => mockDao.getFolders()).thenAnswer(
        (_) async => <TagFolder>[createTestTagFolder(id: 7, name: 'Genres')],
      );
    }

    testWidgets('should render folders on a phone without exceptions', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      stubFolder();

      await pump(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Genres'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('should create a folder from the new folder button', (
      WidgetTester tester,
    ) async {
      when(() => mockDao.createFolder('Mood', color: null)).thenAnswer(
        (_) async => createTestTagFolder(id: 8, name: 'Mood'),
      );
      await pump(tester);

      await tester.tap(find.byIcon(Icons.create_new_folder_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Mood');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      verify(() => mockDao.createFolder('Mood', color: null)).called(1);
      expect(find.text('Mood'), findsOneWidget);
    });

    testWidgets('should file a tag through its move menu', (
      WidgetTester tester,
    ) async {
      stubFolder();
      when(() => mockDao.setTagFolder(1, 7)).thenAnswer((_) async {});
      await pump(tester);

      await tester.tap(find.byIcon(Icons.drive_file_move_outline).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Genres').last);
      await tester.pumpAndSettle();

      verify(() => mockDao.setTagFolder(1, 7)).called(1);
    });

    testWidgets('should delete a folder after confirmation', (
      WidgetTester tester,
    ) async {
      stubFolder();
      when(() => mockDao.deleteFolder(7)).thenAnswer((_) async {});
      await pump(tester);

      // Rows: Alpha (unfiled), the Genres header, then Beta.
      await tester.tap(find.byIcon(Icons.delete_outline).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();

      verify(() => mockDao.deleteFolder(7)).called(1);
      expect(find.text('Genres'), findsNothing);
      expect(find.text('Beta'), findsOneWidget);
    });
  });

  group('TagManagementDialog', () {
    testWidgets('should render every tag row without exceptions', (
      WidgetTester tester,
    ) async {
      await pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
    });

    testWidgets('should show usage counts from the item links', (
      WidgetTester tester,
    ) async {
      await pump(tester);
      expect(find.text('· 2'), findsOneWidget);
    });

    testWidgets('should create a tag from the search query on Enter', (
      WidgetTester tester,
    ) async {
      when(
        () => mockDao.create(
          any(),
          color: any(named: 'color'),
          textColor: any(named: 'textColor'),
        ),
      ).thenAnswer(
        (_) async => createTestTag(id: 9, name: 'fresh', sortOrder: 2),
      );

      await pump(tester);
      await tester.enterText(find.byType(TextField), 'fresh');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      verify(
        () => mockDao.create(
          'fresh',
          color: null,
          textColor: any(named: 'textColor'),
        ),
      ).called(1);
      expect(find.text('fresh'), findsOneWidget);
    });

    testWidgets('should not hit the DAO when creating a duplicate name', (
      WidgetTester tester,
    ) async {
      await pump(tester);
      await tester.enterText(find.byType(TextField), 'ALPHA');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      verifyNever(
        () => mockDao.create(
          any(),
          color: any(named: 'color'),
          textColor: any(named: 'textColor'),
        ),
      );
    });
  });
}
