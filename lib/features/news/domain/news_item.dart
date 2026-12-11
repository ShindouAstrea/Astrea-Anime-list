import 'news_classifier.dart';

/// Una noticia del RSS de MAL.
class NewsItem {
  const NewsItem({
    required this.id,
    required this.title,
    required this.summary,
    required this.link,
    this.thumbnail,
    this.publishedAt,
  });

  /// ID de la noticia en MAL (p. ej. "75043889"). Sirve para recordar qué
  /// noticias ya se vieron.
  final String id;
  final String title;

  /// Resumen corto (el RSS trae el texto truncado).
  final String summary;
  final Uri link;
  final Uri? thumbnail;
  final DateTime? publishedAt;
}

/// Noticia junto con su clasificación.
typedef ClassifiedNews = ({NewsItem item, NewsClassification classification});
