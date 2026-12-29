import '../../../core/domain/job_slot.dart';
import '../../../core/domain/trade.dart';

/// Oferta de campaña con el precio ya pactado: la toma el primero que acepte.
class FixedPrice {
  const FixedPrice({
    required this.labor,
    required this.price,
    required this.campaign,
    required this.includes,
  });

  /// Lo que recibe el técnico, en céntimos.
  final int labor;

  /// Lo que paga el cliente, en céntimos.
  final int price;
  final String campaign;
  final List<String> includes;
}

enum ArrivalTime {
  min15('15 min'),
  min30('30 min'),
  hour1('1 h'),
  hour2('2 h');

  const ArrivalTime(this.label);

  final String label;
}

/// Oferta que el técnico envía por una solicitud.
class JobOffer {
  const JobOffer({required this.labor, required this.note, this.arrival});

  /// Lo que quiere ganar, en céntimos.
  final int labor;
  final String note;

  /// Null si la visita ya tiene fecha.
  final ArrivalTime? arrival;
}

/// Solicitud de un cliente cercano.
class JobRequest {
  const JobRequest({
    required this.id,
    required this.trade,
    required this.title,
    required this.district,
    required this.distanceKm,
    this.detail = '',
    this.slot,
    this.offers = 0,
    this.verified = false,
    this.company = false,
    this.wantsInvoice = false,
    this.guaranteed = false,
    this.photos = const [],
    this.questions = const [],
    this.quickAmounts = const [80, 100, 110, 120, 150],
    this.fixed,
    this.asked = const {},
    this.myOffer,
  });

  final String id;
  final Trade trade;
  final String title;

  /// La dirección exacta se ve recién al quedarse con el trabajo.
  final String district;
  final double distanceKm;
  final String detail;

  /// Null: lo antes posible.
  final JobSlot? slot;

  /// Ofertas que ya tiene, sin contar la propia.
  final int offers;
  final bool verified;

  /// Edificio o empresa, no una persona.
  final bool company;
  final bool wantsInvoice;
  final bool guaranteed;
  final List<String> photos;

  /// Preguntas sugeridas antes de cotizar.
  final List<String> questions;

  /// Montos rápidos, en soles.
  final List<int> quickAmounts;
  final FixedPrice? fixed;

  /// Preguntas que ya envió el técnico.
  final Set<String> asked;
  final JobOffer? myOffer;

  bool get urgent => slot == null;

  JobRequest copyWith({Set<String>? asked, JobOffer? myOffer}) => JobRequest(
    id: id,
    trade: trade,
    title: title,
    district: district,
    distanceKm: distanceKm,
    detail: detail,
    slot: slot,
    offers: offers,
    verified: verified,
    company: company,
    wantsInvoice: wantsInvoice,
    guaranteed: guaranteed,
    photos: photos,
    questions: questions,
    quickAmounts: quickAmounts,
    fixed: fixed,
    asked: asked ?? this.asked,
    myOffer: myOffer ?? this.myOffer,
  );
}
