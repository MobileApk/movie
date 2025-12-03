class HiveConstants {
  static const String bookmarksBox = 'bookmarks_box';
  static const String moviesBox = 'movies_box';
  static const String searchCacheBox = 'search_cache_box';

  static const int movieTypeId = 0;
  static const int bookmarkTypeId = 1;

  static const String trendingCachePrefix = 'trending_';
  static const String nowPlayingCachePrefix = 'now_playing_';
  static const String searchCachePrefix = 'search_';
  static const String movieDetailsPrefix = 'details_';

  static const Duration trendingCacheDuration = Duration(hours: 2);
  static const Duration nowPlayingCacheDuration = Duration(hours: 1);
  static const Duration searchCacheDuration = Duration(minutes: 30);
  static const Duration movieDetailsCacheDuration = Duration(days: 7);
}
