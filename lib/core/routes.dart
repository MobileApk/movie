import 'package:flutter/material.dart';
import 'package:movie/core/route_constants.dart';
import 'package:movie/presentation/home/home_screen.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case RouteConstants.home:
      return MaterialPageRoute(builder: (_) => HomeScreen());

    default:
      return _errorRoute();
  }
}

Route<dynamic> _errorRoute() {
  return MaterialPageRoute(
    builder: (_) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: const Center(child: Text('Page not found')),
    ),
  );
}
