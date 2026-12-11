import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/auth/presentation/view/login_view.dart';
import 'features/auth/presentation/view/splash_view.dart';
import 'features/home/presentation/view/home_shell.dart';
import 'features/network/presentation/widget/network_gate.dart';
import 'features/theme/presentation/bloc/theme_cubit.dart';

class EmployeeApp extends StatelessWidget {
  const EmployeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeCubit>().state;
    final auth = context.watch<AuthBloc>().state;

    return MaterialApp(
      title: 'Zylu People',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) =>
          NetworkGate(child: child ?? const SizedBox.shrink()),
      home: switch (auth.status) {
        AuthStatus.checking => const SplashView(),
        AuthStatus.unauthenticated => const LoginView(),
        AuthStatus.authenticated => const HomeShell(),
      },
    );
  }
}
