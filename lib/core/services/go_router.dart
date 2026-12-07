import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/config.dart';
import 'package:reminiss/core/app/views/loading_view.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/services/dependency_injection.dart';
import 'package:reminiss/src/auth/presentation/bloc/auth_bloc.dart';
import 'package:reminiss/src/auth/presentation/screens/forgot_password_screen.dart';
import 'package:reminiss/src/auth/presentation/screens/sign_in_screen.dart';
import 'package:reminiss/src/auth/presentation/screens/sign_up_screen.dart';
import 'package:reminiss/src/home/presentation/cubit/home_cubit.dart';
import 'package:reminiss/src/home/presentation/views/home_screen.dart';
import 'package:reminiss/src/map/presentation/screens/memory_map_screen.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/presentation/bloc/memory_bloc.dart';
import 'package:reminiss/src/memory/presentation/screens/add_memory_screen.dart';
import 'package:reminiss/src/memory/presentation/screens/memories_screen.dart';
import 'package:reminiss/src/memory/presentation/screens/memory_detail_screen.dart';
import 'package:reminiss/src/on_boarding/presentation/cubit/on_boarding_cubit.dart';
import 'package:reminiss/src/on_boarding/presentation/screens/on_boarding_screen.dart';
import 'package:reminiss/src/profile/presentation/views/edit_profile_view.dart';
import 'package:reminiss/src/profile/presentation/views/profile_view.dart';
import 'package:reminiss/src/splash/presentation/views/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  initialLocation: RoutePath.splash,
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: true,
  routes: [
    GoRoute(
      path: RoutePath.splash,
      name: RouteName.splash,
      builder: (context, state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: RoutePath.initial,
      name: RouteName.initial,
      redirect: (context, state) {
        if (sl<SharedPreferences>().getBool(kFirstTimerKey) ?? true) {
          return RoutePath.onBoarding;
        } else if (sl<Supabase>().client.auth.currentUser != null) {
          context.userProvider.getUserCachedData();
          return RoutePath.home;
        }
        return RoutePath.signIn;
      },
    ),
    GoRoute(
      path: RoutePath.onBoarding,
      name: RouteName.onBoarding,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<OnBoardingCubit>(),
        child: const OnboardingScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.signIn,
      name: RouteName.signIn,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<AuthBloc>(),
        child: const SignInScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.loginCallback,
      name: RouteName.loginCallback,
      builder: (context, state) => const LoadingView(),
    ),
    GoRoute(
      path: RoutePath.signUp,
      name: RouteName.signUp,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<AuthBloc>(),
        child: const SignUpScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.forgetPassword,
      name: RouteName.forgetPassword,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<AuthBloc>(),
        child: const ForgotPasswordScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.home,
      name: RouteName.home,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<HomeCubit>(),
        child: const HomeScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.memories,
      name: RouteName.memories,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<MemoryBloc>(),
        child: const MemoriesScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.memory,
      name: RouteName.memory,
      builder: (context, state) {
        final memory = state.extra! as Memory;
        return BlocProvider(
          create: (context) => sl<MemoryBloc>(),
          child: MemoryDetailScreen(memory: memory),
        );
      },
    ),
    GoRoute(
      path: RoutePath.addMemory,
      name: RouteName.addMemory,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<MemoryBloc>(),
        child: const AddMemoryScreen(),
      ),
    ),
    GoRoute(
      path: RoutePath.map,
      name: RouteName.map,
      builder: (context, state) => const MemoryMapScreen(),
    ),
    GoRoute(
      path: RoutePath.profile,
      name: RouteName.profile,
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: RoutePath.editProfile,
      name: RouteName.editProfile,
      builder: (context, state) => BlocProvider(
        create: (context) => sl<AuthBloc>(),
        child: const EditProfileView(),
      ),
    ),
    // StatefulShellRoute.indexedStack(
    //   builder: (context, state, shell) {
    //     return Dashboard(shell: shell);
    //   },
    //   branches: [
    //     StatefulShellBranch(
    //       routes: [
    //         GoRoute(
    //           path: RoutePath.home,
    //           name: RouteName.home,
    //           builder: (context, state) => const HomeScreen(),
    //         ),
    //       ],
    //     ),
    //     StatefulShellBranch(
    //       routes: [
    //         GoRoute(
    //           path: RoutePath.profile,
    //           name: RouteName.profile,
    //           builder: (context, state) => const ProfileView(),
    //         ),
    //         GoRoute(
    //           path: RoutePath.editProfile,
    //           name: RouteName.editProfile,
    //           builder: (context, state) => BlocProvider(
    //             create: (context) => sl<AuthBloc>(),
    //             child: ChangeNotifierProvider(
    //               create: (_) => ProfileProvider(),
    //               child: const EditProfileView(),
    //             ),
    //           ),
    //         ),
    //         GoRoute(
    //           path: RoutePath.favourite,
    //           name: RouteName.favourite,
    //           builder: (context, state) =>
    //               const Center(child: Text('Favourite View')),
    //         ),
    //         GoRoute(
    //           path: RoutePath.notification,
    //           name: RouteName.notification,
    //           builder: (context, state) =>
    //               const Center(child: Text('Notification View')),
    //         ),
    //         GoRoute(
    //           path: RoutePath.privacy,
    //           name: RouteName.privacy,
    //           builder: (context, state) =>
    //               const Center(child: Text('Privacy View')),
    //         ),
    //       ],
    //     ),
    //   ],
    // ),
  ],
);
