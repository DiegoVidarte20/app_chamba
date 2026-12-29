import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_registration_repository.dart';
import '../domain/registration_draft.dart';
import '../domain/registration_repository.dart';

/// Aquí se cambia el registro simulado por el real.
final registrationRepositoryProvider = Provider<RegistrationRepository>(
  (ref) => const FakeRegistrationRepository(),
);

/// Vive en memoria: si se cierra la app hay que empezar otra vez.
final registrationProvider =
    NotifierProvider<RegistrationNotifier, RegistrationDraft>(
      RegistrationNotifier.new,
    );

/// Estado de la revisión. Null mientras no se envíe.
final reviewProvider = NotifierProvider<ReviewNotifier, List<ReviewItem>?>(
  ReviewNotifier.new,
);

class RegistrationNotifier extends Notifier<RegistrationDraft> {
  @override
  RegistrationDraft build() => const RegistrationDraft();

  /// Empieza con el celular verificado. Si es el mismo, conserva lo avanzado.
  void start(String phone) {
    if (state.phone != phone) state = RegistrationDraft(phone: phone);
  }

  void edit(RegistrationDraft Function(RegistrationDraft draft) change) =>
      state = change(state);

  Future<void> submit() async {
    final review = await ref.read(registrationRepositoryProvider).submit(state);
    ref.read(reviewProvider.notifier).show(review);
    // La clave SOL no se queda en memoria más de lo necesario.
    state = state.copyWith(solPassword: '');
  }

  /// Borra todo al salir de "Documentos en revisión".
  void finish() {
    state = const RegistrationDraft();
    ref.invalidate(reviewProvider);
  }
}

class ReviewNotifier extends Notifier<List<ReviewItem>?> {
  @override
  List<ReviewItem>? build() => null;

  void show(List<ReviewItem> review) => state = review;
}
