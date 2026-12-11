import 'package:astrea_animelist/features/news/domain/news_classifier.dart';
import 'package:flutter_test/flutter_test.dart';

const classifier = NewsClassifier();

void expectCategory(Map<String, NewsCategory> cases) {
  for (final MapEntry(key: headline, value: expected) in cases.entries) {
    final result = classifier.classify(headline);
    expect(result.category, expected, reason: '"$headline" -> $result');
  }
}

void main() {
  group('Titulares reales del RSS de MAL (11-dic-2026)', () {
    test('solo pasan los anuncios', () {
      expectCategory({
        "'Arcanadea' Announces Supporting Cast, Theme Songs": NewsCategory.irrelevant,
        "'Ore to Yuu-nii!' Reveals Additional Cast, Staff, Opening Theme, Main Promo": NewsCategory.irrelevant,
        "Manga 'Black Night Parade' Gets TV Anime in 2027": NewsCategory.newAnime,
        "Manga 'Tensei Majo wa Horobi wo Tsugeru' Receives TV Anime Adaptation in 2027": NewsCategory.newAnime,
        "'Yami Shibai' 18th Season Announced for Winter 2027": NewsCategory.newSeason,
        "'Futsutsuka na Akujo dewa Gozaimasu ga Part 2' Reveals Additional Cast, Opening Theme, Main Promo":
            NewsCategory.irrelevant,
        "'Nabe ni Tama wo Ukenagara' Reveals Additional Cast, Staff, Theme Songs, Main Promo": NewsCategory.irrelevant,
        "'30-sai made Doutei dato Mahoutsukai ni Nareru Rashii' Creator Begins New Manga in January 2027":
            NewsCategory.irrelevant,
        "Light Novel 'Maydare Tensei Monogatari' Receives Anime Adaptation": NewsCategory.newAnime,
        "Manga 'Ogami Tsumiki to Kinichijou.' Receives TV Anime Adaptation in 2027": NewsCategory.newAnime,
        "Manga 'Yancha Gal no Anjou-san' Gets Anime Adaptation": NewsCategory.newAnime,
        "'Shishite Ikiru SSS-kyuu Hunter' Unveils Additional Staff, Opening Theme, Third Promo": NewsCategory.irrelevant,
        "'Jirai nan desu ka? Chihara-san' Reveals Supporting Cast, Theme Songs, Main Promo": NewsCategory.irrelevant,
        "Original TV Anime 'Shirobako' Gets Live-Action Movie in Spring 2027": NewsCategory.irrelevant,
        "'Cheat Fuyo' Announces Additional Cast": NewsCategory.irrelevant,
        "Jun Maeda, Creator of 'Kanon' and 'Clannad', Dies at 51": NewsCategory.irrelevant,
        "'Spirit Circle' Reveals Additional Cast, Staff, Opening Theme, Second Promo": NewsCategory.irrelevant,
        "Light Novel 'Sekigan Sekiwan Sekkyaku no Majutsushi' Receives Anime Adaptation": NewsCategory.newAnime,
        "'Zatsuyou Fuyo Jutsushi ga Jibun no Saikyou ni Kizuku made' Reveals Additional Cast, Staff, Ending Theme, Third Promo":
            NewsCategory.irrelevant,
        "'Wanpaku! Touken Ranbu' Unveils Cast Members, First Promo": NewsCategory.irrelevant,
      });
    });
  });

  group('Formatos típicos de MAL', () {
    test('nuevas temporadas y secuelas', () {
      expectCategory({
        "'Kusuriya no Hitorigoto' 3rd Season Announced": NewsCategory.newSeason,
        "'Kaijuu 8-gou' Announces 2nd Season": NewsCategory.newSeason,
        "'Mushoku Tensei' Gets Sequel Anime": NewsCategory.newSeason,
        "'Dandadan' Season 3 Confirmed": NewsCategory.newSeason,
        "'Shingeki no Kyojin' Final Season Officially Announced": NewsCategory.newSeason,
      });
    });

    test('animes nuevos', () {
      expectCategory({
        "Smartphone Game 'Uma Musume' Gets New TV Anime": NewsCategory.newAnime,
        "Original Anime 'Hoshi no Uta' Announced for Spring 2027": NewsCategory.newAnime,
        "TV Anime of 'Kagurabachi' Announced": NewsCategory.newAnime,
        "'Chainsaw Man' Gets Anime Film": NewsCategory.newAnime,
      });
    });

    test('fechas y temporadas de estreno', () {
      expectCategory({
        "'Oshi no Ko' Season 3 Set for January 2027": NewsCategory.releaseWindow,
        "'Dr. Stone' Final Season Part 3 Delayed to 2027": NewsCategory.releaseWindow,
        "'Sousou no Frieren' 2nd Season Reveals Main Promo, January 2027 Premiere": NewsCategory.releaseWindow,
        "'Blue Box' Reveals Premiere Date": NewsCategory.releaseWindow,
      });
    });

    test('material de animes ya anunciados y otros medios se descartan', () {
      expectCategory({
        "'Spy x Family' Season 3 Reveals Additional Cast": NewsCategory.irrelevant,
        "'Tsuki ga Michibiku Isekai Douchuu' 3rd Season Gets New Promo": NewsCategory.irrelevant,
        "'Chainsaw Man' Gets New Anime Promo": NewsCategory.irrelevant,
        "'Blue Lock' Gets Live-Action Film": NewsCategory.irrelevant,
        "Game 'Persona 6' Set for Spring 2027 Release": NewsCategory.irrelevant,
        "'One Piece' Announces Anime Expo Panel": NewsCategory.irrelevant,
        "'Oshi no Ko' Gets Stage Play in 2027": NewsCategory.irrelevant,
        "'Re:Zero 4th Season' Reveals Additional Cast": NewsCategory.irrelevant,
      });
    });
  });

  group('extractTitles', () {
    test('extrae títulos entre comillas sin cortar apóstrofes internos', () {
      expect(
        NewsClassifier.extractTitles("Jun Maeda, Creator of 'Kanon' and 'Clannad', Dies at 51"),
        ['Kanon', 'Clannad'],
      );
      expect(
        NewsClassifier.extractTitles("'Hell's Paradise' 2nd Season Reveals Additional Cast"),
        ["Hell's Paradise"],
      );
      expect(
        NewsClassifier.extractTitles("'Jirai nan desu ka? Chihara-san' Reveals Supporting Cast"),
        ['Jirai nan desu ka? Chihara-san'],
      );
    });

    test('la clasificación incluye el título para buscarlo en MAL', () {
      final result = classifier.classify("Manga 'Black Night Parade' Gets TV Anime in 2027");
      expect(result.titles, ['Black Night Parade']);
      expect(result.isRelevant, isTrue);
    });
  });
}
