import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/app_snack.dart';
import '../../earnings/presentation/earnings_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/radar_board.dart';
import '../domain/radar_repository.dart';
import 'radar_providers.dart';
import 'widgets/radar_header.dart';
import 'widgets/request_card.dart';

/// Figma: 09 · Radar
class RadarScreen extends ConsumerStatefulWidget {
  const RadarScreen({super.key});

  @override
  ConsumerState<RadarScreen> createState() => _RadarScreenState();
}

class _RadarScreenState extends ConsumerState<RadarScreen> {
  RadarFilter _filter = RadarFilter.all;

  Future<void> _setOnline(bool online) async {
    try {
      await ref.read(onlineProvider.notifier).set(online);
    } on RadarException catch (e) {
      if (mounted) showAppSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (ref.watch(radarProvider)) {
        AsyncValue(:final value?) => _board(value),
        AsyncError(isLoading: false) => AppMessage(
          title: 'No pudimos cargar el radar',
          detail: 'Revisa tu conexión e inténtalo otra vez.',
          action: 'Reintentar',
          onAction: () => ref.invalidate(radarProvider),
        ),
        _ => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
      },
    );
  }

  Widget _board(RadarBoard board) {
    final online = ref.watch(onlineProvider);
    final revoked = ref.watch(profileProvider).value?.accessRevoked ?? false;

    return Column(
      children: [
        RadarHeader(
          board: board,
          earnedNow: ref.watch(earnedNowProvider),
          online: online,
          onOnlineChanged: _setOnline,
        ),
        Expanded(
          child: revoked
              ? AppMessage(
                  title: 'No puedes recibir trabajos',
                  detail: 'Retiraste el mandato con el que emitimos tus boletas.',
                  action: 'Ir a Documentos y SUNAT',
                  onAction: () => context.push(AppRoutes.documents),
                )
              : online
              ? _requests(board)
              : AppMessage(
                  title: 'Estás desconectado',
                  detail: 'No te llegan solicitudes nuevas.',
                  action: 'Conectarme',
                  onAction: () => _setOnline(true),
                ),
        ),
      ],
    );
  }

  Widget _requests(RadarBoard board) {
    final visible = board.requests.where(_filter.accepts).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: Row(
            spacing: 8,
            children: [
              for (final filter in RadarFilter.values)
                AppChip(
                  filter == RadarFilter.all
                      ? '${filter.label} · ${board.requests.length}'
                      : filter.label,
                  small: true,
                  selected: filter == _filter,
                  onTap: () => setState(() => _filter = filter),
                ),
            ],
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? AppMessage(
                  title: 'Nada por aquí',
                  detail: _filter == RadarFilter.all
                      ? 'Te avisamos cuando haya un trabajo cerca.'
                      : 'No hay solicitudes con este filtro.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => RequestCard(
                    visible[i],
                    onTap: () => context.push(AppRoutes.request(visible[i].id)),
                  ),
                ),
        ),
      ],
    );
  }
}
