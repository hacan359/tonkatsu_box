import 'package:core/models/card_link.dart';
import 'package:core/models/collection_item.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tonkatsu_box/shared/widgets/media_detail/comment_container.dart';
import 'package:tonkatsu_box/shared/widgets/media_detail/detail_note_section.dart';

import '../../../helpers/test_helpers.dart';

/// Wires the section the way a detail screen does: the toggle flips editing,
/// a click outside ends it.
class _NoteHarness extends StatefulWidget {
  const _NoteHarness();

  @override
  State<_NoteHarness> createState() => _NoteHarnessState();
}

class _NoteHarnessState extends State<_NoteHarness> {
  final TextEditingController _controller = TextEditingController();
  bool _editing = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        DetailNoteSection(
          icon: Icons.note,
          accentColor: Colors.blue,
          title: 'Notes',
          isEditing: _editing,
          controller: _controller,
          hint: 'hint',
          text: null,
          emptyText: 'empty',
          textStyle: const TextStyle(),
          resolvedLinks: const <CardLinkRef, CollectionItem>{},
          onToggleEdit: () => setState(() => _editing = !_editing),
          onTapOutside: () => setState(() => _editing = false),
        ),
        const Expanded(child: SizedBox.expand(key: Key('elsewhere'))),
      ],
    );
  }
}

void main() {
  group('DetailNoteSection', () {
    final Finder editor = find.byType(TextField);
    final Finder toggle = find.descendant(
      of: find.byType(CommentSectionHeader),
      matching: find.byType(IconButton),
    );
    final Finder elsewhere = find.byKey(const Key('elsewhere'));

    // A real click has frames between press and release; tester.tap has none
    // and would hide a rebuild that happens on the press.
    Future<void> click(
      WidgetTester tester,
      Finder target, {
      PointerDeviceKind kind = PointerDeviceKind.mouse,
    }) async {
      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(target),
        kind: kind,
      );
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.up();
      await tester.pumpAndSettle();
    }

    Future<void> pumpEditing(WidgetTester tester) async {
      await tester.pumpApp(const _NoteHarness(), wrapInScaffold: true);
      expect(editor, findsOneWidget);
    }

    testWidgets('should leave editing when the toggle is clicked', (
      WidgetTester tester,
    ) async {
      await pumpEditing(tester);

      await click(tester, toggle);

      expect(editor, findsNothing);
    });

    testWidgets('should leave editing on a mouse click elsewhere', (
      WidgetTester tester,
    ) async {
      await pumpEditing(tester);

      await click(tester, elsewhere);

      expect(editor, findsNothing);
    });

    testWidgets('should keep editing on a mouse click inside the editor', (
      WidgetTester tester,
    ) async {
      await pumpEditing(tester);

      await click(tester, editor);

      expect(editor, findsOneWidget);
    });

    testWidgets('should keep editing on a touch elsewhere', (
      WidgetTester tester,
    ) async {
      await pumpEditing(tester);

      await click(tester, elsewhere, kind: PointerDeviceKind.touch);

      expect(editor, findsOneWidget);
    });
  });
}
