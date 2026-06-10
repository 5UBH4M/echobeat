import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../../../config/providers.dart';
import '../../../../config/state_notifiers.dart';
import '../../../../database/database_service.dart';
import '../../../../database/models/song.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    final currentIndex = ref.read(audioPlayerProvider).currentIndex;
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in the player index to animate the PageView
    ref.listen<AsyncValue<int?>>(playerCurrentIndexProvider, (prev, next) {
      final nextIndex = next.value;
      if (nextIndex != null && _pageController.hasClients && _pageController.page?.round() != nextIndex) {
        _pageController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    });

    final currentSong = ref.watch(currentPlayingSongProvider);
    if (currentSong == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Now Playing'), elevation: 0),
        body: const Center(
          child: Text('No song playing'),
        ),
      );
    }

    final queue = ref.watch(queueProvider);

    final playerStateAsync = ref.watch(playerStateProvider);
    final isPlaying = playerStateAsync.value?.playing ?? false;

    final positionAsync = ref.watch(currentPositionProvider);
    final position = positionAsync.value ?? Duration.zero;

    final durationAsync = ref.watch(durationProvider);
    final duration = durationAsync.value ?? Duration(milliseconds: currentSong.duration);

    final shuffleAsync = ref.watch(shuffleProvider);
    final shuffle = shuffleAsync.value ?? false;

    final loopModeAsync = ref.watch(loopModeProvider);
    final loopMode = loopModeAsync.value ?? LoopMode.off;

    final favorites = ref.watch(favoritesNotifierProvider);
    final isFav = favorites.contains(currentSong.id);

    final maxMs = duration.inMilliseconds.toDouble();
    final sliderMax = maxMs > 0 ? maxMs : 1.0;
    final sliderVal = position.inMilliseconds.toDouble().clamp(0.0, sliderMax);

    return Scaffold(
      appBar: AppBar(title: const Text('Now Playing'), elevation: 0),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;
          final artSize = isLandscape
              ? (constraints.maxHeight * 0.5).clamp(140.0, 260.0)
              : (constraints.maxWidth * 0.78).clamp(220.0, 320.0);

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Swipeable artwork and metadata
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: queue.length,
                        onPageChanged: (page) async {
                          await ref.read(audioPlayerProvider).seek(Duration.zero, index: page);
                        },
                        itemBuilder: (context, index) {
                          final song = queue[index];
                          return SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 20),
                                Container(
                                  width: artSize,
                                  height: artSize,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    color: Colors.grey[300],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: QueryArtworkWidget(
                                      id: song.id ?? 0,
                                      type: ArtworkType.AUDIO,
                                      keepOldArtwork: true,
                                      nullArtworkWidget: const Icon(Icons.music_note, size: 100, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                SizedBox(height: isLandscape ? 20 : 40),
                                Text(
                                  song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  song.artist,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  song.album,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    // Progress and Controls
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Slider(
                            value: sliderVal,
                            min: 0.0,
                            max: sliderMax,
                            onChanged: (value) {},
                            onChangeEnd: (value) async {
                              await ref.read(audioPlayerProvider).seek(
                                    Duration(milliseconds: value.toInt()),
                                  );
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDuration(position),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                _formatDuration(duration),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          SizedBox(height: isLandscape ? 10 : 20),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              IconButton(
                                icon: Icon(
                                  isFav ? Icons.favorite : Icons.favorite_border,
                                  color: isFav ? Colors.red : null,
                                ),
                                onPressed: () {
                                  final notifier = ref.read(favoritesNotifierProvider.notifier);
                                  if (isFav) {
                                    notifier.removeFavorite(currentSong.id ?? 0);
                                  } else {
                                    notifier.addFavorite(currentSong.id ?? 0);
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.shuffle),
                                onPressed: () async {
                                  await ref.read(audioPlayerProvider).setShuffle(true);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Upcoming queue shuffled')),
                                  );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.skip_previous),
                                iconSize: 32,
                                onPressed: () async {
                                  await ref.read(audioPlayerProvider).previous();
                                },
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                child: IconButton(
                                  icon: Icon(
                                    isPlaying ? Icons.pause : Icons.play_arrow,
                                    color: Colors.white,
                                  ),
                                  iconSize: 32,
                                  onPressed: () async {
                                    final player = ref.read(audioPlayerProvider);
                                    if (isPlaying) {
                                      await player.pause();
                                    } else {
                                      await player.play();
                                    }
                                  },
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.skip_next),
                                iconSize: 32,
                                onPressed: () async {
                                  await ref.read(audioPlayerProvider).next();
                                },
                              ),
                              IconButton(
                                icon: Icon(
                                  loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                                  color: loopMode != LoopMode.off ? Theme.of(context).colorScheme.primary : null,
                                ),
                                onPressed: () async {
                                  final nextMode = loopMode == LoopMode.off
                                      ? LoopMode.one
                                      : loopMode == LoopMode.one
                                          ? LoopMode.all
                                          : LoopMode.off;
                                  await ref.read(audioPlayerProvider).setLoopMode(nextMode);
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.menu),
                                onPressed: () => _showMoreMenu(context, currentSong),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showMoreMenu(BuildContext context, Song song) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Add to Playlist'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddToPlaylistDialog(context, song);
                },
              ),
              ListTile(
                leading: const Icon(Icons.queue_music),
                title: const Text('Upcoming Queue'),
                onTap: () {
                  Navigator.pop(context);
                  _showUpcomingQueue(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Delete Permanently', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(context, song);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddToPlaylistDialog(BuildContext context, Song song) async {
    final playlists = await DatabaseService.playlistDao.getAllPlaylists();
    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add to Playlist'),
          content: playlists.isEmpty
              ? const Text('No playlists found.')
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: playlists.length,
                    itemBuilder: (context, index) {
                      final playlist = playlists[index];
                      return ListTile(
                        title: Text(playlist.name),
                        onTap: () async {
                          await DatabaseService.playlistDao.addSongToPlaylist(playlist.id!, song.id!);
                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Added to ${playlist.name}')));
                            ref.invalidate(playlistsProvider);
                          }
                        },
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ],
        );
      },
    );
  }

  void _showUpcomingQueue(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final initialQueue = ref.read(queueProvider);
        final initialIndex = ref.read(audioPlayerProvider).currentIndex;
        final upcomingQueue = initialIndex + 1 < initialQueue.length
            ? initialQueue.sublist(initialIndex + 1).toList()
            : <dynamic>[];
        int shuffleKey = 0;
            
        return StatefulBuilder(
          builder: (context, setState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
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
                          const Text('Upcoming Queue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          TextButton.icon(
                            onPressed: () async {
                              final playerService = ref.read(audioPlayerProvider);
                              await playerService.shuffleUpcoming();
                              setState(() {
                                final currentQ = ref.read(queueProvider);
                                final curIdx = ref.read(audioPlayerProvider).currentIndex;
                                upcomingQueue.clear();
                                if (curIdx + 1 < currentQ.length) {
                                  upcomingQueue.addAll(currentQ.sublist(curIdx + 1));
                                }
                                shuffleKey++;
                              });
                            },
                            icon: const Icon(Icons.shuffle),
                            label: const Text('Shuffle'),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: upcomingQueue.isEmpty
                          ? const Center(child: Text('No upcoming songs'))
                          : ReorderableListView.builder(
                              scrollController: scrollController,
                              itemCount: upcomingQueue.length,
                              onReorder: (oldIndex, newIndex) async {
                                final playerService = ref.read(audioPlayerProvider);
                                final actualOldIndex = playerService.queue.indexOf(upcomingQueue[oldIndex]);
                                final actualNewIndex = newIndex < upcomingQueue.length
                                    ? playerService.queue.indexOf(upcomingQueue[newIndex])
                                    : playerService.queue.length;

                                if (actualOldIndex != -1) {
                                  setState(() {
                                    if (oldIndex < newIndex) newIndex -= 1;
                                    final item = upcomingQueue.removeAt(oldIndex);
                                    upcomingQueue.insert(newIndex, item);
                                  });
                                  await playerService.moveQueueItem(actualOldIndex, actualNewIndex);
                                }
                              },
                              itemBuilder: (context, index) {
                                final song = upcomingQueue[index];
                                final itemKey = ValueKey('${song.id}_${index}_$shuffleKey');
                                
                                return TweenAnimationBuilder<Offset>(
                                  key: itemKey,
                                  tween: Tween<Offset>(begin: const Offset(0, 500), end: Offset.zero),
                                  duration: Duration(milliseconds: 400 + (index * 40).clamp(0, 600).toInt()),
                                  curve: Curves.easeOutQuint,
                                  builder: (context, offset, child) {
                                    return Transform.translate(
                                      offset: offset,
                                      child: child,
                                    );
                                  },
                                  child: Dismissible(
                                    key: ValueKey('dismiss_${song.id}_$index'),
                                    direction: DismissDirection.endToStart,
                                    background: Container(
                                      color: Colors.red,
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 20),
                                      child: const Icon(Icons.delete, color: Colors.white),
                                    ),
                                    onDismissed: (direction) async {
                                      final playerService = ref.read(audioPlayerProvider);
                                      final actualIndex = playerService.queue.indexOf(song);
                                      if (actualIndex != -1) {
                                        await playerService.removeQueueItemAt(actualIndex);
                                      }
                                      setState(() {
                                        upcomingQueue.removeAt(index);
                                      });
                                    },
                                    child: ListTile(
                                      leading: Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(8)),
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: QueryArtworkWidget(
                                            id: song.id ?? 0,
                                            type: ArtworkType.AUDIO,
                                            keepOldArtwork: true,
                                            nullArtworkWidget: const Icon(Icons.music_note, color: Colors.grey),
                                          ),
                                        ),
                                      ),
                                      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      subtitle: Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      trailing: const Icon(Icons.drag_handle, color: Colors.grey),
                                      onTap: () async {
                                        final playerService = ref.read(audioPlayerProvider);
                                        final actualIndex = playerService.queue.indexOf(song);
                                        if (actualIndex != -1) {
                                          await playerService.seek(Duration.zero, index: actualIndex);
                                          if (context.mounted) Navigator.pop(context);
                                        }
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, Song song) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Permanently?'),
        content: Text('Are you sure you want to permanently delete "${song.title}" from your device? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                final file = File(song.filePath);
                if (await file.exists()) {
                  await file.delete();
                }
                await DatabaseService.songDao.deleteSong(song.id!);
                ref.invalidate(songsProvider);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Song deleted')));
                  await ref.read(audioPlayerProvider).next();
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
