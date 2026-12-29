import '../../../core/domain/job_slot.dart';
import '../../../core/domain/pricing.dart';
import '../../../core/domain/trade.dart';
import '../../../core/media/media_file.dart';

/// Etapas de un trabajo, en orden. Son las mismas que ve la App Cliente.
enum JobStage {
  assigned('ASIGNADA'),
  onTheWay('EN CAMINO'),
  arrived('EN LA PUERTA'),
  working('EN TRABAJO'),
  finished('TERMINADO');

  const JobStage(this.tag);

  final String tag;
}

enum ExtraStatus { pending, approved, rejected }

/// Ampliación de presupuesto que se pide durante el trabajo.
class JobExtra {
  const JobExtra({
    required this.concept,
    required this.labor,
    this.status = ExtraStatus.pending,
  });

  final String concept;

  /// Lo que recibe el técnico, en céntimos.
  final int labor;
  final ExtraStatus status;

  JobExtra withStatus(ExtraStatus status) =>
      JobExtra(concept: concept, labor: labor, status: status);
}

class ChatMessage {
  const ChatMessage(this.text, this.time, {this.mine = false});

  final String text;
  final DateTime time;
  final bool mine;
}

/// Trabajo que ya es del técnico.
class Job {
  const Job({
    required this.id,
    required this.trade,
    required this.title,
    required this.client,
    required this.address,
    required this.labor,
    required this.level,
    this.slot,
    this.stage = JobStage.assigned,
    this.extras = const [],
    this.before,
    this.after,
    this.chat = const [],
  });

  static const codeLength = 4;

  final String id;
  final Trade trade;
  final String title;
  final String client;
  final String address;

  /// Lo pactado, en céntimos y sin ampliaciones.
  final int labor;

  /// Nivel con el que se calculó lo que paga el cliente.
  final TechnicianLevel level;

  /// Null: lo antes posible.
  final JobSlot? slot;
  final JobStage stage;
  final List<JobExtra> extras;
  final MediaFile? before;
  final MediaFile? after;
  final List<ChatMessage> chat;

  String get clientFirstName => client.split(' ').first;

  /// Lo que se lleva el técnico, con las ampliaciones aprobadas.
  int get total =>
      labor +
      extras
          .where((e) => e.status == ExtraStatus.approved)
          .fold(0, (sum, e) => sum + e.labor);

  bool get hasPendingExtra =>
      extras.any((e) => e.status == ExtraStatus.pending);

  /// Para terminar hace falta la foto y que nada quede por aprobar.
  bool get canFinish =>
      stage == JobStage.working && after != null && !hasPendingExtra;

  Job copyWith({
    JobStage? stage,
    List<JobExtra>? extras,
    MediaFile? before,
    List<ChatMessage>? chat,
  }) => Job(
    id: id,
    trade: trade,
    title: title,
    client: client,
    address: address,
    labor: labor,
    level: level,
    slot: slot,
    stage: stage ?? this.stage,
    extras: extras ?? this.extras,
    before: before ?? this.before,
    after: after,
    chat: chat ?? this.chat,
  );

  /// Con null se quita la foto.
  Job withAfter(MediaFile? photo) => Job(
    id: id,
    trade: trade,
    title: title,
    client: client,
    address: address,
    labor: labor,
    level: level,
    slot: slot,
    stage: stage,
    extras: extras,
    before: before,
    after: photo,
    chat: chat,
  );
}

class JobList {
  const JobList(this.all);

  final List<Job> all;

  Iterable<Job> get active => all.where((j) => j.stage != JobStage.finished);
  Iterable<Job> get finished => all.where((j) => j.stage == JobStage.finished);

  Job? byId(String id) => all.where((j) => j.id == id).firstOrNull;
}

/// Títulos de la lista, según cuándo toca cada trabajo.
enum JobGroup {
  today('HOY'),
  thisWeek('ESTA SEMANA'),
  later('MÁS ADELANTE');

  const JobGroup(this.label);

  final String label;

  static JobGroup of(Job job, DateTime now) {
    final day = job.slot?.day;
    final today = DateTime(now.year, now.month, now.day);
    // Lo que ya empezó va primero, sea del día que sea.
    if (day == null || job.stage != JobStage.assigned || !day.isAfter(today)) {
      return JobGroup.today;
    }
    final nextMonday = DateTime(
      now.year,
      now.month,
      now.day + 8 - now.weekday,
    );
    return day.isBefore(nextMonday) ? JobGroup.thisWeek : JobGroup.later;
  }
}
