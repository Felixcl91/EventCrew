import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EventCrew'),
      ),
      body: const Center(
        child: Text('Bienvenido a EventCrew'),
      ),
    );
  }
}
