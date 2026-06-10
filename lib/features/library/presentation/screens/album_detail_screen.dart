import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../database/models/song.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/mini_player.dart';

class AlbumDetailScreen extends ConsumerWidget {
  final String albumName;

  const AlbumDetailScreen({super.key, required this.albumName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songsAsync = ref.watch(songsByAlbumProvider(albumName));
    final favorites = ref.watch(favoritesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(albumName),
      ),
      body: Column(
        children: [
          Expanded(
            child: songsAsync.when(
              data: (songs) {
                if (songs.isEmpty) {
                  return const Center(child: Text('No songs found in this album'));
                }
                final representativeSongId = songs.first.id;

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.grey[300],
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: representativeSongId != null
                                    ? QueryArtworkWidget(
                                        id: representativeSongId,
                                        type: ArtworkType.AUDIO,
                                        keepOldArtwork: true,
                                        nullArtworkWidget: const Icon(Icons.album, size: 100, color: Colors.grey),
                                      )
                                    : const Icon(Icons.album, size: 100, color: Colors.grey),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              albumName,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              songs.first.artist,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${songs.length} ${songs.length == 1 ? "song" : "songs"}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey,
                                  ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final player = ref.read(audioPlayerProvider);
                                    await player.loadPlaylist(songs, startIndex: 0);
                                    await player.play();
                                  },
                                  icon: const Icon(Icons.play_arrow),
                                  label: const Text('Play'),
                                ),
                                const SizedBox(width: 16),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final player = ref.read(audioPlayerProvider);
                                    final shuffledSongs = List<Song>.from(songs)..shuffle();
                                    await player.loadPlaylist(shuffledSongs, startIndex: 0);
                                    await player.play();
                                  },
                                  icon: const Icon(Icons.shuffle),
                                  label: const Text('Shuffle'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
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
                        childCount: songs.length,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err')),
            ),
          ),
          const MiniPlayer(),
        ],
      ),
    );
  }
}
