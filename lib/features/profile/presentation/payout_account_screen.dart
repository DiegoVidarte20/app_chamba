import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/locked_field.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../auth/presentation/widgets/verify_code_sheet.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_form_scaffold.dart';
import 'widgets/profile_scope.dart';

/// Figma: 15f · Cuenta para liquidaciones
class PayoutAccountScreen extends StatelessWidget {
  const PayoutAccountScreen({super.key});

  @override
  Widget build(BuildContext context) => ProfileScope(builder: _Account.new);
}

class _Account extends ConsumerStatefulWidget {
  const _Account(this.profile);

  final TechnicianProfile profile;

  @override
  ConsumerState<_Account> createState() => _AccountState();
}

class _AccountState extends ConsumerState<_Account> {
  final _number = TextEditingController();
  final _cci = TextEditingController();
  Bank? _bank;
  AccountType _type = AccountType.savings;
  bool _saving = false;
  String? _error;

  /// Solo si todo está bien escrito.
  PayoutAccountForm? get _form {
    final bank = _bank;
    if (bank == null ||
        !PayoutAccountForm.isValidNumber(_number.text) ||
        !PayoutAccountForm.isValidCci(_cci.text, bank)) {
      return null;
    }
    return PayoutAccountForm(
      bank: bank,
      type: _type,
      number: _number.text,
      cci: _cci.text,
    );
  }

  @override
  void dispose() {
    _number.dispose();
    _cci.dispose();
    super.dispose();
  }

  Future<void> _chooseBank() async {
    FocusScope.of(context).unfocus();
    final bank = await showAppSheet<Bank>(
      context,
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Elige tu banco', style: AppText.title(18)),
          AppListCard(
            children: [
              for (final bank in Bank.values)
                AppListRow(
                  leading: const AppIcon(AppIcons.banco, size: 18),
                  title: bank.label,
                  selected: bank == _bank,
                  trailing: bank == _bank
                      ? const AppIcon(AppIcons.check, size: 18)
                      : null,
                  onTap: () => Navigator.pop(context, bank),
                ),
            ],
          ),
        ],
      ),
    );
    if (bank != null && mounted) setState(() => _bank = bank);
  }

  Future<void> _save(PayoutAccountForm form) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final phone = widget.profile.phone;
      await ref.read(authRepositoryProvider).requestCode(phone: phone);
      if (!mounted) return;
      // Mientras escribe el código no hay nada cargando.
      setState(() => _saving = false);
      if (!await showVerifyCodeSheet(context, phone) || !mounted) return;
      setState(() => _saving = true);
      await ref.read(profileProvider.notifier).changeAccount(form);
      if (!mounted) return;
      showAppSnack(context, 'Cuenta guardada. Aplica desde la próxima.');
      context.pop();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on ProfileException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final form = _form;
    final bank = _bank;
    final cciMismatch =
        bank != null &&
        _cci.text.length == PayoutAccountForm.cciLength &&
        !PayoutAccountForm.isValidCci(_cci.text, bank);

    return ProfileFormScaffold(
      title: 'Cuenta para liquidaciones',
      action: 'Guardar cuenta',
      onAction: form == null ? null : () => _save(form),
      loading: _saving,
      error: _error,
      footnote: 'Te pediremos un código por WhatsApp para confirmar',
      children: [
        AppCard(
          color: AppColors.soft,
          children: [
            Row(
              spacing: 10,
              children: [
                const AppIcon(AppIcons.banco, size: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text('CUENTA ACTUAL', style: AppText.overline()),
                      Text(
                        widget.profile.account.long,
                        style: AppText.body(14, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        LabeledField('Banco', child: _bankField()),
        LabeledField(
          'Tipo de cuenta',
          child: AppSegmented<AccountType>(
            segments: [
              for (final type in AccountType.values)
                (value: type, label: type.label, icon: null, color: null),
            ],
            selected: _type,
            onSelected: (v) => setState(() => _type = v),
          ),
        ),
        LabeledField(
          'Número de cuenta',
          child: AppTextField(
            key: const Key('account_number'),
            controller: _number,
            semanticLabel: 'Número de cuenta',
            hint: 'Sin espacios ni guiones',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: digitsOnly(20),
            onChanged: (_) => setState(() {}),
          ),
        ),
        LabeledField(
          'CCI (20 dígitos)',
          note: cciMismatch
              ? 'Los CCI de ${bank.label} empiezan con ${bank.cciPrefix}'
              : null,
          child: AppTextField(
            key: const Key('account_cci'),
            controller: _cci,
            semanticLabel: 'CCI, 20 dígitos',
            hint: 'Lo ves en la app de tu banco',
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: digitsOnly(PayoutAccountForm.cciLength),
            onChanged: (_) => setState(() {}),
          ),
        ),
        LabeledField('Titular', child: LockedField(widget.profile.name)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const AppIcon(
                AppIcons.alerta,
                size: 15,
                color: AppColors.warning,
              ),
              Expanded(
                child: Text(
                  'Debe estar a tu nombre. Aplica desde la próxima '
                  'liquidación.',
                  style: AppText.note.copyWith(color: AppColors.warning),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _bankField() => Semantics(
    button: true,
    label: 'Banco',
    child: Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      child: InkWell(
        onTap: _chooseBank,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  _bank?.label ?? 'Elige tu banco',
                  style: AppText.body(
                    14,
                    color: _bank == null
                        ? AppColors.textSecondary
                        : AppColors.text,
                  ),
                ),
              ),
              const AppIcon(AppIcons.abajo, size: 18),
            ],
          ),
        ),
      ),
    ),
  );
}
