import 'package:astrea_animelist/app/theme.dart';
import 'package:astrea_animelist/core/mal/mal_models.dart';
import 'package:astrea_animelist/features/seasons/presentation/season_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers.dart';

void main() {
  // Pantallas angostas y texto agrandado en accesibilidad: donde aparecen los
  // desbordes. 360 dp es el ancho de muchos Android.
  for (final (width, textScale) in [(360.0, 1.0), (360.0, 1.3), (320.0, 1.15)]) {
    testWidgets('el selector no se desborda en $width dp con texto ×$textScale', (tester) async {
      expect(await loadRealFonts(tester), isTrue, reason: 'sin Roboto la prueba no mide como el teléfono');
      setPhoneSize(tester, width: width, textScale: textScale);

      AnimeSeason? picked;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: FilledButton(
                  onPressed: () async => picked = await showSeasonPicker(
                    context,
                    initial: const AnimeSeason(2026, Season.fall),
                    now: DateTime(2026, 12, 11),
                  ),
                  child: const Text('abrir'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();

      // La temporada con el nombre más largo y un año distinto al actual.
      await tester.tap(find.widgetWithText(AccentChoiceChip, 'Primavera'));
      await tester.pump();
      await tester.scrollUntilVisible(find.text('2019'), 48, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('2019'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await tester.tap(find.textContaining('Primavera 2019'));
      await tester.pumpAndSettle();
      expect(picked, const AnimeSeason(2019, Season.spring));
    });
  }
}
