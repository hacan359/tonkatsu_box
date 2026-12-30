import 'dart:async';

import 'package:core/utils/meta_search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/update_service.dart';
import '../../features/welcome/providers/menu_tour_provider.dart';
import '../../l10n/app_localizations.dart';
import '../constants/platform_features.dart';
import '../constants/search_mode_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_surface.dart';
import '../theme/app_typography.dart';
import 'frame_chrome.dart';
import 'nav_tab.dart';
import 'nav_tour_keys.dart';
import 'search_providers.dart';
import 'service_badges.dart';
import '../widgets/glass_panel.dart';
import '../widgets/glass_popup_menu.dart';
import 'frame_metrics.dart';
import 'zone_icon_button.dart';

const double kAppTopBarHeight = 56;

/// The frame's top panel: back + title, the always-open search, actions.
class AppTopBar extends ConsumerStatefulWidget {
  const AppTopBar({
    required this.activeTab,
    required this.onSettingsTap,
    this.personalizationOpen = false,
    super.key,
  });

  /// Decides which provider the search field writes to.
  final NavTab activeTab;

  /// With the hub open the field serves the likes page or nothing at all; a
  /// disabled field drops focus, which on mobile also hides the keyboard.
  final bool personalizationOpen;

  final VoidCallback onSettingsTap;

  @override
  ConsumerState<AppTopBar> createState() => _AppTopBarState();
}

class _AppTopBarState extends ConsumerState<AppTopBar> {
  final TextEditingController _controller = TextEditingController();
  ProviderSubscription<String>? _querySub;
  StateProvider<String>? _subscribedProvider;
  FocusNode? _watchedFocusNode;
  ValueNotifier<bool>? _busySink;
  bool _selectAllOnFocus = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_reportBusy);
  }

  /// Deferred: the controller is also synced from inside build, where the
  /// frame cannot be told to rebuild.
  void _reportBusy() {
    scheduleMicrotask(() {
      if (!mounted) return;
      _busySink?.value =
          (_watchedFocusNode?.hasFocus ?? false) || _controller.text.isNotEmpty;
    });
  }

  @override
  void dispose() {
    _watchedFocusNode?.removeListener(_onFocusChanged);
    _querySub?.close();
    _controller.dispose();
    super.dispose();
  }

  /// Re-subscribes when the tab changed and syncs the controller with the
  /// provider's value.
  void _syncSubscription(SearchContext? ctx) {
    if (ctx?.queryProvider == _subscribedProvider) return;

    _querySub?.close();
    _subscribedProvider = ctx?.queryProvider;

    if (ctx == null) {
      _controller.text = '';
      return;
    }

    final String initial = ref.read(ctx.queryProvider);
    if (_controller.text != initial) {
      _controller.text = initial;
    }

    _querySub = ref.listenManual<String>(ctx.queryProvider, (
      String? previous,
      String next,
    ) {
      if (_controller.text != next) {
        _controller.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });
  }

  /// Rebuilds on focus change — the empty field narrows and widens with it.
  void _syncFocusListener(FocusNode node) {
    if (_watchedFocusNode == node) return;
    _watchedFocusNode?.removeListener(_onFocusChanged);
    _watchedFocusNode = node;
    node.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() {});
    _reportBusy();
    if (!(_watchedFocusNode?.hasFocus ?? false)) {
      _selectAllOnFocus = false;
      return;
    }
    // Type-to-search puts the caret at the end so the next letter appends;
    // only Ctrl+F selects the text for replacing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_selectAllOnFocus) {
        _selectAllOnFocus = false;
        _selectAll();
        return;
      }
      final int end = _controller.text.length;
      _controller.selection = TextSelection.collapsed(offset: end);
    });
  }

  void _selectAll() {
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
  }

  void _focusAndSelectAll() {
    final FrameTopSplit? fold = FrameTopSplit.maybeOf(context);
    if (fold != null && fold.split) fold.onExpand();
    final FocusNode node = ref.read(appTopBarFocusProvider);
    if (node.hasFocus) {
      _selectAll();
      return;
    }
    _selectAllOnFocus = true;
    // A folded bar mounts the field with the whole row, a frame later.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // No field to focus (the title took its room): drop the request, or
      // the next type-to-search would select and overwrite the query.
      if (node.context == null) {
        _selectAllOnFocus = false;
        return;
      }
      node.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final SearchContext? ctx = activeSearchContext(
      tab: widget.activeTab,
      personalizationOpen: widget.personalizationOpen,
      likesSearchActive: ref.watch(likesSearchActiveProvider),
      context: context,
    );
    _syncSubscription(ctx);

    final FocusNode focusNode = ref.watch(appTopBarFocusProvider);
    _syncFocusListener(focusNode);
    ref.listen<int>(
      appTopBarSelectAllRequestProvider,
      (int? previous, int next) => _focusAndSelectAll(),
    );

    final bool enabled = ctx != null;
    final bool hasUpdate =
        ref.watch(updateCheckProvider).valueOrNull?.hasUpdate ?? false;
    final bool settingsActive = widget.activeTab == NavTab.settings;

    final bool metaSearchAvailable = ctx?.supportsMetaSearch ?? false;
    final SearchMode mode = metaSearchAvailable
        ? ref.watch(searchModeProvider)
        : SearchMode.title;
    final String hint = mode == SearchMode.meta
        ? S.of(context).appBarMetaSearchHint
        : ctx?.hint ?? '';
    final FrameChrome? chrome = FrameChromeScope.watch(context)?.current;
    final VoidCallback? onBack = chrome?.onBack;
    final String? title = chrome?.title;
    final bool showSearch = chrome?.showSearch ?? true;
    final NavTourKeys tourKeys = ref.watch(navTourKeysProvider);
    final bool tourActive = ref.watch(menuTourControllerProvider);

    final Widget searchField = _SearchField(
      controller: _controller,
      focusNode: focusNode,
      enabled: enabled,
      hint: hint,
      mode: mode,
      onModeChanged: metaSearchAvailable
          ? (SearchMode value) =>
                ref.read(searchModeProvider.notifier).state = value
          : null,
      onChanged: (String value) {
        if (ctx == null) return;
        ref.read(ctx.queryProvider.notifier).state = value;
      },
      onClear: () {
        if (ctx == null) return;
        _controller.clear();
        ref.read(ctx.queryProvider.notifier).state = '';
        focusNode.unfocus();
      },
    );

    final Widget settingsButton = ZoneIconButton(
      // Tour key only while the menu tour runs — otherwise two shells
      // alive at once (DB-reset `pushReplacement`) reuse it and crash.
      key: tourActive ? tourKeys.keyFor(NavTab.settings) : null,
      icon: settingsActive ? Icons.settings : Icons.settings_outlined,
      color: settingsActive ? AppColors.brand : AppColors.textTertiary,
      badge: hasUpdate,
      onTap: widget.onSettingsTap,
    );

    final FrameTopSplit? fold = FrameTopSplit.maybeOf(context);
    _busySink = fold?.searchBusy;
    if (fold != null && fold.split) {
      return Row(
        key: const ValueKey<String>('top-bar-split'),
        children: <Widget>[
          if (onBack != null || showSearch)
            _ZonePill(
              children: <Widget>[
                if (onBack != null)
                  ZoneIconButton(icon: Icons.arrow_back, onTap: onBack),
                if (showSearch)
                  ZoneIconButton(
                    icon: Icons.search,
                    tooltip: hint.isEmpty ? null : hint,
                    onTap: () {
                      fold.onExpand();
                      if (!enabled) return;
                      // The field mounts with the whole row, a frame later.
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) focusNode.requestFocus();
                      });
                    },
                  ),
              ],
            ),
          // The pill scrolls inside this room: a screen may lend more
          // actions than a phone is wide.
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: _ZonePill(
                children: <Widget>[
                  ...?chrome?.actions,
                  const ServiceBadges(),
                  settingsButton,
                ],
              ),
            ),
          ),
        ],
      );
    }

    // One row in the top panel: back + title, the open search, then the
    // sub-screen's actions, service badges and settings.
    return Row(
      children: <Widget>[
        if (onBack != null)
          ZoneIconButton(icon: Icons.arrow_back, onTap: onBack),
        Expanded(
          // The title and the search share what the buttons leave: the title
          // shrinks to fit, and a search sliver too narrow to use steps aside.
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double titleWidth = title == null
                  ? 0
                  : showSearch
                  ? constraints.maxWidth.clamp(0, kFrameTitleMaxWidth)
                  : constraints.maxWidth;
              return Row(
                children: <Widget>[
                  if (title != null)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: titleWidth),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xs,
                          0,
                          AppSpacing.md,
                          0,
                        ),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.body.copyWith(
                            fontSize: AppTypography.h3Size,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (BuildContext context, BoxConstraints rest) {
                        if (!showSearch ||
                            rest.maxWidth < kFrameSearchFieldMinWidth) {
                          return const SizedBox.shrink();
                        }
                        // No fill or border: the panel is the field's box.
                        return Container(
                          height: kFrameSearchFieldHeight,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                          ),
                          child: searchField,
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        ...?chrome?.actions,
        const ServiceBadges(),
        settingsButton,
      ],
    );
  }
}

/// One end of the split top zone: its own pane of floating glass.
class _ZonePill extends StatelessWidget {
  const _ZonePill({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      premium: true,
      height: kAppTopBarHeight,
      fill: AppSurface.floatingFill(),
      blurSigma: kFrameFloatingBlurSigma,
      padding: const EdgeInsets.symmetric(horizontal: kFrameZoneInset),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.hint,
    required this.mode,
    required this.onModeChanged,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final String hint;
  final SearchMode mode;

  /// Null hides the mode menu: the tab has no metadata to search.
  final ValueChanged<SearchMode>? onModeChanged;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = enabled
        ? AppColors.textTertiary
        : AppColors.textTertiary.withAlpha(120);
    final bool compact = isCompactScreen(context);
    final double textSize = compact ? 12 : 13;
    final double searchIconSize = compact ? 16 : 18;
    final double clearIconSize = compact ? 14 : 16;
    final double clearButtonSize = compact ? 24 : 28;

    final Widget searchIcon = Icon(
      mode == SearchMode.meta ? Icons.manage_search : Icons.search,
      size: searchIconSize,
      color: iconColor,
    );

    return Row(
      children: <Widget>[
        if (onModeChanged != null && enabled)
          _SearchModeMenu(
            mode: mode,
            icon: searchIcon,
            onSelected: onModeChanged!,
          )
        else
          searchIcon,
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            style: AppTypography.body.copyWith(
              fontSize: textSize,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTypography.body.copyWith(
                fontSize: textSize,
                color: AppColors.textTertiary,
              ),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              filled: false,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                vertical: compact ? AppSpacing.xs : AppSpacing.sm,
              ),
            ),
            onChanged: onChanged,
          ),
        ),
        if (enabled && controller.text.isNotEmpty)
          SizedBox(
            width: clearButtonSize,
            height: clearButtonSize,
            child: IconButton(
              icon: Icon(Icons.close, size: clearIconSize),
              color: AppColors.textTertiary,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(
                minWidth: clearButtonSize,
                minHeight: clearButtonSize,
              ),
              onPressed: onClear,
            ),
          ),
      ],
    );
  }
}

/// Title / metadata switch in front of the field; the arrow is the only hint
/// the icon is a menu, so it stays visible even when the field is idle.
class _SearchModeMenu extends StatelessWidget {
  const _SearchModeMenu({
    required this.mode,
    required this.icon,
    required this.onSelected,
  });

  final SearchMode mode;
  final Widget icon;
  final ValueChanged<SearchMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return GlassPopupMenuButton<SearchMode>(
      tooltip: l.searchModeTooltip,
      offset: const Offset(0, AppSpacing.xl),
      onSelected: onSelected,
      rows: (BuildContext _) => <Widget>[
        for (final SearchMode value in SearchMode.values)
          GlassMenuRow<SearchMode>(
            value: value,
            label: value.localizedLabel(l),
            checked: value == mode,
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          icon,
          Icon(
            Icons.arrow_drop_down,
            size: AppSpacing.md,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
