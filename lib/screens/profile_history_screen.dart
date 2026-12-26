import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/theme_controller.dart';
import '../services/ticket_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_toggle_button.dart';
import 'login_screen.dart';

/// Pantalla 5: Perfil Corporativo, Apariencia e Historial de Atenciones
class ProfileHistoryScreen extends StatelessWidget {
  const ProfileHistoryScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          'Se limpiará tu sesión segura y deberás ingresar nuevamente tus credenciales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.accentRose,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      AuthService.instance.signOut();
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = AuthService.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Perfil e Historial',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Ficha de identidad corporativa
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: isDark
                              ? AppTheme.heroGradientDark
                              : AppTheme.heroGradientLight,
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'DR',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.displayName ?? 'Usuario Corporativo',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              user?.role ?? 'Sesión verificada',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text('Razón social: ${user?.company ?? 'Nexus TI Soluciones S.A. de C.V.'}'),
                  const SizedBox(height: 4),
                  Text('RFC: ${user?.rfc ?? 'NTS260101AB1'}'),
                  const SizedBox(height: 4),
                  Text('Correo autorizado: ${user?.email ?? '-'}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Selector directo de Modo Oscuro / Claro
          AnimatedBuilder(
            animation: ThemeController.instance,
            builder: (context, _) {
              final darkActive = ThemeController.instance.isDarkMode;
              return Card(
                child: SwitchListTile(
                  secondary: Icon(
                    darkActive
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    color: AppTheme.accentCyan,
                  ),
                  title: const Text(
                    'Modo Oscuro (Fondo negro)',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    darkActive
                        ? 'Activado — ideal para pantallas OLED'
                        : 'Desactivado — fondo claro',
                  ),
                  value: darkActive,
                  onChanged: (_) => ThemeController.instance.toggleTheme(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            'Historial de Servicios Concluidos',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          AnimatedBuilder(
            animation: TicketRepository.instance,
            builder: (context, _) {
              final completed = TicketRepository.instance.getCompletedTickets();
              if (completed.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Aún no hay servicios concluidos.'),
                  ),
                );
              }
              return Column(
                children: completed
                    .map(
                      (ticket) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.verified_rounded,
                              color: AppTheme.accentEmerald,
                            ),
                            title: Text(
                              ticket.serviceTitle,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('${ticket.id} · ${ticket.branch}'),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentEmerald
                                    .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'Completado',
                                style: TextStyle(
                                  color: AppTheme.accentEmerald,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.accentRose,
              side: const BorderSide(color: AppTheme.accentRose),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Cerrar Sesión Segura',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
