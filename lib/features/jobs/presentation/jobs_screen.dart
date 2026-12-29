import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/clock.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../radar/domain/job_request.dart';
import '../../radar/presentation/radar_providers.dart';
import '../domain/job.dart';
import 'jobs_providers.dart';
import 'widgets/job_card.dart';

/// Figma: 12 · Mis trabajos
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({super.key});

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  bool _finished = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeader(title: 'Mis trabajos'),
            Expanded(
              child: switch (ref.watch(jobsProvider)) {
                AsyncValue(:final value?) => _content(value),
                AsyncError(isLoading: false) => AppMessage(
                  title: 'No pudimos cargar tus trabajos',
                  detail: 'Revisa tu conexión e inténtalo otra vez.',
                  action: 'Reintentar',
                  onAction: () => ref.invalidate(jobsProvider),
                ),
                _ => const Center(
                  child: CircularProgressIndicator(color: AppColors.accent),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(JobList jobs) {
    // Las ofertas que el cliente todavía no responde.
    final waiting = [
      for (final r in ref.watch(radarProvider).value?.requests ?? <JobRequest>[])
        if (r.myOffer != null) r,
    ];
    final count = jobs.active.length + waiting.length;
    final cards = _finished
        ? _finishedCards(jobs)
        : _activeCards(jobs, waiting);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: AppSegmented<bool>(
            segments: [
              (
                value: false,
                label: 'En curso · $count',
                icon: null,
                color: null,
              ),
              (value: true, label: 'Terminados', icon: null, color: null),
            ],
            selected: _finished,
            onSelected: (v) => setState(() => _finished = v),
          ),
        ),
        Expanded(
          child: cards.isEmpty
              ? AppMessage(
                  title: _finished
                      ? 'Aún no terminas trabajos'
                      : 'No tienes trabajos en curso',
                  detail: _finished
                      ? 'Aquí verás los que vayas cerrando.'
                      : 'Busca uno en el Radar: ofertar es gratis.',
                  action: _finished ? null : 'Ir al Radar',
                  onAction: () => context.go(AppRoutes.radar),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                  itemCount: cards.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => cards[i],
                ),
        ),
      ],
    );
  }

  List<Widget> _activeCards(JobList jobs, List<JobRequest> waiting) {
    final now = ref.watch(clockProvider)();

    return [
      for (final group in JobGroup.values)
        if (jobs.active.where((j) => JobGroup.of(j, now) == group).toList()
            case final list when list.isNotEmpty) ...[
          Text(group.label, style: AppText.overline()),
          for (final job in list) JobCard(job, onTap: () => _open(job)),
        ],
      if (waiting.isNotEmpty) ...[
        Text('ESPERANDO RESPUESTA', style: AppText.overline()),
        for (final request in waiting)
          OfferCard(
            request,
            onTap: () => context.push(AppRoutes.request(request.id)),
          ),
      ],
    ];
  }

  List<Widget> _finishedCards(JobList jobs) => [
    for (final job in jobs.finished.toList().reversed)
      JobCard(job, onTap: () => _open(job)),
  ];

  void _open(Job job) => context.push(AppRoutes.job(job.id));
}
