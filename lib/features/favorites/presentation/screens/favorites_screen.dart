import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/mini_player.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(songsProvider);
    final favorites = ref.watch(favoritesNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites'), elevation: 0),
      body: Column(
        children: [
          Expanded(
            child: songsAsync.when(
              data: (songs) {
                final favoriteSongs = songs
                    .where((song) => favorites.contains(song.id))
                    .toList();

                if (favoriteSongs.isEmpty) {
                  return Center(
                    child: Text(
                      'No favorite songs yet',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: favoriteSongs.length,
                  itemBuilder: (context, index) {
                    final song = favoriteSongs[index];
                    return SongTile(
                      songId: song.id,
                      title: song.title,
                      artist: song.artist,
                      isFavorite: true,
                      onTap: () async {
                        final player = ref.read(audioPlayerProvider);
                        await player.loadPlaylist(favoriteSongs, startIndex: index);
                        await player.play();
                      },
                      onFavoriteTap: () {
                        ref
                            .read(favoritesNotifierProvider.notifier)
                            .removeFavorite(song.id ?? 0);
                      },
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
}
