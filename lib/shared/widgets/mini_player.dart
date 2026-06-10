import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../../routes/routes_names.dart';
import '../../config/state_notifiers.dart';
import '../../config/providers.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSong = ref.watch(currentPlayingSongProvider);
    if (currentSong == null) {
      return const SizedBox.shrink();
    }

    final playerStateAsync = ref.watch(playerStateProvider);
    final isPlaying = playerStateAsync.value?.playing ?? false;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return SafeArea(
      top: false,
      child: GestureDetector(
        onVerticalDragEnd: (details) async {
          if (details.primaryVelocity != null && details.primaryVelocity! > 0) {
            final player = ref.read(audioPlayerProvider);
            await player.stop();
          }
        },
        onTap: () => context.pushNamed(RoutesNames.playerNamed),
        child: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                Theme.of(context).primaryColor.withValues(alpha: 0.5),
                Theme.of(context).primaryColor.withValues(alpha: 0.2),
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey[300],
                    child: QueryArtworkWidget(
                      id: currentSong.id ?? 0,
                      type: ArtworkType.AUDIO,
                      keepOldArtwork: true,
                      nullArtworkWidget: const Icon(Icons.music_note, color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currentSong.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        currentSong.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (isLandscape) ...[
                  IconButton(
                    icon: const Icon(Icons.skip_previous),
                    onPressed: () async {
                      final player = ref.read(audioPlayerProvider);
                      await player.previous();
                    },
                  ),
                ],
                IconButton(
                  icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
                  onPressed: () async {
                    final player = ref.read(audioPlayerProvider);
                    if (isPlaying) {
                      await player.pause();
                    } else {
                      await player.play();
                    }
                  },
                ),
                if (isLandscape) ...[
                  IconButton(
                    icon: const Icon(Icons.skip_next),
                    onPressed: () async {
                      final player = ref.read(audioPlayerProvider);
                      await player.next();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
