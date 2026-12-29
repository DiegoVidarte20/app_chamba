import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/media/media_file.dart';
import '../../../core/utils/clock.dart';
import '../data/fake_jobs_repository.dart';
import '../domain/job.dart';
import '../domain/jobs_repository.dart';

/// Aquí se cambian los trabajos simulados por los reales.
final jobsRepositoryProvider = Provider<JobsRepository>(
  (ref) => FakeJobsRepository(ref.watch(clockProvider)),
);

final jobsProvider = AsyncNotifierProvider<JobsNotifier, JobList>(
  JobsNotifier.new,
  // Si falla, la pantalla ofrece reintentar: no insiste por su cuenta.
  retry: (_, _) => null,
);

class JobsNotifier extends AsyncNotifier<JobList> {
  JobsRepository get _repository => ref.read(jobsRepositoryProvider);

  @override
  Future<JobList> build() async =>
      JobList(await ref.watch(jobsRepositoryProvider).load());

  /// Suma un trabajo recién tomado en el Radar.
  Future<void> add(Job job) async {
    final jobs = await future;
    state = AsyncData(JobList([...jobs.all, job]));
  }

  Future<void> setOnTheWay(String id) async {
    await _repository.setOnTheWay(id);
    _edit(id, (j) => j.copyWith(stage: JobStage.onTheWay));
  }

  Future<void> setArrived(String id) async {
    await _repository.setArrived(id);
    _edit(id, (j) => j.copyWith(stage: JobStage.arrived));
  }

  Future<void> start(
    String id, {
    required String code,
    required MediaFile before,
  }) async {
    await _repository.start(id, code: code, before: before);
    _edit(id, (j) => j.copyWith(stage: JobStage.working, before: before));
  }

  Future<void> requestExtra(String id, JobExtra extra) async {
    await _repository.requestExtra(id, extra);
    _edit(id, (j) => j.copyWith(extras: [...j.extras, extra]));
    // La respuesta llega sola, aunque se cierre la pantalla.
    unawaited(_awaitDecision(id, extra));
  }

  Future<void> _awaitDecision(String id, JobExtra extra) async {
    final status = await _repository.extraDecision(id);
    if (!ref.mounted) return;
    _edit(
      id,
      (j) => j.copyWith(
        extras: [
          for (final e in j.extras)
            identical(e, extra) ? e.withStatus(status) : e,
        ],
      ),
    );
  }

  void setAfter(String id, MediaFile? photo) =>
      _edit(id, (j) => j.withAfter(photo));

  Future<void> finish(Job job) async {
    await _repository.finish(job.id, after: job.after!);
    _edit(job.id, (j) => j.copyWith(stage: JobStage.finished));
  }

  /// Aparece al instante; si no se pudo enviar, se quita.
  Future<void> sendMessage(String id, String text) async {
    final message = ChatMessage(text, ref.read(clockProvider)(), mine: true);
    _edit(id, (j) => j.copyWith(chat: [...j.chat, message]));
    try {
      await _repository.sendMessage(id, text);
    } on JobException {
      _edit(
        id,
        (j) => j.copyWith(
          chat: [
            for (final m in j.chat)
              if (!identical(m, message)) m,
          ],
        ),
      );
      rethrow;
    }
  }

  void _edit(String id, Job Function(Job job) change) {
    state = AsyncData(
      JobList([
        for (final j in state.requireValue.all) j.id == id ? change(j) : j,
      ]),
    );
  }
}
