// Revisa cómo clasifica el filtro las noticias actuales del RSS de MAL.
//
//   dart run tool/check_news_feed.dart
//
// Útil para detectar titulares nuevos que el filtro clasifica mal y agregarlos
// como caso a test/features/news/news_classifier_test.dart.
// ignore_for_file: avoid_print
import 'package:astrea_animelist/features/news/data/mal_news_feed.dart';
import 'package:astrea_animelist/features/news/domain/news_classifier.dart';

Future<void> main() async {
  final feed = MalNewsFeed();
  const classifier = NewsClassifier();
  try {
    final items = await feed.fetch();
    for (final item in items) {
      final result = classifier.classify(item.title);
      final mark = result.isRelevant ? '✔' : ' ';
      final category = result.category.label.padRight(16);
      print('$mark $category ${item.title}${result.rule == null ? '' : '  [${result.rule}]'}');
    }
    final relevant = items.where((i) => classifier.classify(i.title).isRelevant).length;
    print('\n$relevant de ${items.length} noticias pasan el filtro.');
  } finally {
    feed.close();
  }
}
