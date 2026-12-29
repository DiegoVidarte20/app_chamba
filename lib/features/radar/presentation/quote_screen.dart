import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/contact_guard.dart';
import '../../../core/domain/pricing.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_option_row.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_area.dart';
import '../domain/job_request.dart';
import '../domain/radar_repository.dart';
import 'radar_providers.dart';
import 'widgets/client_pills.dart';
import 'widgets/price_picker.dart';

/// Figma: 10 · Detalle · Cotizar
class QuoteScreen extends ConsumerStatefulWidget {
  const QuoteScreen({super.key, required this.request});

  final JobRequest request;

  @override
  ConsumerState<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends ConsumerState<QuoteScreen> {
  late final TextEditingController _note;
  late int _soles;
  late ArrivalTime _arrival;
  String? _asking;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Si ya ofertó, parte de lo que envió.
    final offer = widget.request.myOffer;
    final amounts = widget.request.quickAmounts;
    _note = TextEditingController(text: offer?.note);
    _soles = offer == null ? amounts[amounts.length ~/ 2] : offer.labor ~/ 100;
    _arrival = offer?.arrival ?? ArrivalTime.min30;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _ask(String question) async {
    if (_asking != null) return;
    setState(() => _asking = question);
    try {
      await ref.read(radarProvider.notifier).ask(widget.request.id, question);
    } on RadarException catch (e) {
      if (mounted) showAppSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _asking = null);
    }
  }

  Future<void> _send() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    final offer = JobOffer(
      labor: _soles * 100,
      note: _note.text.trim(),
      arrival: widget.request.urgent ? _arrival : null,
    );
    try {
      await ref
          .read(radarProvider.notifier)
          .sendOffer(widget.request.id, offer);
      if (!mounted) return;
      showAppSnack(context, 'Oferta enviada. Te avisamos si te eligen.');
      context.pop();
    } on RadarException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final board = ref.watch(radarProvider).value;
    final request = board?.byId(widget.request.id) ?? widget.request;
    final level = board?.level ?? TechnicianLevel.base;
    final sharing = sharesContact(_note.text);
    final title = AppText.body(14, weight: FontWeight.w700);
    final price = formatSoles(_soles * 100);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: request.title,
              subtitle:
                  '${request.district} · '
                  '${request.distanceKm.toStringAsFixed(1)} km · '
                  '${request.slot?.short ?? 'lo antes posible'}',
              onBack: () => context.pop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    if (request.photos.isNotEmpty) _PhotoSample(request.photos),
                    Text(
                      '"${request.detail}"',
                      style: AppText.body(13, height: 1.4),
                    ),
                    ClientPills(request),
                    if (request.questions.isNotEmpty) _questions(request),
                    Text('¿Cuánto quieres ganar?', style: title),
                    PricePicker(
                      soles: _soles,
                      quickAmounts: request.quickAmounts,
                      onChanged: (v) => setState(() => _soles = v),
                    ),
                    _Summary(labor: _soles * 100, level: level),
                    if (request.urgent) ...[
                      Text('Llego en', style: title),
                      AppOptionRow<ArrivalTime>(
                        options: [
                          for (final t in ArrivalTime.values) (t, t.label),
                        ],
                        selected: _arrival,
                        onSelected: (v) => setState(() => _arrival = v),
                      ),
                    ],
                    AppTextArea(
                      controller: _note,
                      label: 'Nota al cliente',
                      hint: 'Puedo pasar hoy mismo.',
                      onChanged: (_) => setState(() {}),
                    ),
                    if (sharing)
                      Text(
                        contactWarning,
                        style: AppText.note.copyWith(color: AppColors.error),
                      ),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                if (_error != null) AppErrorText(_error!),
                AppButton(
                  label: request.myOffer == null
                      ? 'Enviar oferta · $price'
                      : 'Actualizar oferta · $price',
                  loading: _sending,
                  onPressed: sharing ? null : _send,
                ),
                Text(
                  'Ofertar es gratis. Solo trabajas si el cliente te elige.',
                  textAlign: TextAlign.center,
                  style: AppText.note,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _questions(JobRequest request) {
    return AppCard(
      color: AppColors.soft,
      spacing: 8,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                'Preguntar antes de cotizar',
                style: AppText.body(13, weight: FontWeight.w700),
              ),
            ),
            Text('opcional', style: AppText.caption),
          ],
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final question in request.questions)
              if (request.asked.contains(question))
                AppChip('✓ $question', small: true, selected: true, onTap: () {})
              else
                Opacity(
                  opacity: _asking == question ? 0.4 : 1,
                  child: AppChip(
                    question,
                    small: true,
                    onTap: () => _ask(question),
                  ),
                ),
          ],
        ),
        if (request.asked.isNotEmpty)
          Text('Enviado. Te avisamos cuando responda.', style: AppText.note),
      ],
    );
  }
}

/// Recuadro de muestra: las fotos reales llegan con la API.
class _PhotoSample extends StatelessWidget {
  const _PhotoSample(this.photos);

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: AppColors.map,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 6,
        children: [
          const AppIcon(
            AppIcons.cam,
            size: 26,
            color: AppColors.textSecondary,
          ),
          Text(
            '${photos.first} · 1 de ${photos.length}',
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.labor, required this.level});

  final int labor;
  final TechnicianLevel level;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.soft,
      spacing: 4,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                'Tú recibes',
                style: AppText.body(14, weight: FontWeight.w700),
              ),
            ),
            Text(
              formatMoney(labor),
              style: AppText.title(18, color: AppColors.success),
            ),
          ],
        ),
        Text('100 % · el viernes en tu cuenta', style: AppText.note),
        const Divider(height: 9, thickness: 1, color: AppColors.border),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                'El cliente ve',
                style: AppText.body(
                  13,
                  weight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              formatMoney(clientPriceFor(labor, level)),
              style: AppText.body(14, weight: FontWeight.w700),
            ),
          ],
        ),
        Text('incluye tarifa CHAMBA + IGV', style: AppText.note),
      ],
    );
  }
}
