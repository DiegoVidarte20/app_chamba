import 'package:app_chamba/core/widgets/photo_grid.dart';
import 'package:app_chamba/features/auth/presentation/login_phone_screen.dart';
import 'package:app_chamba/features/profile/domain/technician_profile.dart';
import 'package:app_chamba/features/profile/presentation/profile_screen.dart';
import 'package:app_chamba/features/radar/presentation/widgets/request_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _openProfile(WidgetTester tester) async {
  await login(tester);
  await tapText(tester, 'Perfil');
}

Future<void> _addPhoto(WidgetTester tester, String button) async {
  await tapText(tester, button);
  await tapText(tester, 'Tomar foto');
}

/// Deja pasar el aviso de abajo, que puede tapar botones.
Future<void> _waitSnack(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Ingresos suma los trabajos terminados', (tester) async {
    await startApp(tester);
    await login(tester);
    await tapText(tester, 'Ingresos');
    expect(find.text('S/ 2 040.00'), findsOneWidget);
    expect(find.text('BCP ····4821'), findsOneWidget);

    await tapText(tester, 'Mis trabajos');
    await tapText(tester, 'Mantenimiento de terma');
    await _addPhoto(tester, 'Después');
    await tapText(tester, 'Terminar trabajo');
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    // Ana: S/ 52 + S/ 40 de la ampliación.
    await tapText(tester, 'Ingresos');
    expect(find.text('S/ 2 132.00'), findsOneWidget);
    expect(find.textContaining('8 trabajos'), findsOneWidget);
  });

  testWidgets('La galería llena sus cuadros con varias fotos', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    Finder slot(int n) => find.byKey(Key('photo_slot_$n'));
    for (var n = 1; n <= 4; n++) {
      expect(slot(n), findsOneWidget);
    }

    // Elige 2 desde el cuadro 2: ocupan el 2 y el 3.
    await tester.tap(slot(2));
    await tester.pumpAndSettle();
    await tapText(tester, 'Elegir de la galería');
    expect(find.byType(PhotoTile), findsNWidgets(2));
    expect(slot(1), findsOneWidget);
    expect(slot(4), findsOneWidget);

    // La foto se quita desde la vista ampliada.
    await tester.tap(find.byType(PhotoTile).first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Quitar foto');
    expect(slot(2), findsOneWidget);
    expect(find.byType(PhotoTile), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Editar perfil guarda los cambios', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Editar');
    expect(isEnabled(tester, 'Guardar cambios'), isFalse);

    await tapText(tester, '+ Más');
    await tapText(tester, 'Pintura');
    await tapText(tester, 'Jesús María');
    await tapText(tester, 'Guardar cambios');
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(
      find.text('Gasfitería · Electricidad · Pintura · Miraflores'),
      findsOneWidget,
    );
  });

  testWidgets('Cambiar el celular pide un código', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Editar');
    await tapText(tester, 'Cambiar');
    await tester.enterText(find.byKey(const Key('new_phone')), '987654321');
    await tester.pump();
    await tapText(tester, sendLabel);
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pump();
    await tapText(tester, 'Confirmar');
    expect(find.text('+51 987 654 321'), findsOneWidget);
    expect(isEnabled(tester, 'Guardar cambios'), isTrue);
  });

  testWidgets('Revocar el acceso corta el radar', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Documentos y SUNAT');
    expect(find.text('Todo en regla'), findsOneWidget);
    await tapText(tester, 'Revocar acceso');
    await tapText(tester, 'Sí, revocar');
    expect(find.text('Acceso revocado'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Volver'));
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Radar');
    expect(find.byType(RequestCard), findsNothing);
    await tapText(tester, 'Ir a Documentos y SUNAT');
    await tapText(tester, 'Volver a autorizar');
    expect(find.text('Todo en regla'), findsOneWidget);
  });

  testWidgets('Actualizar documentos los deja en revisión', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Documentos y SUNAT');

    await tapText(tester, 'DNI y selfie');
    await _addPhoto(tester, 'DNI · frente');
    await _addPhoto(tester, 'DNI · reverso');
    expect(isEnabled(tester, 'Enviar a revisión'), isFalse);
    await tapText(tester, 'Selfie con prueba de vida');
    await tapText(tester, 'Enviar a revisión');
    expect(find.text('REVISANDO'), findsOneWidget);
    await _waitSnack(tester);

    await tapText(tester, 'Certificado Único Laboral');
    await tapText(tester, 'Toca para subir el PDF');
    await tapText(tester, 'Enviar a revisión');
    expect(find.text('REVISANDO'), findsNWidgets(2));
  });

  testWidgets('Cambiar la cuenta valida el CCI y pide código', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Cuenta para liquidaciones');
    await tapText(tester, 'Elige tu banco');
    await tapText(tester, 'Interbank');
    await tester.enterText(
      find.byKey(const Key('account_number')),
      '2003001234567',
    );
    await tester.enterText(
      find.byKey(const Key('account_cci')),
      '00220000300123456741',
    );
    await tester.pump();
    expect(find.textContaining('empiezan con 003'), findsOneWidget);
    expect(isEnabled(tester, 'Guardar cuenta'), isFalse);

    await tester.enterText(
      find.byKey(const Key('account_cci')),
      '00320000300123456741',
    );
    await tester.pump();
    await tapText(tester, 'Guardar cuenta');
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.pump();
    await tapText(tester, 'Confirmar');
    expect(find.textContaining('Interbank ····4567'), findsOneWidget);
  });

  testWidgets('Los avisos se marcan leídos y abren su pestaña', (
    tester,
  ) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Liquidación');
    expect(find.text('Mis ingresos'), findsOneWidget);
  });

  testWidgets('Cerrar sesión vuelve al login', (tester) async {
    await startApp(tester);
    await _openProfile(tester);
    await tapText(tester, 'Cerrar sesión');
    await tapText(tester, 'Cerrar sesión');
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await login(tester);
    await tapText(tester, 'Ingresos');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Perfil');
    expect(tester.takeException(), isNull);
    await tapText(tester, 'Documentos y SUNAT');
    expect(tester.takeException(), isNull);
  });

  test('De la cuenta solo se conserva el final', () {
    const form = PayoutAccountForm(
      bank: Bank.interbank,
      type: AccountType.savings,
      number: '2003001234567',
      cci: '00320000300123456741',
    );
    expect(form.saved.long, 'Interbank · Ahorros ····4567');
  });
}
