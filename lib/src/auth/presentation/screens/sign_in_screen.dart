import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/resources/colors.dart';
import 'package:reminiss/core/app/resources/fonts.dart';
import 'package:reminiss/core/app/resources/media_res.dart';
import 'package:reminiss/core/app/widgets/gradient_background.dart';
import 'package:reminiss/core/app/widgets/rounded_button.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/services/dependency_injection.dart';
import 'package:reminiss/core/utils/core_utils.dart';
import 'package:reminiss/src/auth/data/models/local_user_model.dart';
import 'package:reminiss/src/auth/presentation/bloc/auth_bloc.dart';
import 'package:reminiss/src/auth/presentation/screens/forms/sign_in_form.dart';
import 'package:reminiss/src/auth/presentation/screens/widgets/auth_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  late final StreamSubscription<void> _authSubscription;

  @override
  void initState() {
    super.initState();

    _authSubscription = sl<Supabase>().client.auth.onAuthStateChange.listen((
      data,
    ) {
      debugPrint('Listening to the auth stream ....');
      debugPrint('Auth Event is ${data.event.jsName}');
      final session = data.session;
      if (session != null) {
        if (!mounted) return;
        final user = session.user;
        context.userProvider.cacheUserData(
          LocalUserModel(
            uid: user.id,
            email: user.email!,
            name: user.userMetadata!['fullName'] as String,
          ),
        );
        context.goNamed(RouteName.home);
      }
    });
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    debugPrint('Cancelling the _authSubscription ....');
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (_, state) {
          if (state is AuthError) {
            CoreUtils.showSnackbar(context, state.message);
          } else if (state is SignedIn) {
            debugPrint('User After Signed In => ${state.user}');
            if (sl<Supabase>().client.auth.currentSession != null) {
              sl<Supabase>().client.auth.refreshSession();
            }

            if (kDebugMode) print('........ Signed In successfully ........');
          }
        },
        builder: (_, state) {
          return GradientBackground(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const Image(
                      height: 150,
                      width: 150,
                      image: AssetImage(MediaRes.appIcon),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Sign In ',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        fontFamily: Fonts.aeonik,
                      ),
                    ),
                    const SizedBox(height: 40),
                    SignInForm(
                      formKey: formKey,
                      emailController: emailController,
                      passwordController: passwordController,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        style: const ButtonStyle(
                          padding: WidgetStatePropertyAll(EdgeInsets.zero),
                          splashFactory: NoSplash.splashFactory,
                        ),
                        onPressed: () {
                          context.pushNamed(RouteName.forgetPassword);
                        },
                        child: const Text(
                          'Forgot Password?',
                          style: TextStyle(color: Colours.grey600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (state is AuthLoading)
                      const Center(child: CircularProgressIndicator())
                    else
                      RoundedButton(
                        'Sign In',
                        onPressed: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          if (formKey.currentState!.validate()) {
                            context.read<AuthBloc>().add(
                              SignInEvent(
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                              ),
                            );
                          }
                        },
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? "),
                        TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            context.pushNamed(RouteName.signUp);
                          },
                          child: const Text('Create Account'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      spacing: 12,
                      children: <Widget>[
                        Expanded(child: Divider(thickness: 1)),
                        Text('OR'),
                        Expanded(child: Divider(thickness: 1)),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 15,
                      children: [
                        AuthButton(
                          image: AssetImage(MediaRes.googleIcon),
                        ),
                        AuthButton(
                          image: AssetImage(MediaRes.facebookIcon),
                        ),
                        AuthButton(image: AssetImage(MediaRes.xIcon)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
