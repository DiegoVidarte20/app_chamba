import 'package:app_chamba/core/router/app_shell.dart';
import 'package:app_chamba/features/auth/presentation/login_code_screen.dart';
import 'package:app_chamba/features/auth/presentation/login_phone_screen.dart';
import 'package:app_chamba/features/auth/presentation/phone_input_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('El botón se activa solo con un celular válido', (tester) async {
    await startApp(tester);
    expect(find.byType(LoginPhoneScreen), findsOneWidget);
    expect(isEnabled(tester, sendLabel), isFalse);

    await tester.enterText(find.byKey(phoneField), '812345678');
    await tester.pump();
    expect(isEnabled(tester, sendLabel), isFalse);

    await tester.enterText(find.byKey(phoneField), '912345678');
    await tester.pump();
    expect(find.text('912 345 678'), findsWidgets);
    expect(isEnabled(tester, sendLabel), isTrue);
  });

  testWidgets('Celular, código y pestañas', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    expect(find.byType(LoginCodeScreen), findsOneWidget);
    expect(isEnabled(tester, 'Entrar'), isFalse);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    await tapText(tester, 'Entrar');
    expect(find.byType(AppShell), findsOneWidget);

    await tapText(tester, 'Ingresos');
    expect(find.text('Mis ingresos'), findsOneWidget);
  });

  testWidgets('Un código incorrecto avisa y limpia las casillas', (
    tester,
  ) async {
    await startApp(tester, auth: const RejectingAuthRepository());
    await login(tester);
    expect(find.byType(LoginCodeScreen), findsOneWidget);
    expect(find.text('El código no es correcto'), findsOneWidget);
    expect(isEnabled(tester, 'Entrar'), isFalse);
  });

  testWidgets('Volver conserva el celular', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginCodeScreen), findsNothing);
    expect(find.text('912 345 678'), findsOneWidget);
  });

  testWidgets('Reenviar aparece al terminar el contador', (tester) async {
    await startApp(tester);
    await goToCode(tester);
    expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
    for (var i = 0; i < 46; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.textContaining('Reenviar en'), findsNothing);

    await tester.tapOnText(find.textRange.ofSubstring('Reenviar'));
    await tester.pump();
    expect(find.textContaining('Enviando…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
  });

  testWidgets('No se desborda en pantalla chica con letra grande', (
    tester,
  ) async {
    await startApp(tester, size: const Size(320, 568), textScale: 1.3);
    await goToCode(tester);
    expect(find.byType(LoginCodeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('El celular acepta números pegados con +51', () {
    const pasted = '+51 912345678';
    final result = const PhoneInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: pasted,
        selection: TextSelection.collapsed(offset: pasted.length),
      ),
    );
    expect(result.text, '912 345 678');
    expect(result.selection.end, 11);
  });
}
