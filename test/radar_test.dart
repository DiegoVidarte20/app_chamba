import 'package:app_chamba/core/domain/contact_guard.dart';
import 'package:app_chamba/core/domain/pricing.dart';
import 'package:app_chamba/features/jobs/domain/job.dart';
import 'package:app_chamba/features/radar/data/fake_radar_repository.dart';
import 'package:app_chamba/features/radar/domain/radar_repository.dart';
import 'package:app_chamba/features/radar/presentation/fixed_price_screen.dart';
import 'package:app_chamba/features/radar/presentation/quote_screen.dart';
import 'package:app_chamba/features/radar/presentation/radar_screen.dart';
import 'package:app_chamba/features/radar/presentation/widgets/request_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Otro técnico siempre llega primero.
class _TakenRadarRepository extends FakeRadarRepository {
  _TakenRadarRepository() : super(() => DateTime(2026, 12, 28, 10));

  @override
  Future<Job> accept(String requestId) async {
    throw const RadarException('Otro técnico lo aceptó primero');
  }
}

void main() {
  testWidgets('El radar muestra números, solicitudes y filtros', (
    tester,
  ) async {
    // Alta, para que entren las 4 tarjetas.
    await startApp(tester, size: const Size(390, 1200));
    await login(tester);
    expect(find.byType(RadarScreen), findsOneWidget);
    expect(find.text('S/ 1 190'), findsOneWidget);
    expect(find.text('vie 1'), findsOneWidget);
    expect(find.byType(RequestCard), findsNWidgets(4));

    await tapText(tester, 'Edificios');
    expect(find.byType(RequestCard), findsOneWidget);
    await tapText(tester, 'Programadas');
    expect(find.byType(RequestCard), findsNWidgets(3));
  });

  testWidgets('Desconectado no muestra solicitudes', (tester) async {
    await startApp(tester);
    await login(tester);
    await tester.tap(find.byKey(const Key('radar_online')));
    await tester.pumpAndSettle();
    expect(find.byType(RequestCard), findsNothing);
    await tapText(tester, 'Conectarme');
    expect(find.byType(RequestCard), findsWidgets);
    // El aviso al servidor simulado termina después de la animación.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Cotizar, ver la oferta y actualizarla', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Fuga de agua · Baño');
    expect(find.byType(QuoteScreen), findsOneWidget);
    expect(find.text('S/ 129.47'), findsOneWidget);

    await tapText(tester, '¿PVC o cobre?');
    expect(find.text('✓ ¿PVC o cobre?'), findsOneWidget);

    await tapText(tester, '120');
    await tester.ensureVisible(find.byTooltip('Subir precio'));
    await tester.tap(find.byTooltip('Subir precio'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Enviar oferta · S/ 125');

    expect(find.byType(QuoteScreen), findsNothing);
    expect(find.text('✓ Ofertaste S/ 125'), findsOneWidget);

    await tapText(tester, 'Fuga de agua · Baño');
    expect(find.text('Actualizar oferta · S/ 125'), findsOneWidget);
  });

  testWidgets('Se puede escribir otro monto', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Fuga de agua · Baño');
    await tapText(tester, 'S/ 110');
    await tester.enterText(find.byKey(const Key('quote_amount')), '10');
    await tester.pump();
    expect(isEnabled(tester, 'Listo'), isFalse);
    await tester.enterText(find.byKey(const Key('quote_amount')), '480');
    await tester.pump();
    await tapText(tester, 'Listo');
    expect(find.text('Enviar oferta · S/ 480'), findsOneWidget);
  });

  testWidgets('No deja pasar teléfonos en la nota', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Fuga de agua · Baño');
    await tester.enterText(find.byType(TextField), 'Llámame al 912 345 678');
    await tester.pump();
    expect(find.text(contactWarning), findsOneWidget);
    expect(isEnabled(tester, 'Enviar oferta · S/ 110'), isFalse);
  });

  testWidgets('Aceptar un precio fijo lo saca del radar', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Mantenimiento de terma');
    expect(find.byType(FixedPriceScreen), findsOneWidget);
    expect(find.text('Miércoles 30 · mañana (8–12)'), findsOneWidget);
    await tapText(tester, 'Aceptar por S/ 52');
    expect(find.byType(FixedPriceScreen), findsNothing);
    expect(find.text('Mantenimiento de terma'), findsNothing);
    expect(find.text('Todas · 3'), findsOneWidget);
  });

  testWidgets('Si otro lo aceptó primero, avisa', (tester) async {
    await startApp(tester, radar: _TakenRadarRepository());
    await login(tester);
    await tapText(tester, 'Mantenimiento de terma');
    await tapText(tester, 'Aceptar por S/ 52');
    expect(find.byType(FixedPriceScreen), findsOneWidget);
    expect(find.text('Otro técnico lo aceptó primero'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Fuga de agua · Baño');
    expect(find.byType(QuoteScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Lo que ve el cliente depende del nivel', () {
    expect(clientPriceFor(11000, TechnicianLevel.base), 13596);
    expect(clientPriceFor(11000, TechnicianLevel.pro), 12947);
    expect(clientPriceFor(11000, TechnicianLevel.elite), 12298);
  });
}
