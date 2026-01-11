import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/register_request.dart';
import '../models/login_request.dart';
import '../auth_service.dart';

class UserState {
  final User? user;
  final bool isLoading;
  final String? error;

  const UserState({
    this.user,
    this.isLoading = false,
    this.error,
  });

  UserState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return UserState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class UserNotifier extends StateNotifier<UserState> {
  final AuthService _authService;

  UserNotifier(this._authService) : super(const UserState()) {
    print('🔄 STATE: [UserNotifier] - Constructor called, initializing user state');
    _initializeUser();
  }

  Future<void> _initializeUser() async {
    // Set loading state first
    state = state.copyWith(isLoading: true);
    await loadCurrentUser();
  }

  Future<void> login(String email, String password) async {
    print('🔄 STATE: [UserNotifier] - login() called with email: $email');
    print('🔄 STATE: [UserNotifier] - Setting loading state to true');
    
    state = state.copyWith(isLoading: true, clearError: true);
    
    try {
      print('🔄 STATE: [UserNotifier] - Calling AuthService.login() with real API');
      
      // Use real AuthService for API login
      final loginRequest = LoginRequest(email: email, password: password);
      final user = await _authService.login(loginRequest);
      
      print('✅ SUCCESS: [UserNotifier] - AuthService returned user: ${user.email} (${user.role})');
      print('🔄 STATE: [UserNotifier] - Setting state with user and loading false');
      
      state = state.copyWith(user: user, isLoading: false, clearError: true);
      
      print('✅ SUCCESS: [UserNotifier] - Login completed, user: ${user.email} (${user.role})');
      print('🔄 STATE: [UserNotifier] - Final state: isLoading=${state.isLoading}, user=${state.user?.email}');
      
      // Give a small delay to ensure state propagates to router
      await Future.delayed(const Duration(milliseconds: 100));
    } catch (e) {
      print('🚨 ERROR: [UserNotifier] - Login failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String fullName,
    String? phoneNumber,
  }) async {
    print('🔄 STATE: [UserNotifier] - register() called with email: $email');
    print('🔄 STATE: [UserNotifier] - Setting loading state to true immediately');
    
    // CRITICAL: Set loading state immediately to prevent router redirects
    state = state.copyWith(isLoading: true, clearError: true);
    
    print('🔄 STATE: [UserNotifier] - Current state after setting loading: isLoading=${state.isLoading}, user=${state.user?.email}');
    
    try {
      print('🔄 STATE: [UserNotifier] - Calling AuthService.register() with real API');
      
      // Split fullName into firstName and lastName for backend compatibility
      final nameParts = fullName.trim().split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : fullName;
      final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
      
      print('🔄 STATE: [UserNotifier] - Split name: firstName=$firstName, lastName=$lastName');
      
      // FIXED: Use correct field names that match backend expectations
      final registerRequest = RegisterRequest(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phone: phoneNumber, // Backend expects 'phone', not 'phoneNumber'
        role: 'customer', // Explicitly set role to prevent validation errors
      );
      
      print('🔄 STATE: [UserNotifier] - Register request created with role: customer, calling API...');
      print('🔄 STATE: [UserNotifier] - Request data: email=$email, firstName=$firstName, lastName=$lastName, phone=${phoneNumber ?? 'null'}, role=customer');
      
      final user = await _authService.register(registerRequest);
      
      print('✅ SUCCESS: [UserNotifier] - AuthService returned user: ${user.email} (${user.role})');
      print('🔄 STATE: [UserNotifier] - Setting state with user and loading false');
      
      // Ensure state is set properly
      state = state.copyWith(user: user, isLoading: false, clearError: true);
      
      print('✅ SUCCESS: [UserNotifier] - Registration completed, user: ${user.email} (${user.role})');
      print('🔄 STATE: [UserNotifier] - Final state: isLoading=${state.isLoading}, user=${state.user?.email}');
      
      // Give additional time for state propagation and UI stabilization
      await Future.delayed(const Duration(milliseconds: 200));
      
    } catch (e) {
      print('🚨 ERROR: [UserNotifier] - Registration failed: $e');
      
      // Enhanced error handling - preserve detailed error information
      String errorMessage = e.toString();
      
      // Parse specific validation errors to provide better feedback
      if (errorMessage.contains('Role must be customer or merchant')) {
        errorMessage = 'Invalid user role specified';
        print('🚨 ERROR: [UserNotifier] - Role validation error detected');
      } else if (errorMessage.contains('already exists') || errorMessage.contains('already registered')) {
        errorMessage = 'This email is already registered';
        print('🚨 ERROR: [UserNotifier] - Email already exists error');
      } else if (errorMessage.contains('validation failed') || errorMessage.contains('Validation failed')) {
        print('🚨 ERROR: [UserNotifier] - General validation error');
      }
      
      // Ensure loading is turned off even on error
      state = state.copyWith(error: errorMessage, isLoading: false);
      
      print('🔄 STATE: [UserNotifier] - Error state set: error=${state.error}, isLoading=${state.isLoading}');
      
      // Don't rethrow here - let the UI handle the error state
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    
    try {
      print('🔄 STATE: [UserNotifier] - Logging out user');
      // Use real AuthService for logout
      await _authService.logout();
      print('✅ SUCCESS: [UserNotifier] - User logged out successfully');
      state = const UserState();
    } catch (e) {
      print('🚨 ERROR: [UserNotifier] - Logout failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadCurrentUser() async {
    print('🔄 STATE: [UserNotifier] - loadCurrentUser() called');
    state = state.copyWith(isLoading: true);
    
    try {
      print('🔄 STATE: [UserNotifier] - Getting current user from AuthService');
      // Use real AuthService to get current user
      final user = await _authService.getCurrentUser();
      print('🔄 STATE: [UserNotifier] - Found stored user: ${user?.email ?? 'none'}');
      
      state = state.copyWith(user: user, isLoading: false);
      
      print('🔄 STATE: [UserNotifier] - loadCurrentUser completed, user: ${user?.email ?? 'null'}');
    } catch (e) {
      print('🚨 ERROR: [UserNotifier] - loadCurrentUser failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    print('🔄 STATE: [UserNotifier] - updateProfile() called');
    state = state.copyWith(isLoading: true, clearError: true);
    
    try {
      final currentUser = state.user;
      if (currentUser == null) {
        throw Exception('No user logged in');
      }
      
      print('🔄 STATE: [UserNotifier] - Calling AuthService.updateProfile() with real API');
      
      // Use real AuthService for profile update
      final updatedUser = await _authService.updateProfile({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
      });
      
      state = state.copyWith(user: updatedUser, isLoading: false);
      print('✅ SUCCESS: [UserNotifier] - Profile updated for: ${updatedUser.email}');
    } catch (e) {
      print('🚨 ERROR: [UserNotifier] - updateProfile failed: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
      rethrow;
    }
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }

  bool get isAuthenticated => state.user != null;
  bool get isCustomer => state.user?.isCustomer ?? false;
  bool get isMerchant => state.user?.isMerchant ?? false;
  String? get userRole => state.user?.role;

}

final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return UserNotifier(authService);
});