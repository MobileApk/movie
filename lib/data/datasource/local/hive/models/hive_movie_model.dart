// lib/data/datasources/local/hive/models/hive_movie_model.dart
import 'package:hive/hive.dart';
import 'package:movie/core/hive_constants.dart';

part 'hive_movie_model.g.dart';

@HiveType(typeId: HiveConstants.movieTypeId)
class HiveMovieModel {
  @HiveField(0)
  final int id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String overview;
  
  @HiveField(3)
  final String? posterPath;
  
  @HiveField(4)
  final String? backdropPath;
  
  @HiveField(5)
  final String? releaseDate;
  
  @HiveField(6)
  final double voteAverage;
  
  @HiveField(7)
  final int voteCount;
  
  @HiveField(8)
  final List<int>? genreIds;
  
  @HiveField(9)
  final DateTime cachedAt;
  
  @HiveField(10)
  final String cacheKey;
  
  @HiveField(11)
  final String cacheType;
  
  @HiveField(12)
  final int page;

  HiveMovieModel({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    required this.voteAverage,
    required this.voteCount,
    this.genreIds,
    required this.cacheKey,
    required this.cacheType,
    this.page = 1,
    DateTime? cachedAt,
  }) : cachedAt = cachedAt ?? DateTime.now();
}