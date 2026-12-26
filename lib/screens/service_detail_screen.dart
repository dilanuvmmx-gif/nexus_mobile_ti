import 'package:flutter/material.dart';
import '../models/service_item.dart';
import '../models/ticket.dart';
import '../services/ticket_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_toggle_button.dart';

/// Pantalla 3: Detalle y Solicitud de Servicio (CREATE en CRUD)
class ServiceDetailScreen extends StatefulWidget {
  final ServiceItem service;

  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  final List<String> _branches = [
    'Matriz Polanco - CDMX',
    'Sucursal Reforma - CDMX',
    'Centro de Datos Santa Fe - CDMX',
  ];

  late String _selectedBranch;
  DateTime _visitDate = DateTime.now().add(const Duration(days: 1));
  TicketUrgency _urgency = TicketUrgency.media;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedBranch = _branches.first;
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked != null) {
      setState(() => _visitDate = picked);
    }
  }

  void _applySmartUrgencySuggestion() {
    final suggested =
        TicketRepository.instance.suggestUrgency(_notesController.text);
    setState(() => _urgency = suggested);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sugerencia inteligente: urgencia "${suggested.label}" según tus observaciones.',
        ),
      ),
    );
  }

  Future<void> _submitOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);
    final created = await TicketRepository.instance.createTicket(
      serviceId: widget.service.id,
      serviceTitle: widget.service.title,
      branch: _selectedBranch,
      visitDate: _visitDate,
      urgency: _urgency,
      notes: _notesController.text,
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Orden ${created.id} generada con éxito.')),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final formattedDate =
        '${_visitDate.day.toString().padLeft(2, '0')}/${_visitDate.month.toString().padLeft(2, '0')}/${_visitDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitud de Servicio'),
        actions: const [ThemeToggleButton()],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: isDark
                    ? AppTheme.heroGradientDark
                    : AppTheme.heroGradientLight,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Hero(
                    tag: 'service-icon-${service.id}',
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(service.icon, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'SLA: ${service.sla}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qué incluye el servicio',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...service.includes.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              size: 18,
                              color: AppTheme.accentEmerald,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Datos de la orden de trabajo',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _selectedBranch,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Sucursal / Dirección',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: _branches
                  .map(
                    (b) => DropdownMenuItem(
                      value: b,
                      child: Text(b, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _selectedBranch = value);
              },
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Fecha sugerida de visita'),
                subtitle: Text(formattedDate),
                trailing: TextButton(
                  onPressed: _pickDate,
                  child: const Text('Cambiar'),
                ),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TicketUrgency>(
              initialValue: _urgency,
              decoration: const InputDecoration(
                labelText: 'Nivel de urgencia',
                prefixIcon: Icon(Icons.priority_high_outlined),
              ),
              items: TicketUrgency.values
                  .map(
                    (u) => DropdownMenuItem(value: u, child: Text(u.label)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _urgency = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              maxLength: 500,
              validator: (value) {
                if (value == null || value.trim().length < 8) {
                  return 'Describe brevemente la incidencia o requerimiento.';
                }
                return null;
              },
              decoration: const InputDecoration(
                labelText: 'Observaciones técnicas',
                alignLabelWithHint: true,
                hintText: 'Ej. Servidor lento o caída intermitente en piso 2...',
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _applySmartUrgencySuggestion,
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: const Text('Sugerir urgencia automáticamente'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _isSubmitting ? null : _submitOrder,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: _isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: const Text(
              'Confirmar y Generar Orden de Trabajo',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
