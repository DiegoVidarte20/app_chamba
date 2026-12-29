import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../domain/job_request.dart';
import '../domain/radar_repository.dart';
import 'radar_providers.dart';
import 'widgets/client_pills.dart';

/// Figma: 11 · Detalle · Precio fijo
class FixedPriceScreen extends ConsumerStatefulWidget {
  const FixedPriceScreen({super.key, required this.request});

  /// Siempre con [JobRequest.fixed].
  final JobRequest request;

  @override
  ConsumerState<FixedPriceScreen> createState() => _FixedPriceScreenState();
}

class _FixedPriceScreenState extends ConsumerState<FixedPriceScreen> {
  bool _accepting = false;
  String? _error;

  Future<void> _accept() async {
    if (_accepting) return;
    setState(() {
      _accepting = true;
      _error = null;
    });
    try {
      await ref.read(radarProvider.notifier).accept(widget.request);
      if (!mounted) return;
      showAppSnack(context, 'El trabajo es tuyo. Lo verás en Mis trabajos.');
      context.pop();
    } on RadarException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final fixed = request.fixed!;
    final title = AppText.body(14, weight: FontWeight.w700);
    final line = AppText.body(13.5, weight: FontWeight.w600, height: 1.4);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: request.title,
              subtitle: 'Precio fijo · ${fixed.campaign}',
              onBack: () => context.pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    const _FirstTakesIt(),
                    AppCard(
                      spacing: 4,
                      children: [
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(child: Text('Tú recibes', style: title)),
                            Text(
                              formatSoles(fixed.labor),
                              style: AppText.title(30),
                            ),
                          ],
                        ),
                        Text(
                          'el cliente paga ${formatSoles(fixed.price)} · '
                          'cobras el viernes',
                          style: AppText.note,
                        ),
                      ],
                    ),
                    Text('Qué incluye', style: title),
                    Column(
                      spacing: 8,
                      children: [
                        for (final item in fixed.includes)
                          _line(
                            AppIcons.check,
                            Text(item, style: line),
                            color: AppColors.success,
                          ),
                      ],
                    ),
                    Text('Cuándo y dónde', style: title),
                    AppCard(
                      children: [
                        _line(
                          AppIcons.calendario,
                          Text(
                            request.slot?.long ?? 'Lo antes posible',
                            style: line,
                          ),
                        ),
                        _line(
                          AppIcons.pin,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                '${request.district} · '
                                '${request.distanceKm.toStringAsFixed(1)} km',
                                style: line,
                              ),
                              Text(
                                'La dirección exacta se ve al aceptar',
                                style: AppText.note,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    ClientPills(request),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                if (_error != null) AppErrorText(_error!),
                AppButton(
                  label: 'Aceptar por ${formatSoles(fixed.labor)}',
                  loading: _accepting,
                  onPressed: _accept,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(AppIcons icon, Widget child, {Color color = AppColors.text}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          AppIcon(icon, size: 18, color: color),
          Expanded(child: child),
        ],
      );
}

class _FirstTakesIt extends StatelessWidget {
  const _FirstTakesIt();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 8,
        children: [
          const AppIcon(
            AppIcons.electricidad,
            size: 16,
            color: AppColors.warning,
          ),
          Expanded(
            child: Text(
              'Lo toma el primero que acepte',
              style: AppText.body(
                13,
                weight: FontWeight.w700,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
