import 'package:material_ui/material_ui.dart';

class CompanyScreen extends StatelessWidget {
  const CompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empresa'),
      ),
      body: const Center(
        child: Text('Perfil de empresa'),
      ),
    );
  }
}