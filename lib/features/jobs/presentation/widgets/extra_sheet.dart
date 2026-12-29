import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/pricing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../domain/job.dart';
import '../../domain/jobs_repository.dart';
import '../jobs_providers.dart';

/// Figma: 13b · Ampliar presupuesto
Future<void> showExtraSheet(BuildContext context, Job job) =>
    showAppSheet<void>(context, (context) => _ExtraForm(job));

class _ExtraForm extends ConsumerStatefulWidget {
  const _ExtraForm(this.job);

  final Job job;

  @override
  ConsumerState<_ExtraForm> createState() => _ExtraFormState();
}

class _ExtraFormState extends ConsumerState<_ExtraForm> {
  final _concept = TextEditingController();
  final _amount = TextEditingController();
  bool _sending = false;
  String? _error;

  int get _labor => (int.tryParse(_amount.text) ?? 0) * 100;

  bool get _isValid => _concept.text.trim().length >= 3 && _labor > 0;

  @override
  void dispose() {
    _concept.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_isValid || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(jobsProvider.notifier)
          .requestExtra(
            widget.job.id,
            JobExtra(concept: _concept.text.trim(), labor: _labor),
          );
      if (mounted) Navigator.pop(context);
    } on JobException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text('Ampliar presupuesto', style: AppText.title(18)),
        _banner(),
        LabeledField(
          'Qué encontraste',
          child: AppTextField(
            key: const Key('extra_concept'),
            controller: _concept,
            semanticLabel: 'Qué encontraste',
            hint: 'Cambio de llave de paso interna',
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 10,
          children: [
            Expanded(
              child: LabeledField(
                'Quieres ganar (S/)',
                child: AppTextField(
                  key: const Key('extra_amount'),
                  controller: _amount,
                  semanticLabel: 'Lo que quieres ganar, en soles',
                  hint: '50',
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: digitsOnly(4),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            Expanded(child: _clientSees()),
          ],
        ),
        _script(),
        if (_error != null) AppErrorText(_error!),
        AppButton(
          label: 'Enviar al cliente para aprobar',
          loading: _sending,
          onPressed: _isValid ? _send : null,
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancelar',
            style: AppText.body(
              13,
              weight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _banner() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.warningSoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      spacing: 8,
      children: [
        const AppIcon(AppIcons.alerta, size: 15, color: AppColors.warning),
        Expanded(
          child: Text(
            'No continúes hasta que el cliente apruebe',
            style: AppText.body(
              12.5,
              weight: FontWeight.w700,
              color: AppColors.warning,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _clientSees() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: AppColors.accent,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 1,
      children: [
        Text(
          'EL CLIENTE VE',
          style: AppText.body(10, weight: FontWeight.w700, letterSpacing: 0.5),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatMoney(clientPriceFor(_labor, widget.job.level)),
            style: AppText.title(20, color: AppColors.onAccent),
          ),
        ),
        Text(
          'incluye tarifa + IGV',
          style: AppText.body(10, weight: FontWeight.w700),
        ),
      ],
    ),
  );

  Widget _script() => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.soft,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        const AppIcon(AppIcons.chat, size: 16),
        Expanded(
          child: Text.rich(
            const TextSpan(
              text: 'Dile al cliente: ',
              style: TextStyle(fontWeight: FontWeight.w700),
              children: [
                TextSpan(
                  text:
                      '"Déjeme ingresarlo al sistema para ver el total '
                      'exacto". Él aprueba en su pantalla.',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            style: AppText.body(12.5, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
