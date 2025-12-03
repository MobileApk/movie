import 'package:flutter/material.dart';
import 'package:movie/domain/entities/movie_entity.dart';
import 'package:movie/presentation/home/widgets/movie_card.dart';

class MovieList extends StatelessWidget {
  final List<MovieEntity> movies;

  const MovieList({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: movies.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: MovieCard(movie: movies[index]),
          );
        },
      ),
    );
  }
}
