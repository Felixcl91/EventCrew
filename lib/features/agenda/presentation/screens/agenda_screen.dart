import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Agenda',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const EmptyState(
        icon: Icons.calendar_month_outlined,
        title: 'No hay eventos programados',
        description:
            'Consulta aquí tus próximos montajes '
            'y organiza tu calendario de trabajo.',
      ),
    );
  }
}
