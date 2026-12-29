import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Abre Google Maps con la ruta. Devuelve falso si no se pudo.
Future<bool> openDirections(String address) => openUrl(
  Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '$address, Lima, Perú',
  }),
);

/// Abre una dirección fuera de la app. Devuelve falso si no se pudo.
Future<bool> openUrl(Uri url) async {
  try {
    return await launchUrl(url, mode: LaunchMode.externalApplication);
  } on PlatformException {
    return false;
  }
}
