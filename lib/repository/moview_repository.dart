import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:moview_app/core/constants.dart';
import 'package:moview_app/models/cast_model.dart';
import 'package:moview_app/models/movie_model.dart';

class MovieRepository {
  final http.Client client;

  MovieRepository({http.Client? client}) : client = client ?? http.Client();

  /// Fetch popular movies by page
  Future<List<Movie>> fetchPopularMovies(int page) async {
    try {
      final response = await client.get(
        Uri.parse("$baseUrl/movie/popular?api_key=$apiKey&page=$page"),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List results = data['results'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        print("Failed to fetch popular movies: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching popular movies: $e");
      return [];
    }
  }

  /// Fetch movie by id
  Future<Movie?> fetchMovieById(int id) async {
    try {
      final response =
          await client.get(Uri.parse("$baseUrl/movie/$id?api_key=$apiKey"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Movie.fromJson(data);
      } else {
        print("Failed to fetch movie $id: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error fetching movie $id: $e");
      return null;
    }
  }


    /// Fetch cast for a movie by movieId
  Future<List<Cast>> fetchCast(int movieId) async {
    try {
      final response =
          await client.get(Uri.parse("$baseUrl/movie/$movieId/credits?api_key=$apiKey"));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        List castJson = data['cast'];
        return castJson.map((e) => Cast.fromJson(e)).take(10).toList();
      } else {
        print("Failed to fetch cast: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      print("Error fetching cast: $e");
      return [];
    }
  }
}
