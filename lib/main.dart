import 'package:flutter/material.dart';
import 'package:movie/core/injection_container.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:movie/core/routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/data/datasource/local/interfaces/hive_initializer.dart';
import 'package:movie/presentation/bookmark/cubit/bookmark_cubit.dart';
import 'package:movie/presentation/detail/cubit/movie_details_cubit.dart';
import 'package:movie/presentation/home/cubit/movie_cubit.dart';
import 'package:movie/presentation/search/cubit/search_cubit.dart';
import 'core/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await di.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<MoviesCubit>()..loadTrendingMovies()),
        BlocProvider(create: (_) => sl<SearchCubit>()),
        BlocProvider(create: (_) => sl<BookmarksCubit>()..loadBookmarks()),
        BlocProvider(create: (_) => sl<MovieDetailsCubit>()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: AppRoutes.dashboard,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
