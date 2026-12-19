import 'package:material_ui/material_ui.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Eventos'),
      ),
      body: const Center(
        child: Text('Listado de eventos'),
      ),
    );
  }
}
