class RoutePath{
  const RoutePath._();

  // Full screen routes section
  static const initial = '/';
  static const onBoarding = '/on-boarding';
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const loginCallback = '/login-callback';
  static const signUp = '/sign-up';
  static const forgetPassword = '/forget-password';
  static const dashboard = '/dashboard';
  static const addMemory = '/add-memory';
  static const map = '/map';
  static const memories = '/memories';
  static const memory = '/memory';

  // Tab view routes section
  static const home = '/home';
  static const profile = '/profile';

  // Nested Tab view routes section
  static const editProfile = '$profile/edit-profile';
  static const setting = '$profile/setting';
  static const notification = '$profile/notiflcation';
  static const privacy = '$profile/privacy';
  static const favourite = '$profile/favourite';

}

class RouteName{
  const RouteName._();

  // Full screen routes section
  static const initial = 'initial';
  static const onBoarding = 'on-boarding';
  static const splash = 'splash';
  static const signIn = 'sign-in';
  static const signUp = 'sign-up';
  static const loginCallback = 'login-callback';
  static const forgetPassword = 'forget-password';
  static const dashboard = 'dashboard';
  static const addMemory = 'add-memory';
  static const memories = 'memories';
  static const memory = 'memory';
  static const map = 'map';

  // Tab view routes section
  static const home = 'home';
  static const profile = 'profile';

  // Nested Tab view routes section
  static const editProfile = 'edit-profile';
  static const setting = 'setting';
  static const notification = 'notiflcation';
  static const privacy = 'privacy';
  static const favourite = 'favourite';

}
