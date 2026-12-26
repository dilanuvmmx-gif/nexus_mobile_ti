enum TicketUrgency { baja, media, critica }

extension TicketUrgencyLabel on TicketUrgency {
  String get label {
    switch (this) {
      case TicketUrgency.baja:
        return 'Baja';
      case TicketUrgency.media:
        return 'Media';
      case TicketUrgency.critica:
        return 'Crítica';
    }
  }
}

class Ticket {
  final String id;
  final String serviceId;
  final String serviceTitle;
  final String branch;
  final DateTime visitDate;
  final DateTime createdAt;
  final TicketUrgency urgency;
  final String notes;
  final int statusStep; // 0: Recibida, 1: En ruta, 2: En proceso, 3: Finalizado
  final String assignedTech;
  final String techPhone;

  const Ticket({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.branch,
    required this.visitDate,
    required this.createdAt,
    required this.urgency,
    required this.notes,
    required this.statusStep,
    this.assignedTech = 'Ing. Carlos Mendoza',
    this.techPhone = '+52 55 1234 5678',
  });

  bool get isCompleted => statusStep >= 3;

  String get statusLabel {
    switch (statusStep) {
      case 0:
        return 'Solicitud Recibida';
      case 1:
        return 'Técnico Asignado y en Ruta';
      case 2:
        return 'Diagnóstico / Mantenimiento en Proceso';
      default:
        return 'Servicio Finalizado y Conformidad';
    }
  }

  Ticket copyWith({
    String? branch,
    DateTime? visitDate,
    TicketUrgency? urgency,
    String? notes,
    int? statusStep,
    String? assignedTech,
    String? techPhone,
  }) {
    return Ticket(
      id: id,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      branch: branch ?? this.branch,
      visitDate: visitDate ?? this.visitDate,
      createdAt: createdAt,
      urgency: urgency ?? this.urgency,
      notes: notes ?? this.notes,
      statusStep: statusStep ?? this.statusStep,
      assignedTech: assignedTech ?? this.assignedTech,
      techPhone: techPhone ?? this.techPhone,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'serviceId': serviceId,
      'serviceTitle': serviceTitle,
      'branch': branch,
      'visitDate': visitDate.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'urgency': urgency.name,
      'notes': notes,
      'statusStep': statusStep,
      'assignedTech': assignedTech,
      'techPhone': techPhone,
    };
  }

  factory Ticket.fromMap(Map<String, dynamic> map) {
    return Ticket(
      id: map['id'] as String,
      serviceId: map['serviceId'] as String,
      serviceTitle: map['serviceTitle'] as String,
      branch: map['branch'] as String,
      visitDate: DateTime.parse(map['visitDate'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
      urgency: TicketUrgency.values.firstWhere(
        (e) => e.name == map['urgency'],
        orElse: () => TicketUrgency.media,
      ),
      notes: map['notes'] as String? ?? '',
      statusStep: (map['statusStep'] as num?)?.toInt() ?? 0,
      assignedTech: map['assignedTech'] as String? ?? 'Por asignar',
      techPhone: map['techPhone'] as String? ?? '',
    );
  }
}
