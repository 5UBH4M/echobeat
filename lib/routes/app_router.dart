import 'package:go_router/go_router.dart';
import '../features/player/presentation/screens/player_screen.dart';
import '../features/library/presentation/screens/library_screen.dart';
import '../features/library/presentation/screens/artist_detail_screen.dart';
import '../features/library/presentation/screens/album_detail_screen.dart';
import '../features/playlists/presentation/screens/playlists_screen.dart';
import '../features/playlists/presentation/screens/playlist_detail_screen.dart';
import '../features/favorites/presentation/screens/favorites_screen.dart';
import '../features/search/presentation/screens/search_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../shared/screens/home_screen.dart';
import 'routes_names.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RoutesNames.home,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: RoutesNames.home,
      name: RoutesNames.homeNamed,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: RoutesNames.player,
      name: RoutesNames.playerNamed,
      builder: (context, state) => const PlayerScreen(),
    ),
    GoRoute(
      path: RoutesNames.library,
      name: RoutesNames.libraryNamed,
      builder: (context, state) => const LibraryScreen(),
    ),
    GoRoute(
      path: RoutesNames.playlists,
      name: RoutesNames.playlistsNamed,
      builder: (context, state) => const PlaylistsScreen(),
      routes: [
        GoRoute(
          path: RoutesNames.playlistDetail,
          name: RoutesNames.playlistDetailNamed,
          builder: (context, state) {
            final playlistId = state.pathParameters['id'] ?? '';
            return PlaylistDetailScreen(playlistId: playlistId);
          },
        ),
      ],
    ),
    GoRoute(
      path: RoutesNames.artistDetail,
      name: RoutesNames.artistDetailNamed,
      builder: (context, state) {
        final artistName = state.pathParameters['name'] ?? '';
        return ArtistDetailScreen(artistName: artistName);
      },
    ),
    GoRoute(
      path: RoutesNames.albumDetail,
      name: RoutesNames.albumDetailNamed,
      builder: (context, state) {
        final albumName = state.pathParameters['name'] ?? '';
        return AlbumDetailScreen(albumName: albumName);
      },
    ),
    GoRoute(
      path: RoutesNames.favorites,
      name: RoutesNames.favoritesNamed,
      builder: (context, state) => const FavoritesScreen(),
    ),
    GoRoute(
      path: RoutesNames.search,
      name: RoutesNames.searchNamed,
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: RoutesNames.settings,
      name: RoutesNames.settingsNamed,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
