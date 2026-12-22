import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/core/services/update_service.dart';
import 'package:tonkatsu_box/shared/navigation/app_top_bar.dart';
import 'package:tonkatsu_box/shared/navigation/frame_chrome.dart';
import 'package:tonkatsu_box/shared/navigation/nav_tab.dart';
import 'package:tonkatsu_box/shared/navigation/search_providers.dart';

import '../../helpers/test_helpers.dart';

void main() {
  group('AppTopBar', () {
    late FrameChromeController chrome;

    setUp(() => chrome = FrameChromeController());
    tearDown(() => chrome.dispose());

    Future<void> pumpBar(WidgetTester tester, {required double width}) {
      return tester.pumpApp(
        Center(
          child: SizedBox(
            width: width,
            child: FrameChromeScope(
              controller: chrome,
              child: AppTopBar(
                activeTab: NavTab.settings,
                onSettingsTap: () {},
              ),
            ),
          ),
        ),
        overrides: <Override>[
          updateCheckProvider.overrideWith((Ref ref) async => null),
        ],
      );
    }

    void lendLongChrome() {
      chrome.set(
        const Object(),
        FrameChrome(
          title: 'A sub-screen title long enough to hit the title cap',
          onBack: () {},
          actions: const <Widget>[
            SizedBox(width: 40, height: 40),
            SizedBox(width: 40, height: 40),
          ],
        ),
      );
    }

    group('split by the frame', () {
      late ValueNotifier<bool> busy;
      late int expands;

      setUp(() {
        busy = ValueNotifier<bool>(false);
        expands = 0;
      });
      tearDown(() => busy.dispose());

      Future<void> pumpSplit(WidgetTester tester, {bool split = true}) {
        return tester.pumpApp(
          Center(
            child: SizedBox(
              width: 400,
              child: FrameChromeScope(
                controller: chrome,
                child: FrameTopSplit(
                  split: split,
                  searchBusy: busy,
                  onExpand: () => expands++,
                  child: AppTopBar(
                    activeTab: NavTab.home,
                    onSettingsTap: () {},
                  ),
                ),
              ),
            ),
          ),
          overrides: <Override>[
            updateCheckProvider.overrideWith((Ref ref) async => null),
          ],
        );
      }

      testWidgets('should trade the field for a magnifier', (
        WidgetTester tester,
      ) async {
        await pumpSplit(tester);

        expect(find.byType(TextField), findsNothing);
        expect(find.byIcon(Icons.search), findsOneWidget);
        expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('should ask the frame to expand on the magnifier', (
        WidgetTester tester,
      ) async {
        await pumpSplit(tester);

        await tester.tap(find.byIcon(Icons.search));
        await tester.pump();

        expect(expands, 1);
      });

      testWidgets('should keep back and actions on a screen without search', (
        WidgetTester tester,
      ) async {
        int backs = 0;
        chrome.set(
          const Object(),
          FrameChrome(
            onBack: () => backs++,
            showSearch: false,
            actions: const <Widget>[Icon(Icons.favorite)],
          ),
        );
        await pumpSplit(tester);

        await tester.tap(find.byIcon(Icons.arrow_back));

        expect(backs, 1);
        expect(find.byIcon(Icons.search), findsNothing);
        expect(find.byIcon(Icons.favorite), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('should raise busy while the field holds text', (
        WidgetTester tester,
      ) async {
        await pumpSplit(tester, split: false);

        await tester.enterText(find.byType(TextField), 'abc');
        await tester.pump();

        expect(busy.value, isTrue);
      });
    });

    testWidgets('should show the search field when there is room', (
      WidgetTester tester,
    ) async {
      await pumpBar(tester, width: 900);

      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('should hide the search field when the screen opts out', (
      WidgetTester tester,
    ) async {
      chrome.set(const Object(), FrameChrome(onBack: () {}, showSearch: false));
      await pumpBar(tester, width: 900);

      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'should drop the search field when title and actions leave no room',
      (WidgetTester tester) async {
        lendLongChrome();
        await pumpBar(tester, width: 470);

        expect(find.byType(TextField), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('should shrink the title when the buttons leave it less', (
      WidgetTester tester,
    ) async {
      lendLongChrome();
      await pumpBar(tester, width: 300);

      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    });

    group('select-all request', () {
      ProviderContainer containerOf(WidgetTester tester) {
        return ProviderScope.containerOf(
          tester.element(find.byType(AppTopBar)),
        );
      }

      TextSelection? selection(WidgetTester tester) {
        return tester
            .widget<TextField>(find.byType(TextField))
            .controller
            ?.selection;
      }

      testWidgets('should focus the field and select its text', (
        WidgetTester tester,
      ) async {
        await pumpBar(tester, width: 900);
        final ProviderContainer container = containerOf(tester);
        container.read(settingsSearchQueryProvider.notifier).state = 'abc';
        await tester.pump();

        container.read(appTopBarSelectAllRequestProvider.notifier).state++;
        await tester.pumpAndSettle();

        expect(container.read(appTopBarFocusProvider).hasFocus, isTrue);
        expect(
          selection(tester),
          const TextSelection(baseOffset: 0, extentOffset: 3),
        );
      });

      testWidgets(
        'should not select on a later focus when the request found no field',
        (WidgetTester tester) async {
          const Object owner = Object();
          chrome.set(owner, FrameChrome(onBack: () {}, showSearch: false));
          await pumpBar(tester, width: 900);
          final ProviderContainer container = containerOf(tester);

          container.read(appTopBarSelectAllRequestProvider.notifier).state++;
          await tester.pumpAndSettle();

          chrome.clear(owner);
          container.read(settingsSearchQueryProvider.notifier).state = 'abc';
          await tester.pumpAndSettle();
          container.read(appTopBarFocusProvider).requestFocus();
          await tester.pumpAndSettle();

          expect(selection(tester), const TextSelection.collapsed(offset: 3));
        },
      );
    });
  });
}
