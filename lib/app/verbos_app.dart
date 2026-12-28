import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/auth/models/permission.dart';
import '../core/auth/screens/account_screen.dart';
import '../core/auth/screens/login_screen.dart';
import '../core/auth/widgets/auth_gate.dart';
import '../core/auth/widgets/permission_guard.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/exams/exams_screen.dart';
import '../features/unlockables/unlockables_screen.dart';
import '../features/admin/admin_screen.dart';
import '../features/admin/screens/user_management_screen.dart';
import '../features/courses/admin/admin_screen.dart' as course_admin;
import '../core/state/app_state.dart';
import 'theme.dart';

class VerbosApp extends StatelessWidget {
  const VerbosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (_, app, __) {
        final light = AppThemes.light(app.appTheme);
        final dark = AppThemes.dark(app.appTheme);

        return MaterialApp(
          title: 'Verbos ES',
          debugShowCheckedModeBanner: false,
          theme: light,
          darkTheme: dark,
          themeMode: app.themeMode, // system / light / dark
          home: const AuthGate(child: HomeScreen()),
          routes: {
            '/settings': (_) => const SettingsScreen(),
            '/exams': (_) => const ExamsScreen(),
            '/unlockables': (_) => const UnlockablesScreen(),
            '/login': (_) => const LoginScreen(),
            '/account': (_) => const AccountScreen(),
            '/admin': (_) => const PermissionGuard(
              permission: Permission.vocabularyManage,
              child: AdminScreen(),
            ),
            '/admin/courses': (_) => const PermissionGuard(
              permission: Permission.coursesManage,
              child: course_admin.AdminScreen(),
            ),
            '/admin/users': (_) => const PermissionGuard(
              permission: Permission.usersManage,
              child: UserManagementScreen(),
            ),
          },
        );
      },
    );
  }
}
