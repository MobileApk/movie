import 'package:flutter/material.dart';
import 'package:movie/core/injection_container.dart';
import 'package:movie/core/route_constants.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:movie/core/routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
   await dotenv.load(fileName: ".env");
  setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: RouteConstants.home,
      onGenerateRoute: onGenerateRoute,
    );
  }
}



