import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../domain/district.dart';

/// Figma: 03b · Registro · Elegir distrito
Future<District?> showDistrictSheet(
  BuildContext context, {
  District? selected,
  String title = '¿En qué distrito vives?',
}) => showModalBottomSheet<District>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: true,
  showDragHandle: true,
  backgroundColor: AppColors.card,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.72,
      child: _DistrictSheet(selected: selected, title: title),
    ),
  ),
);

class _DistrictSheet extends StatefulWidget {
  const _DistrictSheet({required this.selected, required this.title});

  final District? selected;
  final String title;

  @override
  State<_DistrictSheet> createState() => _DistrictSheetState();
}

class _DistrictSheetState extends State<_DistrictSheet> {
  String _query = '';
  bool _locationNotice = false;

  @override
  Widget build(BuildContext context) {
    final found = District.all.where((d) => d.matches(_query)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 6, 4),
          child: Row(
            children: [
              Expanded(
                child: Text(widget.title, style: AppText.title(18)),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.pop(context),
                icon: const AppIcon(
                  AppIcons.cerrar,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              18,
              0,
              18,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              _search(),
              const SizedBox(height: 12),
              _useLocation(),
              if (_locationNotice)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Todavía no está disponible. Elígelo de la lista.',
                    style: AppText.note,
                  ),
                ),
              if (found.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: Text(
                    'No encontramos ese distrito',
                    textAlign: TextAlign.center,
                    style: AppText.note,
                  ),
                ),
              for (final (i, district) in found.indexed) ...[
                if (i == 0 || found[i - 1].zone != district.zone)
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 4),
                    child: Text(
                      district.zone.label.toUpperCase(),
                      style: AppText.overline(),
                    ),
                  ),
                _DistrictRow(
                  district: district,
                  selected: district.name == widget.selected?.name,
                  onTap: () => Navigator.pop(context, district),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _search() {
    return Semantics(
      label: 'Buscar distrito',
      child: TextField(
        onChanged: (value) => setState(() => _query = value),
        textInputAction: TextInputAction.search,
        style: AppText.body(14),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.soft,
          hintText: 'Buscar distrito',
          hintStyle: AppText.body(14, color: AppColors.textSecondary),
          constraints: const BoxConstraints(minHeight: 46),
          contentPadding: const EdgeInsets.symmetric(vertical: 13.4),
          prefixIcon: const Padding(
            padding: EdgeInsets.only(left: 12, right: 8),
            child: AppIcon(
              AppIcons.lupa,
              size: 17,
              color: AppColors.textSecondary,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minHeight: 40),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  /// Falta el GPS: por ahora solo avisa.
  Widget _useLocation() {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _locationNotice = true),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            child: Row(
              spacing: 10,
              children: [
                const AppIcon(AppIcons.ubicacion, size: 18),
                Expanded(
                  child: Text(
                    'Usar mi ubicación',
                    style: AppText.body(13.5, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DistrictRow extends StatelessWidget {
  const _DistrictRow({
    required this.district,
    required this.selected,
    required this.onTap,
  });

  final District district;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.soft : AppColors.card,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Text(
                      district.name,
                      style: AppText.body(
                        14,
                        weight: selected ? FontWeight.w700 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (selected) const AppIcon(AppIcons.check, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
