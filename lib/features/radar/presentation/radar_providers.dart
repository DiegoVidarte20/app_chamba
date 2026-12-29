import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../jobs/presentation/jobs_providers.dart';
import '../data/fake_radar_repository.dart';
import '../domain/job_request.dart';
import '../domain/radar_board.dart';
import '../domain/radar_repository.dart';

/// Aquí se cambia el radar simulado por el real.
final radarRepositoryProvider = Provider<RadarRepository>(
  (ref) => FakeRadarRepository(ref.watch(clockProvider)),
);

final radarProvider = AsyncNotifierProvider<RadarNotifier, RadarBoard>(
  RadarNotifier.new,
  // Si falla, la pantalla ofrece reintentar: no insiste por su cuenta.
  retry: (_, _) => null,
);

/// Si el técnico está recibiendo solicitudes.
final onlineProvider = NotifierProvider<OnlineNotifier, bool>(
  OnlineNotifier.new,
);

class RadarNotifier extends AsyncNotifier<RadarBoard> {
  RadarRepository get _repository => ref.read(radarRepositoryProvider);

  @override
  Future<RadarBoard> build() => ref.watch(radarRepositoryProvider).load();

  Future<void> ask(String id, String question) async {
    await _repository.ask(id, question);
    _replace(id, (r) => r.copyWith(asked: {...r.asked, question}));
  }

  Future<void> sendOffer(String id, JobOffer offer) async {
    await _repository.sendOffer(id, offer);
    _replace(id, (r) => r.copyWith(myOffer: offer));
  }

  Future<void> accept(JobRequest request) async {
    final job = await _repository.accept(request.id);
    await ref.read(jobsProvider.notifier).add(job);
    final board = state.requireValue;
    state = AsyncData(
      board.withRequests([
        for (final r in board.requests)
          if (r.id != request.id) r,
      ]),
    );
  }

  void _replace(String id, JobRequest Function(JobRequest request) change) {
    final board = state.requireValue;
    state = AsyncData(
      board.withRequests([
        for (final r in board.requests) r.id == id ? change(r) : r,
      ]),
    );
  }
}

class OnlineNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  /// Cambia al instante; si el servidor falla, vuelve atrás.
  Future<void> set(bool online) async {
    final before = state;
    state = online;
    try {
      await ref.read(radarRepositoryProvider).setOnline(online);
    } on RadarException {
      state = before;
      rethrow;
    }
  }
}
