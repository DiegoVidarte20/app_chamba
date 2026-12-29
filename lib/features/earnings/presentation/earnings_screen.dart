import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_box.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_message.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/earnings.dart';
import 'earnings_providers.dart';

/// Figma: 14 · Mis ingresos, con íconos y menos texto: el detalle sale al
/// tocar cada tarjeta.
class EarningsScreen extends ConsumerWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppHeader(title: 'Mis ingresos'),
            Expanded(
              child: switch (ref.watch(earningsProvider)) {
                AsyncValue(:final value?) => _Content(value),
                AsyncError(isLoading: false) => AppMessage(
                  title: 'No pudimos cargar tus ingresos',
                  detail: 'Revisa tu conexión e inténtalo otra vez.',
                  action: 'Reintentar',
                  onAction: () => reloadEarnings(ref),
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
}

class _Content extends ConsumerWidget {
  const _Content(this.earnings);

  final Earnings earnings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(clockProvider)();
    final month = formatMonth(now);
    final title = AppText.body(14, weight: FontWeight.w700);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _Payout(
            earnings,
            account: ref.watch(profileProvider).value?.account.short,
          ),
          _figures([
            _Figure(AppIcons.sol, 'Hoy', earnings.today),
            _Figure(AppIcons.semana, 'Semana', earnings.week),
          ]),
          _figures([
            _Figure(
              AppIcons.calendario,
              '${month[0].toUpperCase()}${month.substring(1)}',
              earnings.month,
            ),
            _Figure(AppIcons.barras, '${now.year}', earnings.year),
          ]),
          _Rus(earnings, month: month),
          Text('Boletas', style: title),
          AppListCard(
            children: [
              for (final receipt in earnings.receipts)
                _receiptRow(context, receipt),
            ],
          ),
          Text('Estado de cuenta', style: title),
          AppListCard(
            children: [
              for (final movement in earnings.movements) _movementRow(movement),
            ],
          ),
          // TODO: descargar el PDF cuando lo genere la API.
          AppButton(
            label: 'Resumen anual',
            icon: AppIcons.descargar,
            style: AppButtonStyle.secondary,
            small: true,
            onPressed: () =>
                showAppSnack(context, 'El resumen estará listo pronto'),
          ),
        ],
      ),
    );
  }

  Widget _figures(List<Widget> pair) => Row(
    spacing: 8,
    children: [for (final figure in pair) Expanded(child: figure)],
  );

  Widget _receiptRow(BuildContext context, Receipt receipt) {
    final issued = receipt.issued;
    final day = formatDay(receipt.date);

    return AppListRow(
      leading: AppIconBox(
        issued ? AppIcons.check : AppIcons.clock,
        background: issued ? AppColors.successSoft : AppColors.warningSoft,
        color: issued ? AppColors.success : AppColors.warning,
      ),
      title: receipt.client,
      titleSize: 13.5,
      detail: '$day · ${issued ? 'Emitida' : 'En cola'}',
      trailing: _amount(formatSoles(receipt.amount)),
      onTap: () => showInfoSheet(
        context,
        title: issued ? 'Boleta ${receipt.number}' : 'Boleta en cola',
        lines: [
          '${receipt.client} · ${formatMoney(receipt.amount)}',
          '${receipt.concept} · $day',
          issued
              ? 'CHAMBA ya la emitió a tu nombre.'
              : 'Se emite sola cuando el cliente pague.',
        ],
      ),
    );
  }

  Widget _movementRow(Movement movement) {
    final out = movement.amount < 0;
    final color = out ? AppColors.error : AppColors.success;

    return AppListRow(
      leading: AppIconBox(
        out ? AppIcons.sale : AppIcons.entra,
        background: out ? AppColors.errorSoft : AppColors.successSoft,
        color: color,
      ),
      title: movement.title,
      titleSize: 13.5,
      detail: movement.detail,
      trailing: _amount(
        '${out ? '−' : '+'} ${formatSoles(movement.amount.abs())}',
        color: color,
      ),
    );
  }

  Widget _amount(String text, {Color color = AppColors.text}) => Text(
    text,
    style: AppText.body(13.5, weight: FontWeight.w700, color: color),
  );
}

class _Payout extends StatelessWidget {
  const _Payout(this.earnings, {required this.account});

  final Earnings earnings;
  final String? account;

  @override
  Widget build(BuildContext context) {
    final jobs = earnings.payoutJobs;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 6,
            children: [
              const AppIcon(AppIcons.calendario, size: 17),
              Expanded(
                child: Text(
                  'Cobras el ${formatLongWeekday(earnings.payday).toLowerCase()}',
                  style: AppText.body(13.5, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              formatMoney(earnings.payout),
              style: AppText.title(32, color: AppColors.onAccent),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _Pill(
                AppIcons.trabajos,
                jobs == 1 ? '1 trabajo' : '$jobs trabajos',
              ),
              if (account != null) _Pill(AppIcons.banco, account!),
              const _Pill(AppIcons.shield, 'Garantizado'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pastilla blanca sobre la tarjeta naranja.
class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.text);

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          AppIcon(icon, size: 14),
          Flexible(
            child: Text(
              text,
              style: AppText.body(12, weight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure(this.icon, this.label, this.amount);

  final AppIcons icon;
  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          spacing: 10,
          children: [
            AppIconBox(
              icon,
              background: AppColors.accentSoft,
              color: AppColors.accent,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatSoles(amount),
                      style: AppText.body(16, weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Cuánto más puede vender este mes. Al tocarla se explica el régimen.
class _Rus extends StatelessWidget {
  const _Rus(this.earnings, {required this.month});

  final Earnings earnings;
  final String month;

  @override
  Widget build(BuildContext context) {
    final over = earnings.overLimit;
    final quota = formatSoles(earnings.rusQuota);
    final limit = formatSoles(earnings.rusLimit);

    return AppListCard(
      children: [
        Semantics(
          button: true,
          child: InkWell(
            onTap: () => showInfoSheet(
              context,
              title: 'Tu Nuevo RUS',
              lines: [
                'Estás en la categoría ${earnings.rusCategory}. En $month '
                    'llevas ${formatSoles(earnings.month)} de $limit.',
                'Tu cuota es $quota al mes. CHAMBA la descuenta el viernes y '
                    'la paga a SUNAT por ti.',
                'Si vendes más de S/ 5 000 al mes, pasas a la categoría 2: '
                    'cuota de S/ 50, hasta S/ 8 000.',
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      AppIconBox(
                        over ? AppIcons.alerta : AppIcons.shield,
                        background: over
                            ? AppColors.errorSoft
                            : AppColors.successSoft,
                        color: over ? AppColors.error : AppColors.success,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              over
                                  ? 'Pasaste el tope del Nuevo RUS'
                                  : 'Nuevo RUS al día',
                              style: AppText.body(14, weight: FontWeight.w700),
                            ),
                            Text(
                              'Cuota $quota · la pagamos por ti',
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
                  AppProgressBar(
                    earnings.rusProgress,
                    color: over ? AppColors.error : AppColors.accent,
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    children: [
                      Text(
                        over
                            ? 'Te contactaremos para subirla'
                            : 'Puedes vender ${formatSoles(earnings.rusLeft)} '
                                  'más',
                        style: AppText.body(12.5, weight: FontWeight.w700),
                      ),
                      Text('tope $limit', style: AppText.caption),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
