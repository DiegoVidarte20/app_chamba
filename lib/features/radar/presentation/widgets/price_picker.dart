import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_option_row.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';

/// Precio con − y +, montos rápidos, y tocando el número se escribe otro.
class PricePicker extends StatelessWidget {
  const PricePicker({
    super.key,
    required this.soles,
    required this.quickAmounts,
    required this.onChanged,
  });

  static const min = 20;
  static const max = 5000;
  static const _step = 5;

  final int soles;
  final List<int> quickAmounts;
  final ValueChanged<int> onChanged;

  Future<void> _write(BuildContext context) async {
    final value = await showAppSheet<int>(
      context,
      (context) => const _AmountForm(),
    );
    if (value != null) onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            _button('−', 'Bajar precio', soles - _step),
            Expanded(
              child: Semantics(
                button: true,
                hint: 'Escribir otro monto',
                child: InkWell(
                  onTap: () => _write(context),
                  borderRadius: BorderRadius.circular(12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatSoles(soles * 100),
                      style: AppText.title(32),
                    ),
                  ),
                ),
              ),
            ),
            _button('+', 'Subir precio', soles + _step),
          ],
        ),
        AppOptionRow<int>(
          spacing: 6,
          options: [for (final amount in quickAmounts) (amount, '$amount')],
          selected: soles,
          onSelected: onChanged,
        ),
      ],
    );
  }

  Widget _button(String symbol, String tooltip, int next) {
    return IconButton(
      tooltip: tooltip,
      onPressed: next < min || next > max ? null : () => onChanged(next),
      icon: Text(
        symbol,
        textScaler: TextScaler.noScaling,
        style: AppText.body(20, weight: FontWeight.w700),
      ),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.card,
        fixedSize: const Size.square(44),
        minimumSize: const Size.square(44),
        padding: EdgeInsets.zero,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    );
  }
}

class _AmountForm extends StatefulWidget {
  const _AmountForm();

  @override
  State<_AmountForm> createState() => _AmountFormState();
}

class _AmountFormState extends State<_AmountForm> {
  final _amount = TextEditingController();

  int? get _valid {
    final value = int.tryParse(_amount.text);
    return value != null && value >= PricePicker.min && value <= PricePicker.max
        ? value
        : null;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (_valid != null) Navigator.pop(context, _valid);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text('¿Cuánto quieres ganar?', style: AppText.title(18)),
        AppTextField(
          key: const Key('quote_amount'),
          controller: _amount,
          semanticLabel: 'Monto en soles',
          hint: 'Monto en soles, sin céntimos',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: digitsOnly(4),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _save(),
        ),
        Text(
          'Entre ${formatSoles(PricePicker.min * 100)} y '
          '${formatSoles(PricePicker.max * 100)}',
          style: AppText.note,
        ),
        AppButton(label: 'Listo', onPressed: _valid == null ? null : _save),
      ],
    );
  }
}
