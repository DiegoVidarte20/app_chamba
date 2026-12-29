import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/code_input.dart';
import '../../../core/widgets/icon_note.dart';
import '../../earnings/presentation/earnings_providers.dart';
import '../../jobs/presentation/jobs_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../radar/presentation/radar_providers.dart';
import '../../registration/presentation/registration_providers.dart';
import '../domain/auth_repository.dart';
import '../domain/login_draft.dart';
import 'auth_providers.dart';

/// Figma: 02 · Login · Código OTP
class LoginCodeScreen extends ConsumerStatefulWidget {
  const LoginCodeScreen({super.key, required this.draft});

  final LoginDraft draft;

  @override
  ConsumerState<LoginCodeScreen> createState() => _LoginCodeScreenState();
}

class _LoginCodeScreenState extends ConsumerState<LoginCodeScreen> {
  static const _resendSeconds = 45;

  final _code = TextEditingController();
  late final _changeTap = TapGestureRecognizer()..onTap = _changePhone;
  late final _resendTap = TapGestureRecognizer()..onTap = _resend;
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  bool get _isComplete => _code.text.length == LoginDraft.codeLength;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _changeTap.dispose();
    _resendTap.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  void _changePhone() => context.go(AppRoutes.login);

  Future<void> _resend() async {
    if (_resending) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .requestCode(phone: widget.draft.phone);
      if (!mounted) return;
      setState(() {
        _code.clear();
        _startCountdown();
      });
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _verify() async {
    if (!_isComplete || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(phone: widget.draft.phone, code: _code.text);
      if (!mounted) return;
      if (widget.draft.isNew) {
        ref.read(registrationProvider.notifier).start(widget.draft.phone);
        context.go(AppRoutes.register);
      } else {
        // Cada sesión carga sus propios datos, no los de quien entró antes.
        ref
          ..invalidate(radarProvider)
          ..invalidate(jobsProvider)
          ..invalidate(profileProvider)
          ..invalidate(onlineProvider);
        reloadEarnings(ref);
        ref.read(sessionProvider.notifier).start();
        context.go(AppRoutes.radar);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _code.clear();
        _error = e.message;
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Ingresa el código', onBack: _changePhone),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    _sentTo(),
                    CodeInput(
                      controller: _code,
                      length: LoginDraft.codeLength,
                      enabled: !_verifying,
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) => _verify(),
                    ),
                    _resendText(),
                    if (_error != null) AppErrorText(_error!),
                    AppButton(
                      label: widget.draft.isNew ? 'Continuar' : 'Entrar',
                      loading: _verifying,
                      onPressed: _isComplete ? _verify : null,
                    ),
                    const IconNote(
                      'No compartas este código, ni con un cliente.',
                      iconSize: 15,
                      iconColor: AppColors.text,
                      spacing: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sentTo() {
    const strong = TextStyle(
      color: AppColors.text,
      fontWeight: FontWeight.w700,
    );

    return Text.rich(
      TextSpan(
        text: 'Lo enviamos por WhatsApp al ',
        children: [
          TextSpan(text: widget.draft.maskedPhone, style: strong),
          const TextSpan(text: ' · '),
          TextSpan(
            text: 'Cambiar',
            style: strong.copyWith(decoration: TextDecoration.underline),
            recognizer: _changeTap,
          ),
        ],
      ),
      style: AppText.body(14, color: AppColors.textSecondary, height: 1.4),
    );
  }

  Widget _resendText() {
    const strong = TextStyle(
      color: AppColors.text,
      fontWeight: FontWeight.w700,
    );
    final waiting = _secondsLeft > 0;

    return Text.rich(
      TextSpan(
        text: waiting ? '¿No te llegó? Reenviar en ' : '¿No te llegó? ',
        children: [
          waiting
              ? TextSpan(
                  text: '0:${_secondsLeft.toString().padLeft(2, '0')}',
                  style: strong,
                )
              : TextSpan(
                  text: _resending ? 'Enviando…' : 'Reenviar',
                  style: strong.copyWith(
                    decoration: TextDecoration.underline,
                  ),
                  recognizer: _resendTap,
                ),
        ],
      ),
      textAlign: TextAlign.center,
      style: AppText.body(
        13,
        weight: FontWeight.w600,
        color: AppColors.textSecondary,
        height: 1.4,
      ),
    );
  }
}
