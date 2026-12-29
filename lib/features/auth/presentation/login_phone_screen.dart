import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/labeled_field.dart';
import '../domain/auth_repository.dart';
import '../domain/login_draft.dart';
import 'auth_providers.dart';
import 'phone_input_formatter.dart';
import 'widgets/benefit_seals.dart';
import 'widgets/phone_field.dart';
import 'widgets/pro_logo.dart';

/// Figma: 01 · Login · Celular
class LoginPhoneScreen extends ConsumerStatefulWidget {
  const LoginPhoneScreen({super.key});

  @override
  ConsumerState<LoginPhoneScreen> createState() => _LoginPhoneScreenState();
}

class _LoginPhoneScreenState extends ConsumerState<LoginPhoneScreen> {
  final _phone = TextEditingController();
  bool _sending = false;
  String? _error;

  String get _phoneDigits => PhoneInputFormatter.digitsOf(_phone.text);

  bool get _isValid => LoginDraft.isValidPhone(_phoneDigits);

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  /// El registro también empieza verificando el celular.
  void _register() {
    if (_isValid) {
      _sendCode(isNew: true);
    } else {
      setState(() => _error = 'Escribe tu celular para registrarte');
    }
  }

  Future<void> _sendCode({bool isNew = false}) async {
    if (!_isValid || _sending) return;
    FocusScope.of(context).unfocus();
    final draft = LoginDraft(phone: _phoneDigits, isNew: isNew);

    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).requestCode(phone: draft.phone);
      if (!mounted) return;
      ref.read(loginDraftProvider.notifier).save(draft);
      context.go(AppRoutes.loginCode);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // En Figma el logo está a 64 del borde superior, barra de estado incluida.
    final top = math.max(64.0, MediaQuery.viewPaddingOf(context).top + 20);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, top, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 26,
                children: [
                  const _Hero(),
                  LabeledField(
                    'Tu celular',
                    note: 'El mismo con el que te registraste',
                    child: PhoneField(
                      fieldKey: const Key('login_phone'),
                      controller: _phone,
                      semanticLabel: 'Tu celular',
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() => _error = null),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppBottomAction(
            spacing: 10,
            children: [
              if (_error != null) AppErrorText(_error!),
              AppButton(
                label: 'Enviar código por WhatsApp',
                icon: AppIcons.chat,
                loading: _sending,
                onPressed: _isValid ? _sendCode : null,
              ),
              AppButton(
                label: 'Soy nuevo, quiero registrarme',
                style: AppButtonStyle.secondary,
                onPressed: _sending ? null : _register,
              ),
              const _LegalText(),
            ],
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 14,
      children: [
        const ProLogo(),
        Text('CHAMBA PRO', style: AppText.title(16, letterSpacing: 1.28)),
        Text(
          'Tú pones tu precio.\nTe llevas el 100 %.',
          textAlign: TextAlign.center,
          style: AppText.title(26, height: 1.18),
        ),
        const BenefitSeals(),
      ],
    );
  }
}

class _LegalText extends StatelessWidget {
  const _LegalText();

  @override
  Widget build(BuildContext context) {
    // TODO: abrir el documento cuando exista el texto legal.
    return Text.rich(
      const TextSpan(
        text: 'Al continuar aceptas los ',
        children: [
          TextSpan(
            text: 'Términos para técnicos',
            style: TextStyle(
              color: AppColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: AppText.body(
        11,
        weight: FontWeight.w600,
        color: AppColors.textSecondary,
        height: 1.4,
      ),
    );
  }
}
