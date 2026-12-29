import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_error_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/auth_repository.dart';
import '../../domain/login_draft.dart';
import '../auth_providers.dart';
import '../phone_input_formatter.dart';
import 'phone_field.dart';
import 'verify_code_sheet.dart';

/// Pide un celular nuevo y lo verifica. Devuelve sus 9 dígitos, o null.
Future<String?> showChangePhoneSheet(
  BuildContext context, {
  required String current,
}) async {
  final phone = await showAppSheet<String>(
    context,
    (context) => _NewPhone(current),
  );
  if (phone == null || !context.mounted) return null;
  return await showVerifyCodeSheet(context, phone) ? phone : null;
}

class _NewPhone extends ConsumerStatefulWidget {
  const _NewPhone(this.current);

  final String current;

  @override
  ConsumerState<_NewPhone> createState() => _NewPhoneState();
}

class _NewPhoneState extends ConsumerState<_NewPhone> {
  final _phone = TextEditingController();
  bool _sending = false;
  String? _error;

  String get _digits => PhoneInputFormatter.digitsOf(_phone.text);

  bool get _isValid =>
      LoginDraft.isValidPhone(_digits) && _digits != widget.current;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_isValid) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).requestCode(phone: _digits);
      if (mounted) Navigator.pop(context, _digits);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Tu celular nuevo', style: AppText.title(18)),
        PhoneField(
          fieldKey: const Key('new_phone'),
          controller: _phone,
          semanticLabel: 'Tu celular nuevo',
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() => _error = null),
        ),
        if (_error != null) AppErrorText(_error!),
        AppButton(
          label: 'Enviar código por WhatsApp',
          icon: AppIcons.chat,
          loading: _sending,
          onPressed: _isValid ? _send : null,
        ),
      ],
    );
  }
}
