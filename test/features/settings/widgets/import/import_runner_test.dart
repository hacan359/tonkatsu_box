import 'dart:async';

import 'package:core/models/collection.dart';
import 'package:core/models/collection_import.dart';
import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tonkatsu_box/core/database/database_service.dart';
import 'package:tonkatsu_box/core/import/import_progress.dart';
import 'package:tonkatsu_box/features/collections/providers/collections_provider.dart';
import 'package:tonkatsu_box/features/settings/screens/import_result_screen.dart';
import 'package:tonkatsu_box/features/settings/widgets/import/import_runner.dart';

import '../../../../helpers/test_helpers.dart';

class _Collections extends CollectionsNotifier {
  static int builds = 0;

  @override
  Future<List<Collection>> build() async {
    builds++;
    return const <Collection>[];
  }
}

class _Harness extends ConsumerStatefulWidget {
  const _Harness({required this.start, this.describeError});

  final ImportStarter start;
  final String? Function(Exception error)? describeError;

  @override
  ConsumerState<_Harness> createState() => _HarnessState();
}

class _HarnessState extends ConsumerState<_Harness>
    with InlineImportRunner<_Harness> {
  @override
  Widget build(BuildContext context) {
    ref.watch(collectionsProvider);
    return Column(
      children: <Widget>[
        Text('importing:$isImporting'),
        Text('current:${importProgress?.current}'),
        TextButton(
          onPressed: () => runInlineImport(
            source: ImportSourceKind.steam,
            start: widget.start,
            options: const <String, Object?>{'k': 'v'},
            describeError: widget.describeError,
          ),
          child: const Text('run'),
        ),
        TextButton(
          onPressed: () async {
            final UniversalImportResult? result = await runImportInDialog(
              context,
              title: 'Importing',
              start: widget.start,
            );
            if (result == null || !context.mounted) return;
            completeImport(
              context,
              ref,
              result: result,
              source: ImportSourceKind.trakt,
            );
          },
          child: const Text('dialog'),
        ),
      ],
    );
  }
}

void main() {
  late MockDatabaseService mockDb;
  late MockCollectionImportDao mockImportDao;

  setUpAll(() {
    registerAllFallbacks();
    registerFallbackValue(
      CollectionImport(
        collectionId: 0,
        source: ImportSourceKind.steam,
        lastRunAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    _Collections.builds = 0;
    mockDb = MockDatabaseService();
    mockImportDao = MockCollectionImportDao();
    when(() => mockDb.collectionImportDao).thenReturn(mockImportDao);
    when(() => mockImportDao.upsert(any())).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester, {
    required ImportStarter start,
    String? Function(Exception error)? describeError,
  }) {
    return tester.pumpApp(
      _Harness(start: start, describeError: describeError),
      wrapInScaffold: true,
      overrides: <Override>[
        databaseServiceProvider.overrideWithValue(mockDb),
        collectionsProvider.overrideWith(_Collections.new),
      ],
    );
  }

  const UniversalImportResult success = UniversalImportResult(
    sourceName: 'Steam',
    success: true,
    collectionId: 5,
  );

  group('InlineImportRunner', () {
    group('runInlineImport', () {
      testWidgets('should expose progress while the import runs', (
        WidgetTester tester,
      ) async {
        final Completer<UniversalImportResult> completer =
            Completer<UniversalImportResult>();
        await pump(
          tester,
          start: (void Function(ImportProgress) onProgress) {
            onProgress(
              const ImportProgress(
                stage: ImportStage.addingItems,
                current: 2,
                total: 9,
              ),
            );
            return completer.future;
          },
        );

        await tester.tap(find.text('run'));
        await tester.pump();

        expect(find.text('importing:true'), findsOneWidget);
        expect(find.text('current:2'), findsOneWidget);

        completer.complete(success);
        await tester.pumpAndSettle();
      });

      testWidgets('should record the run and open the result on success', (
        WidgetTester tester,
      ) async {
        await pump(tester, start: (_) async => success);

        await tester.tap(find.text('run'));
        await tester.pumpAndSettle();

        expect(find.byType(ImportResultScreen), findsOneWidget);
        final CollectionImport recorded =
            verify(() => mockImportDao.upsert(captureAny())).captured.single
                as CollectionImport;
        expect(recorded.collectionId, 5);
        expect(recorded.source, ImportSourceKind.steam);
        expect(recorded.options, <String, Object?>{'k': 'v'});
      });

      testWidgets('should refresh collections after a successful run', (
        WidgetTester tester,
      ) async {
        await pump(tester, start: (_) async => success);
        final int before = _Collections.builds;

        await tester.tap(find.text('run'));
        await tester.pump();
        await tester.pump();

        expect(_Collections.builds, greaterThan(before));
        await tester.pumpAndSettle();
      });

      testWidgets('should show the fatal error and stay on the form', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          start: (_) async => const UniversalImportResult.failure(
            sourceName: 'Steam',
            error: 'Library is private',
          ),
        );

        await tester.tap(find.text('run'));
        await tester.pump();
        await tester.pump();

        expect(find.text('Library is private'), findsOneWidget);
        expect(find.byType(ImportResultScreen), findsNothing);
        expect(find.text('importing:false'), findsOneWidget);
        verifyNever(() => mockImportDao.upsert(any()));
      });

      testWidgets('should use the source message for a known exception', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          start: (_) async => throw const FormatException('boom'),
          describeError: (Exception e) =>
              e is FormatException ? 'No such user' : null,
        );

        await tester.tap(find.text('run'));
        await tester.pump();
        await tester.pump();

        expect(find.text('No such user'), findsOneWidget);
        expect(find.text('importing:false'), findsOneWidget);
      });

      testWidgets('should fall back to the generic error for the rest', (
        WidgetTester tester,
      ) async {
        await pump(
          tester,
          start: (_) async => throw Exception('boom'),
          describeError: (Exception e) => null,
        );

        await tester.tap(find.text('run'));
        await tester.pump();
        await tester.pump();

        expect(find.textContaining('boom'), findsOneWidget);
        expect(find.byType(ImportResultScreen), findsNothing);
        expect(find.text('importing:false'), findsOneWidget);
      });
    });
  });

  group('runImportInDialog', () {
    testWidgets('should hand back the result once the dialog closes', (
      WidgetTester tester,
    ) async {
      await pump(
        tester,
        start: (void Function(ImportProgress) onProgress) async {
          // Without a progress event the dialog keeps its loader spinning.
          onProgress(
            const ImportProgress(
              stage: ImportStage.completed,
              current: 1,
              total: 1,
            ),
          );
          return success;
        },
      );

      await tester.tap(find.text('dialog'));
      await tester.pumpAndSettle();
      expect(find.byType(ImportResultScreen), findsNothing);

      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(find.byType(ImportResultScreen), findsOneWidget);
      verify(() => mockImportDao.upsert(any())).called(1);
    });
  });
}
