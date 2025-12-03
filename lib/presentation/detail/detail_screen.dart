import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:movie/core/api_constants.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/presentation/detail/cubit/movie_details_cubit.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class MovieDetailsScreen extends StatefulWidget {
  final MovieEntity? data;
  final int? movieId;

  const MovieDetailsScreen({super.key, this.data, this.movieId});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late final MovieDetailsCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<MovieDetailsCubit>();

    if (widget.data != null) {
      _cubit.updateMovie(widget.data!);
    } else if (widget.movieId != null) {
      _cubit.getMovieById(widget.movieId!);
    }
  }

  void _shareMovie(MovieEntity movie) {
    Share.share(
      'Check out ${movie.title}! moviesapp://movie/${movie.id}',
      subject: movie.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
        builder: (context, state) {
          final movie = _cubit.movie;

          if (state is MovieDetailsLoading && movie == null) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF8700)),
            );
          }

          if (state is MovieDetailsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8700),
                    ),
                    child: const Text(
                      'Go Back',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          if (movie != null &&
              (state is MovieDetailsLoaded || widget.data != null)) {
            final imageUrl =
                movie.backdropPath != null && movie.backdropPath!.isNotEmpty
                ? '${ApiConstants.imageOriginalUrl}${movie.backdropPath}'
                : '';

            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 300,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imageUrl.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) =>
                                Container(color: Colors.grey.shade800),
                            errorWidget: (_, __, ___) => Container(
                              color: Colors.grey.shade800,
                              child: const Icon(
                                Icons.error,
                                color: Colors.white,
                              ),
                            ),
                          )
                        else
                          Container(
                            color: Colors.grey.shade800,
                            child: const Center(
                              child: Icon(
                                Icons.movie,
                                size: 100,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.7),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    if (movie.id != null)
                      IconButton(
                        icon: Icon(
                          _cubit.isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: _cubit.isBookmarked
                              ? const Color(0xFFFF8700)
                              : Colors.white,
                        ),
                        onPressed: () {},
                      ),
                    IconButton(
                      icon: const Icon(Icons.share, color: Colors.white),
                      onPressed: () => _shareMovie(movie),
                    ),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          movie.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF8700),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.star,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    movie.voteAverage?.toStringAsFixed(1) ??
                                        'N/A',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${movie.voteCount ?? 0} votes',
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                            const SizedBox(width: 12),
                            if (movie.releaseDate != null &&
                                movie.releaseDate!.isNotEmpty)
                              Text(
                                DateFormat(
                                  'MMM yyyy',
                                ).format(DateTime.parse(movie.releaseDate!)),
                                style: TextStyle(color: Colors.grey.shade400),
                              ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Overview',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          movie.overview,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade300,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No movie data available'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF8700),
                  ),
                  child: const Text(
                    'Go Back',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
