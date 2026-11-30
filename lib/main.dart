import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_page.dart';
import 'services/log_store.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(PushUpTrackerApp(store: LogStore(prefs)));
  // Notification setup is best-effort and platform-conditional. It runs after
  // the first frame, and scheduling awaits it again before use.
  unawaited(NotificationService().init());
}

class PushUpTrackerApp extends StatelessWidget {
  const PushUpTrackerApp({super.key, required this.store});

  final LogStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Push-up Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: HomePage(store: store),
    );
  }
}
