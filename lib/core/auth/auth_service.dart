import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/api_client.dart';
import '../exceptions/api_exceptions.dart';
import '../api/interceptors/auth_interceptor.dart';
import 'models/user.dart';
import 'models/unified_user.dart';
import 'models/user_role.dart';
import 'models/login_request.dart';
import 'models/register_request.dart';

/// Social authentication providers
enum SocialProvider {
  google,
  facebook,
  apple,
}

class AuthService {
  final ApiClient _apiClient;
  final AuthInterceptor _authInterceptor;
  final FlutterSecureStorage _secureStorage;

  AuthService(this._apiClient, this._authInterceptor, this._secureStorage);

  /// Login with email and password (hardcoded logic - no API calls)
  Future<User> login(LoginRequest request) async {
    print('✅ SUCCESS: [AuthService] - login() method called with email: ${request.email}');
    
    try {
      print('🔄 STATE: [AuthService] - Using hardcoded authentication logic');
      
      User user;
      
      // Hardcoded authentication logic
      if (request.email == 'customer@beautify.com') {
        user = User(
          id: 'customer_123',
          email: request.email,
          firstName: 'Customer',
          lastName: 'User',
          phone: '+1234567890',
          isVerified: true,
          role: 'customer',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        print('✅ SUCCESS: [AuthService] - Customer login successful');
      } else if (request.email == 'merchant@beautify.com') {
        user = User(
          id: 'merchant_123',
          email: request.email,
          firstName: 'Merchant',
          lastName: 'User',
          phone: '+1234567890',
          isVerified: true,
          role: 'merchant',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        print('✅ SUCCESS: [AuthService] - Merchant login successful');
      } else {
        print('🚨 ERROR: [AuthService] - Invalid email for hardcoded login');
        throw ApiException('Invalid credentials. Use customer@beautify.com or merchant@beautify.com');
      }
      
      print('✅ SUCCESS: [AuthService] - Created user: ${user.email} (${user.role})');
      
      // Store mock tokens (not needed for hardcoded flow but keeping for compatibility)
      await _authInterceptor.storeTokens('mock_access_token', 'mock_refresh_token');
      print('✅ SUCCESS: [AuthService] - Stored mock authentication tokens');
      
      // Store user data
      await _storeUserData(user);
      print('✅ SUCCESS: [AuthService] - Stored user data locally');
      
      return user;
    } catch (e) {
      print('🚨 ERROR: [AuthService] - Login failed: $e');
      
      if (e is ApiException) {
        print('🚨 ERROR: [AuthService] - API Exception: ${e.message}');
        rethrow;
      }
      print('🚨 ERROR: [AuthService] - Creating new ApiException');
      throw ApiException('Login failed: ${e.toString()}');
    }
  }

  /// Unified login with email and password - returns UnifiedUser (hardcoded)
  Future<UnifiedUser> unifiedLogin(String email, String password) async {
    try {
      // Use hardcoded logic similar to regular login
      throw ApiException('Unified login not needed for hardcoded authentication. Use regular login instead.');
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Login failed: ${e.toString()}');
    }
  }

  /// Register new user (hardcoded logic - no API calls)
  Future<User> register(RegisterRequest request) async {
    print('✅ SUCCESS: [AuthService] - register() method called with email: ${request.email}');
    
    try {
      print('🔄 STATE: [AuthService] - Using hardcoded registration logic');
      
      User user;
      
      // Hardcoded registration logic - auto-assign roles based on email
      if (request.email == 'customer@beautify.com') {
        user = User(
          id: 'customer_${DateTime.now().millisecondsSinceEpoch}',
          email: request.email,
          firstName: request.firstName,
          lastName: request.lastName,
          phone: request.phone,
          isVerified: true,
          role: 'customer',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        print('✅ SUCCESS: [AuthService] - Customer registration successful');
      } else if (request.email == 'merchant@beautify.com') {
        user = User(
          id: 'merchant_${DateTime.now().millisecondsSinceEpoch}',
          email: request.email,
          firstName: request.firstName,
          lastName: request.lastName,
          phone: request.phone,
          isVerified: true,
          role: 'merchant',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        print('✅ SUCCESS: [AuthService] - Merchant registration successful');
      } else {
        print('🚨 ERROR: [AuthService] - Invalid email for hardcoded registration');
        throw ApiException('Registration only available for customer@beautify.com or merchant@beautify.com');
      }
      
      print('✅ SUCCESS: [AuthService] - Created user: ${user.email} (${user.role})');
      
      // Store mock tokens (keeping for compatibility)
      await _authInterceptor.storeTokens('mock_access_token', 'mock_refresh_token');
      print('✅ SUCCESS: [AuthService] - Stored mock authentication token');
      
      // Store user data
      await _storeUserData(user);
      print('✅ SUCCESS: [AuthService] - Stored user data locally');
      
      return user;
    } catch (e) {
      print('🚨 ERROR: [AuthService] - Registration failed: $e');
      
      if (e is ApiException) {
        print('🚨 ERROR: [AuthService] - API Exception: ${e.message}');
        rethrow;
      }
      print('🚨 ERROR: [AuthService] - Creating new ApiException');
      throw ApiException('Registration failed: ${e.toString()}');
    }
  }

  /// Unified registration with role support
  Future<UnifiedUser> unifiedRegister({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
    String? phoneNumber,
    BusinessInfo? businessInfo,
  }) async {
    try {
      final requestData = {
        'email': email,
        'password': password,
        'full_name': fullName,
        'role': role.value,
        if (phoneNumber != null) 'phone_number': phoneNumber,
        if (businessInfo != null) 'business_info': businessInfo.toJson(),
      };

      final response = await _apiClient.post('/auth/register', data: requestData);
      
      final data = response.data;
      final user = UnifiedUser.fromJson(data['user']);
      final accessToken = data['access_token'];
      final refreshToken = data['refresh_token'];
      
      // Store tokens securely
      await _authInterceptor.storeTokens(accessToken, refreshToken);
      
      // Store unified user data
      await _storeUnifiedUserData(user);
      
      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Registration failed: ${e.toString()}');
    }
  }

  /// Logout user (no API calls - clears local storage only)
  Future<void> logout() async {
    try {
      print('🔄 [AuthService] - Logging out user (clearing local storage)');
      // Clear local storage only (no API calls)
      await _authInterceptor.clearTokens();
      await _clearUserData();
      await _clearUnifiedUserData();
      print('✅ [AuthService] - Logout completed successfully');
    } catch (e) {
      print('🚨 [AuthService] - Logout error: $e');
      // Continue anyway to ensure clean state
      await _clearUserData();
      await _clearUnifiedUserData();
    }
  }

  /// Get current user (no API calls - uses local storage only)
  Future<User?> getCurrentUser() async {
    try {
      print('🔍 [AuthService] - Getting current user from local storage...');
      
      // Simply get cached user data (no API validation)
      final cachedUser = await _getCachedUser();
      print('🔍 [AuthService] - Cached user: ${cachedUser?.email ?? 'none'}');
      
      if (cachedUser != null) {
        print('✅ [AuthService] - Found cached user: ${cachedUser.email}');
        return cachedUser;
      }

      print('🔍 [AuthService] - No cached user found');
      return null;
    } catch (e) {
      print('🚨 [AuthService] - getCurrentUser error: $e');
      return null;
    }
  }

  /// Get current unified user
  Future<UnifiedUser?> getCurrentUnifiedUser() async {
    try {
      final hasToken = await _authInterceptor.hasValidToken();
      if (!hasToken) return null;

      // Try to get user from local storage first
      final cachedUser = await _getCachedUnifiedUser();
      if (cachedUser != null) {
        return cachedUser;
      }

      // Fetch from server if not cached
      final response = await _apiClient.get('/auth/me');
      final user = UnifiedUser.fromJson(response.data);
      
      // Cache the user data
      await _storeUnifiedUserData(user);
      
      return user;
    } catch (e) {
      if (e is UnauthorizedException) {
        // Token is invalid, clear local data
        await logout();
      }
      return null;
    }
  }

  /// Update user profile
  Future<User> updateProfile(Map<String, dynamic> userData) async {
    try {
      final response = await _apiClient.put('/auth/profile', data: userData);
      final user = User.fromJson(response.data);
      
      // Update cached user data
      await _storeUserData(user);
      
      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Profile update failed: ${e.toString()}');
    }
  }

  /// Change password
  Future<void> changePassword(String currentPassword, String newPassword) async {
    try {
      await _apiClient.put('/auth/change-password', data: {
        'current_password': currentPassword,
        'new_password': newPassword,
      });
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Password change failed: ${e.toString()}');
    }
  }

  /// Send forgot password email
  Future<void> forgotPassword(String email) async {
    try {
      await _apiClient.post('/auth/forgot-password', data: {
        'email': email,
      });
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Failed to send reset email: ${e.toString()}');
    }
  }

  /// Reset password with token
  Future<void> resetPassword(String token, String newPassword) async {
    try {
      await _apiClient.post('/auth/reset-password', data: {
        'token': token,
        'password': newPassword,
      });
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Password reset failed: ${e.toString()}');
    }
  }

  /// Upload profile picture
  Future<User> uploadProfilePicture(String imagePath) async {
    try {
      final response = await _apiClient.upload(
        '/auth/profile/avatar',
        imagePath,
        fileName: 'avatar',
      );
      
      final user = User.fromJson(response.data);
      await _storeUserData(user);
      
      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Profile picture upload failed: ${e.toString()}');
    }
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    return await _authInterceptor.hasValidToken();
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    try {
      await _apiClient.delete('/auth/account');
      await logout();
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Account deletion failed: ${e.toString()}');
    }
  }

  /// Social authentication methods
  
  /// Sign in with Google
  Future<User> signInWithGoogle(String accessToken, {String? idToken}) async {
    try {
      final response = await _apiClient.post('/auth/social/google', data: {
        'access_token': accessToken,
        if (idToken != null) 'id_token': idToken,
      });

      final data = response.data;
      final user = User.fromJson(data['user']);
      final jwtAccessToken = data['access_token'];
      final refreshToken = data['refresh_token'];

      // Store tokens securely
      await _authInterceptor.storeTokens(jwtAccessToken, refreshToken);
      
      // Store user data
      await _storeUserData(user);

      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Google sign-in failed: ${e.toString()}');
    }
  }

  /// Sign in with Facebook
  Future<User> signInWithFacebook(String accessToken) async {
    try {
      final response = await _apiClient.post('/auth/social/facebook', data: {
        'access_token': accessToken,
      });

      final data = response.data;
      final user = User.fromJson(data['user']);
      final jwtAccessToken = data['access_token'];
      final refreshToken = data['refresh_token'];

      // Store tokens securely
      await _authInterceptor.storeTokens(jwtAccessToken, refreshToken);
      
      // Store user data
      await _storeUserData(user);

      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Facebook sign-in failed: ${e.toString()}');
    }
  }

  /// Sign in with Apple
  Future<User> signInWithApple({
    required String identityToken,
    required String authorizationCode,
    required String userIdentifier,
    String? givenName,
    String? familyName,
    String? email,
    String? nonce,
  }) async {
    try {
      final response = await _apiClient.post('/auth/social/apple', data: {
        'identity_token': identityToken,
        'authorization_code': authorizationCode,
        'user_identifier': userIdentifier,
        if (givenName != null) 'given_name': givenName,
        if (familyName != null) 'family_name': familyName,
        if (email != null) 'email': email,
        if (nonce != null) 'nonce': nonce,
      });

      final data = response.data;
      final user = User.fromJson(data['user']);
      final jwtAccessToken = data['access_token'];
      final refreshToken = data['refresh_token'];

      // Store tokens securely
      await _authInterceptor.storeTokens(jwtAccessToken, refreshToken);
      
      // Store user data
      await _storeUserData(user);

      return user;
    } catch (e) {
      if (e is ApiException) {
        rethrow;
      }
      throw ApiException('Apple sign-in failed: ${e.toString()}');
    }
  }

  // Private methods
  static const String _userDataKey = 'user_data';
  static const String _unifiedUserDataKey = 'unified_user_data';

  Future<void> _storeUserData(User user) async {
    await _secureStorage.write(key: _userDataKey, value: jsonEncode(user.toJson()));
  }

  Future<void> _storeUnifiedUserData(UnifiedUser user) async {
    await _secureStorage.write(key: _unifiedUserDataKey, value: jsonEncode(user.toJson()));
  }

  Future<User?> _getCachedUser() async {
    try {
      final userDataString = await _secureStorage.read(key: _userDataKey);
      if (userDataString != null) {
        return User.fromJson(jsonDecode(userDataString));
      }
    } catch (e) {
      // If parsing fails, clear corrupted data
      await _clearUserData();
    }
    return null;
  }

  Future<UnifiedUser?> _getCachedUnifiedUser() async {
    try {
      final userDataString = await _secureStorage.read(key: _unifiedUserDataKey);
      if (userDataString != null) {
        return UnifiedUser.fromJson(jsonDecode(userDataString));
      }
    } catch (e) {
      // If parsing fails, clear corrupted data
      await _clearUnifiedUserData();
    }
    return null;
  }

  Future<void> _clearUserData() async {
    await _secureStorage.delete(key: _userDataKey);
  }

  Future<void> _clearUnifiedUserData() async {
    await _secureStorage.delete(key: _unifiedUserDataKey);
  }
}

// Providers
final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  const secureStorage = FlutterSecureStorage();
  return AuthInterceptor(secureStorage);
});

final authServiceProvider = Provider<AuthService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  final authInterceptor = ref.watch(authInterceptorProvider);
  const secureStorage = FlutterSecureStorage();
  return AuthService(apiClient, authInterceptor, secureStorage);
});

// Auth state provider
final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.loading()) {
    print('🔄 STATE: [AuthNotifier] - Constructor called, initializing auth');
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    print('🔄 STATE: [AuthNotifier] - _initializeAuth() called');
    try {
      print('🔄 STATE: [AuthNotifier] - Getting current user from AuthService');
      final user = await _authService.getCurrentUser();
      print('🔄 STATE: [AuthNotifier] - Got user from AuthService: ${user?.email ?? 'null'}');
      
      state = AsyncValue.data(user);
      print('🔄 STATE: [AuthNotifier] - Initial auth state set to: ${user != null ? 'logged in (${user.email})' : 'not logged in'}');
    } catch (e) {
      print('🚨 ERROR: [AuthNotifier] - Failed to initialize auth: $e');
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> login(LoginRequest request) async {
    print('🔄 STATE: [AuthNotifier] - login() method called with email: ${request.email}');
    print('🔄 STATE: [AuthNotifier] - Setting state to loading');
    
    state = const AsyncValue.loading();
    
    try {
      print('🔄 STATE: [AuthNotifier] - Calling authService.login()');
      final user = await _authService.login(request);
      
      print('✅ SUCCESS: [AuthNotifier] - AuthService returned user: ${user.email} (ID: ${user.id}, Role: ${user.role})');
      print('🔄 STATE: [AuthNotifier] - Setting state to data with user');
      
      state = AsyncValue.data(user);
      
      print('🔄 STATE: [AuthNotifier] - State updated successfully');
      print('🔄 STATE: [AuthNotifier] - Current state type: ${state.runtimeType}');
      
      // Verify the state was set correctly
      state.when(
        data: (stateUser) {
          print('✅ SUCCESS: [AuthNotifier] - State verification: User in state: ${stateUser?.email}');
        },
        loading: () {
          print('🚨 ERROR: [AuthNotifier] - State verification: Still loading after setting data');
        },
        error: (error, stack) {
          print('🚨 ERROR: [AuthNotifier] - State verification: Error in state: $error');
        },
      );
      
    } catch (e) {
      print('🚨 ERROR: [AuthNotifier] - Login failed with error: $e');
      print('🔄 STATE: [AuthNotifier] - Setting state to error');
      
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> register(RegisterRequest request) async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.register(request);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  Future<void> updateProfile(Map<String, dynamic> userData) async {
    try {
      final user = await _authService.updateProfile(userData);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> uploadProfilePicture(String imagePath) async {
    try {
      final user = await _authService.uploadProfilePicture(imagePath);
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  /// Social authentication methods
  Future<void> socialLogin(SocialProvider provider, Map<String, dynamic> credentials) async {
    state = const AsyncValue.loading();
    try {
      User user;
      switch (provider) {
        case SocialProvider.google:
          user = await _authService.signInWithGoogle(
            credentials['accessToken'], 
            idToken: credentials['idToken'],
          );
          break;
        case SocialProvider.facebook:
          user = await _authService.signInWithFacebook(credentials['accessToken']);
          break;
        case SocialProvider.apple:
          user = await _authService.signInWithApple(
            identityToken: credentials['identityToken'],
            authorizationCode: credentials['authorizationCode'],
            userIdentifier: credentials['userIdentifier'],
            givenName: credentials['givenName'],
            familyName: credentials['familyName'],
            email: credentials['email'],
            nonce: credentials['nonce'],
          );
          break;
      }
      state = AsyncValue.data(user);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  bool get isAuthenticated => state.value != null;
  User? get currentUser => state.value;

  // Mock login for UI testing
  Future<void> mockLogin(String email) async {
    state = const AsyncValue.loading();
    try {
      // Create mock user based on email
      User mockUser;
      if (email == 'customer@beautify.com') {
        mockUser = User(
          id: 'customer_123',
          email: email,
          firstName: 'Customer',
          lastName: 'User',
          phone: '+1234567890',
          isVerified: true,
          role: 'customer',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else if (email == 'merchant@beautify.com') {
        mockUser = User(
          id: 'merchant_123',
          email: email,
          firstName: 'Merchant',
          lastName: 'User',
          phone: '+1234567890',
          isVerified: true,
          role: 'merchant',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      } else {
        throw Exception('Invalid mock user email');
      }

      // Store mock user data locally (simulate successful authentication)
      // Since _storeUserData is private, we'll skip storage for mock login
      // The user will be stored in state which is what matters for routing
      
      // Update state
      state = AsyncValue.data(mockUser);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}