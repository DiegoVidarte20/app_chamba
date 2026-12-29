import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/media/media_file.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/code_input.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/photo_grid.dart';
import '../domain/job.dart';
import '../domain/jobs_repository.dart';
import 'jobs_providers.dart';
import 'widgets/extra_card.dart';
import 'widgets/extra_sheet.dart';
import 'widgets/job_header.dart';

/// Figma: 13 · Trabajo en campo. El diseño muestra solo "En trabajo"; las
/// demás etapas siguen el mismo estilo.
class JobScreen extends ConsumerStatefulWidget {
  const JobScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends ConsumerState<JobScreen> {
  final _code = TextEditingController();

  /// Foto del antes, hasta que el trabajo empiece.
  MediaFile? _before;
  bool _busy = false;
  String? _error;

  JobsNotifier get _notifier => ref.read(jobsProvider.notifier);

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on JobException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _takeBefore() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) setState(() => _before = photo);
  }

  Future<void> _takeAfter() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) _notifier.setAfter(widget.id, photo);
  }

  Future<void> _openMaps(String address) async {
    final opened = await openDirections(address);
    if (!opened && mounted) showAppSnack(context, 'No se pudo abrir el mapa.');
  }

  @override
  Widget build(BuildContext context) {
    final job = ref.watch(jobsProvider).value?.byId(widget.id);
    if (job == null) return const Scaffold();

    return Scaffold(
      body: Column(
        children: [
          JobHeader(job: job, onBack: () => context.pop()),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  if (job.stage != JobStage.finished) _contact(job),
                  ...switch (job.stage) {
                    JobStage.assigned ||
                    JobStage.onTheWay => [_Visit(job)],
                    JobStage.arrived => _arrived(),
                    JobStage.working => _working(job),
                    JobStage.finished => _finished(job),
                  },
                ],
              ),
            ),
          ),
          if (job.stage != JobStage.finished) _bottom(job),
        ],
      ),
    );
  }

  Widget _contact(Job job) => Row(
    spacing: 8,
    children: [
      _ContactButton(
        AppIcons.chat,
        'Chat',
        onTap: () => context.push(AppRoutes.jobChat(job.id)),
      ),
      _ContactButton(
        AppIcons.phone,
        'Llamar',
        onTap: () => showCallSoon(context),
      ),
      _ContactButton(
        AppIcons.pin,
        'Llegar',
        onTap: () => _openMaps(job.address),
      ),
    ],
  );

  List<Widget> _arrived() => [
    AppCard(
      children: [
        Text(
          'Código de llegada',
          style: AppText.body(14, weight: FontWeight.w700),
        ),
        Text(
          'Pídeselo al cliente en la puerta: lo ve en su app.',
          style: AppText.note,
        ),
        CodeInput(
          controller: _code,
          length: Job.codeLength,
          autofocus: false,
          enabled: !_busy,
          onChanged: (_) => setState(() => _error = null),
        ),
      ],
    ),
    _photosTitle(),
    _photos(
      before: _before,
      onBefore: _takeBefore,
      onRemoveBefore: () => setState(() => _before = null),
    ),
    const IconNote(
      'Toma la foto de cómo está antes de tocar nada',
      icon: AppIcons.cam,
      iconSize: 14,
    ),
  ];

  List<Widget> _working(Job job) => [
    _ExtraButton(
      onTap: job.hasPendingExtra ? null : () => showExtraSheet(context, job),
    ),
    ..._extras(job),
    _photosTitle(),
    _photos(
      before: job.before,
      after: job.after,
      onAfter: _takeAfter,
      onRemoveAfter: () => _notifier.setAfter(job.id, null),
    ),
    if (!job.canFinish)
      IconNote(
        job.hasPendingExtra
            ? 'Espera a que ${job.clientFirstName} responda la ampliación'
            : 'Sube la foto del después para terminar',
        icon: job.hasPendingExtra ? AppIcons.clock : AppIcons.cam,
        iconSize: 14,
      ),
  ];

  List<Widget> _finished(Job job) => [
    AppCard(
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
              formatSoles(job.total),
              style: AppText.title(26, color: AppColors.success),
            ),
          ],
        ),
        Text(
          'Le avisamos a ${job.clientFirstName} para que revise y pague. '
          'Tú cobras el viernes.',
          style: AppText.note,
        ),
      ],
    ),
    ..._extras(job),
    _photosTitle(),
    _photos(before: job.before, after: job.after),
  ];

  List<Widget> _extras(Job job) => [
    for (final extra in job.extras)
      ExtraCard(extra: extra, clientName: job.clientFirstName),
  ];

  Widget _photosTitle() => Text(
    'Fotos del trabajo',
    style: AppText.body(14, weight: FontWeight.w700),
  );

  /// Un espacio sin foto y sin acción no se dibuja.
  Widget _photos({
    MediaFile? before,
    MediaFile? after,
    VoidCallback? onBefore,
    VoidCallback? onAfter,
    VoidCallback? onRemoveBefore,
    VoidCallback? onRemoveAfter,
  }) {
    Widget slot(
      String label,
      MediaFile? photo,
      VoidCallback? onAdd,
      VoidCallback? onRemove,
    ) {
      if (photo != null) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            SizedBox(
              height: 96,
              child: PhotoTile(
                photo: photo,
                label: 'foto del ${label.toLowerCase()}',
                onRemove: onRemove,
              ),
            ),
            Text(
              '$label ✓',
              textAlign: TextAlign.center,
              style: AppText.body(
                11,
                weight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ],
        );
      }
      return onAdd == null
          ? const SizedBox.shrink()
          : SizedBox(
              height: 96,
              child: AddPhotoButton(onTap: onAdd, label: label),
            );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Expanded(child: slot('Antes', before, onBefore, onRemoveBefore)),
        Expanded(child: slot('Después', after, onAfter, onRemoveAfter)),
      ],
    );
  }

  Widget _bottom(Job job) {
    final before = _before;
    final (label, action) = switch (job.stage) {
      JobStage.assigned => (
        'Voy en camino',
        () => _notifier.setOnTheWay(job.id),
      ),
      JobStage.onTheWay => ('Ya llegué', () => _notifier.setArrived(job.id)),
      JobStage.arrived => (
        'Empezar trabajo',
        before == null || _code.text.length != Job.codeLength
            ? null
            : () => _notifier.start(job.id, code: _code.text, before: before),
      ),
      _ => (
        'Terminar trabajo',
        job.canFinish ? () => _notifier.finish(job) : null,
      ),
    };

    return AppBottomAction(
      children: [
        if (_error != null) AppErrorText(_error!),
        AppButton(
          label: label,
          loading: _busy,
          onPressed: action == null ? null : () => _run(action),
        ),
        if (job.stage == JobStage.working)
          Text(
            'Si el cliente no paga, CHAMBA te paga igual el viernes.',
            textAlign: TextAlign.center,
            style: AppText.note,
          ),
      ],
    );
  }
}

// TODO: llamar cuando la API entregue un número intermediario.
void showCallSoon(BuildContext context) =>
    showAppSnack(context, 'Las llamadas estarán listas pronto');

class _ContactButton extends StatelessWidget {
  const _ContactButton(this.icon, this.label, {required this.onTap});

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        child: Material(
          color: AppColors.card,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
            side: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  spacing: 8,
                  children: [
                    AppIcon(icon, size: 18),
                    Text(
                      label,
                      style: AppText.body(13, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cuándo y dónde, antes de llegar.
class _Visit extends StatelessWidget {
  const _Visit(this.job);

  final Job job;

  @override
  Widget build(BuildContext context) {
    final style = AppText.body(13.5, weight: FontWeight.w600, height: 1.4);

    return AppCard(
      children: [
        for (final (icon, text) in [
          (AppIcons.calendario, job.slot?.long ?? 'Lo antes posible'),
          (AppIcons.pin, job.address),
          (AppIcons.user, job.client),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              AppIcon(icon, size: 18),
              Expanded(child: Text(text, style: style)),
            ],
          ),
      ],
    );
  }
}

/// Fila punteada que abre la hoja 13b. Apagada si ya hay una por aprobar.
class _ExtraButton extends StatelessWidget {
  const _ExtraButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? 0.4 : 1,
        child: Material(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: CustomPaint(
              painter: const DashedBorder(AppColors.textSecondary, radius: 14),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(
                  spacing: 10,
                  children: [
                    const AppIcon(AppIcons.mas, size: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            'Ampliar presupuesto',
                            style: AppText.body(14, weight: FontWeight.w700),
                          ),
                          Text(
                            'Si encuentras algo más, pide aprobación aquí',
                            style: AppText.note,
                          ),
                        ],
                      ),
                    ),
                    const AppIcon(
                      AppIcons.flecha,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
