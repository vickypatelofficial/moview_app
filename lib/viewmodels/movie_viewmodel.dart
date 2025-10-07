import 'package:flutter/material.dart';
import 'package:moview_app/models/movie_model.dart'; 
import 'package:moview_app/repository/moview_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MovieViewModel extends ChangeNotifier {
  MovieRepository repository = MovieRepository();

  List<Movie> movies = [];
  List<Movie> favorites = [];
  List<Movie> watchlist = [];
  int page = 1;
  bool isLoading = false;
  bool hasError = false; // <-- new error flag

  MovieViewModel() {
    loadMovies();
    loadSavedLists();
  }

  /// Load popular movies with error handling
  Future<void> loadMovies() async {
    if (isLoading) return;
    isLoading = true;
    hasError = false; // reset error on new request
    notifyListeners();

    try {
      final newMovies = await repository.fetchPopularMovies(page);
      movies.addAll(newMovies);
      page++;
    } catch (e) {
      print("Error fetching popular movies: $e");
      hasError = true;  
    }

    isLoading = false;
    notifyListeners();
  }

  /// Toggle favorite
  void toggleFavorite(Movie movie) {
    if (favorites.any((m) => m.id == movie.id)) {
      favorites.removeWhere((m) => m.id == movie.id);
    } else {
      favorites.add(movie);
    }
    saveList('favorites', favorites);
    notifyListeners();
  }

  /// Toggle watchlist
  void toggleWatchlist(Movie movie) {
    if (watchlist.any((m) => m.id == movie.id)) {
      watchlist.removeWhere((m) => m.id == movie.id);
    } else {
      watchlist.add(movie);
    }
    saveList('watchlist', watchlist);
    notifyListeners();
  }

  bool isFavorite(Movie movie) => favorites.any((m) => m.id == movie.id);
  bool isInWatchlist(Movie movie) => watchlist.any((m) => m.id == movie.id);

  /// Save list to SharedPreferences
  Future<void> saveList(String key, List<Movie> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = list.map((m) => m.id.toString()).toList();
      await prefs.setStringList(key, ids);
    } catch (e) {
      print("Error saving $key: $e");
    }
  }

  /// Load saved lists from SharedPreferences
  Future<void> loadSavedLists() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favIds = prefs.getStringList('favorites') ?? [];
      final watchIds = prefs.getStringList('watchlist') ?? [];

      favorites.clear();
      watchlist.clear();

      for (var id in favIds) {
        final movie = await repository.fetchMovieById(int.parse(id));
        if (movie != null) favorites.add(movie);
      }
      for (var id in watchIds) {
        final movie = await repository.fetchMovieById(int.parse(id));
        if (movie != null) watchlist.add(movie);
      }

      notifyListeners();
    } catch (e) {
      print("Error loading saved lists: $e");
    }
  }
}
