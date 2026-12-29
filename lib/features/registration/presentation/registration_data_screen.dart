import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../auth/presentation/phone_input_formatter.dart';
import '../domain/registration_draft.dart';
import 'registration_providers.dart';
import 'widgets/district_field.dart';
import 'widgets/district_sheet.dart';
import 'widgets/registration_scaffold.dart';

/// Figma: 03 · Registro · Paso 1 Datos
class RegistrationDataScreen extends ConsumerStatefulWidget {
  const RegistrationDataScreen({super.key});

  @override
  ConsumerState<RegistrationDataScreen> createState() =>
      _RegistrationDataScreenState();
}

class _RegistrationDataScreenState
    extends ConsumerState<RegistrationDataScreen> {
  late final TextEditingController _name;
  late final TextEditingController _dni;

  RegistrationNotifier get _notifier => ref.read(registrationProvider.notifier);

  @override
  void initState() {
    super.initState();
    final draft = ref.read(registrationProvider);
    _name = TextEditingController(text: draft.name);
    _dni = TextEditingController(text: draft.dni);
  }

  @override
  void dispose() {
    _name.dispose();
    _dni.dispose();
    super.dispose();
  }

  Future<void> _chooseDistrict() async {
    FocusScope.of(context).unfocus();
    final district = await showDistrictSheet(
      context,
      selected: ref.read(registrationProvider).district,
    );
    if (district == null || !mounted) return;
    _notifier.edit((d) => d.copyWith(district: district));
  }

  void _showRules() => showInfoSheet(
    context,
    title: 'Las reglas de CHAMBA',
    lines: const [
      'Cero efectivo: todo se cobra por la app.',
      'Si cobras por fuera, recibes un strike.',
      'CHAMBA emite tus boletas y paga tu cuota a SUNAT con el mandato que '
          'firmas al final del registro.',
    ],
  );

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(registrationProvider);

    // Es la primera pantalla de la pila: el botón atrás va al login.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.login);
      },
      child: RegistrationScaffold(
        step: RegistrationStep.data,
        onBack: () => context.go(AppRoutes.login),
        onContinue: draft.isComplete(RegistrationStep.data)
            ? () => context.push(AppRoutes.registerIdentity)
            : null,
        children: [
          LabeledField('Celular', child: _VerifiedPhone(draft.phone)),
          LabeledField(
            'Nombre completo',
            child: AppTextField(
              key: const Key('register_name'),
              controller: _name,
              semanticLabel: 'Nombre completo',
              hint: 'Como aparece en tu DNI',
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              onChanged: (v) => _notifier.edit((d) => d.copyWith(name: v)),
            ),
          ),
          LabeledField(
            'DNI',
            child: AppTextField(
              key: const Key('register_dni'),
              controller: _dni,
              semanticLabel: 'DNI',
              hint: '8 dígitos',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: digitsOnly(8),
              onChanged: (v) => _notifier.edit((d) => d.copyWith(dni: v)),
            ),
          ),
          LabeledField(
            'Distrito donde vives',
            note: 'Te mostramos trabajos cerca de aquí',
            child: DistrictField(
              district: draft.district,
              onTap: _chooseDistrict,
            ),
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: AppCheckbox(
                  'Acepto las reglas de CHAMBA',
                  value: draft.acceptsRules,
                  onChanged: (v) =>
                      _notifier.edit((d) => d.copyWith(acceptsRules: v)),
                ),
              ),
              AppLink('Ver reglas', onTap: _showRules),
            ],
          ),
        ],
      ),
    );
  }
}

/// Celular que ya se confirmó con el código: no se edita.
class _VerifiedPhone extends StatelessWidget {
  const _VerifiedPhone(this.phone);

  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              '+51 ${PhoneInputFormatter.format(phone)}',
              style: AppText.body(14),
            ),
          ),
          Text(
            '✓ Verificado',
            style: AppText.body(
              12,
              weight: FontWeight.w700,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
