import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/core/widgets/empty_state.dart';

class CompanyScreen extends StatelessWidget {
  const CompanyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Empresa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: const EmptyState(
        icon: Icons.business_outlined,
        title: 'Configura tu empresa',
        description:
            'Completa los datos de tu empresa para personalizar '
            'tus eventos y las comunicaciones con tu equipo.',
      ),
    );
  }
}
