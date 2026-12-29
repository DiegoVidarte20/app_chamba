import 'package:app_chamba/core/domain/job_slot.dart';
import 'package:app_chamba/core/domain/pricing.dart';
import 'package:app_chamba/core/domain/trade.dart';
import 'package:app_chamba/features/jobs/domain/job.dart';
import 'package:app_chamba/features/jobs/presentation/job_chat_screen.dart';
import 'package:app_chamba/features/jobs/presentation/job_screen.dart';
import 'package:app_chamba/features/jobs/presentation/widgets/job_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _openJobs(WidgetTester tester) async {
  await login(tester);
  await tapText(tester, 'Mis trabajos');
}

Future<void> _addPhoto(WidgetTester tester, String button) async {
  await tapText(tester, button);
  await tapText(tester, 'Tomar foto');
}

void main() {
  testWidgets('Agrupa los trabajos y suma las ofertas enviadas', (
    tester,
  ) async {
    await startApp(tester, size: const Size(390, 1100));
    await login(tester);
    await tapText(tester, 'Fuga de agua · Baño');
    await tapText(tester, 'Enviar oferta · S/ 110');
    await tapText(tester, 'Mis trabajos');

    expect(find.text('En curso · 3'), findsOneWidget);
    expect(find.text('HOY'), findsOneWidget);
    expect(find.text('ESTA SEMANA'), findsOneWidget);
    expect(find.text('ESPERANDO RESPUESTA'), findsOneWidget);
    expect(find.byType(JobCard), findsNWidgets(2));
    expect(find.byType(OfferCard), findsOneWidget);

    await tapText(tester, 'Terminados');
    expect(find.text('Aún no terminas trabajos'), findsOneWidget);
  });

  testWidgets('Del camino al trabajo terminado', (tester) async {
    await startApp(tester);
    await _openJobs(tester);
    await tapText(tester, 'Bomba de agua · cuarto de máquinas');
    expect(find.byType(JobScreen), findsOneWidget);

    await tapText(tester, 'Voy en camino');
    await tapText(tester, 'Ya llegué');

    expect(isEnabled(tester, 'Empezar trabajo'), isFalse);
    await tester.enterText(find.byType(TextField), '4821');
    await tester.pump();
    expect(isEnabled(tester, 'Empezar trabajo'), isFalse);
    await _addPhoto(tester, 'Antes');
    await tapText(tester, 'Empezar trabajo');

    expect(isEnabled(tester, 'Terminar trabajo'), isFalse);
    await _addPhoto(tester, 'Después');
    await tapText(tester, 'Terminar trabajo');
    expect(find.textContaining('Tú cobras el viernes'), findsOneWidget);

    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Terminados');
    expect(find.byType(JobCard), findsOneWidget);
  });

  testWidgets('La ampliación bloquea terminar hasta que aprueben', (
    tester,
  ) async {
    await startApp(tester);
    await _openJobs(tester);
    await tapText(tester, 'Mantenimiento de terma');
    // S/ 52 más la ampliación ya aprobada de S/ 40.
    expect(find.text('S/ 92'), findsOneWidget);
    await _addPhoto(tester, 'Después');
    expect(isEnabled(tester, 'Terminar trabajo'), isTrue);

    await tapText(tester, 'Ampliar presupuesto');
    await tester.enterText(
      find.byKey(const Key('extra_concept')),
      'Cambio de llave de paso interna',
    );
    await tester.enterText(find.byKey(const Key('extra_amount')), '50');
    await tester.pump();
    expect(find.text('S/ 58.85'), findsOneWidget);
    await tapText(tester, 'Enviar al cliente para aprobar');
    expect(find.text('AMPLIACIÓN ENVIADA'), findsOneWidget);
    expect(isEnabled(tester, 'Terminar trabajo'), isFalse);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('AMPLIACIÓN APROBADA'), findsNWidgets(2));
    expect(find.text('S/ 142'), findsOneWidget);
    expect(isEnabled(tester, 'Terminar trabajo'), isTrue);
  });

  testWidgets('El chat envía mensajes y respuestas rápidas', (tester) async {
    await startApp(tester);
    await _openJobs(tester);
    await tapText(tester, 'Bomba de agua · cuarto de máquinas');
    await tapText(tester, 'Chat');
    expect(find.byType(JobChatScreen), findsOneWidget);
    await tapText(tester, 'Llego en 10 minutos');
    expect(find.text('Llego en 10 minutos'), findsNWidgets(2));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Un precio fijo aceptado aparece en Mis trabajos', (
    tester,
  ) async {
    await startApp(tester, size: const Size(390, 1100));
    await login(tester);
    await tapText(tester, 'Mantenimiento de terma');
    await tapText(tester, 'Aceptar por S/ 52');
    await tapText(tester, 'Mis trabajos');
    expect(find.text('En curso · 3'), findsOneWidget);
    expect(find.textContaining('Rosa Quintana'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await _openJobs(tester);
    await tapText(tester, 'Mantenimiento de terma');
    await tapText(tester, 'Ampliar presupuesto');
    expect(find.text('Cancelar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('El grupo depende del día', () {
    final monday = DateTime(2026, 12, 28, 10);
    Job on(int days) => Job(
      id: '$days',
      trade: Trade.pintura,
      title: '',
      client: '',
      address: '',
      labor: 0,
      level: TechnicianLevel.base,
      slot: JobSlot(DateTime(2026, 12, 28 + days), TimeBlock.morning),
    );
    expect(JobGroup.of(on(0), monday), JobGroup.today);
    expect(JobGroup.of(on(6), monday), JobGroup.thisWeek);
    expect(JobGroup.of(on(7), monday), JobGroup.later);
    expect(
      JobGroup.of(on(7).copyWith(stage: JobStage.working), monday),
      JobGroup.today,
    );
  });
}
