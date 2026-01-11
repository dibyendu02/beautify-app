import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api_client.dart';
import '../../auth/models/user.dart';
import '../../auth/models/auth_response.dart';

class AuthApiService {
  final ApiClient _apiClient;

  AuthApiService(this._apiClient);

  // Register new user
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    required String role, // 'customer' or 'merchant'
    String? phoneNumber,
    Map<String, dynamic>? additionalData,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (additionalData != null) ...additionalData,
      },
    );

    return AuthResponse.fromJson(response.data!);
  }

  // Login user
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );

    return AuthResponse.fromJson(response.data!);
  }

  // Logout user
  Future<void> logout() async {
    await _apiClient.post('/auth/logout');
  }

  // Refresh token
  Future<AuthResponse> refreshToken({required String refreshToken}) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/refresh',
      data: {
        'refreshToken': refreshToken,
      },
    );

    return AuthResponse.fromJson(response.data!);
  }

  // Verify email
  Future<void> verifyEmail({required String verificationCode}) async {
    await _apiClient.post(
      '/auth/verify-email',
      data: {
        'verificationCode': verificationCode,
      },
    );
  }

  // Resend verification email
  Future<void> resendVerificationEmail({required String email}) async {
    await _apiClient.post(
      '/auth/resend-verification',
      data: {
        'email': email,
      },
    );
  }

  // Forgot password
  Future<void> forgotPassword({required String email}) async {
    await _apiClient.post(
      '/auth/forgot-password',
      data: {
        'email': email,
      },
    );
  }

  // Reset password
  Future<void> resetPassword({
    required String resetToken,
    required String newPassword,
  }) async {
    await _apiClient.post(
      '/auth/reset-password',
      data: {
        'resetToken': resetToken,
        'newPassword': newPassword,
      },
    );
  }

  // Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _apiClient.post(
      '/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }

  // Get current user profile
  Future<User> getCurrentUser() async {
    final response = await _apiClient.get<Map<String, dynamic>>('/auth/me');
    return User.fromJson(response.data!['user']);
  }

  // Update user profile
  Future<User> updateProfile({
    String? name,
    String? phoneNumber,
    String? dateOfBirth,
    String? gender,
    Map<String, dynamic>? preferences,
    Map<String, dynamic>? address,
  }) async {
    final response = await _apiClient.put<Map<String, dynamic>>(
      '/auth/profile',
      data: {
        if (name != null) 'name': name,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (gender != null) 'gender': gender,
        if (preferences != null) 'preferences': preferences,
        if (address != null) 'address': address,
      },
    );

    return User.fromJson(response.data!['user']);
  }

  // Delete account
  Future<void> deleteAccount({required String password}) async {
    await _apiClient.delete(
      '/auth/delete-account',
      data: {
        'password': password,
      },
    );
  }

  // Social authentication (Google, Facebook, Apple)
  Future<AuthResponse> socialAuth({
    required String provider, // 'google', 'facebook', 'apple'
    required String token,
    String? role,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/social/$provider',
      data: {
        'token': token,
        if (role != null) 'role': role,
      },
    );

    return AuthResponse.fromJson(response.data!);
  }

  // Link social account
  Future<void> linkSocialAccount({
    required String provider,
    required String token,
  }) async {
    await _apiClient.post(
      '/auth/link-social/$provider',
      data: {
        'token': token,
      },
    );
  }

  // Unlink social account
  Future<void> unlinkSocialAccount({required String provider}) async {
    await _apiClient.delete('/auth/unlink-social/$provider');
  }

  // Check email availability
  Future<bool> checkEmailAvailable({required String email}) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '/auth/check-email',
      queryParameters: {
        'email': email,
      },
    );

    return response.data!['available'] ?? false;
  }

  // Two-factor authentication
  Future<void> enableTwoFactor() async {
    await _apiClient.post('/auth/2fa/enable');
  }

  Future<void> disableTwoFactor({required String code}) async {
    await _apiClient.post(
      '/auth/2fa/disable',
      data: {
        'code': code,
      },
    );
  }

  Future<AuthResponse> verifyTwoFactor({
    required String email,
    required String password,
    required String code,
  }) async {
    final response = await _apiClient.post<Map<String, dynamic>>(
      '/auth/2fa/verify',
      data: {
        'email': email,
        'password': password,
        'code': code,
      },
    );

    return AuthResponse.fromJson(response.data!);
  }
}

// Provider for auth API service
final authApiServiceProvider = Provider<AuthApiService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return AuthApiService(apiClient);
});