// lib/core/deep_link_handler.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uni_links/uni_links.dart';
import 'package:movie/core/routes.dart';

class DeepLinkHandler {
  static StreamSubscription? _sub;

  static void initDeepLinks(BuildContext context) {
    // Handle initial link if app was terminated
    getInitialUri()
        .then((Uri? uri) {
          if (uri != null) {
            _handleDeepLink(context, uri);
          }
        })
        .catchError((err) {
          debugPrint('Error getting initial URI: $err');
        });

    _sub = uriLinkStream.listen(
      (Uri? uri) {
        if (uri != null) {
          _handleDeepLink(context, uri);
        }
      },
      onError: (err) {
        debugPrint('Error listening to URI stream: $err');
      },
    );
  }

  static void _handleDeepLink(BuildContext context, Uri uri) {
    debugPrint('Received deep link: $uri');

    if (uri.scheme == 'moviesapp' && uri.host == 'movie') {
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        final movieId = int.tryParse(pathSegments[0]);
        if (movieId != null) {
          Future.delayed(const Duration(milliseconds: 100), () {
            Navigator.of(
              context,
            ).pushNamed(AppRoutes.details, arguments: {'movieId': movieId});
          });
        }
      }
    }
  }

  static String generateMovieDeepLink(int movieId) {
    return Uri(
      scheme: 'moviesapp',
      host: 'movie',
      path: movieId.toString(),
    ).toString();
  }

  static String generateSearchDeepLink(String query) {
    return Uri(scheme: 'moviesapp', host: 'search', path: query).toString();
  }

  static String generateHomeDeepLink() {
    return Uri(scheme: 'moviesapp', host: 'home').toString();
  }

  static void dispose() {
    _sub?.cancel();
  }
}
