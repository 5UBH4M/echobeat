import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../config/providers.dart';
import '../../database/database_service.dart';
import '../../database/models/playlist.dart';

class SongTile extends ConsumerWidget {
  final int? songId;
  final int? playlistId;
  final String title;
  final String artist;
  final Function()? onTap;
  final Function()? onFavoriteTap;
  final bool isFavorite;

  const SongTile({
    super.key,
    this.songId,
    this.playlistId,
    required this.title,
    required this.artist,
    this.onTap,
    this.onFavoriteTap,
    this.isFavorite = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: onTap,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[300],
          ),
          child: songId != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: QueryArtworkWidget(
                    id: songId!,
                    type: ArtworkType.AUDIO,
                    keepOldArtwork: true,
                    nullArtworkWidget: Icon(Icons.music_note, color: Colors.grey[600]),
                  ),
                )
              : Icon(Icons.music_note, color: Colors.grey[600]),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(
          artist,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : null,
              ),
              onPressed: onFavoriteTap,
            ),
            if (songId != null)
              IconButton(
                icon: const Icon(Icons.more_vert),
                onPressed: () {
                  _showPlaylistOptions(context, ref, songId!, playlistId);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showPlaylistOptions(BuildContext context, WidgetRef ref, int songId, int? playlistId) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (playlistId != null)
                ListTile(
                  leading: const Icon(Icons.remove_circle_outline, color: Colors.red),
                  title: const Text('Remove from this playlist'),
                  onTap: () async {
                    await DatabaseService.playlistDao.removeSongFromPlaylist(playlistId, songId);
                    ref.invalidate(playlistsProvider);
                    ref.invalidate(playlistProvider(playlistId));
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Removed from playlist')),
                      );
                    }
                  },
                ),
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Add to playlist...'),
                onTap: () {
                  Navigator.pop(context); // Close current options sheet
                  _showAddToPlaylistSheet(context, ref, songId);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddToPlaylistSheet(BuildContext context, WidgetRef ref, int songId) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final playlistsAsync = ref.watch(playlistsProvider);

            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Add to playlist', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  ListTile(
                    leading: const Icon(Icons.add, color: Colors.orange),
                    title: const Text('Create new playlist...', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                    onTap: () {
                      Navigator.pop(context); // Close sheet
                      _showCreatePlaylistAndAddSongDialog(context, ref, songId);
                    },
                  ),
                  const Divider(),
                  Expanded(
                    child: playlistsAsync.when(
                      data: (playlists) {
                        if (playlists.isEmpty) {
                          return const Center(child: Text('No playlists found. Create one above!'));
                        }
                        return ListView.builder(
                          itemCount: playlists.length,
                          itemBuilder: (context, index) {
                            final playlist = playlists[index];
                            return ListTile(
                              leading: const Icon(Icons.playlist_play),
                              title: Text(playlist.name),
                              onTap: () async {
                                await DatabaseService.playlistDao.addSongToPlaylist(playlist.id!, songId);
                                ref.invalidate(playlistsProvider);
                                ref.invalidate(playlistProvider(playlist.id!));
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Added to ${playlist.name}')),
                                  );
                                }
                              },
                            );
                          },
                        );
                      },
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (err, _) => Center(child: Text('Error: $err')),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCreatePlaylistAndAddSongDialog(BuildContext context, WidgetRef ref, int songId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Playlist'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Playlist name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isNotEmpty) {
                final now = DateTime.now().millisecondsSinceEpoch;
                final newPlaylist = Playlist()
                  ..name = name
                  ..createdDate = now
                  ..modifiedDate = now
                  ..songIds = [songId];

                await DatabaseService.playlistDao.createPlaylist(newPlaylist);
                ref.invalidate(playlistsProvider);

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Created playlist "$name" with this song')),
                  );
                }
              } else {
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Create & Add'),
          ),
        ],
      ),
    );
  }
}
