// Switches between device-local profiles without restarting the app. Playback stops and each
// local library is reloaded for the selected profile.

import 'dart:async';

import '../../data/app_settings.dart';
import '../../data/audiobooks/audiobook_player.dart';
import '../../data/catalog/tmdb.dart' show MyList;
import '../../data/live_tv/live_favorites.dart';
import '../../data/manga/manga_library.dart' show MangaFavorites, MangaHistory;
import '../../data/manga/sites/site_list.dart' show MangaSites;
import '../../data/music/music_library.dart';
import '../../data/music/music_player.dart';
import '../../data/playback/watch_progress.dart';
import '../../data/profiles/profiles.dart';
import '../../data/trackers/tracker_hub.dart';
import '../home/up_next.dart';
import '../player/player_page.dart' show MiniPlayer;

/// Puts profile [id]'s data in place while the app runs. Nothing of one profile reaches the
/// other's account or lists on the way.
Future<void> switchProfile(String id) async {
  if (id == Profiles.active.value) return;
  // Stop local playback before switching the active local profile.
  MiniPlayer.close();
  await Future.wait([
    MusicPlayer.stopIfAny().catchError((Object _) {}),
    AudiobookPlayer.stopIfAny().catchError((Object _) {}),
  ]);
  await Profiles.swapTo(id);
  AppSettings.reload();
    await Future.wait([
      WatchProgress.reload(),
      UpNext.reload(),
      MyList.reload(),
      MusicLibrary.reload(),
      MangaFavorites.reload(),
      MangaSites.reload(),
      LiveFavorites.reload(),
      AudiobookPlayer.reloadRecents(),
      TrackerHub.reload(),
    ].map((f) => f.catchError((Object _) {})));
    MangaHistory.reload();
}
}
