import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_text.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/code_input.dart';
import '../../domain/auth_repository.dart';
import '../../domain/login_draft.dart';
import '../auth_providers.dart';

/// Pide el código que ya se envió a [phone]. Devuelve si se confirmó.
Future<bool> showVerifyCodeSheet(BuildContext context, String phone) async =>
    await showAppSheet<bool>(context, (context) => _VerifyCode(phone)) ?? false;

class _VerifyCode extends ConsumerStatefulWidget {
  const _VerifyCode(this.phone);

  final String phone;

  @override
  ConsumerState<_VerifyCode> createState() => _VerifyCodeState();
}

class _VerifyCodeState extends ConsumerState<_VerifyCode> {
  final _code = TextEditingController();
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_checking || _code.text.length != LoginDraft.codeLength) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(phone: widget.phone, code: _code.text);
      if (mounted) Navigator.pop(context, true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _code.clear();
        _error = e.message;
      });
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Ingresa el código', style: AppText.title(18)),
        Text(
          'Lo enviamos por WhatsApp al '
          '${LoginDraft(phone: widget.phone).maskedPhone}',
          style: AppText.note,
        ),
        CodeInput(
          controller: _code,
          length: LoginDraft.codeLength,
          enabled: !_checking,
          onChanged: (_) => setState(() => _error = null),
          onSubmitted: (_) => _confirm(),
        ),
        if (_error != null) AppErrorText(_error!),
        AppButton(
          label: 'Confirmar',
          loading: _checking,
          onPressed: _code.text.length == LoginDraft.codeLength
              ? _confirm
              : null,
        ),
      ],
    );
  }
}
