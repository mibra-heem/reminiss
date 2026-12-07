import 'package:flutter_dotenv/flutter_dotenv.dart';

const kDefaultAvatar =
    'https://images.freeimages.com/fic/images/icons/573/must_have/256/user.png';

const appName = 'reminiss';
const kFirstTimerKey = 'first_timer';

final supabaseAppUrl = dotenv.env['SUPABASE_APP_URL'] ?? '';
final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

final mapboxApiKey = dotenv.env['MAPBOX_API_KEY'] ?? '';
