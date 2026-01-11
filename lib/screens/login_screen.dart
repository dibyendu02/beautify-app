import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../core/auth/providers/user_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _performLogin() async {
    print('🔐 LOGIN: Button pressed - starting login process');
    
    if (_isLoading) {
      print('🔐 LOGIN: Already loading, ignoring request');
      return;
    }
    
    // Basic validation
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      print('🚨 ERROR: [LoginScreen] - Empty email or password');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter both email and password'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    print('🔐 LOGIN: User credentials - email: $email, password: ${password.isNotEmpty ? '[PROVIDED]' : '[EMPTY]'}');

    setState(() {
      _isLoading = true;
    });
    
    print('🔄 STATE: [LoginScreen] - Loading state set to true');

    try {
      print('🔐 LOGIN: Calling userProvider.login() with email: $email');
      
      // Use userProvider for real authentication
      await ref.read(userProvider.notifier).login(email, password);
      
      // Wait a moment for state to propagate
      await Future.delayed(const Duration(milliseconds: 200));
      
      // Check if login was successful by checking the user state
      final userState = ref.read(userProvider);
      
      if (userState.user != null) {
        print('✅ SUCCESS: [LoginScreen] - Login successful, user: ${userState.user!.email} (${userState.user!.role})');
        print('🌐 ROUTER: [LoginScreen] - Router will handle redirect to appropriate home');
        
        // Clear any previous error states
        ref.read(userProvider.notifier).clearError();
        
        // Router will handle redirect automatically based on userProvider
        // Don't manually navigate - let the router redirect based on user state
      } else if (userState.error != null) {
        print('🚨 ERROR: [LoginScreen] - Login failed with error: ${userState.error}');
        
        // Parse API error for better user experience
        String errorMessage = _parseApiError(userState.error!);
        
        // Show error to user
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Dismiss',
                textColor: Colors.white,
                onPressed: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                },
              ),
            ),
          );
        }
      } else {
        print('🚨 WARNING: [LoginScreen] - Login completed but no user or error in state');
        
        // If no user and no error, something went wrong with state management  
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login failed - please try again'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (error) {
      print('🚨 ERROR: [LoginScreen] - Login failed with exception: $error');
      
      // Handle any unexpected errors
      if (mounted) {
        String errorMessage = 'Login failed';
        
        // Parse common error messages
        if (error.toString().contains('Invalid credentials')) {
          errorMessage = 'Invalid email or password';
        } else if (error.toString().contains('Network')) {
          errorMessage = 'Network error. Please check your connection';
        } else if (error.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please try again';
        } else {
          errorMessage = error.toString().replaceAll('Exception: ', '');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Try Again',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                _performLogin();
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('🔄 STATE: [LoginScreen] - Loading state set to false');
      }
    }
  }

  /// Parse API error response to extract meaningful error messages for login
  String _parseApiError(String errorString) {
    try {
      // Handle specific login errors
      if (errorString.contains('Invalid credentials') || errorString.contains('invalid credentials')) {
        return 'Invalid email or password. Please try again.';
      }
      if (errorString.contains('User not found') || errorString.contains('user not found')) {
        return 'No account found with this email address.';
      }
      if (errorString.contains('Account not verified') || errorString.contains('not verified')) {
        return 'Please verify your email before logging in.';
      }
      if (errorString.contains('Account locked') || errorString.contains('locked')) {
        return 'Account temporarily locked. Please try again later.';
      }
      if (errorString.contains('Password expired') || errorString.contains('expired')) {
        return 'Password expired. Please reset your password.';
      }
      if (errorString.contains('invalid email') || errorString.contains('email format')) {
        return 'Please enter a valid email address';
      }
      if (errorString.contains('Network') || errorString.contains('network')) {
        return 'Network error. Please check your connection and try again.';
      }
      if (errorString.contains('timeout')) {
        return 'Request timed out. Please try again.';
      }
      if (errorString.contains('500') || errorString.contains('server error')) {
        return 'Server error. Please try again later.';
      }
      if (errorString.contains('400') || errorString.contains('Bad Request')) {
        return 'Invalid login information. Please check and try again.';
      }
      if (errorString.contains('401') || errorString.contains('Unauthorized')) {
        return 'Invalid email or password. Please try again.';
      }
      
      // Clean up generic error messages
      String cleanError = errorString.replaceAll('Exception: ', '').replaceAll('Error: ', '');
      if (cleanError.length > 100) {
        return 'Login failed. Please try again.';
      }
      
      return cleanError.isEmpty ? 'Login failed. Please try again.' : cleanError;
    } catch (e) {
      return 'Login failed. Please try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.primaryGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height - 
                            MediaQuery.of(context).padding.top - 
                            MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 40),
                    
                    // Logo and Brand
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.white.withAlpha(51),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withAlpha(51),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Image.asset(
                            'assets/images/beautify_logo.png',
                            width: 80,
                            height: 80,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              // Fallback to spa icon if image fails to load
                              return const Icon(
                                Icons.spa,
                                size: 60,
                                color: AppColors.white,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'beautify',
                      style: AppTextStyles.brandTitle,
                    ),
                    const SizedBox(height: 60),
                    
                    // Sign In Title
                    Text(
                      'Sign in',
                      style: AppTextStyles.h2.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Welcome back to your beauty journey',
                      style: AppTextStyles.brandSubtitle,
                    ),
                    const SizedBox(height: 32),
                    
                    // Email Field
                    CustomTextField(
                      controller: _emailController,
                      hintText: 'jonathan.smith@gmail.com',
                      label: 'Email',
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    
                    // Password Field
                    CustomTextField(
                      controller: _passwordController,
                      hintText: '••••••••••••',
                      label: 'Password',
                      isPassword: true,
                    ),
                    const SizedBox(height: 16),
                    
                    // Remember Me
                    Row(
                      children: [
                        SizedBox(
                          height: 20,
                          width: 20,
                          child: Checkbox(
                            value: _rememberMe,
                            onChanged: (value) {
                              setState(() {
                                _rememberMe = value ?? false;
                              });
                            },
                            fillColor: WidgetStateProperty.resolveWith((states) {
                              if (states.contains(WidgetState.selected)) {
                                return AppColors.white;
                              }
                              return Colors.transparent;
                            }),
                            checkColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.white, width: 2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Remember me',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Sign In Button
                    CustomButton(
                      text: 'Sign In',
                      onPressed: _isLoading ? null : () => _performLogin(),
                      isLoading: _isLoading,
                      isSecondary: false,
                    ),
                    const SizedBox(height: 24),
                    
                    // Sign Up Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account? ",
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.white.withAlpha(204),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.go('/register');
                          },
                          child: Text(
                            'Sign Up',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.white,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Forgot Password
                    GestureDetector(
                      onTap: () {
                        context.go('/forgot-password');
                      },
                      child: Text(
                        'Forgot Password?',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.white.withAlpha(204),
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

