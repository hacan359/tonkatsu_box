import 'dart:math';

import 'package:core/models/collection_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/collection_repository.dart';
import '../../shared/theme/app_colors.dart';
import '../settings/providers/settings_provider.dart';
import 'new_year_fireworks.dart';

final Logger _log = Logger('NewYearGreeting');

const String _greetedKey = 'new_year_2027_greeted';
const int _skyAlpha = 170;

final Provider<DateTime Function()> newYearClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

bool isNewYearGreetingDue(SharedPreferences prefs, DateTime now) =>
    !(prefs.getBool(_greetedKey) ?? false) && !now.isBefore(DateTime(2027));

/// Every item that has a cover, shuffled: the order the bursts throw them in.
List<CollectionItem> newYearCovers(
  List<CollectionItem> items, {
  Random? random,
}) =>
    items.where((CollectionItem i) => i.thumbnailUrl != null).toList()
      ..shuffle(random ?? Random());

/// Shows the greeting once, on the first launch in 2027 or later.
Future<void> maybeShowNewYearGreeting(
  BuildContext context,
  WidgetRef ref,
) async {
  // Never throws: the release notes wait on this future.
  try {
    await _showGreetingIfDue(context, ref);
  } on Object catch (error, stack) {
    _log.warning('New Year greeting failed', error, stack);
  }
}

Future<void> _showGreetingIfDue(BuildContext context, WidgetRef ref) async {
  final SharedPreferences prefs = ref.read(sharedPreferencesProvider);
  if (!isNewYearGreetingDue(prefs, ref.read(newYearClockProvider)())) return;
  // Marked before showing: a launch killed mid-greeting must not repeat it.
  await prefs.setBool(_greetedKey, true);
  List<CollectionItem> items = const <CollectionItem>[];
  try {
    items = await ref.read(collectionRepositoryProvider).getAllItemsWithData();
  } on Object catch (error, stack) {
    // The bursts fall back to placeholder tiles; the greeting still shows.
    _log.warning('Could not load covers for the fireworks', error, stack);
  }
  if (!context.mounted) return;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    // A night sky rather than the skin's barrier: on a light palette that one
    // is too pale for the white greeting.
    barrierColor: AppColors.scrim.withAlpha(_skyAlpha),
    pageBuilder: (BuildContext context, _, _) =>
        NewYearFireworks(covers: newYearCovers(items)),
  );
}
