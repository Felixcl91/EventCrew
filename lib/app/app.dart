import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/app/theme/app_theme.dart';
import 'package:eventcrew/features/home/presentation/screens/home_screen.dart';

class EventCrewApp extends StatelessWidget {
  const EventCrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventCrew',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const HomeScreen(),
    );
  }
}
