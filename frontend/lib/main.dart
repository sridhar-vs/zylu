import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/departments/presentation/bloc/department_bloc.dart';
import 'features/employees/presentation/bloc/employee_list_bloc.dart';
import 'features/network/presentation/bloc/network_cubit.dart';
import 'features/theme/presentation/bloc/theme_cubit.dart';
import 'injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final dependencies = AppDependencies.create(preferences: preferences);
  final authBloc = dependencies.createAuthBloc();

  // Any 401 from the API ends the session, wherever it happened.
  dependencies.apiClient.onUnauthorized = () {
    authBloc.add(const AuthSessionExpired());
  };
  authBloc.add(const AuthStarted());

  runApp(
    RepositoryProvider<AppDependencies>.value(
      value: dependencies,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ThemeCubit>.value(
            value: dependencies.createThemeCubit(),
          ),
          BlocProvider<EmployeeListBloc>.value(
            value: dependencies.createEmployeeListBloc(),
          ),
          BlocProvider<DepartmentBloc>.value(
            value: dependencies.createDepartmentBloc(),
          ),
          BlocProvider<DashboardBloc>.value(
            value: dependencies.createDashboardBloc(),
          ),
          BlocProvider<NetworkCubit>.value(
            value: dependencies.createNetworkCubit(),
          ),
        ],
        child: const EmployeeApp(),
      ),
    ),
  );
}
