import 'package:material_ui/material_ui.dart';
import 'package:eventcrew/app/theme/app_theme.dart';
import 'package:eventcrew/app/router/app_router.dart';

class EventCrewApp extends StatelessWidget {
  const EventCrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EventCrew',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
