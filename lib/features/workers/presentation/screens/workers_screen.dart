import 'package:material_ui/material_ui.dart';

class WorkersScreen extends StatelessWidget {
  const WorkersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal'),
      ),
      body: const Center(
        child: Text('Directorio de trabajadores'),
      ),
    );
  }
}
