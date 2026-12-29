import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/contact_guard.dart';
import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';
import '../../../core/media/pick_media.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_area.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../../core/widgets/locked_field.dart';
import '../../auth/presentation/phone_input_formatter.dart';
import '../../auth/presentation/widgets/change_phone_sheet.dart';
import '../../registration/presentation/widgets/district_sheet.dart';
import '../domain/profile_repository.dart';
import '../domain/technician_profile.dart';
import 'profile_providers.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_form_scaffold.dart';
import 'widgets/profile_scope.dart';

/// Figma: 15b · Editar perfil
class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) => ProfileScope(builder: _Form.new);
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.profile);

  final TechnicianProfile profile;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final TextEditingController _about;
  late String _phone;
  late List<Trade> _trades;
  late List<String> _zones;
  MediaFile? _photo;
  bool _allTrades = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _about = TextEditingController(text: profile.about);
    _phone = profile.phone;
    _trades = profile.trades;
    _zones = profile.zones;
    _photo = profile.photo;
  }

  @override
  void dispose() {
    _about.dispose();
    super.dispose();
  }

  bool get _changed {
    final profile = widget.profile;
    return _phone != profile.phone ||
        !listEquals(_trades, profile.trades) ||
        !listEquals(_zones, profile.zones) ||
        !identical(_photo, profile.photo) ||
        _about.text.trim() != profile.about;
  }

  bool get _sharesContact => sharesContact(_about.text);

  Future<void> _changePhoto() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) setState(() => _photo = photo);
  }

  Future<void> _changePhone() async {
    final phone = await showChangePhoneSheet(context, current: _phone);
    if (phone != null && mounted) setState(() => _phone = phone);
  }

  void _toggle(Trade trade) {
    final trades = toggleTrade(_trades, trade);
    if (trades == null) {
      showAppSnack(context, 'Máximo $maxTrades. Quita uno para elegir otro.');
    } else if (trades.isEmpty) {
      showAppSnack(context, 'Deja al menos un oficio.');
    } else {
      setState(() => _trades = trades);
    }
  }

  void _removeZone(String zone) {
    if (_zones.length == 1) {
      showAppSnack(context, 'Deja al menos una zona.');
    } else {
      setState(() => _zones = [..._zones]..remove(zone));
    }
  }

  Future<void> _addZone() async {
    final district = await showDistrictSheet(
      context,
      title: '¿Dónde más trabajas?',
    );
    if (district == null || !mounted || _zones.contains(district.name)) return;
    setState(() => _zones = [..._zones, district.name]);
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(profileProvider.notifier)
          .save(
            widget.profile.copyWith(
              phone: _phone,
              trades: _trades,
              zones: _zones,
              about: _about.text.trim(),
              photo: _photo,
            ),
          );
      if (!mounted) return;
      showAppSnack(context, 'Cambios guardados');
      context.pop();
    } on ProfileException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = AppText.body(13, weight: FontWeight.w700);

    return ProfileFormScaffold(
      title: 'Editar perfil',
      action: 'Guardar cambios',
      onAction: _changed && !_sharesContact ? _save : null,
      loading: _saving,
      error: _error,
      children: [
        _photoPicker(),
        LabeledField(
          'Nombre',
          note: 'Viene de tu DNI, no se puede cambiar',
          child: LockedField(widget.profile.name),
        ),
        LabeledField(
          'Celular',
          child: LockedField(
            '+51 ${PhoneInputFormatter.format(_phone)}',
            trailing: AppLink('Cambiar', onTap: _changePhone),
          ),
        ),
        Text('Oficios', style: label),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final trade in [
              ..._trades,
              if (_allTrades)
                for (final t in Trade.values)
                  if (!_trades.contains(t)) t,
            ])
              AppChip(
                trade == _trades.first ? '★ ${trade.label}' : trade.label,
                selected: _trades.contains(trade),
                onTap: () => _toggle(trade),
              ),
            if (!_allTrades)
              AppChip('+ Más', onTap: () => setState(() => _allTrades = true)),
          ],
        ),
        Text('Zona donde trabajas', style: label),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final zone in _zones)
              AppChip(zone, selected: true, onTap: () => _removeZone(zone)),
            AppChip('+ Agregar', onTap: _addZone),
          ],
        ),
        AppTextArea(
          controller: _about,
          label: 'Sobre mí',
          hint: 'Cuéntale al cliente tu experiencia',
          onChanged: (_) => setState(() {}),
        ),
        if (_sharesContact)
          Text(
            contactWarning,
            style: AppText.note.copyWith(color: AppColors.error),
          ),
      ],
    );
  }

  Widget _photoPicker() => Center(
    child: Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _changePhoto,
        child: Column(
          spacing: 6,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ProfileAvatar(
                  initials: widget.profile.initials,
                  photo: _photo,
                  size: 72,
                ),
                Positioned(
                  left: 48,
                  top: 48,
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.screen, width: 2),
                    ),
                    child: const AppIcon(
                      AppIcons.cam,
                      size: 13,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'Cambiar foto',
              style: AppText.body(
                12,
                weight: FontWeight.w700,
              ).copyWith(decoration: TextDecoration.underline),
            ),
          ],
        ),
      ),
    ),
  );
}
