import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/labeled_field.dart';
import '../domain/registration_draft.dart';
import '../domain/registration_repository.dart';
import 'registration_providers.dart';
import 'widgets/registration_scaffold.dart';

/// Figma: 07 · Registro · Paso 5 SUNAT
class RegistrationSunatScreen extends ConsumerStatefulWidget {
  const RegistrationSunatScreen({super.key});

  @override
  ConsumerState<RegistrationSunatScreen> createState() =>
      _RegistrationSunatScreenState();
}

class _RegistrationSunatScreenState
    extends ConsumerState<RegistrationSunatScreen> {
  static const _rucLength = 11;

  late final TextEditingController _ruc;
  late final TextEditingController _user;
  late final TextEditingController _password;
  bool _showPassword = false;
  bool _sending = false;
  String? _error;

  RegistrationNotifier get _notifier => ref.read(registrationProvider.notifier);

  @override
  void initState() {
    super.initState();
    final draft = ref.read(registrationProvider);
    _ruc = TextEditingController(text: draft.ruc);
    _user = TextEditingController(text: draft.solUser);
    _password = TextEditingController(text: draft.solPassword);
  }

  @override
  void dispose() {
    _ruc.dispose();
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _notifier.submit();
      if (mounted) context.go(AppRoutes.registerReview);
    } on RegistrationException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(registrationProvider);

    return RegistrationScaffold(
      step: RegistrationStep.sunat,
      actionLabel: 'Enviar a revisión',
      loading: _sending,
      error: _error,
      onContinue: draft.isComplete(RegistrationStep.sunat) ? _submit : null,
      children: [
        const _RusSummary(),
        AppSegmented<bool>(
          segments: const [
            (value: true, label: 'Ya tengo RUC', icon: null, color: null),
            (value: false, label: 'Aún no tengo', icon: null, color: null),
          ],
          selected: draft.hasRuc,
          onSelected: (v) => _notifier.edit((d) => d.copyWith(hasRuc: v)),
        ),
        if (draft.hasRuc) _rucField(draft),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in RusCategory.values)
              AppChip(
                category.label,
                selected: draft.rusCategory == category,
                onTap: () =>
                    _notifier.edit((d) => d.copyWith(rusCategory: category)),
              ),
          ],
        ),
        if (draft.hasRuc)
          ..._solFields()
        else
          AppCheckbox(
            'Autorizo a CHAMBA a inscribirme en el Nuevo RUS con mi DNI',
            value: draft.authorizesRus,
            onChanged: (v) =>
                _notifier.edit((d) => d.copyWith(authorizesRus: v)),
          ),
        AppCheckbox(
          'Firmo el mandato de gestión tributaria (lo puedo revocar)',
          value: draft.signsMandate,
          onChanged: (v) => _notifier.edit((d) => d.copyWith(signsMandate: v)),
        ),
      ],
    );
  }

  Widget _rucField(RegistrationDraft draft) {
    final mismatch = draft.ruc.length == _rucLength && !draft.isValidRuc;

    return LabeledField(
      'RUC (10 + DNI)',
      note: mismatch ? 'Debe ser 10, tu DNI (${draft.dni}) y un dígito' : null,
      child: AppTextField(
        key: const Key('register_ruc'),
        controller: _ruc,
        semanticLabel: 'RUC',
        hint: '11 dígitos',
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.next,
        inputFormatters: digitsOnly(_rucLength),
        onChanged: (v) => _notifier.edit((d) => d.copyWith(ruc: v)),
      ),
    );
  }

  List<Widget> _solFields() => [
    LabeledField(
      'Usuario secundario SOL',
      child: AppTextField(
        key: const Key('register_sol_user'),
        controller: _user,
        semanticLabel: 'Usuario secundario SOL',
        hint: 'Por ejemplo, CHAMBA01',
        textCapitalization: TextCapitalization.characters,
        textInputAction: TextInputAction.next,
        onChanged: (v) => _notifier.edit((d) => d.copyWith(solUser: v)),
      ),
    ),
    LabeledField(
      'Clave del usuario secundario',
      child: AppTextField(
        key: const Key('register_sol_password'),
        controller: _password,
        semanticLabel: 'Clave del usuario secundario',
        obscureText: !_showPassword,
        // Evita que el teclado sugiera o aprenda la clave.
        keyboardType: TextInputType.visiblePassword,
        textInputAction: TextInputAction.done,
        onChanged: (v) => _notifier.edit((d) => d.copyWith(solPassword: v)),
        suffix: IconButton(
          tooltip: _showPassword ? 'Ocultar clave' : 'Mostrar clave',
          onPressed: () => setState(() => _showPassword = !_showPassword),
          icon: AppIcon(
            AppIcons.ojo,
            size: 18,
            color: _showPassword ? AppColors.text : AppColors.textSecondary,
          ),
        ),
      ),
    ),
    Align(
      alignment: Alignment.centerLeft,
      child: AppLink(
        '¿Cómo creo el usuario secundario? ›',
        onTap: () => showInfoSheet(
          context,
          title: 'Crea tu usuario secundario',
          numbered: true,
          lines: const [
            'Entra a SUNAT Operaciones en Línea con tu Clave SOL.',
            'Busca la administración de usuarios secundarios y crea uno nuevo.',
            'Ponle un usuario y una clave distinta a tu Clave SOL.',
            'Dale solo los permisos para emitir boletas y pagar tu cuota.',
            'Escribe aquí ese usuario y esa clave. Nunca tu Clave SOL '
                'principal.',
          ],
        ),
      ),
    ),
  ];
}

class _RusSummary extends StatelessWidget {
  const _RusSummary();

  static const _points = [
    (AppIcons.moneda, 'Cuota fija desde S/ 20 al mes'),
    (AppIcons.documento, 'Sin IGV ni declaración anual'),
    (AppIcons.banco, 'CHAMBA paga la cuota por ti'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.soft,
      spacing: 8,
      children: [
        for (final (icon, text) in _points)
          Row(
            spacing: 10,
            children: [
              AppIcon(icon, size: 18),
              Expanded(
                child: Text(
                  text,
                  style: AppText.body(13, weight: FontWeight.w600),
                ),
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: AppLink(
            'Ver detalle',
            onTap: () => showInfoSheet(
              context,
              title: 'El Nuevo RUS en simple',
              lines: const [
                'Todos los técnicos de CHAMBA trabajan con RUC 10 en el Nuevo '
                    'RUS y emiten boletas electrónicas.',
                'Pagas una cuota fija: S/ 20 al mes si vendes hasta S/ 5 000, '
                    'o S/ 50 hasta S/ 8 000.',
                'CHAMBA emite tus boletas, descuenta la cuota de tu '
                    'liquidación y la paga a SUNAT por ti.',
              ],
            ),
          ),
        ),
      ],
    );
  }
}
