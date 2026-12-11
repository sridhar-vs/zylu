import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/api_client.dart';
import 'core/network/connectivity_service.dart';
import 'features/auth/data/datasource/auth_local_data_source.dart';
import 'features/auth/data/datasource/auth_remote_data_source.dart';
import 'features/auth/data/repository/auth_repository_impl.dart';
import 'features/auth/domain/repository/auth_repository.dart';
import 'features/auth/domain/usecase/clear_session_usecase.dart';
import 'features/auth/domain/usecase/login_usecase.dart';
import 'features/auth/domain/usecase/logout_usecase.dart';
import 'features/auth/domain/usecase/restore_session_usecase.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/dashboard/data/datasource/dashboard_remote_data_source.dart';
import 'features/dashboard/data/repository/dashboard_repository_impl.dart';
import 'features/dashboard/domain/repository/dashboard_repository.dart';
import 'features/dashboard/domain/usecase/get_stats_usecase.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'features/departments/data/datasource/department_remote_data_source.dart';
import 'features/departments/data/repository/department_repository_impl.dart';
import 'features/departments/domain/repository/department_repository.dart';
import 'features/departments/domain/usecase/get_departments_usecase.dart';
import 'features/departments/presentation/bloc/department_bloc.dart';
import 'features/employees/data/datasource/employee_remote_data_source.dart';
import 'features/employees/data/repository/employee_repository_impl.dart';
import 'features/employees/domain/entity/employee.dart';
import 'features/employees/domain/repository/employee_repository.dart';
import 'features/employees/domain/usecase/employee_usecases.dart';
import 'features/employees/presentation/bloc/employee_detail_bloc.dart';
import 'features/employees/presentation/bloc/employee_form_bloc.dart';
import 'features/employees/presentation/bloc/employee_list_bloc.dart';
import 'features/network/presentation/bloc/network_cubit.dart';
import 'features/theme/data/datasource/theme_local_data_source.dart';
import 'features/theme/data/repository/theme_repository_impl.dart';
import 'features/theme/domain/repository/theme_repository.dart';
import 'features/theme/domain/usecase/theme_usecases.dart';
import 'features/theme/presentation/bloc/theme_cubit.dart';

/// Composition root: builds every data source, repository, use case and bloc.
///
/// Views receive blocs from the widget tree and only ask for one-off actions
/// (such as delete) through the use cases exposed here.
class AppDependencies {
  AppDependencies._(
    this.apiClient,
    this._authRepository,
    this._employeeRepository,
    this._departmentRepository,
    this._dashboardRepository,
    this._themeRepository,
  ) {
    getEmployees = GetEmployeesUseCase(_employeeRepository);
    createEmployee = CreateEmployeeUseCase(_employeeRepository);
    updateEmployee = UpdateEmployeeUseCase(_employeeRepository);
    deleteEmployee = DeleteEmployeeUseCase(_employeeRepository);
    uploadPhoto = UploadPhotoUseCase(_employeeRepository);
    getDepartments = GetDepartmentsUseCase(_departmentRepository);
    getStats = GetStatsUseCase(_dashboardRepository);
    _getThemeIsDark = GetThemeIsDarkUseCase(_themeRepository);
    _setThemeIsDark = SetThemeIsDarkUseCase(_themeRepository);
  }

  factory AppDependencies.create({
    required SharedPreferences preferences,
    ApiClient? apiClient,
  }) {
    final api = apiClient ?? ApiClient();

    final authRepository = AuthRepositoryImpl(
      api,
      AuthRemoteDataSource(api),
      AuthLocalDataSource(preferences),
    );
    final employeeRepository = EmployeeRepositoryImpl(
      EmployeeRemoteDataSource(api),
    );
    final departmentRepository = DepartmentRepositoryImpl(
      DepartmentRemoteDataSource(api),
    );
    final dashboardRepository = DashboardRepositoryImpl(
      DashboardRemoteDataSource(api),
    );
    final themeRepository = ThemeRepositoryImpl(
      ThemeLocalDataSource(preferences),
    );

    return AppDependencies._(
      api,
      authRepository,
      employeeRepository,
      departmentRepository,
      dashboardRepository,
      themeRepository,
    );
  }

  final ApiClient apiClient;

  final AuthRepository _authRepository;
  final EmployeeRepository _employeeRepository;
  final DepartmentRepository _departmentRepository;
  final DashboardRepository _dashboardRepository;
  final ThemeRepository _themeRepository;

  late final GetEmployeesUseCase getEmployees;
  late final CreateEmployeeUseCase createEmployee;
  late final UpdateEmployeeUseCase updateEmployee;
  late final DeleteEmployeeUseCase deleteEmployee;
  late final UploadPhotoUseCase uploadPhoto;
  late final GetDepartmentsUseCase getDepartments;
  late final GetStatsUseCase getStats;
  late final GetThemeIsDarkUseCase _getThemeIsDark;
  late final SetThemeIsDarkUseCase _setThemeIsDark;

  AuthBloc createAuthBloc() => AuthBloc(
    RestoreSessionUseCase(_authRepository),
    LoginUseCase(_authRepository),
    LogoutUseCase(_authRepository),
    ClearSessionUseCase(_authRepository),
  );

  EmployeeListBloc createEmployeeListBloc() => EmployeeListBloc(getEmployees);

  DepartmentBloc createDepartmentBloc() => DepartmentBloc(getDepartments);

  DashboardBloc createDashboardBloc() => DashboardBloc(getStats);

  EmployeeFormBloc createEmployeeFormBloc({Employee? employee}) =>
      EmployeeFormBloc(
        createEmployee,
        updateEmployee,
        uploadPhoto,
        employee: employee,
      );

  EmployeeDetailBloc createEmployeeDetailBloc(Employee employee) =>
      EmployeeDetailBloc(deleteEmployee, employee);

  ThemeCubit createThemeCubit() => ThemeCubit(_getThemeIsDark, _setThemeIsDark);

  NetworkCubit createNetworkCubit() =>
      NetworkCubit(PlatformConnectivityService());
}
