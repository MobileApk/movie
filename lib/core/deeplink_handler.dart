import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:movie/core/routes.dart';

class DeepLinkHandler {
  DeepLinkHandler._();
  static final DeepLinkHandler instance = DeepLinkHandler._();

  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;

    final uri = await _appLinks.getInitialLink();
    if (uri != null) _handleUri(uri);

    _sub = _appLinks.uriLinkStream.listen(_handleUri);
  }

  void dispose() {
    _sub?.cancel();
  }

  void _handleUri(Uri uri) {
    debugPrint('🔗 Deep link: $uri');
    
    String? movieId;
    
    if (uri.host == 'movie') {
      if (uri.pathSegments.isNotEmpty && uri.pathSegments[0].isNotEmpty) {
        movieId = uri.pathSegments[0];
      } else {
        movieId = uri.queryParameters['id'];
      }
    }

    if (movieId != null && movieId.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        AppRoutes.navigatorKey.currentState?.pushNamed(
          AppRoutes.details,
          arguments: {'movieId': movieId},
        );
      });
    }
  }
}
