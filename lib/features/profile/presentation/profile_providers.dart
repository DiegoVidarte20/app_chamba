import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/media/media_file.dart';
import '../../../core/media/photo_slots.dart';
import '../../../core/utils/clock.dart';
import '../data/fake_profile_repository.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';

/// Aquí se cambia el perfil simulado por el real.
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FakeProfileRepository(ref.watch(clockProvider)),
);

final profileProvider =
    AsyncNotifierProvider<ProfileNotifier, TechnicianProfile>(
      ProfileNotifier.new,
      // Si falla, la pantalla ofrece reintentar: no insiste por su cuenta.
      retry: (_, _) => null,
    );

class ProfileNotifier extends AsyncNotifier<TechnicianProfile> {
  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  @override
  Future<TechnicianProfile> build() =>
      ref.watch(profileRepositoryProvider).load();

  Future<void> save(TechnicianProfile profile) async {
    await _repository.save(profile);
    state = AsyncData(profile);
  }

  /// Cambia al instante; si no se pudo guardar, vuelve atrás.
  Future<void> setWorkVisible(PortfolioWork work, bool visible) => _optimistic(
    (p) => p.copyWith(
      works: [
        for (final w in p.works)
          identical(w, work) ? PortfolioWork(w.title, visible: visible) : w,
      ],
    ),
  );

  Future<void> addPhotos(List<MediaFile> photos, {required int slot}) =>
      _optimistic(
        (p) => p.copyWith(gallery: fillSlots(p.gallery, photos, from: slot)),
      );

  Future<void> removePhoto(int slot) =>
      _optimistic((p) => p.copyWith(gallery: clearSlot(p.gallery, slot)));

  void markRead(ProfileNotice notice) => _set(
    (p) => p.copyWith(
      notices: [
        for (final n in p.notices) identical(n, notice) ? n.asRead() : n,
      ],
    ),
  );

  Future<void> sendIdentity({
    required MediaFile front,
    required MediaFile back,
    required MediaFile selfie,
  }) async {
    await _repository.sendIdentity(front: front, back: back, selfie: selfie);
    _set((p) => p.copyWith(identityInReview: true));
  }

  Future<void> sendCul(MediaFile pdf) async {
    await _repository.sendCul(pdf);
    _set((p) => p.copyWith(culInReview: true));
  }

  Future<void> changeAccount(PayoutAccountForm form) async {
    await _repository.changeAccount(form);
    _set((p) => p.copyWith(account: form.saved));
  }

  Future<void> setAccess({required bool revoked}) async {
    await _repository.setAccess(revoked: revoked);
    _set((p) => p.copyWith(accessRevoked: revoked));
  }

  void _set(TechnicianProfile Function(TechnicianProfile p) change) =>
      state = AsyncData(change(state.requireValue));

  Future<void> _optimistic(
    TechnicianProfile Function(TechnicianProfile p) change,
  ) async {
    final before = state.requireValue;
    _set(change);
    try {
      await _repository.save(state.requireValue);
    } on ProfileException {
      state = AsyncData(before);
      rethrow;
    }
  }
}
