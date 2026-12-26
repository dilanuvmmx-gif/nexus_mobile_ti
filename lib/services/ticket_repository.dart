import 'package:flutter/foundation.dart';
import '../models/ticket.dart';
import 'auth_service.dart';

/// Repositorio central de tickets con soporte para operaciones CRUD.
///
/// Actualmente funciona en memoria para facilitar pruebas inmediatas y la
/// demostración del proyecto integrador. Para conectar con Firebase Cloud
/// Firestore, habilita las dependencias en `pubspec.yaml` y reemplaza los
/// métodos CRUD por llamadas a `FirebaseFirestore.instance.collection('tickets')`.
class TicketRepository extends ChangeNotifier {
  TicketRepository._internal();

  static final TicketRepository instance = TicketRepository._internal();

  int _nextTicketSequence = 49;

  final List<Ticket> _tickets = [
    Ticket(
      id: '#TK-2026-048',
      serviceId: 'srv-02',
      serviceTitle: 'Certificación de Cableado Cat 6A',
      branch: 'Matriz Polanco - CDMX',
      visitDate: DateTime(2026, 12, 26),
      createdAt: DateTime(2026, 12, 20),
      urgency: TicketUrgency.media,
      notes: 'Se requiere certificar 12 nodos en el piso 3 antes de auditoría.',
      statusStep: 1,
      assignedTech: 'Ing. Carlos Mendoza',
      techPhone: '+52 55 4100 8821',
    ),
    Ticket(
      id: '#TK-2026-041',
      serviceId: 'srv-01',
      serviceTitle: 'Mantenimiento Preventivo y Correctivo',
      branch: 'Sucursal Reforma - CDMX',
      visitDate: DateTime(2026, 11, 18),
      createdAt: DateTime(2026, 11, 15),
      urgency: TicketUrgency.baja,
      notes: 'Limpieza y actualización de 6 estaciones de trabajo.',
      statusStep: 3,
      assignedTech: 'Ing. Sofía Herrera',
      techPhone: '+52 55 9012 3340',
    ),
  ];

  /// READ: Recupera todos los tickets ordenados del más reciente al más antiguo.
  List<Ticket> getAllTickets() {
    final copy = List<Ticket>.from(_tickets);
    copy.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy;
  }

  /// READ filtrado: Tickets activos (en proceso).
  List<Ticket> getActiveTickets() =>
      getAllTickets().where((t) => !t.isCompleted).toList();

  /// READ filtrado: Historial de tickets concluidos.
  List<Ticket> getCompletedTickets() =>
      getAllTickets().where((t) => t.isCompleted).toList();

  /// CREATE: Agrega un nuevo ticket sanitizando campos y notifica a la interfaz.
  Future<Ticket> createTicket({
    required String serviceId,
    required String serviceTitle,
    required String branch,
    required DateTime visitDate,
    required TicketUrgency urgency,
    required String notes,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final sequence = _nextTicketSequence++;
    final formattedSeq = sequence.toString().padLeft(3, '0');
    final cleanBranch = AuthService.sanitizeText(branch, maxLength: 100);
    final cleanNotes = AuthService.sanitizeText(notes, maxLength: 500);
    final newTicket = Ticket(
      id: '#TK-2026-$formattedSeq',
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      branch: cleanBranch,
      visitDate: visitDate,
      createdAt: DateTime.now(),
      urgency: urgency,
      notes: cleanNotes,
      statusStep: 0,
      assignedTech: 'Mesa de Despacho Nexus TI',
      techPhone: '+52 55 8000 1020',
    );
    _tickets.add(newTicket);
    notifyListeners();
    return newTicket;
  }

  /// UPDATE: Actualiza urgencia, observaciones sanitizadas o avance de estado.
  Future<void> updateTicket(Ticket updated) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final index = _tickets.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tickets[index] = updated.copyWith(
        notes: AuthService.sanitizeText(updated.notes, maxLength: 500),
      );
      notifyListeners();
    }
  }

  /// DELETE: Cancela y elimina un ticket existente.
  Future<void> deleteTicket(String ticketId) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _tickets.removeWhere((t) => t.id == ticketId);
    notifyListeners();
  }

  /// Sugerencia heurística de urgencia (punto de integración futura con Gemini API).
  TicketUrgency suggestUrgency(String observations) {
    final text = observations.toLowerCase();
    const criticalWords = [
      'caído',
      'caido',
      'urgente',
      'servidor',
      'ataque',
      'virus',
      'ransomware',
      'sin red',
      'sin internet',
      'bloqueado',
    ];
    const mediumWords = [
      'lento',
      'intermitente',
      'error',
      'falla',
      'auditoría',
      'auditoria',
      'respaldo',
    ];
    if (criticalWords.any(text.contains)) return TicketUrgency.critica;
    if (mediumWords.any(text.contains)) return TicketUrgency.media;
    return TicketUrgency.baja;
  }
}
