import 'package:supabase_flutter/supabase_flutter.dart';

class LoggedInService {
  final SupabaseClient supabaseClient;

  LoggedInService({required this.supabaseClient});

  bool isLoggedIn() {
    return supabaseClient.auth.currentSession != null;
  }

  User? get currentUser => supabaseClient.auth.currentUser;
}
