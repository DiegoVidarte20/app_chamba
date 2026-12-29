import '../../../core/media/media_file.dart';
import 'technician_profile.dart';

/// Contrato del perfil. Las pantallas solo conocen esta interfaz.
/// Todo puede lanzar [ProfileException].
abstract interface class ProfileRepository {
  Future<TechnicianProfile> load();

  /// Guarda lo editable: foto, celular, oficios, zonas, texto y galería.
  Future<void> save(TechnicianProfile profile);

  Future<void> sendIdentity({
    required MediaFile front,
    required MediaFile back,
    required MediaFile selfie,
  });

  Future<void> sendCul(MediaFile pdf);

  Future<void> changeAccount(PayoutAccountForm form);

  /// Retira o devuelve el mandato de gestión tributaria.
  Future<void> setAccess({required bool revoked});
}

/// Error con un mensaje listo para mostrar al usuario.
class ProfileException implements Exception {
  const ProfileException(this.message);

  final String message;

  @override
  String toString() => message;
}
