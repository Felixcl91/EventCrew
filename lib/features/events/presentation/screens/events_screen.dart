import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Eventos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const EmptyState(
        icon: Icons.event_outlined,
        title: 'No hay eventos',
        description: 'Aquí podrás organizar y consultar todos tus montajes.',
      ),
    );
  }
}
