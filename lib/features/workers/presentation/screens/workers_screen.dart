import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';

class WorkersScreen extends StatelessWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Personal',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const EmptyState(
        icon: Icons.people_outline,
        title: 'No hay trabajadores',
        description:
            'Añade trabajadores a tu directorio para organizar '
            'tu equipo y asignarlos a tus eventos.',
      ),
    );
  }
}
