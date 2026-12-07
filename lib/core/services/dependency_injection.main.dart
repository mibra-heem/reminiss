part of 'dependency_injection.dart';

final sl = GetIt.instance;

/// Injectiing Dependencies
Future<void> init() async {
  await dotenv.load();
  await _initSupabase();
  MapboxOptions.setAccessToken(mapboxApiKey);
  await _initSharedPreferences();
  await _initApiClient();
  await _initOnBoarding();
  await _initAuth();
  await _initHome();
  await _initMemory();
  await _initTheme();
}

/// Initialize Supabase
Future<void> _initSupabase() async {
  await Supabase.initialize(url: supabaseAppUrl, anonKey: supabaseAnonKey);
}

// Inject SharedPreference intance
Future<void> _initSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);
}

// Setup ApiClient
Future<void> _initApiClient() async {
  sl.registerLazySingleton(() => ApiService(baseUrl: ApiConfig.baseUrl));
}

/// Feature --> On Boarding
Future<void> _initOnBoarding() async {
  sl
    ..registerLazySingleton(
      () =>
          OnBoardingCubit(cacheFirstTimer: sl(), checkIfUserIsFirstTimer: sl()),
    )
    ..registerLazySingleton(() => CacheFirstTimer(sl()))
    ..registerLazySingleton(() => CheckIfUserIsFirstTimer(sl()))
    ..registerLazySingleton<OnBoardingRepo>(() => OnBoardingRepoImpl(sl()))
    ..registerLazySingleton<OnBoardingLocalDataSource>(
      () => OnBoardingLocalDataSrcImpl(sl<SharedPreferences>()),
    );
}

/// Feature --> Auth
Future<void> _initAuth() async {
  sl
    ..registerFactory<AuthBloc>(
      () => AuthBloc(
        googleSignIn: sl(),
        signIn: sl(),
        signUp: sl(),
        forgotPassword: sl(),
        updateUser: sl(),
      ),
    )
    ..registerLazySingleton<UserProvider>(
      () => UserProvider(getUserCachedData: sl(), cacheUserData: sl()),
    )
    ..registerLazySingleton(() => SignIn(sl()))
    ..registerLazySingleton(() => GoogleLoginIn(sl()))
    ..registerLazySingleton(() => SignUp(sl()))
    ..registerLazySingleton(() => ForgotPassword(sl()))
    ..registerLazySingleton(() => UpdateUser(sl()))
    ..registerLazySingleton(() => CacheUserData(sl()))
    ..registerLazySingleton(() => GetUserCachedData(sl()))
    ..registerLazySingleton<AuthRepo>(
      () => AuthRepoImpl(remoteDataSource: sl(), localDataSource: sl()),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSrcImpl(
        supabase: sl(),
        // googleSignIn: sl(),
      ),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSrcImpl(prefs: sl<SharedPreferences>()),
    )
    ..registerLazySingleton(() => Supabase.instance);
}

/// Feature --> Home
Future<void> _initHome() async {
  sl
    ..registerFactory(() => HomeCubit(sl()))
    ..registerLazySingleton(() => GetLatestMemories(sl()))
    ..registerLazySingleton<HomeRepo>(() => HomeRepoImpl(sl()))
    ..registerLazySingleton<HomeRemoteDataSrc>(
      () => HomeRemoteDataSrcImpl(supabase: sl()),
    );
}

/// Feature --> Memory
Future<void> _initMemory() async {
  sl
    ..registerFactory(() => MemoryBloc(addMemory: sl(), getMemories: sl()))
    ..registerLazySingleton(() => AddMemory(sl()))
    ..registerLazySingleton(() => GetMemories(sl()))
    ..registerLazySingleton<MemoryRepo>(() => MemoryRepoImpl(sl()))
    ..registerLazySingleton<MemoryRemoteDataSrc>(
      () => MemoryRemoteDataSrcImpl(supabase: sl()),
    );
}

/// Feature --> Theme
Future<void> _initTheme() async {
  sl
    ..registerLazySingleton(
      () => ThemeProvider(cacheThemeMode: sl(), loadThemeMode: sl()),
    )
    ..registerLazySingleton(() => CacheThemeMode(sl()))
    ..registerLazySingleton(() => LoadThemeMode(sl()))
    ..registerLazySingleton<ThemeRepo>(() => ThemeRepoImpl(sl()))
    ..registerLazySingleton<ThemeLocalDataSrc>(
      () => ThemeLocalDataSrcImpl(prefs: sl<SharedPreferences>()),
    );
}
