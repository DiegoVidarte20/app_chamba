import 'package:app_chamba/core/domain/trade.dart';
import 'package:app_chamba/features/auth/presentation/login_phone_screen.dart';
import 'package:app_chamba/features/registration/domain/district.dart';
import 'package:app_chamba/features/registration/presentation/registration_data_screen.dart';
import 'package:app_chamba/features/registration/presentation/registration_exam_screen.dart';
import 'package:app_chamba/features/registration/presentation/registration_identity_screen.dart';
import 'package:app_chamba/features/registration/presentation/registration_review_screen.dart';
import 'package:app_chamba/features/registration/presentation/registration_sunat_screen.dart';
import 'package:app_chamba/features/registration/presentation/registration_trade_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(Key(key)), text);
  await tester.pump();
}

Future<void> _start(WidgetTester tester) async {
  await tester.enterText(find.byKey(phoneField), '912345678');
  await tester.pump();
  await tapText(tester, registerLabel);
  await tester.enterText(find.byType(TextField), '1234');
  await tester.pump();
  await tapText(tester, 'Continuar');
}

Future<void> _fillData(WidgetTester tester) async {
  await _type(tester, 'register_name', 'Pablo Huamán');
  await _type(tester, 'register_dni', '47120933');
  await tapText(tester, 'Elige tu distrito');
  await tapText(tester, 'Breña');
  await tapText(tester, 'Acepto las reglas de CHAMBA');
}

Future<void> _addPhoto(WidgetTester tester, String button) async {
  await tapText(tester, button);
  await tapText(tester, 'Tomar foto');
}

Future<void> _fillIdentity(WidgetTester tester) async {
  await _addPhoto(tester, 'Subir frente');
  await _addPhoto(tester, 'Subir reverso');
  await tapText(tester, 'Tomar selfie');
  await tapText(tester, 'Subir PDF');
}

Future<void> _tapSlot(WidgetTester tester, int number) async {
  final slot = find.byKey(Key('photo_slot_$number'));
  await tester.ensureVisible(slot);
  await tester.pumpAndSettle();
  await tester.tap(slot);
  await tester.pumpAndSettle();
}

Future<void> _fillTrade(WidgetTester tester) async {
  await tapText(tester, 'Pintura');
  // Dos de la galería a la vez y la tercera con la cámara.
  await _tapSlot(tester, 1);
  await tapText(tester, 'Elegir de la galería');
  expect(isEnabled(tester, 'Continuar'), isFalse);
  await _tapSlot(tester, 3);
  await tapText(tester, 'Tomar foto');
}

Future<void> _goToExam(WidgetTester tester) async {
  await _start(tester);
  await _fillData(tester);
  await tapText(tester, 'Continuar');
  await _fillIdentity(tester);
  await tapText(tester, 'Continuar');
  await _fillTrade(tester);
  await tapText(tester, 'Continuar');
}

void main() {
  testWidgets('Sin celular no deja registrarse', (tester) async {
    await startApp(tester);
    await tapText(tester, registerLabel);
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
    expect(find.text('Escribe tu celular para registrarte'), findsOneWidget);
  });

  testWidgets('Registro completo con RUC', (tester) async {
    await startApp(tester);
    await _start(tester);
    expect(find.byType(RegistrationDataScreen), findsOneWidget);
    expect(find.text('+51 912 345 678'), findsOneWidget);
    expect(isEnabled(tester, 'Continuar'), isFalse);
    await _fillData(tester);
    await tapText(tester, 'Continuar');

    expect(find.byType(RegistrationIdentityScreen), findsOneWidget);
    expect(isEnabled(tester, 'Continuar'), isFalse);
    await _fillIdentity(tester);
    expect(find.text('✓ CARGADO'), findsNWidgets(3));
    await tapText(tester, 'Continuar');

    expect(find.byType(RegistrationTradeScreen), findsOneWidget);
    await _fillTrade(tester);
    expect(find.text('★ Pintura · Principal'), findsOneWidget);
    await tapText(tester, 'Continuar');

    expect(find.byType(RegistrationExamScreen), findsOneWidget);
    await tapText(tester, 'Cortar la llave general de luz');
    await tapText(tester, 'Acepto si es poco');
    expect(isEnabled(tester, 'Responde las 3 para seguir'), isFalse);
    await tapText(tester, 'Al estar en la puerta del domicilio');

    // Con una mala no avanza.
    await tapText(tester, 'Continuar');
    expect(find.byType(RegistrationExamScreen), findsOneWidget);
    expect(find.textContaining('Revisa las respuestas'), findsOneWidget);
    await tapText(tester, 'Lo registro como ampliación en la app');
    await tapText(tester, 'Continuar');

    expect(find.byType(RegistrationSunatScreen), findsOneWidget);
    await _type(tester, 'register_ruc', '10999999991');
    expect(find.textContaining('Debe ser 10, tu DNI'), findsOneWidget);
    await _type(tester, 'register_ruc', '10471209331');
    await _type(tester, 'register_sol_user', 'CHAMBA01');
    await _type(tester, 'register_sol_password', 'secreta1');
    expect(isEnabled(tester, 'Enviar a revisión'), isFalse);
    await tapText(
      tester,
      'Firmo el mandato de gestión tributaria (lo puedo revocar)',
    );
    await tapText(tester, 'Enviar a revisión');

    expect(find.byType(RegistrationReviewScreen), findsOneWidget);
    expect(find.text('Revisando'), findsNWidgets(2));
    await tapText(tester, 'Volver al inicio');
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
  });

  testWidgets('Sin RUC basta con autorizar la inscripción', (tester) async {
    await startApp(tester);
    await _goToExam(tester);
    await tapText(tester, 'Cortar la llave general de luz');
    await tapText(tester, 'Lo registro como ampliación en la app');
    await tapText(tester, 'Al estar en la puerta del domicilio');
    await tapText(tester, 'Continuar');

    await tapText(tester, 'Aún no tengo');
    expect(find.byKey(const Key('register_ruc')), findsNothing);
    await tapText(
      tester,
      'Autorizo a CHAMBA a inscribirme en el Nuevo RUS con mi DNI',
    );
    await tapText(
      tester,
      'Firmo el mandato de gestión tributaria (lo puedo revocar)',
    );
    expect(isEnabled(tester, 'Enviar a revisión'), isTrue);
  });

  testWidgets('Volver un paso conserva lo escrito', (tester) async {
    await startApp(tester);
    await _start(tester);
    await _fillData(tester);
    await tapText(tester, 'Continuar');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationDataScreen), findsOneWidget);
    expect(find.text('Pablo Huamán'), findsOneWidget);
    expect(find.text('Breña'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await _goToExam(tester);
    expect(find.byType(RegistrationExamScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('El distrito se busca sin tildes y no se repite', () {
    final names = District.all.map((d) => d.name);
    expect(names.toSet().length, 50);
    expect(names.length, 50);
    expect(District.all.where((d) => d.matches('jesus maria')), hasLength(1));
    expect(District.all.where((d) => d.matches('BREN')), hasLength(1));
  });

  test('Máximo 3 oficios y al quitar el principal sigue el segundo', () {
    const trades = [Trade.pintura, Trade.gasfiteria, Trade.limpieza];
    expect(toggleTrade(trades, Trade.aire), isNull);
    expect(toggleTrade(trades, Trade.pintura)!.first, Trade.gasfiteria);
  });
}
