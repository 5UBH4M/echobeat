import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../database/database_service.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/mini_player.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = int.tryParse(playlistId) ?? 0;
    final playlistAsync = ref.watch(playlistProvider(id));
    final songsAsync = ref.watch(songsProvider);
    final favorites = ref.watch(favoritesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: playlistAsync.when(
          data: (playlist) => Text(playlist?.name ?? 'Playlist Detail'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Error'),
        ),
        elevation: 0,
        actions: [
          playlistAsync.when(
            data: (playlist) {
              if (playlist == null) return const SizedBox.shrink();
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      final allSongs = songsAsync.value ?? [];
                      _showAddSongsModal(context, ref, playlist, allSongs);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      _showDeleteConfirmDialog(context, ref, playlist);
                    },
                  ),
                ],
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: playlistAsync.when(
        data: (playlist) {
          if (playlist == null) {
            return const Center(child: Text('Playlist not found'));
          }

          return songsAsync.when(
            data: (allSongs) {
              final playlistSongs = allSongs
                  .where((song) => playlist.songIds.contains(song.id))
                  .toList();

              return Column(
                children: [
                  if (playlistSongs.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Play All'),
                        onPressed: () async {
                          final player = ref.read(audioPlayerProvider);
                          await player.loadPlaylist(playlistSongs, startIndex: 0);
                          await player.play();
                        },
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 48),
                        ),
                      ),
                    ),
                  Expanded(
                    child: playlistSongs.isEmpty
                        ? const Center(child: Text('No songs in this playlist'))
                        : ListView.builder(
                            itemCount: playlistSongs.length,
                            itemBuilder: (context, index) {
                              final song = playlistSongs[index];
                              final isFav = favorites.contains(song.id);
                              return SongTile(
                                songId: song.id,
                                playlistId: id,
                                title: song.title,
                                artist: song.artist,
                                isFavorite: isFav,
                                onTap: () async {
                                  final player = ref.read(audioPlayerProvider);
                                  await player.loadPlaylist(playlistSongs, startIndex: index);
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
                          ),
                  ),
                  const MiniPlayer(),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, WidgetRef ref, dynamic playlist) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Playlist'),
        content: Text('Are you sure you want to delete "${playlist.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await DatabaseService.playlistDao.deletePlaylist(playlist.id);
              ref.invalidate(playlistsProvider);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                context.pop(); // Go back to playlists list screen
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddSongsModal(BuildContext context, WidgetRef ref, dynamic playlist, List<dynamic> allSongs) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return _AddSongsSheet(playlist: playlist, allSongs: allSongs, ref: ref);
      },
    );
  }
}

class _AddSongsSheet extends StatefulWidget {
  final dynamic playlist;
  final List<dynamic> allSongs;
  final WidgetRef ref;

  const _AddSongsSheet({required this.playlist, required this.allSongs, required this.ref});

  @override
  State<_AddSongsSheet> createState() => _AddSongsSheetState();
}

class _AddSongsSheetState extends State<_AddSongsSheet> {
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _selectedIds.addAll(widget.playlist.songIds.cast<int>());
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Add Songs', style: Theme.of(context).textTheme.titleLarge),
                  ElevatedButton(
                    onPressed: () async {
                      widget.playlist.songIds = _selectedIds.toList();
                      await DatabaseService.playlistDao.updatePlaylist(widget.playlist);
                      widget.ref.invalidate(playlistProvider(widget.playlist.id));
                      if (context.mounted) Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: widget.allSongs.length,
                itemBuilder: (context, index) {
                  final song = widget.allSongs[index];
                  final isSelected = _selectedIds.contains(song.id);
                  return CheckboxListTile(
                    value: isSelected,
                    title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _selectedIds.add(song.id ?? 0);
                        } else {
                          _selectedIds.remove(song.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
