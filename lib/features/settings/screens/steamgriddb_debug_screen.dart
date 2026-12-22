import 'package:core/models/steamgriddb_game.dart';
import 'package:core/models/steamgriddb_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/steamgriddb_api.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/extensions/snackbar_extension.dart';
import '../../../shared/theme/app_colors.dart';
import '../../../shared/widgets/frame_page.dart';
import '../../../shared/theme/app_spacing.dart';
import '../../../shared/theme/app_typography.dart';

class SteamGridDbDebugScreen extends ConsumerStatefulWidget {
  const SteamGridDbDebugScreen({super.key});

  @override
  ConsumerState<SteamGridDbDebugScreen> createState() =>
      _SteamGridDbDebugScreenState();
}

class _SteamGridDbDebugScreenState
    extends ConsumerState<SteamGridDbDebugScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _gameIdController = TextEditingController();

  List<SteamGridDbGame> _searchResults = <SteamGridDbGame>[];
  List<SteamGridDbImage> _images = <SteamGridDbImage>[];
  bool _isSearching = false;
  bool _isLoadingImages = false;
  String? _searchError;
  String? _imageError;
  int _lastImageTab = -1;

  @override
  void dispose() {
    _searchController.dispose();
    _gameIdController.dispose();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final String term = _searchController.text.trim();
    if (term.isEmpty) return;

    setState(() {
      _isSearching = true;
      _searchError = null;
      _searchResults = <SteamGridDbGame>[];
    });

    try {
      final SteamGridDbApi api = ref.read(steamGridDbApiProvider);
      final List<SteamGridDbGame> results = await api.searchGames(term);
      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } on SteamGridDbApiException catch (e) {
      if (mounted) {
        setState(() {
          _searchError = e.message;
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _loadImages(int tabIndex) async {
    final String idText = _gameIdController.text.trim();
    if (idText.isEmpty) return;

    final int? gameId = int.tryParse(idText);
    if (gameId == null) {
      setState(() {
        _imageError = 'Invalid game ID';
      });
      return;
    }

    setState(() {
      _isLoadingImages = true;
      _imageError = null;
      _images = <SteamGridDbImage>[];
      _lastImageTab = tabIndex;
    });

    try {
      final SteamGridDbApi api = ref.read(steamGridDbApiProvider);
      final List<SteamGridDbImage> results;

      switch (tabIndex) {
        case 1:
          results = await api.getGrids(gameId);
        case 2:
          results = await api.getHeroes(gameId);
        case 3:
          results = await api.getLogos(gameId);
        case 4:
          results = await api.getIcons(gameId);
        default:
          results = <SteamGridDbImage>[];
      }

      if (mounted) {
        setState(() {
          _images = results;
          _isLoadingImages = false;
        });
      }
    } on SteamGridDbApiException catch (e) {
      if (mounted) {
        setState(() {
          _imageError = e.message;
          _isLoadingImages = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final S l = S.of(context);
    return FramePage(
      title: l.steamGridDbPanelTitle,
      child: DefaultTabController(
      length: 5,
      child: Column(
        children: <Widget>[
          Material(
            color: AppColors.surface,
            child: TabBar(
              isScrollable: true,
              tabs: <Widget>[
                Tab(text: l.search),
                Tab(text: l.steamGridDbGrids),
                Tab(text: l.steamGridDbHeroes),
                Tab(text: l.steamGridDbLogos),
                Tab(text: l.steamGridDbIcons),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: <Widget>[
                _buildSearchTab(),
                _buildImageTab(1),
                _buildImageTab(2),
                _buildImageTab(3),
                _buildImageTab(4),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildSearchTab() {
    final S l = S.of(context);
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: l.debugSearchGames,
              hintText: l.debugEnterGameName,
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.ms),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: _performSearch,
                    ),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _performSearch(),
          ),
        ),
        if (_searchError != null)
          _buildErrorCard(_searchError!),
        Expanded(
          child: _searchResults.isEmpty && !_isSearching
              ? Center(
                  child: Text(
                    l.debugEnterGameNameHint,
                    style: TextStyle(color: AppColors.textTertiary),
                  ),
                )
              : ListView.builder(
                  itemCount: _searchResults.length,
                  itemBuilder: (BuildContext context, int index) {
                    final SteamGridDbGame game = _searchResults[index];
                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(game.id.toString()),
                      ),
                      title: Text(game.name),
                      subtitle: Text(
                        <String>[
                          'ID: ${game.id}',
                          if (game.types != null && game.types!.isNotEmpty)
                            game.types!.join(', '),
                        ].join(' | '),
                      ),
                      trailing: game.verified
                          ? Icon(Icons.verified,
                              color: AppColors.statusInProgress, size: 20)
                          : null,
                      onTap: () {
                        _gameIdController.text = game.id.toString();
                        context.showSnack(
                          'Game ID ${game.id} copied to image tabs',
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildImageTab(int tabIndex) {
    final S l = S.of(context);
    final String tabName = switch (tabIndex) {
      1 => l.steamGridDbGrids,
      2 => l.steamGridDbHeroes,
      3 => l.steamGridDbLogos,
      4 => l.steamGridDbIcons,
      _ => '',
    };

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _gameIdController,
                  decoration: InputDecoration(
                    labelText: l.debugGameId,
                    hintText: l.debugEnterGameId,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.tag),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _loadImages(tabIndex),
                ),
              ),
              const SizedBox(width: AppSpacing.ms),
              SizedBox(
                width: 140,
                height: 48,
                child: FilledButton.icon(
                  onPressed:
                      _isLoadingImages ? null : () => _loadImages(tabIndex),
                  icon: _isLoadingImages
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onOverlay,
                          ),
                        )
                      : const Icon(Icons.download),
                  label: Text(l.debugLoadTab(tabName)),
                ),
              ),
            ],
          ),
        ),
        if (_imageError != null && _lastImageTab == tabIndex)
          _buildErrorCard(_imageError!),
        Expanded(
          child: _images.isEmpty && _lastImageTab != tabIndex
              ? Center(
                  child: Text(
                    l.debugEnterGameIdHint(tabName),
                    style: TextStyle(color: AppColors.textTertiary),
                  ),
                )
              : _images.isEmpty && !_isLoadingImages
                  ? Center(
                      child: Text(
                        l.debugNoImagesFound,
                        style: TextStyle(color: AppColors.textTertiary),
                      ),
                    )
                  : _lastImageTab == tabIndex
                      ? GridView.builder(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: _images.length,
                          itemBuilder: (BuildContext context, int index) {
                            return _buildImageCard(_images[index]);
                          },
                        )
                      : Center(
                          child: Text(
                            l.debugEnterGameIdHint(tabName),
                            style: TextStyle(color: AppColors.textTertiary),
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildImageCard(SteamGridDbImage image) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Image.network(
              image.thumb,
              fit: BoxFit.cover,
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) {
                return Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 48,
                    color: AppColors.textTertiary,
                  ),
                );
              },
              loadingBuilder: (
                BuildContext context,
                Widget child,
                ImageChunkEvent? loadingProgress,
              ) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  image.dimensions,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: AppTypography.bodySmallSize,
                  ),
                ),
                Text(
                  '${image.style} | Score: ${image.score}',
                  style: TextStyle(
                    fontSize: AppTypography.captionSize,
                    color: AppColors.textTertiary,
                  ),
                ),
                if (image.author != null)
                  Text(
                    'by ${image.author}',
                    style: TextStyle(
                      fontSize: AppTypography.microSize,
                      color: AppColors.textTertiary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Card(
        color: colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.ms),
          child: Row(
            children: <Widget>[
              Icon(Icons.warning_amber, color: colorScheme.onErrorContainer),
              const SizedBox(width: AppSpacing.ms),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(color: colorScheme.onErrorContainer),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
