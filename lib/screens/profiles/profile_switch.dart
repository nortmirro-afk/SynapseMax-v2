// Switches the active on-device profile without restarting the app.

import 'package:flutter/foundation.dart' show debugPrint;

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

/// Puts profile [id]'s local data in place while the app is running.
Future<void> switchProfile(String id) async {
  if (id == Profiles.active.value) return;

  MiniPlayer.close();
  await Future.wait([
    MusicPlayer.stopIfAny().catchError((Object _) {}),
    AudiobookPlayer.stopIfAny().catchError((Object _) {}),
  ]);

  try {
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
  } catch (e) {
    debugPrint('Profiles: local profile switch failed: $e');
    rethrow;
  }
}
