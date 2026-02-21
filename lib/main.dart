




import 'package:connection_notifier/connection_notifier.dart';
import 'package:consult/firebase_options.dart';
import 'package:consult/src/pages/auth_gate.dart';
import 'package:consult/src/pages/dashboard.dart';
import 'package:consult/src/pages/job_list.dart';
import 'package:consult/src/pages/login_screen.dart';
import 'package:consult/src/pages/signup_screen.dart';
import 'package:consult/src/utils/notification_service.dart';
import 'package:consult/src/utils/theme_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'package:consult/src/providers/user_provider.dart';
import 'package:consult/src/utils/navigation_service.dart';



void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

await NotificationService.init();


  runApp(
  ChangeNotifierProvider(
    create: (_) => ThemeProvider(),
    child: MyApp(),
  ),
);

}

class MyApp extends StatelessWidget {
   MyApp({super.key});

  final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();


  @override
  Widget build(BuildContext context) {
      final themeProvider =
        Provider.of<ThemeProvider>(context);

        
    return MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => UserProvider()),
  ],
  child: MaterialApp(
    navigatorKey: NavigationService.navigatorKey,
    debugShowCheckedModeBanner: false,

     themeMode: themeProvider.themeMode,

      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
      ),

      darkTheme:  ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.cyan,
      ),
    home: const AuthGate(),
  ),
);

  }
  
}