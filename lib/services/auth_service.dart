import 'package:supabase_flutter/supabase_flutter.dart';

/// Authentication service for Supabase
/// Handles sign up, sign in, sign out, and auth state management
class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  
  // Get current user
  User? get currentUser => _supabase.auth.currentUser;
  
  // Get current session
  Session? get currentSession => _supabase.auth.currentSession;
  
  // Get auth token for API calls
  String? get token {
    final session = _supabase.auth.currentSession;
    final token = session?.accessToken;
    print('🔐 AuthService.token called:');
    print('   Session exists: ${session != null}');
    print('   Token exists: ${token != null}');
    if (token != null) {
      print('   Token preview: ${token.substring(0, 20)}...');
    }
    return token;
  }
  
  // Check if user is logged in
  bool get isLoggedIn => currentUser != null;
  
  /// Sign up with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }
  
  /// Sign in with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  /// Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
  
  /// Listen to auth state changes
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
