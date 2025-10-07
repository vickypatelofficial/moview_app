import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:moview_app/models/movie_model.dart';
import 'package:moview_app/viewmodels/movie_detail_viewmodel.dart';
import 'package:moview_app/viewmodels/movie_viewmodel.dart';
import 'package:moview_app/core/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;
  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    final detailProvider = Provider.of<MovieDetailViewModel>(context);

    if (detailProvider.castList.isEmpty) {
      detailProvider.fetchCast(movie.id);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FullScreenMoviePoster(movie: movie),
                  ),
                );
              },
              child: Hero(
                tag: 'movie_${movie.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: "$imageUrl${movie.posterPath}",
                    width: double.infinity,
                    height: 400,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text("Rating: ${movie.rating}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text(movie.overview),
            const SizedBox(height: 20),
           Row(
  children: [
    Expanded(
      child: Consumer<MovieViewModel>(
        builder: (_, movieVM, __) {
          return Container(
            height: 50, // constant height
            child: ElevatedButton.icon(
              onPressed: () => movieVM.toggleFavorite(movie),
              icon: Icon(
                movieVM.isFavorite(movie)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: Colors.white,
              ),
              label: Text(
                movieVM.isFavorite(movie)
                    ? "Remove Favorite"
                    : "Add Favorite",
                style: const TextStyle(fontSize: 16,color: Colors.white),
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: movieVM.isFavorite(movie)
                    ? Colors.red
                    : Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          );
        },
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Consumer<MovieViewModel>(
        builder: (_, movieVM, __) {
          return Container(
            height: 50, // constant height
            child: ElevatedButton.icon(
              onPressed: () => movieVM.toggleWatchlist(movie),
              icon: Icon(
                movieVM.isInWatchlist(movie)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
                color: Colors.white,
              ),
              label: Text(
                movieVM.isInWatchlist(movie)
                    ? "Remove Watchlist"
                    : "Add Watchlist",
                style: const TextStyle(fontSize: 16,color: Colors.white),
                overflow: TextOverflow.visible,
                textAlign: TextAlign.center,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: movieVM.isInWatchlist(movie)
                    ? Colors.orange
                    : Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          );
        },
      ),
    ),
  ],
)
,
            const SizedBox(height: 20),
            const Text("Cast:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            detailProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: detailProvider.castList.length,
                      itemBuilder: (_, i) {
                        final cast = detailProvider.castList[i];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FullScreenCastImage(cast: cast),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 10),
                            width: 100,
                            child: Column(
                              children: [
                                Hero(
                                  tag: 'cast_${cast.name}',
                                  child: ClipOval(
                                    child: CachedNetworkImage(
                                      imageUrl: "$imageUrl${cast.profilePath}",
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  cast.name,
                                  maxLines: 2,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class FullScreenMoviePoster extends StatelessWidget {
  final Movie movie;
  const FullScreenMoviePoster({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Center(
          child: Hero(
            tag: 'movie_${movie.id}',
            child: CachedNetworkImage(
              imageUrl: "$imageUrl${movie.posterPath}",
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class FullScreenCastImage extends StatelessWidget {
  final dynamic cast;
  const FullScreenCastImage({super.key, required this.cast});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: Center(
          child: Hero(
            tag: 'cast_${cast.name}',
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: "$imageUrl${cast.profilePath}",
                fit: BoxFit.cover,
                width: 300,
                height: 300,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
