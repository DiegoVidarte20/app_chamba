import 'dart:convert';

import 'package:app_chamba/app.dart';
import 'package:app_chamba/core/media/media_picker.dart';
import 'package:app_chamba/core/media/media_file.dart';
import 'package:app_chamba/core/utils/clock.dart';
import 'package:app_chamba/features/auth/domain/auth_repository.dart';
import 'package:app_chamba/features/auth/presentation/auth_providers.dart';
import 'package:app_chamba/features/radar/domain/radar_repository.dart';
import 'package:app_chamba/features/radar/presentation/radar_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const sendLabel = 'Enviar código por WhatsApp';
const registerLabel = 'Soy nuevo, quiero registrarme';
const phoneField = Key('login_phone');

/// Rechaza el código siempre, para probar los errores.
class RejectingAuthRepository implements AuthRepository {
  const RejectingAuthRepository();

  @override
  Future<void> requestCode({required String phone}) async {}

  @override
  Future<void> verifyCode({required String phone, required String code}) async {
    throw const AuthException('El código no es correcto');
  }
}

/// Devuelve siempre una imagen de 1×1 o un PDF, sin abrir la cámara.
class FakeMediaPicker implements MediaPicker {
  const FakeMediaPicker();

  @override
  bool get hasCamera => true;

  @override
  Future<MediaFile?> photo({
    required bool fromCamera,
    bool front = false,
  }) async => MediaFile(
    name: 'foto.png',
    bytes: base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
      '+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
    ),
  );

  @override
  Future<List<MediaFile>> photos({required int max}) async => [
    for (var i = 0; i < max && i < 2; i++) (await photo(fromCamera: false))!,
  ];

  @override
  Future<MediaFile?> pdf() async =>
      MediaFile(name: 'cul.pdf', bytes: utf8.encode('%PDF-1.4'));
}

Future<void> startApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  AuthRepository? auth,
  RadarRepository? radar,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        mediaPickerProvider.overrideWithValue(const FakeMediaPicker()),
        // Lunes: la liquidación es el viernes 1.
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 28, 10)),
        if (radar != null) radarRepositoryProvider.overrideWithValue(radar),
        if (auth != null) authRepositoryProvider.overrideWithValue(auth),
      ],
      child: const ChambaProApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> goToCode(WidgetTester tester) async {
  await tester.enterText(find.byKey(phoneField), '912345678');
  await tester.pump();
  await tapText(tester, sendLabel);
}

Future<void> login(WidgetTester tester) async {
  await goToCode(tester);
  await tester.enterText(find.byType(TextField), '1234');
  await tester.pump();
  await tapText(tester, 'Entrar');
}

/// Baja hasta el texto si hace falta y lo toca.
Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

bool isEnabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, label))
    .enabled;
