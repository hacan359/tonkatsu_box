import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../constants/platform_features.dart';

/// One row of the F1 shortcut legend.
class ShortcutEntry {
  const ShortcutEntry({required this.keys, required this.description});

  /// Human-readable combo, e.g. `Ctrl+N`.
  final String keys;

  /// What the combo does.
  final String description;
}

/// One section of the F1 legend.
class ShortcutGroup {
  const ShortcutGroup({required this.title, required this.entries});

  /// Section heading.
  final String title;

  final List<ShortcutEntry> entries;
}

/// Desktop only. [onSwitchSlot] takes a visual slot of the bar, not a
/// `NavTab` index: slot 3 is Personalization.
Map<ShortcutActivator, VoidCallback> buildGlobalShortcuts({
  required void Function(int slot) onSwitchSlot,
  required VoidCallback onOpenSettings,
  required VoidCallback onNextTab,
  required VoidCallback onPreviousTab,
  required VoidCallback onBack,
  required VoidCallback onFocusSearch,
  required VoidCallback onSearch,
  required VoidCallback onRefresh,
  required VoidCallback onShowHelp,
  required VoidCallback onZoomIn,
  required VoidCallback onZoomOut,
  required VoidCallback onZoomReset,
}) {
  if (kIsMobile) return <ShortcutActivator, VoidCallback>{};

  return <ShortcutActivator, VoidCallback>{
    // Ctrl+1..7, one per visual slot of the bar.
    const SingleActivator(LogicalKeyboardKey.digit1, control: true):
        () => onSwitchSlot(0),
    const SingleActivator(LogicalKeyboardKey.digit2, control: true):
        () => onSwitchSlot(1),
    const SingleActivator(LogicalKeyboardKey.digit3, control: true):
        () => onSwitchSlot(2),
    const SingleActivator(LogicalKeyboardKey.digit4, control: true):
        () => onSwitchSlot(3),
    const SingleActivator(LogicalKeyboardKey.digit5, control: true):
        () => onSwitchSlot(4),
    const SingleActivator(LogicalKeyboardKey.digit6, control: true):
        () => onSwitchSlot(5),
    const SingleActivator(LogicalKeyboardKey.digit7, control: true):
        () => onSwitchSlot(6),

    // Ctrl+, opens preferences in most desktop apps.
    const SingleActivator(LogicalKeyboardKey.comma, control: true):
        onOpenSettings,

    const SingleActivator(LogicalKeyboardKey.tab, control: true):
        onNextTab,
    const SingleActivator(LogicalKeyboardKey.tab, control: true, shift: true):
        onPreviousTab,

    const SingleActivator(LogicalKeyboardKey.escape):
        onBack,

    // Alt+Left goes back, browser-style.
    const SingleActivator(LogicalKeyboardKey.arrowLeft, alt: true):
        onBack,

    // Ctrl+F stays on the current screen; the Search tab moved to F3.
    const SingleActivator(LogicalKeyboardKey.keyF, control: true):
        onFocusSearch,
    const SingleActivator(LogicalKeyboardKey.f3):
        onSearch,

    const SingleActivator(LogicalKeyboardKey.f5):
        onRefresh,

    const SingleActivator(LogicalKeyboardKey.f1):
        onShowHelp,

    // Browser-style zoom; `equal` is the unshifted key under `+` on most
    // layouts, the shifted variant covers a literal `+`.
    const SingleActivator(LogicalKeyboardKey.equal, control: true):
        onZoomIn,
    const SingleActivator(LogicalKeyboardKey.equal, control: true, shift: true):
        onZoomIn,
    const SingleActivator(LogicalKeyboardKey.numpadAdd, control: true):
        onZoomIn,
    const SingleActivator(LogicalKeyboardKey.minus, control: true):
        onZoomOut,
    const SingleActivator(LogicalKeyboardKey.numpadSubtract, control: true):
        onZoomOut,
    const SingleActivator(LogicalKeyboardKey.digit0, control: true):
        onZoomReset,
    const SingleActivator(LogicalKeyboardKey.numpad0, control: true):
        onZoomReset,
  };
}

/// Suppresses single-letter hotkeys (V, B, L…) while the user is typing.
bool isTextFieldFocused() {
  final FocusNode? focus = FocusManager.instance.primaryFocus;
  if (focus == null) return false;

  final BuildContext? ctx = focus.context;
  if (ctx == null) return false;

  bool found = false;
  ctx.visitAncestorElements((Element element) {
    if (element.widget is EditableText) {
      found = true;
      return false; // stop walking
    }
    return true;
  });
  return found;
}

/// Global navigation shortcuts group for the F1 legend.
ShortcutGroup globalShortcutGroup(S l) => ShortcutGroup(
      title: l.shortcutsGroupNavigation,
      entries: <ShortcutEntry>[
        ShortcutEntry(keys: 'Ctrl+1..7', description: l.shortcutSwitchTab),
        ShortcutEntry(keys: 'Ctrl+,', description: l.navSettings),
        ShortcutEntry(keys: 'Ctrl+Tab', description: l.shortcutNextTab),
        ShortcutEntry(keys: 'Ctrl+Shift+Tab', description: l.shortcutPreviousTab),
        ShortcutEntry(keys: 'Escape', description: l.back),
        ShortcutEntry(keys: 'Alt+←', description: l.back),
        ShortcutEntry(keys: 'Ctrl+F', description: l.shortcutFocusSearchField),
        ShortcutEntry(keys: 'F3', description: l.search),
        ShortcutEntry(keys: 'F5', description: l.refresh),
        ShortcutEntry(keys: 'F1', description: l.shortcutThisHelp),
        ShortcutEntry(keys: 'Ctrl++ / Ctrl+Wheel', description: l.shortcutZoomIn),
        ShortcutEntry(keys: 'Ctrl+- / Ctrl+Wheel', description: l.shortcutZoomOut),
        ShortcutEntry(keys: 'Ctrl+0', description: l.shortcutZoomReset),
      ],
    );
