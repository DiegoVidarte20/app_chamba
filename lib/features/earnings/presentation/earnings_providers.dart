import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../jobs/presentation/jobs_providers.dart';
import '../data/fake_earnings_repository.dart';
import '../domain/earnings.dart';

/// Aquí se cambian los ingresos simulados por los reales.
final earningsRepositoryProvider = Provider<EarningsRepository>(
  (ref) => FakeEarningsRepository(ref.watch(clockProvider)),
);

final _loadedEarningsProvider = FutureProvider<Earnings>(
  (ref) => ref.watch(earningsRepositoryProvider).load(),
  // Si falla, la pantalla ofrece reintentar: no insiste por su cuenta.
  retry: (_, _) => null,
);

/// Lo ganado en trabajos terminados desde que se abrió la app. Con la API real
/// se quita: el servidor ya lo incluye.
final earnedNowProvider = Provider<int>(
  (ref) =>
      ref
          .watch(jobsProvider)
          .value
          ?.finished
          .fold<int>(0, (sum, job) => sum + job.total) ??
      0,
);

/// Los ingresos cargados más los trabajos terminados en esta sesión.
final earningsProvider = Provider<AsyncValue<Earnings>>((ref) {
  final finished = ref.watch(jobsProvider).value?.finished ?? const [];
  final now = ref.watch(clockProvider)();

  return ref
      .watch(_loadedEarningsProvider)
      .whenData(
        (earnings) => finished.fold(
          earnings,
          (sum, job) => sum.plus(
            job.total,
            Receipt(
              client: job.client,
              concept: job.title,
              date: now,
              amount: job.total,
            ),
          ),
        ),
      );
});

/// Vuelve a pedir los ingresos.
void reloadEarnings(WidgetRef ref) => ref.invalidate(_loadedEarningsProvider);
