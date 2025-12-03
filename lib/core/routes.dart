import 'package:flutter/material.dart';
import 'package:movie/presentation/detail/detail_screen.dart';
import 'package:movie/presentation/home/home_screen.dart';

class AppRoutes {
  static const String dashboard = '/';
  static const String details = '/details';

    static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();


  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.dashboard:
        return MaterialPageRoute(builder: (_) => HomeScreen());
      case AppRoutes.details:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => MovieDetailsScreen(movieId: args['movieId']),
        );

      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Page not found')),
      ),
    );
  }
}
