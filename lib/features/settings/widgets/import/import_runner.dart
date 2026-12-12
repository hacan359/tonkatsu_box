import 'dart:async';

import 'package:core/models/import_source_kind.dart';
import 'package:core/models/universal_import_result.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/api/api_error_extract.dart';
import '../../../../core/import/import_progress.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/extensions/snackbar_extension.dart';
import '../../../../shared/widgets/glass_dialog.dart';
import '../../../../shared/widgets/import_progress_dialog.dart';
import '../../../collections/providers/canvas_provider.dart';
import '../../../collections/providers/collection_covers_provider.dart';
import '../../../collections/providers/collection_imports_provider.dart';
import '../../../collections/providers/collections_provider.dart';
import '../../../home/providers/all_items_provider.dart';
import '../../../wishlist/providers/wishlist_provider.dart';
import '../../screens/import_result_screen.dart';

typedef ImportStarter = Future<UniversalImportResult> Function(
  void Function(ImportProgress progress) onProgress,
);

/// Null [collectionId] still refreshes the lists: a run that failed halfway
/// may have created a collection the UI has not seen yet.
void invalidateAfterImport(WidgetRef ref, int? collectionId) {
  ref.invalidate(collectionsProvider);
  if (collectionId != null) {
    ref.invalidate(collectionStatsProvider(collectionId));
    ref.invalidate(collectionCoversProvider(collectionId));
    ref.invalidate(collectionItemsNotifierProvider(collectionId));
    ref.invalidate(canvasNotifierProvider(collectionId));
  }
  ref.invalidate(allItemsNotifierProvider);
  ref.invalidate(wishlistProvider);
}

/// What every source does once its run has settled: refresh, record the run,
/// then show the result screen or the fatal error.
void completeImport(
  BuildContext context,
  WidgetRef ref, {
  required UniversalImportResult result,
  required ImportSourceKind source,
  Map<String, Object?> options = const <String, Object?>{},
}) {
  final int? collectionId = result.effectiveCollectionId;
  invalidateAfterImport(ref, collectionId);

  if (!result.success) {
    final String? fatalError = result.fatalError;
    if (fatalError != null) {
      context.showErrorSnack(fatalError, detail: result.fatalDetail);
    }
    return;
  }

  unawaited(
    recordCollectionImport(
      ref,
      source: source,
      collectionId: collectionId,
      options: options,
    ),
  );
  // Pushed without an await or follow-up pop: the import screen stays
  // underneath so a later tab-root reset can't pop the tab root out.
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (BuildContext context) => ImportResultScreen(result: result),
    ),
  );
}

/// Runs an import behind the locked progress dialog; null when the dialog
/// closed before the run produced a result.
Future<UniversalImportResult?> runImportInDialog(
  BuildContext context, {
  required String title,
  required ImportStarter start,
}) async {
  final ValueNotifier<ImportProgress?> progressNotifier =
      ValueNotifier<ImportProgress?>(null);
  UniversalImportResult? importResult;

  final Future<UniversalImportResult> importFuture = start(
    (ImportProgress progress) => progressNotifier.value = progress,
  ).then((UniversalImportResult result) => importResult = result);

  await showGlassDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) =>
        ImportProgressDialog<UniversalImportResult>(
          title: title,
          progressNotifier: progressNotifier,
          importFuture: importFuture,
        ),
  );
  progressNotifier.dispose();
  return importResult;
}

/// State for a source that shows its progress inline under the form.
mixin InlineImportRunner<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  bool isImporting = false;
  ImportProgress? importProgress;

  /// [describeError] turns a source-specific exception into a message; null
  /// from it falls back to the generic "import failed" snack.
  Future<void> runInlineImport({
    required ImportSourceKind source,
    required ImportStarter start,
    Map<String, Object?> options = const <String, Object?>{},
    String? Function(Exception error)? describeError,
  }) async {
    final S l = S.of(context);
    setState(() {
      isImporting = true;
      importProgress = null;
    });

    try {
      final UniversalImportResult result = await start((
        ImportProgress progress,
      ) {
        if (mounted) setState(() => importProgress = progress);
      });
      if (!mounted) return;
      setState(() => isImporting = false);
      completeImport(
        context,
        ref,
        result: result,
        source: source,
        options: options,
      );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() => isImporting = false);
      // The service may have written the collection before throwing.
      invalidateAfterImport(ref, null);
      final String? described = describeError?.call(e);
      if (described != null) {
        context.showSnack(described, type: SnackType.error);
        return;
      }
      final ApiError err = extractApiError(e);
      context.showErrorSnack(l.importFailed(err.message), detail: err.detail);
    }
  }
}
