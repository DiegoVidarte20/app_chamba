import '../../../core/domain/pricing.dart';
import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';
import '../../../core/media/photo_slots.dart';

/// Banco y el código con el que empiezan sus CCI.
enum Bank {
  bcp('BCP', '002'),
  interbank('Interbank', '003'),
  bbva('BBVA', '011'),
  scotiabank('Scotiabank', '009'),
  nacion('Banco de la Nación', '018'),
  banbif('BanBif', '038'),
  pichincha('Banco Pichincha', '035');

  const Bank(this.label, this.cciPrefix);

  final String label;
  final String cciPrefix;
}

enum AccountType {
  savings('Ahorros'),
  checking('Corriente');

  const AccountType(this.label);

  final String label;
}

/// Cuenta donde cobra. Solo se guarda el final: el número completo queda en el
/// servidor.
class PayoutAccount {
  const PayoutAccount(this.bank, this.type, this.ending);

  final Bank bank;
  final AccountType type;
  final String ending;

  /// "BCP ····4821"
  String get short => '${bank.label} ····$ending';

  /// "BCP · Ahorros ····4821"
  String get long => '${bank.label} · ${type.label} ····$ending';
}

/// Datos de la cuenta nueva, solo mientras se envían.
class PayoutAccountForm {
  const PayoutAccountForm({
    required this.bank,
    required this.type,
    required this.number,
    required this.cci,
  });

  static const cciLength = 20;

  final Bank bank;
  final AccountType type;
  final String number;
  final String cci;

  static bool isValidNumber(String value) =>
      RegExp(r'^\d{10,20}$').hasMatch(value);

  static bool isValidCci(String value, Bank bank) =>
      value.length == cciLength && value.startsWith(bank.cciPrefix);

  PayoutAccount get saved =>
      PayoutAccount(bank, type, number.substring(number.length - 4));
}

/// Trabajo de la galería. El técnico decide si se ve en su perfil.
class PortfolioWork {
  const PortfolioWork(this.title, {this.visible = true});

  final String title;
  final bool visible;
}

enum NoticeTarget { jobs, earnings }

class ProfileNotice {
  const ProfileNotice({
    required this.title,
    required this.text,
    required this.time,
    required this.target,
    this.read = false,
  });

  final String title;
  final String text;
  final DateTime time;

  /// Qué pestaña abre.
  final NoticeTarget target;
  final bool read;

  ProfileNotice asRead() => ProfileNotice(
    title: title,
    text: text,
    time: time,
    target: target,
    read: true,
  );
}

class TechnicianProfile {
  const TechnicianProfile({
    required this.name,
    required this.phone,
    required this.level,
    required this.rating,
    required this.jobs,
    required this.trades,
    required this.zones,
    required this.about,
    required this.eliteProgress,
    required this.verifiedWorks,
    required this.works,
    required this.notices,
    required this.account,
    required this.ruc,
    required this.rusCategory,
    required this.approvedOn,
    required this.culName,
    this.photo,
    this.gallery = const [null, null, null, null],
    this.identityInReview = false,
    this.culInReview = false,
    this.accessRevoked = false,
  });

  final String name;

  /// 9 dígitos, sin +51.
  final String phone;
  final TechnicianLevel level;
  final String rating;
  final int jobs;

  /// El primero es el principal.
  final List<Trade> trades;

  /// Distritos donde trabaja.
  final List<String> zones;
  final String about;

  /// De 0 a 1.
  final double eliteProgress;
  final int verifiedWorks;
  final List<PortfolioWork> works;
  final List<ProfileNotice> notices;
  final PayoutAccount account;
  final String ruc;
  final int rusCategory;

  /// Cuándo se aprobaron los documentos actuales.
  final DateTime approvedOn;
  final String culName;
  final MediaFile? photo;

  /// Un espacio por cuadro; null si está libre. Para tener más cuadros basta
  /// con agrandar la lista.
  final PhotoSlots gallery;

  /// Mientras se revisa lo nuevo, siguen valiendo los documentos actuales.
  final bool identityInReview;
  final bool culInReview;

  /// Retiró el mandato: no puede recibir trabajos.
  final bool accessRevoked;

  String get initials =>
      name.split(' ').take(2).map((word) => word[0]).join().toUpperCase();

  int get unread => notices.where((n) => !n.read).length;

  TechnicianProfile copyWith({
    String? phone,
    List<Trade>? trades,
    List<String>? zones,
    String? about,
    List<PortfolioWork>? works,
    List<ProfileNotice>? notices,
    PayoutAccount? account,
    MediaFile? photo,
    PhotoSlots? gallery,
    bool? identityInReview,
    bool? culInReview,
    bool? accessRevoked,
  }) => TechnicianProfile(
    name: name,
    phone: phone ?? this.phone,
    level: level,
    rating: rating,
    jobs: jobs,
    trades: trades ?? this.trades,
    zones: zones ?? this.zones,
    about: about ?? this.about,
    eliteProgress: eliteProgress,
    verifiedWorks: verifiedWorks,
    works: works ?? this.works,
    notices: notices ?? this.notices,
    account: account ?? this.account,
    ruc: ruc,
    rusCategory: rusCategory,
    approvedOn: approvedOn,
    culName: culName,
    photo: photo ?? this.photo,
    gallery: gallery ?? this.gallery,
    identityInReview: identityInReview ?? this.identityInReview,
    culInReview: culInReview ?? this.culInReview,
    accessRevoked: accessRevoked ?? this.accessRevoked,
  );
}
