import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../routes/routes_names.dart';
import '../../config/providers.dart';
import '../../config/state_notifiers.dart';
import '../../database/database_service.dart';
import '../../database/models/song.dart';
import '../../shared/widgets/mini_player.dart';
import 'package:on_audio_query/on_audio_query.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _hasStartedInitialScan = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scanEmptyLibraryOnce();
    });
  }

  Future<void> _scanEmptyLibraryOnce() async {
    if (_hasStartedInitialScan || !mounted) return;
    _hasStartedInitialScan = true;

    final songCount = await DatabaseService.songDao.getTotalSongCount();
    final settings = await DatabaseService.appSettingsDao.getSettings();
    if (!mounted || songCount > 0 || settings.lastScannedDate != null) return;

    try {
      await ref.read(musicScannerProvider).scanLocalMusic();
      ref
        ..invalidate(songsProvider)
        ..invalidate(recentlyPlayedProvider)
        ..invalidate(mostPlayedProvider)
        ..invalidate(artistsProvider)
        ..invalidate(albumsProvider)
        ..invalidate(genresProvider)
        ..invalidate(appSettingsProvider);
    } catch (_) {
      // If permission is denied or scanning fails, Settings still offers manual retry.
    }
  }

  @override
  Widget build(BuildContext context) {
    final songs = ref.watch(songsProvider);
    final favorites = ref.watch(favoritesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EchoBeat'),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.pushNamed(RoutesNames.searchNamed),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.pushNamed(RoutesNames.settingsNamed),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await ref.read(musicScannerProvider).scanLocalMusic();
                ref
                  ..invalidate(songsProvider)
                  ..invalidate(recentlyPlayedProvider)
                  ..invalidate(mostPlayedProvider)
                  ..invalidate(artistsProvider)
                  ..invalidate(albumsProvider)
                  ..invalidate(genresProvider)
                  ..invalidate(appSettingsProvider)
                  ..invalidate(allFoldersProvider);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  // Recently Added Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recently Added',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        songs.when(
                          data: (songList) {
                            if (songList.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    'No songs found. EchoBeat scans automatically on first launch, or you can rescan in settings.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ),
                              );
                            }
                            return SizedBox(
                              height: 260,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: songList.length > 5
                                    ? 5
                                    : songList.length,
                                itemBuilder: (context, index) {
                                  final song = songList[index];
                                  return SongCard(song: song, playlist: songList);
                                },
                              ),
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) =>
                              Center(child: Text('Error: $err')),
                        ),
                      ],
                    ),
                  ),
                  // Most Played Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Most Played',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        ref
                            .watch(mostPlayedProvider)
                            .when(
                              data: (mostPlayedSongs) {
                                if (mostPlayedSongs.isEmpty) {
                                  return Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Text(
                                        'Start playing songs to see your most played.',
                                        textAlign: TextAlign.center,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium,
                                      ),
                                    ),
                                  );
                                }
                                return SizedBox(
                                  height: 260,
                                  child: ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: mostPlayedSongs.length > 5
                                        ? 5
                                        : mostPlayedSongs.length,
                                    itemBuilder: (context, index) {
                                      final song = mostPlayedSongs[index];
                                      return SongCard(
                                        song: song,
                                        playlist: mostPlayedSongs,
                                      );
                                    },
                                  ),
                                );
                              },
                              loading: () => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              error: (err, stack) =>
                                  Center(child: Text('Error: $err')),
                            ),
                      ],
                    ),
                  ),
                  // Favorites Section
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Favorites',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        songs.when(
                          data: (songList) {
                            final favoriteSongs = songList
                                .where((song) => favorites.contains(song.id))
                                .toList();

                            if (favoriteSongs.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Text(
                                    'Add songs to favorites to see them here.',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ),
                              );
                            }

                            return SizedBox(
                              height: 260,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: favoriteSongs.length > 5
                                    ? 5
                                    : favoriteSongs.length,
                                itemBuilder: (context, index) {
                                  final song = favoriteSongs[index];
                                  return SongCard(song: song, playlist: favoriteSongs);
                                },
                              ),
                            );
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (err, stack) =>
                              Center(child: Text('Error: $err')),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ),
          ),
          const MiniPlayer(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Library',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.playlist_play),
            label: 'Playlists',
          ),
        ],
        onTap: (index) {
          switch (index) {
            case 0:
              context.pushNamed(RoutesNames.homeNamed);
              break;
            case 1:
              context.pushNamed(RoutesNames.libraryNamed);
              break;
            case 2:
              context.pushNamed(RoutesNames.playlistsNamed);
              break;
          }
        },
      ),
    );
  }
}

class SongCard extends ConsumerWidget {
  final Song song;
  final List<Song> playlist;

  const SongCard({super.key, required this.song, required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final player = ref.read(audioPlayerProvider);
          final index = playlist.indexOf(song);
          await player.loadPlaylist(playlist, startIndex: index >= 0 ? index : 0);
          await player.play();
        },
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  height: 120,
                  color: Colors.grey[300],
                  child: QueryArtworkWidget(
                    id: song.id ?? 0,
                    type: ArtworkType.AUDIO,
                    keepOldArtwork: true,
                    artworkFit: BoxFit.cover,
                    nullArtworkWidget: const Icon(Icons.music_note, color: Colors.grey, size: 50),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                song.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
