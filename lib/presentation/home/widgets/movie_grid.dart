import 'package:flutter/material.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'movie_card.dart';

class MovieGrid extends StatelessWidget {
  final List<MovieEntity> movies;
  final bool showRemoveOption;

  const MovieGrid({
    super.key,
    required this.movies,
    this.showRemoveOption = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return Stack(
          children: [
            MovieCard(movie: movie),
            if (showRemoveOption)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    // context.read<BookmarksCubit>().removeBookmarkById(movie.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
