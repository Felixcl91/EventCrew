import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:eventcrew/app/theme/app_colors.dart';
import 'package:eventcrew/features/home/presentation/widgets/stat_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'EventCrew',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Panel de control',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Organiza tus eventos y tu equipo.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            // Statistics
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 156,
              children: [
                StatCard(
                  title: 'Esta semana',
                  value: '0',
                  icon: Icons.event_outlined,
                  color: theme.colorScheme.primary,
                ),
                const StatCard(
                  title: 'Pendientes',
                  value: '0',
                  icon: Icons.schedule,
                  color: AppColors.warning,
                ),
                StatCard(
                  title: 'Trabajadores',
                  value: '0',
                  icon: Icons.people_outline,
                  color: theme.colorScheme.primary,
                ),
                const StatCard(
                  title: 'Completados',
                  value: '0',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Next event
            Text(
              'Próximo evento',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 48,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No hay próximos eventos',
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Los próximos montajes aparecerán aquí.',
                        style: theme.textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Quick action
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.goNamed('events'),
                icon: const Icon(Icons.event_outlined),
                label: const Text('Ver eventos'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
