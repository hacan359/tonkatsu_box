import 'package:core/models/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/features/collections/providers/collections_provider.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_target_selector.dart';
import 'package:tonkatsu_box/l10n/app_localizations.dart';
import 'package:tonkatsu_box/shared/widgets/collection_picker_field.dart';

import '../../../../helpers/test_helpers.dart';

class _Collections extends CollectionsNotifier {
  _Collections(this._items);

  final List<Collection> _items;

  @override
  Future<List<Collection>> build() async => _items;
}

void main() {
  group('ImportTarget', () {
    group('initial', () {
      test('should create a new collection when no id is given', () {
        final ImportTarget target = ImportTarget.initial(null);

        expect(target.useNewCollection, isTrue);
        expect(target.isChosen, isTrue);
        expect(target.collectionId, isNull);
      });

      test('should point at the given collection', () {
        final ImportTarget target = ImportTarget.initial(7);

        expect(target.useNewCollection, isFalse);
        expect(target.isChosen, isTrue);
        expect(target.collectionId, 7);
      });
    });

    group('isChosen', () {
      test('should be false for an existing target with nothing picked', () {
        expect(const ImportTarget.existing(null).isChosen, isFalse);
      });
    });
  });

  group('ImportTargetSelector', () {
    Future<List<ImportTarget>> pump(
      WidgetTester tester, {
      required ImportTarget target,
      bool enabled = true,
      TextEditingController? newNameController,
      List<Collection> collections = const <Collection>[],
    }) async {
      final List<ImportTarget> changes = <ImportTarget>[];
      await tester.pumpApp(
        ImportTargetSelector(
          target: target,
          enabled: enabled,
          newNameController: newNameController,
          onChanged: changes.add,
        ),
        wrapInScaffold: true,
        overrides: <Override>[
          collectionsProvider.overrideWith(() => _Collections(collections)),
        ],
      );
      return changes;
    }

    S loc(WidgetTester tester) =>
        S.of(tester.element(find.byType(ImportTargetSelector)));

    testWidgets('should switch to an existing collection on tap', (
      WidgetTester tester,
    ) async {
      final List<ImportTarget> changes = await pump(
        tester,
        target: const ImportTarget.createNew(),
      );

      await tester.tap(find.text(loc(tester).importUseExistingCollection));

      expect(changes.single.useNewCollection, isFalse);
      expect(changes.single.isChosen, isFalse);
    });

    testWidgets('should drop the picked collection when switching to new', (
      WidgetTester tester,
    ) async {
      final List<ImportTarget> changes = await pump(
        tester,
        target: const ImportTarget.existing(3),
      );

      await tester.tap(find.text(loc(tester).importCreateNew));

      expect(changes.single.useNewCollection, isTrue);
      expect(changes.single.selectedCollectionId, isNull);
    });

    testWidgets('should ignore taps while disabled', (
      WidgetTester tester,
    ) async {
      final List<ImportTarget> changes = await pump(
        tester,
        target: const ImportTarget.createNew(),
        enabled: false,
      );

      await tester.tap(find.text(loc(tester).importUseExistingCollection));

      expect(changes, isEmpty);
    });

    testWidgets('should show the name field only for a new collection', (
      WidgetTester tester,
    ) async {
      final TextEditingController controller = TextEditingController();
      addTearDown(controller.dispose);

      await pump(
        tester,
        target: const ImportTarget.createNew(),
        newNameController: controller,
      );
      expect(find.byType(TextField), findsOneWidget);

      await pump(
        tester,
        target: const ImportTarget.existing(null),
        newNameController: controller,
      );
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('should offer the picker when collections exist', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        target: const ImportTarget.existing(null),
        collections: <Collection>[createTestCollection(id: 1)],
      );

      expect(find.byType(CollectionPickerField), findsOneWidget);
    });

    testWidgets('should not offer the picker without collections', (
      WidgetTester tester,
    ) async {
      await pump(tester, target: const ImportTarget.existing(null));

      expect(find.byType(CollectionPickerField), findsNothing);
    });
  });
}
