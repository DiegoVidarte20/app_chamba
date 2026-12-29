import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';
import '../../../core/media/photo_slots.dart';
import 'district.dart';
import 'exam.dart';

enum RegistrationStep {
  data('Tus datos', 'Paso 1 de 5 · ~5 min en total'),
  identity('Tu identidad', 'Paso 2 de 5'),
  trade('Tu oficio', 'Paso 3 de 5'),
  exam('Examen', 'Paso 4 de 5 · seguridad y reglas'),
  sunat('SUNAT', 'Paso 5 de 5 · Nuevo RUS');

  const RegistrationStep(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

enum IdentityFile { dniFront, dniBack, selfie, cul }

enum RusCategory {
  one('Cat. 1 · hasta S/ 5 000'),
  two('Cat. 2 · hasta S/ 8 000');

  const RusCategory(this.label);

  final String label;
}

/// Lo que el técnico va llenando en los 5 pasos.
class RegistrationDraft {
  const RegistrationDraft({
    this.phone = '',
    this.name = '',
    this.dni = '',
    this.district,
    this.acceptsRules = false,
    this.files = const {},
    this.trades = const [],
    this.workPhotos = const [null, null, null],
    this.answers = const {},
    this.hasRuc = true,
    this.ruc = '',
    this.rusCategory = RusCategory.one,
    this.solUser = '',
    this.solPassword = '',
    this.authorizesRus = false,
    this.signsMandate = false,
  });


  /// Celular ya verificado con el código. Vacío si aún no pasó por ahí.
  final String phone;
  final String name;
  final String dni;
  final District? district;
  final bool acceptsRules;

  final Map<IdentityFile, MediaFile> files;

  /// El primero es el principal.
  final List<Trade> trades;

  /// Hay que llenar todos los cuadros.
  final PhotoSlots workPhotos;

  /// Pregunta → opción elegida.
  final Map<int, int> answers;

  final bool hasRuc;
  final String ruc;
  final RusCategory rusCategory;
  final String solUser;
  final String solPassword;

  /// Sin RUC: permite que CHAMBA lo inscriba en el Nuevo RUS.
  final bool authorizesRus;
  final bool signsMandate;

  static bool isValidDni(String value) => RegExp(r'^\d{8}$').hasMatch(value);

  /// RUC de persona: 10 + DNI + un dígito. Que exista lo confirma el servidor.
  bool get isValidRuc => RegExp('^10$dni\\d\$').hasMatch(ruc);

  bool isComplete(RegistrationStep step) => switch (step) {
    RegistrationStep.data =>
      name.trim().contains(' ') &&
          isValidDni(dni) &&
          district != null &&
          acceptsRules,
    RegistrationStep.identity => IdentityFile.values.every(files.containsKey),
    RegistrationStep.trade =>
      trades.isNotEmpty && freeSlots(workPhotos) == 0,
    RegistrationStep.exam => answers.length == examQuestions.length,
    RegistrationStep.sunat =>
      signsMandate &&
          (hasRuc
              ? isValidRuc && solUser.trim().isNotEmpty && solPassword.isNotEmpty
              : authorizesRus),
  };

  RegistrationDraft copyWith({
    String? name,
    String? dni,
    District? district,
    bool? acceptsRules,
    Map<IdentityFile, MediaFile>? files,
    List<Trade>? trades,
    PhotoSlots? workPhotos,
    Map<int, int>? answers,
    bool? hasRuc,
    String? ruc,
    RusCategory? rusCategory,
    String? solUser,
    String? solPassword,
    bool? authorizesRus,
    bool? signsMandate,
  }) => RegistrationDraft(
    phone: phone,
    name: name ?? this.name,
    dni: dni ?? this.dni,
    district: district ?? this.district,
    acceptsRules: acceptsRules ?? this.acceptsRules,
    files: files ?? this.files,
    trades: trades ?? this.trades,
    workPhotos: workPhotos ?? this.workPhotos,
    answers: answers ?? this.answers,
    hasRuc: hasRuc ?? this.hasRuc,
    ruc: ruc ?? this.ruc,
    rusCategory: rusCategory ?? this.rusCategory,
    solUser: solUser ?? this.solUser,
    solPassword: solPassword ?? this.solPassword,
    authorizesRus: authorizesRus ?? this.authorizesRus,
    signsMandate: signsMandate ?? this.signsMandate,
  );
}
