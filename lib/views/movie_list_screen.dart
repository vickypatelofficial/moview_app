import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:moview_app/viewmodels/movie_viewmodel.dart';
import 'package:moview_app/core/constants.dart';
import 'movie_detail_screen.dart';

class MovieListScreen extends StatelessWidget {
  const MovieListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Movie App", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        elevation: 4,
      ),
      backgroundColor: Colors.grey[100],
      body: Consumer<MovieViewModel>(
        builder: (context, viewModel, _) {
          return Stack(
            children: [
              // Movie List
              NotificationListener<ScrollNotification>(
                onNotification: (scrollInfo) {
                  if (scrollInfo.metrics.pixels ==
                      scrollInfo.metrics.maxScrollExtent) {
                    viewModel.loadMovies();
                  }
                  return false;
                },
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    if (viewModel.favorites.isNotEmpty)
                      _buildHorizontalList("Favorites", viewModel.favorites),
                    ...List.generate(viewModel.movies.length, (index) {
                      if (index == 10 && viewModel.watchlist.isNotEmpty) {
                        return Column(
                          children: [
                            _buildHorizontalList(
                                "Watchlist", viewModel.watchlist),
                            CustomMoviewCard(
                                context: context,
                                movie: viewModel.movies[index]),
                          ],
                        );
                      }
                      return CustomMoviewCard(
                          context: context, movie: viewModel.movies[index]);
                    }),
                  ],
                ),
              ),

              // Loading /  Retry Overlay
              if (viewModel.isLoading ||
                  viewModel.hasError ||
                  viewModel.movies.isEmpty)
                Center(
                  child: viewModel.isLoading
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Failed to load movies",
                              style: TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: () => viewModel.loadMovies(),
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHorizontalList(String title, List movies) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            itemBuilder: (context, index) {
              final movie = movies[index];
              return Padding(
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: "$imageUrl${movie.posterPath}",
                    width: 100,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: Colors.grey[300]),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error, color: Colors.red),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CustomMoviewCard extends StatelessWidget {
  final BuildContext context;
  final dynamic movie;
  const CustomMoviewCard({required this.context, this.movie});

  @override
  Widget build(context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: "$imageUrl${movie.posterPath}",
              width: 60,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.grey[300]),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.error, color: Colors.red),
            ),
          ),
          title: Text(movie.title),
          subtitle: Text("${movie.rating.toStringAsFixed(1)}"),
        ),
      ),
    );
  }
}
