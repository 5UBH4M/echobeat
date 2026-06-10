import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../routes/routes_names.dart';
import '../../../../config/providers.dart';
import '../../../../database/database_service.dart';
import '../../../../database/models/playlist.dart';
import '../../../../shared/widgets/mini_player.dart';

class PlaylistsScreen extends ConsumerWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlistsAsync = ref.watch(playlistsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Playlists'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showCreatePlaylistDialog(context, ref);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: playlistsAsync.when(
              data: (playlists) {
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: playlists.length + 1, // +1 for Favorites
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.favorite, color: Colors.red),
                            title: const Text('Favorites'),
                            subtitle: const Text('Your favorite songs'),
                            trailing: const Icon(Icons.arrow_forward_ios),
                            onTap: () {
                              context.pushNamed(RoutesNames.favoritesNamed);
                            },
                          ),
                          const Divider(),
                        ],
                      );
                    }

                    final playlist = playlists[index - 1];
                    return Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.playlist_play),
                          title: Text(playlist.name),
                          subtitle: Text('${playlist.songIds.length} songs'),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            context.pushNamed(
                              RoutesNames.playlistDetailNamed,
                              pathParameters: {'id': playlist.id.toString()},
                            );
                          },
                        ),
                        const Divider(),
                      ],
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
          const MiniPlayer(),
        ],
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, WidgetRef ref) {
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
                  ..songIds = [];

                await DatabaseService.playlistDao.createPlaylist(newPlaylist);
                ref.invalidate(playlistsProvider);
              }
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
