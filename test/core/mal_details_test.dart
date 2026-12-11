import 'package:astrea_animelist/core/mal/mal_labels.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  group('MalAnimeDetails', () {
    test('lee la ficha completa y limpia la firma de la sinopsis', () {
      final details = MalAnimeDetails.fromJson(
        detailsJson(52991, title: 'Sousou no Frieren', related: const [(1, 'Precuela', 'prequel')]),
      );

      expect(details.anime.title, 'Sousou no Frieren');
      expect(details.synopsis, 'Tras derrotar al Rey Demonio, la maga elfa Frieren recorre el mundo.');
      expect(details.genres, ['Adventure', 'Drama', 'Fantasy']);
      expect(details.studios, ['Madhouse']);
      expect(details.japaneseTitle, '葬送のフリーレン');
      expect(details.episodeDuration, const Duration(minutes: 24, seconds: 35));
      expect(details.broadcast?.weekday, DateTime.friday);
      expect(details.members, 1234567);
      expect(details.related.single.relationType, 'prequel');
    });

    test('tolera una ficha sin campos opcionales', () {
      final details = MalAnimeDetails.fromJson({'id': 1, 'title': 'Mínimo'});
      expect(details.synopsis, isNull);
      expect(details.genres, isEmpty);
      expect(details.broadcast, isNull);
      expect(details.episodeDuration, isNull);
    });
  });

  group('Broadcast.toLocal', () {
    const chile = Duration(hours: -3);

    test('pasa la hora de Japón a la del teléfono', () {
      expect(const Broadcast(weekday: DateTime.friday, time: '23:00').toLocal(chile), (
        weekday: DateTime.friday,
        time: '11:00',
      ));
    });

    test('puede caer el día anterior', () {
      expect(const Broadcast(weekday: DateTime.sunday, time: '01:30').toLocal(chile), (
        weekday: DateTime.saturday,
        time: '13:30',
      ));
      expect(const Broadcast(weekday: DateTime.monday, time: '00:00').toLocal(chile), (
        weekday: DateTime.sunday,
        time: '12:00',
      ));
    });

    test('sin hora conserva el día de Japón', () {
      expect(const Broadcast(weekday: DateTime.monday).toLocal(chile), (weekday: DateTime.monday, time: null));
    });
  });

  test('fechas incompletas de MAL', () {
    expect(formatMalDate('2027-04-10'), '10 abr 2027');
    expect(formatMalDate('2027-04'), 'abr 2027');
    expect(formatMalDate('2027'), '2027');
  });

  test('etiquetas en español', () {
    expect(genreLabel('Slice of Life'), 'Recuentos de la vida');
    expect(genreLabel('Género nuevo'), 'Género nuevo');
    expect(sourceLabel('light_novel'), 'Novela ligera');
    expect(mediaTypeLabel('movie'), 'Película');
    expect(formatThousands(1234567), '1.234.567');
    expect(formatThousands(999), '999');
  });
}
