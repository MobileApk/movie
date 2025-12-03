import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie/presentation/home/cubit/movie_cubit.dart';
import 'package:movie/presentation/home/widgets/loading_simmer.dart';
import 'package:movie/presentation/home/widgets/movielist.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MoviesCubit>().loadTrendingMovies();
      context.read<MoviesCubit>().loadNowPlayingMovies();
    });
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: () {
            context.read<MoviesCubit>().refreshMovies();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MoviesCubit, MoviesState>(
      listener: (context, state) {
        if (state is MoviesError) {
          _showErrorSnackbar(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Movies',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                context.read<MoviesCubit>().refreshMovies();
              },
            ),
          ],
        ),
        body: BlocBuilder<MoviesCubit, MoviesState>(
          builder: (context, state) {
            final cubit = context.read<MoviesCubit>();
            final trendingMovies = cubit.trending;
            final nowPlayingMovies = cubit.nowPlaying;

            // Show loading shimmer when either is loading initially
            final isLoading =
                state is TrendingMoviesLoading ||
                state is NowPlayingMoviesLoading;

            final isInitialLoading =
                (trendingMovies.isEmpty && nowPlayingMovies.isEmpty) &&
                isLoading;

            if (isInitialLoading) {
              return const LoadingShimmer();
            }

            // Show content if either list has data
            final hasTrendingData = trendingMovies.isNotEmpty;
            final hasNowPlayingData = nowPlayingMovies.isNotEmpty;

            if (!hasTrendingData && !hasNowPlayingData && !isLoading) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.movie_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No movies available',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Pull down to refresh',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        cubit.refreshMovies();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                cubit.refreshMovies();
                // Add a small delay to show refresh indicator properly
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Trending Movies Section
                    if (hasTrendingData) ...[
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Text(
                              'Trending This Week',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (state is TrendingMoviesLoading)
                              const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.orange,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      MovieList(movies: trendingMovies),
                      const SizedBox(height: 24),
                    ] else if (!hasTrendingData && isLoading) ...[
                      // Show shimmer for trending if loading and empty
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 200,
                              height: 24,
                              color: Colors.grey.shade800,
                              margin: const EdgeInsets.only(bottom: 16),
                            ),
                            const LoadingShimmer(),
                          ],
                        ),
                      ),
                    ],

                    // Now Playing Section
                    if (hasNowPlayingData) ...[
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Text(
                              'Now Playing',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (state is NowPlayingMoviesLoading)
                              const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.orange,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      MovieList(movies: nowPlayingMovies),
                      const SizedBox(height: 16),
                    ] else if (!hasNowPlayingData && isLoading) ...[
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 150,
                              height: 24,
                              color: Colors.grey.shade800,
                              margin: const EdgeInsets.only(bottom: 16),
                            ),
                            const LoadingShimmer(),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
