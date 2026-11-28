import 'dart:convert';

class Media {
  final int id;
  final String name;
  final String overview;
  final String? poster;
  final String? backdrop;
  final String year;
  final double rating;
  final bool isSeries;
  final List<int> genres;

  const Media({
    required this.id,
    required this.name,
    required this.overview,
    required this.poster,
    required this.backdrop,
    required this.year,
    required this.rating,
    required this.isSeries,
    required this.genres,
  });

  String get key => '${isSeries ? 'tv' : 'movie'}$id';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'overview': overview,
        'poster': poster,
        'backdrop': backdrop,
        'year': year,
        'rating': rating,
        'isSeries': isSeries,
        'genres': genres,
      };

  factory Media.fromJson(Map<String, dynamic> j) => Media(
        id: (j['id'] as num).toInt(),
        name: (j['name'] ?? '') as String,
        overview: (j['overview'] ?? '') as String,
        poster: j['poster'] as String?,
        backdrop: j['backdrop'] as String?,
        year: (j['year'] ?? '') as String,
        rating: ((j['rating'] ?? 0) as num).toDouble(),
        isSeries: (j['isSeries'] ?? false) as bool,
        genres: ((j['genres'] ?? <dynamic>[]) as List)
            .map((e) => (e as num).toInt())
            .toList(),
      );

  static String encodeList(List<Media> l) =>
      jsonEncode(l.map((e) => e.toJson()).toList());

  static List<Media> decodeList(String s) {
    final raw = jsonDecode(s) as List;
    return raw
        .map((e) => Media.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}

class Episode {
  final int number;
  final String name;
  final String overview;
  final String? still;
  final int runtime;
  const Episode(
      {required this.number,
      required this.name,
      required this.overview,
      required this.still,
      required this.runtime});
}

class Detail {
  final Media title;
  final int runtime;
  final int seasons;
  final List<String> genreNames;
  final String? trailerKey;
  final List<Media> similar;
  const Detail(
      {required this.title,
      required this.runtime,
      required this.seasons,
      required this.genreNames,
      required this.trailerKey,
      required this.similar});
}

class Genre {
  final int id;
  final String ar;
  final String en;
  const Genre(this.id, this.ar, this.en);
}

const movieGenres = <Genre>[
  Genre(28, 'أكشن', 'Action'),
  Genre(12, 'مغامرات', 'Adventure'),
  Genre(16, 'أنمي وكرتون', 'Animation'),
  Genre(35, 'كوميدي', 'Comedy'),
  Genre(80, 'جريمة', 'Crime'),
  Genre(18, 'دراما', 'Drama'),
  Genre(14, 'فانتازيا', 'Fantasy'),
  Genre(27, 'رعب', 'Horror'),
  Genre(10749, 'رومانسي', 'Romance'),
  Genre(878, 'خيال علمي', 'Sci-Fi'),
  Genre(53, 'إثارة', 'Thriller'),
];

const tvGenres = <Genre>[
  Genre(10759, 'أكشن ومغامرة', 'Action & Adventure'),
  Genre(16, 'أنمي وكرتون', 'Animation'),
  Genre(35, 'كوميدي', 'Comedy'),
  Genre(80, 'جريمة', 'Crime'),
  Genre(18, 'دراما', 'Drama'),
  Genre(10765, 'خيال علمي وفانتازيا', 'Sci-Fi & Fantasy'),
  Genre(9648, 'غموض', 'Mystery'),
  Genre(10751, 'عائلي', 'Family'),
];

String genreName(int id, bool ar) {
  for (final g in [...movieGenres, ...tvGenres]) {
    if (g.id == id) return ar ? g.ar : g.en;
  }
  return '';
}
