import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import 'package:audio_service/audio_service.dart';
import '../core/exceptions/app_exceptions.dart';
import '../database/models/song.dart';
import '../database/database_service.dart';

class AudioPlayerService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final List<Song> _queue = [];
  int _currentIndex = 0;
  ConcatenatingAudioSource? _playlistSource;

  AudioPlayerService() {
    initialize();
  }

  AudioPlayer get player => _audioPlayer;
  List<Song> get queue => _queue;
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      _currentIndex < _queue.length ? _queue[_currentIndex] : null;

  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;
  Stream<Duration?> get positionStream => _audioPlayer.positionStream;
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  Stream<int?> get currentIndexStream => _audioPlayer.currentIndexStream;
  Stream<SequenceState?> get sequenceStateStream =>
      _audioPlayer.sequenceStateStream;

  Future<void> initialize() async {
    try {
      // Configure audio session for system-level playback routing
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());

      _audioPlayer.currentIndexStream.listen((index) {
        if (index != null) {
          _currentIndex = index;
        }
      });
      _audioPlayer.playbackEventStream.listen((event) {
        // Handle playback events
      });
    } catch (e) {
      throw AudioServiceException('Failed to initialize audio player: $e');
    }
  }

  Future<void> loadPlaylist(List<Song> songs, {int startIndex = 0}) async {
    try {
      _queue.clear();
      _queue.addAll(songs);
      _currentIndex = startIndex;

      final audioSources = songs.map((song) {
        final uri = Uri.parse('content://media/external/audio/media/${song.id}');
        return AudioSource.uri(
          uri,
          tag: MediaItem(
            id: song.id.toString(),
            album: song.album,
            title: song.title,
            artist: song.artist,
            duration: Duration(milliseconds: song.duration),
            artUri: Uri.parse('content://media/external/audio/media/${song.id}/albumart'),
          ),
        );
      }).toList();

      _playlistSource = ConcatenatingAudioSource(children: audioSources);
      await _audioPlayer.setAudioSource(
        _playlistSource!,
        initialIndex: startIndex,
      );
    } catch (e) {
      throw PlaybackException('Failed to load playlist: $e');
    }
  }

  Future<void> removeQueueItemAt(int index) async {
    if (_playlistSource != null && index >= 0 && index < _queue.length) {
      _queue.removeAt(index);
      await _playlistSource!.removeAt(index);
    }
  }

  Future<void> moveQueueItem(int oldIndex, int newIndex) async {
    if (_playlistSource != null &&
        oldIndex >= 0 &&
        oldIndex < _queue.length &&
        newIndex >= 0 &&
        newIndex <= _queue.length) {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final item = _queue.removeAt(oldIndex);
      _queue.insert(newIndex, item);
      await _playlistSource!.move(oldIndex, newIndex);
    }
  }

  Future<void> shuffleUpcoming() async {
    if (_playlistSource == null || _currentIndex + 1 >= _queue.length) return;
    
    final startIndex = _currentIndex + 1;
    final upcomingCount = _queue.length - startIndex;
    
    // Extract and shuffle the upcoming songs
    final upcomingSongs = _queue.sublist(startIndex);
    upcomingSongs.shuffle();
    
    // Remove the old upcoming songs
    for (int i = 0; i < upcomingCount; i++) {
      _queue.removeLast();
      await _playlistSource!.removeAt(_playlistSource!.length - 1);
    }
    
    // Add them back in the new order
    _queue.addAll(upcomingSongs);
    final newSources = upcomingSongs.map((song) {
      final uri = Uri.parse('content://media/external/audio/media/${song.id}');
      return AudioSource.uri(
        uri,
        tag: MediaItem(
          id: song.id.toString(),
          album: song.album,
          title: song.title,
          artist: song.artist,
          duration: Duration(milliseconds: song.duration),
          artUri: Uri.parse('content://media/external/audio/media/${song.id}/albumart'),
        ),
      );
    }).toList();
    
    await _playlistSource!.addAll(newSources);
  }

  Future<void> play() async {
    try {
      if (currentSong != null) {
        await DatabaseService.songDao.updateLastPlayed(currentSong!.id ?? 0);
      }
      await _audioPlayer.play();
    } catch (e) {
      throw PlaybackException('Failed to play: $e');
    }
  }

  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      throw PlaybackException('Failed to pause: $e');
    }
  }

  Future<void> resume() async {
    try {
      await _audioPlayer.play();
    } catch (e) {
      throw PlaybackException('Failed to resume: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _queue.clear();
      _currentIndex = 0;
      await _audioPlayer.setAudioSource(ConcatenatingAudioSource(children: []));
    } catch (e) {
      throw PlaybackException('Failed to stop: $e');
    }
  }

  Future<void> next() async {
    try {
      if (_currentIndex < _queue.length - 1) {
        _currentIndex++;
        await _audioPlayer.seekToNext();
      }
    } catch (e) {
      throw PlaybackException('Failed to play next: $e');
    }
  }

  Future<void> previous() async {
    try {
      if (_currentIndex > 0) {
        _currentIndex--;
        await _audioPlayer.seekToPrevious();
      }
    } catch (e) {
      throw PlaybackException('Failed to play previous: $e');
    }
  }

  Future<void> seek(Duration position, {int? index}) async {
    try {
      await _audioPlayer.seek(position, index: index);
      if (index != null) {
        _currentIndex = index;
      }
    } catch (e) {
      throw PlaybackException('Failed to seek: $e');
    }
  }

  Future<void> setLoopMode(LoopMode mode) async {
    try {
      await _audioPlayer.setLoopMode(mode);
    } catch (e) {
      throw PlaybackException('Failed to set loop mode: $e');
    }
  }

  Future<void> setShuffle(bool shuffle) async {
    try {
      await shuffleUpcoming();
    } catch (e) {
      throw PlaybackException('Failed to set shuffle: $e');
    }
  }

  Future<void> setSpeed(double speed) async {
    try {
      await _audioPlayer.setSpeed(speed);
    } catch (e) {
      throw PlaybackException('Failed to set speed: $e');
    }
  }

  Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
