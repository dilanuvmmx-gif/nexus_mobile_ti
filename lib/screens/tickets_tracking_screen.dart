import 'package:flutter/material.dart';
import '../models/ticket.dart';
import '../services/ticket_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_toggle_button.dart';

/// Pantalla 4: Centro de Seguimiento en Tiempo Real (READ, UPDATE y DELETE)
class TicketsTrackingScreen extends StatelessWidget {
  const TicketsTrackingScreen({super.key});

  Future<void> _editTicket(BuildContext context, Ticket ticket) async {
    final updated = await showDialog<Ticket>(
      context: context,
      builder: (_) => _EditTicketDialog(ticket: ticket),
    );

    if (updated != null) {
      await TicketRepository.instance.updateTicket(updated);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ticket ${ticket.id} actualizado.')),
        );
      }
    }
  }

  Future<void> _advanceStatus(BuildContext context, Ticket ticket) async {
    if (ticket.isCompleted) return;
    await TicketRepository.instance.updateTicket(
      ticket.copyWith(statusStep: ticket.statusStep + 1),
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Estado de ${ticket.id} actualizado.')),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, Ticket ticket) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar orden de servicio'),
        content: Text(
          '¿Seguro que deseas eliminar el ticket ${ticket.id}? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Mantener'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentRose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await TicketRepository.instance.deleteTicket(ticket.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ticket ${ticket.id} eliminado.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Seguimiento de Tickets',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: AnimatedBuilder(
        animation: TicketRepository.instance,
        builder: (context, _) {
          final activeTickets = TicketRepository.instance.getActiveTickets();

          if (activeTickets.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 56,
                          color: AppTheme.accentEmerald,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No tienes tickets activos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Solicita un servicio desde la pestaña Inicio para iniciar el seguimiento.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: activeTickets.length,
            itemBuilder: (context, index) {
              final ticket = activeTickets[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _TicketCard(
                  ticket: ticket,
                  onEdit: () => _editTicket(context, ticket),
                  onAdvance: () => _advanceStatus(context, ticket),
                  onDelete: () => _confirmDelete(context, ticket),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EditTicketDialog extends StatefulWidget {
  final Ticket ticket;

  const _EditTicketDialog({required this.ticket});

  @override
  State<_EditTicketDialog> createState() => _EditTicketDialogState();
}

class _EditTicketDialogState extends State<_EditTicketDialog> {
  late final TextEditingController _notesController;
  late TicketUrgency _selectedUrgency;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.ticket.notes);
    _selectedUrgency = widget.ticket.urgency;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Editar ${widget.ticket.id}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<TicketUrgency>(
              initialValue: _selectedUrgency,
              decoration: const InputDecoration(labelText: 'Urgencia'),
              items: TicketUrgency.values
                  .map(
                    (u) => DropdownMenuItem(value: u, child: Text(u.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedUrgency = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Observaciones técnicas',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(
              widget.ticket.copyWith(
                urgency: _selectedUrgency,
                notes: _notesController.text.trim(),
              ),
            );
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  final Ticket ticket;
  final VoidCallback onEdit;
  final VoidCallback onAdvance;
  final VoidCallback onDelete;

  const _TicketCard({
    required this.ticket,
    required this.onEdit,
    required this.onAdvance,
    required this.onDelete,
  });

  static const _steps = [
    'Solicitud Recibida',
    'Técnico Asignado y en Ruta',
    'Diagnóstico / Mantenimiento en Proceso',
    'Servicio Finalizado y Conformidad',
  ];

  Color _urgencyColor(TicketUrgency urgency) {
    switch (urgency) {
      case TicketUrgency.critica:
        return AppTheme.accentRose;
      case TicketUrgency.media:
        return AppTheme.accentAmber;
      case TicketUrgency.baja:
        return AppTheme.accentEmerald;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final urgencyColor = _urgencyColor(ticket.urgency);
    final progress = (ticket.statusStep + 1) / _steps.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color:
                              theme.colorScheme.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ticket.id,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: urgencyColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          ticket.urgency.label,
                          style: TextStyle(
                            color: urgencyColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Editar ticket',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
                IconButton(
                  tooltip: 'Eliminar ticket',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppTheme.accentRose,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ticket.serviceTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              'Sucursal: ${ticket.branch}',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            Text(
              'Técnico: ${ticket.assignedTech} (${ticket.techPhone})',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
            if (ticket.notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Notas: ${ticket.notes}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 14),
            // Barra animada de progreso
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.12),
                color: AppTheme.accentEmerald,
              ),
            ),
            const SizedBox(height: 14),
            ...List.generate(_steps.length, (i) {
              final done = i <= ticket.statusStep;
              final isCurrent = i == ticket.statusStep;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      done
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 19,
                      color: done
                          ? AppTheme.accentEmerald
                          : theme.colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _steps[i],
                        style: TextStyle(
                          fontWeight:
                              isCurrent ? FontWeight.w700 : FontWeight.w400,
                          color: done
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: onAdvance,
                icon: const Icon(Icons.skip_next_rounded),
                label: const Text('Avanzar estado'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
