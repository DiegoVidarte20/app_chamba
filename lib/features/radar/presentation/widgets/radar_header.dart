import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../domain/radar_board.dart';

/// Cabecera naranja con el saludo, el interruptor y los números.
class RadarHeader extends StatelessWidget {
  const RadarHeader({
    super.key,
    required this.board,
    required this.earnedNow,
    required this.online,
    required this.onOnlineChanged,
  });

  final RadarBoard board;

  /// Lo terminado en esta sesión, que se suma a los números cargados.
  final int earnedNow;
  final bool online;
  final ValueChanged<bool> onOnlineChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.accent,
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.paddingOf(context).top + 18,
        18,
        14,
      ),
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    // Oscuro: el gris de Figma no se lee sobre el naranja.
                    Text(
                      'CHAMBA PRO',
                      style: AppText.overline(color: AppColors.text),
                    ),
                    Text(
                      'Hola, ${board.firstName}',
                      style: AppText.title(20, color: AppColors.onAccent),
                    ),
                  ],
                ),
              ),
              _OnlineSwitch(value: online, onChanged: onOnlineChanged),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              _kpi('Hoy', formatSoles(board.today + earnedNow)),
              _kpi('Semana', formatSoles(board.week + earnedNow)),
              _kpi('Liquidación', formatWeekday(board.payday)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value) {
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.dark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              _fit(
                Text(
                  label,
                  style: AppText.body(
                    11,
                    weight: FontWeight.w600,
                    color: AppColors.onDarkSoft,
                  ),
                ),
              ),
              _fit(
                Text(value, style: AppText.title(15, color: AppColors.onDark)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Con letra grande se achica en vez de cortarse.
  Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, child: child);
}

class _OnlineSwitch extends StatelessWidget {
  const _OnlineSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      toggled: value,
      label: 'En línea',
      excludeSemantics: true,
      onTap: () => onChanged(!value),
      child: GestureDetector(
        key: const Key('radar_online'),
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(
                value ? 'En línea' : 'Desconectado',
                style: AppText.body(12, weight: FontWeight.w700),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 46,
                height: 26,
                padding: const EdgeInsets.all(3),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: value ? AppColors.success : AppColors.dark,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: AppColors.card,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
