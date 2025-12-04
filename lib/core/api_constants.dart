import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String baseUrl = dotenv.env['TMDB_BASE_URL'] ?? '';
  static String apiKey = dotenv.env['TMDB_API_KEY'] ?? '';
  static String imageBaseUrl = dotenv.env['TMDB_IMAGE_BASE_URL'] ?? '';
  static String imageOriginalUrl = dotenv.env['TMDB_IMAGE_ORIGINAL_URL'] ?? '';
  static String tmdbToken = dotenv.env['TMDB_TOKEN'] ?? '';

}
