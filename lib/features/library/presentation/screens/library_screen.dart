import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../routes/routes_names.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/mini_player.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filteredSongsAsync = ref.watch(filteredSongsProvider);
    final artistsAsync = ref.watch(artistsWithArtProvider);
    final albumsAsync = ref.watch(albumsWithArtProvider);
    final favorites = ref.watch(favoritesNotifierProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Songs'),
              Tab(text: 'Artists'),
              Tab(text: 'Albums'),
            ],
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: TabBarView(
                children: [
                  // Songs Tab
                  Column(
                    children: [
                      const SongsFilterBar(),
                      Expanded(
                        child: filteredSongsAsync.when(
                          data: (songs) {
                            if (songs.isEmpty) {
                              return Center(
                                child: Text(
                                  'No songs matched filters',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              );
                            }
                            return ListView.builder(
                              itemCount: songs.length,
                              itemBuilder: (context, index) {
                                final song = songs[index];
                                final isFav = favorites.contains(song.id);
                                return SongTile(
                                  songId: song.id,
                                  title: song.title,
                                  artist: song.artist,
                                  isFavorite: isFav,
                                  onTap: () async {
                                    final player = ref.read(audioPlayerProvider);
                                    await player.loadPlaylist(songs, startIndex: index);
                                    await player.play();
                                  },
                                  onFavoriteTap: () {
                                    final notifier = ref.read(favoritesNotifierProvider.notifier);
                                    if (isFav) {
                                      notifier.removeFavorite(song.id ?? 0);
                                    } else {
                                      notifier.addFavorite(song.id ?? 0);
                                    }
                                  },
                                );
                              },
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) => Center(child: Text('Error: $err')),
                        ),
                      ),
                    ],
                  ),
                  // Artists Tab
                  artistsAsync.when(
                    data: (artists) {
                      if (artists.isEmpty) {
                        return Center(
                          child: Text(
                            'No artists found',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: artists.length,
                        itemBuilder: (context, index) {
                          final artist = artists[index];
                          return ListTile(
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.grey[300],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: QueryArtworkWidget(
                                  id: artist.songId,
                                  type: ArtworkType.AUDIO,
                                  keepOldArtwork: true,
                                  nullArtworkWidget: const Icon(Icons.person, color: Colors.grey, size: 40),
                                ),
                              ),
                            ),
                            title: Text(artist.name),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              context.pushNamed(
                                RoutesNames.artistDetailNamed,
                                pathParameters: {'name': artist.name},
                              );
                            },
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                  // Albums Tab
                  albumsAsync.when(
                    data: (albums) {
                      if (albums.isEmpty) {
                        return Center(
                          child: Text(
                            'No albums found',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.78,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        itemCount: albums.length,
                        itemBuilder: (context, index) {
                          final album = albums[index];
                          return GestureDetector(
                            onTap: () {
                              context.pushNamed(
                                RoutesNames.albumDetailNamed,
                                pathParameters: {'name': album.name},
                              );
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AspectRatio(
                                  aspectRatio: 1.0,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: Colors.grey[300],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: QueryArtworkWidget(
                                        id: album.songId,
                                        type: ArtworkType.AUDIO,
                                        keepOldArtwork: true,
                                        nullArtworkWidget: const Icon(Icons.album, color: Colors.grey, size: 40),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: Text(
                                    album.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.titleSmall,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (err, stack) => Center(child: Text('Error: $err')),
                  ),
                ],
              ),
            ),
            const MiniPlayer(),
          ],
        ),
      ),
    );
  }
}

class SongsFilterBar extends ConsumerWidget {
  const SongsFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final durationFilter = ref.watch(songDurationFilterProvider);
    final folderFilter = ref.watch(songFolderFilterProvider);
    final uniqueFolders = ref.watch(uniqueFoldersProvider);

    String folderLabel = 'All Folders';
    if (folderFilter != 'all') {
      final matched = uniqueFolders.firstWhere(
        (e) => e.key == folderFilter,
        orElse: () => MapEntry(folderFilter, 'Folder'),
      );
      folderLabel = matched.value;
    }

    String durationLabel = 'All Lengths';
    if (durationFilter == 'short') durationLabel = '< 1 min';
    if (durationFilter == 'medium') durationLabel = '1-5 mins';
    if (durationFilter == 'long') durationLabel = '> 5 mins';

    final hasActiveFilter = durationFilter != 'all' || folderFilter != 'all';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          PopupMenuButton<String>(
            initialValue: durationFilter,
            onSelected: (val) => ref.read(songDurationFilterProvider.notifier).state = val,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Lengths')),
              const PopupMenuItem(value: 'short', child: Text('Short (< 1 min)')),
              const PopupMenuItem(value: 'medium', child: Text('Medium (1-5 mins)')),
              const PopupMenuItem(value: 'long', child: Text('Long (> 5 mins)')),
            ],
            child: IgnorePointer(
              child: FilterChip(
                label: Text(durationLabel),
                selected: durationFilter != 'all',
                onSelected: (_) {},
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilterChip(
            label: Text(folderLabel),
            selected: folderFilter != 'all',
            onSelected: (_) {
              _showFolderSelectSheet(context, ref, uniqueFolders, folderFilter);
            },
          ),
          if (hasActiveFilter) ...[
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                ref.read(songDurationFilterProvider.notifier).state = 'all';
                ref.read(songFolderFilterProvider.notifier).state = 'all';
              },
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Reset'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showFolderSelectSheet(
    BuildContext context,
    WidgetRef ref,
    List<MapEntry<String, String>> folders,
    String currentFolder,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Filter by Folder',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      title: const Text('All Folders'),
                      trailing: currentFolder == 'all' ? const Icon(Icons.check, color: Colors.orange) : null,
                      onTap: () {
                        ref.read(songFolderFilterProvider.notifier).state = 'all';
                        Navigator.pop(context);
                      },
                    ),
                    const Divider(height: 1),
                    ...folders.map((folder) => ListTile(
                          title: Text(folder.value),
                          subtitle: Text(folder.key, maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: currentFolder == folder.key ? const Icon(Icons.check, color: Colors.orange) : null,
                          onTap: () {
                            ref.read(songFolderFilterProvider.notifier).state = folder.key;
                            Navigator.pop(context);
                          },
                        )),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

