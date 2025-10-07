import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:moview_app/core/constants.dart';
import 'dart:convert';
import 'package:moview_app/models/cast_model.dart';
import 'package:moview_app/repository/moview_repository.dart';

class MovieDetailViewModel extends ChangeNotifier {
  List<Cast> castList = [];
  bool isLoading = false;

  MovieRepository repository = MovieRepository();
  Future<void> fetchCast(int movieId) async {
    isLoading = true;
    notifyListeners();

    final cast = await repository.fetchCast(movieId);
    castList = cast;

    isLoading = false;
    notifyListeners();
  }
}
