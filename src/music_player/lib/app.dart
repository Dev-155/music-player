import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_constants.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'state/session_state.dart';
import 'theme/app_theme.dart';

class SixtySevenApp extends StatelessWidget {
  const SixtySevenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SessionState(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<SessionState>(
          builder: (context, session, _) {
            return session.isAuthenticated
                ? const DashboardScreen()
                : const AuthScreen();
          },
        ),
      ),
    );
  }
}
