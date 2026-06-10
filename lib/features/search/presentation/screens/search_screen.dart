import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../shared/widgets/song_tile.dart';
import '../../../../shared/widgets/mini_player.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);
    final searchResults = ref.watch(searchResultsProvider);
    final favorites = ref.watch(favoritesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: InputDecoration(
            hintText: 'Search songs, artists...',
            border: InputBorder.none,
            hintStyle: Theme.of(context).textTheme.bodyMedium,
          ),
          onChanged: (value) {
            ref.read(searchQueryProvider.notifier).state = value;
          },
        ),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: searchQuery.isEmpty
                ? Center(
                    child: Text(
                      'Start typing to search',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : searchResults.when(
                    data: (results) {
                      if (results.isEmpty) {
                        return Center(
                          child: Text(
                            'No results found',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: results.length,
                        itemBuilder: (context, index) {
                          final song = results[index];
                          final isFav = favorites.contains(song.id);
                          return SongTile(
                            songId: song.id,
                            title: song.title,
                            artist: song.artist,
                            isFavorite: isFav,
                            onTap: () async {
                              final player = ref.read(audioPlayerProvider);
                              await player.loadPlaylist(results, startIndex: index);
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
          const MiniPlayer(),
        ],
      ),
    );
  }
}
