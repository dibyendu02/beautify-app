import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_button.dart';
import '../core/auth/providers/user_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _agreeToTerms = false;
  bool _isLoading = false;
  
  // Validation state
  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  PasswordStrength _passwordStrength = PasswordStrength.weak;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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
                    
                    // Back Button (positioned at top-left)
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            context.go('/login');
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.white.withAlpha(51),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: AppColors.white,
                              size: 20,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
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
                    const SizedBox(height: 40),
                    
                    // Sign Up Title
                    Text(
                      'Create Account',
                      style: AppTextStyles.h2.copyWith(color: AppColors.white),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Join our beauty community today',
                      style: AppTextStyles.brandSubtitle,
                    ),
                    const SizedBox(height: 32),
                    
                    // Signup Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Full Name Field
                          _ValidatedTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            hintText: 'Enter your full name',
                            keyboardType: TextInputType.name,
                            prefixIcon: Icons.person_outline,
                            error: _nameError,
                            onChanged: _validateName,
                          ),
                          const SizedBox(height: 16),
                          
                          // Phone Field
                          _ValidatedTextField(
                            controller: _phoneController,
                            label: 'Phone Number',
                            hintText: 'Enter your phone number',
                            keyboardType: TextInputType.phone,
                            prefixIcon: Icons.phone_outlined,
                            error: _phoneError,
                            onChanged: _validatePhone,
                          ),
                          const SizedBox(height: 16),
                          
                          // Email Field
                          _ValidatedTextField(
                            controller: _emailController,
                            label: 'Email Address *',
                            hintText: 'Enter your email address',
                            keyboardType: TextInputType.emailAddress,
                            prefixIcon: Icons.email_outlined,
                            error: _emailError,
                            onChanged: _validateEmail,
                          ),
                          const SizedBox(height: 16),
                          
                          // Password Field
                          _ValidatedTextField(
                            controller: _passwordController,
                            label: 'Password *',
                            hintText: 'Create a strong password',
                            isPassword: true,
                            prefixIcon: Icons.lock_outline,
                            error: _passwordError,
                            onChanged: _validatePassword,
                            suffix: _buildPasswordStrengthIndicator(),
                          ),
                          const SizedBox(height: 16),
                          
                          // Confirm Password Field
                          _ValidatedTextField(
                            controller: _confirmPasswordController,
                            label: 'Confirm Password',
                            hintText: 'Re-enter your password',
                            isPassword: true,
                            prefixIcon: Icons.lock_outline,
                            error: _confirmPasswordError,
                            onChanged: _validateConfirmPassword,
                          ),
                          const SizedBox(height: 24),
                          
                          // Terms Agreement
                          _buildTermsAgreement(),
                          const SizedBox(height: 32),
                          
                          // Sign Up Button
                          CustomButton(
                            text: 'Create Account',
                            onPressed: _canSubmit() && !_isLoading ? _handleSignup : null,
                            isLoading: _isLoading,
                          ),
                          const SizedBox(height: 24),
                          
                          // Divider
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 1,
                                  color: AppColors.white.withAlpha(77),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  'OR',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.white.withAlpha(204),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 1,
                                  color: AppColors.white.withAlpha(77),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          
                          // Social Signup
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _SocialSignupButton(
                                imagePath: 'assets/icons/googleIcon.png',
                                label: 'Google',
                                onTap: _handleGoogleSignup,
                              ),
                              const SizedBox(width: 16),
                              _SocialSignupButton(
                                icon: Icons.apple,
                                label: 'Apple',
                                onTap: _handleAppleSignup,
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          
                          // Sign In Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Already have an account? ",
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.white.withAlpha(204),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  context.go('/login');
                                },
                                child: Text(
                                  'Sign In',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _buildPasswordStrengthIndicator() {
    Color strengthColor;
    String strengthText;
    
    switch (_passwordStrength) {
      case PasswordStrength.weak:
        strengthColor = AppColors.error;
        strengthText = 'Weak';
        break;
      case PasswordStrength.medium:
        strengthColor = AppColors.warning;
        strengthText = 'Medium';
        break;
      case PasswordStrength.strong:
        strengthColor = AppColors.success;
        strengthText = 'Strong';
        break;
    }
    
    if (_passwordController.text.isEmpty) {
      return const SizedBox();
    }
    
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 4,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(2),
              color: strengthColor.withValues(alpha: 0.3),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: _passwordStrength == PasswordStrength.weak ? 1 : 
                        _passwordStrength == PasswordStrength.medium ? 2 : 3,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: strengthColor,
                    ),
                  ),
                ),
                if (_passwordStrength != PasswordStrength.strong)
                  Expanded(
                    flex: _passwordStrength == PasswordStrength.weak ? 2 : 1,
                    child: const SizedBox(),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            strengthText,
            style: AppTextStyles.bodySmall.copyWith(
              color: strengthColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTermsAgreement() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 20,
          width: 20,
          child: Checkbox(
            value: _agreeToTerms,
            onChanged: (value) {
              setState(() {
                _agreeToTerms = value ?? false;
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
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.white.withAlpha(204),
              ),
              children: [
                const TextSpan(text: 'I agree to the '),
                TextSpan(
                  text: 'Terms & Conditions',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.white,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.white,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Validation methods
  void _validateName(String value) {
    setState(() {
      if (value.isEmpty) {
        _nameError = 'Name is required';
      } else if (value.length < 2) {
        _nameError = 'Name must be at least 2 characters';
      } else {
        _nameError = null;
      }
    });
  }

  void _validatePhone(String value) {
    setState(() {
      if (value.isNotEmpty) {
        // Phone validation (basic)
        final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,}$');
        if (!phoneRegex.hasMatch(value)) {
          _phoneError = 'Please enter a valid phone number';
        } else {
          _phoneError = null;
        }
      } else {
        _phoneError = null;
      }
    });
  }

  void _validateEmail(String value) {
    setState(() {
      if (value.isEmpty) {
        _emailError = 'Email is required';
      } else {
        // Email validation
        final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
        if (!emailRegex.hasMatch(value)) {
          _emailError = 'Please enter a valid email address';
        } else {
          _emailError = null;
        }
      }
    });
  }

  void _validatePassword(String value) {
    setState(() {
      if (value.isEmpty) {
        _passwordError = 'Password is required';
        _passwordStrength = PasswordStrength.weak;
      } else if (value.length < 8) {
        _passwordError = 'Password must be at least 8 characters';
        _passwordStrength = PasswordStrength.weak;
      } else {
        _passwordError = null;
        
        // Calculate password strength
        int score = 0;
        if (value.length >= 8) score++;
        if (RegExp(r'[A-Z]').hasMatch(value)) score++;
        if (RegExp(r'[a-z]').hasMatch(value)) score++;
        if (RegExp(r'[0-9]').hasMatch(value)) score++;
        if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) score++;
        
        if (score < 3) {
          _passwordStrength = PasswordStrength.weak;
        } else if (score < 5) {
          _passwordStrength = PasswordStrength.medium;
        } else {
          _passwordStrength = PasswordStrength.strong;
        }
      }
      
      // Re-validate confirm password if it has content
      if (_confirmPasswordController.text.isNotEmpty) {
        _validateConfirmPassword(_confirmPasswordController.text);
      }
    });
  }

  void _validateConfirmPassword(String value) {
    setState(() {
      if (value.isEmpty) {
        _confirmPasswordError = 'Please confirm your password';
      } else if (value != _passwordController.text) {
        _confirmPasswordError = 'Passwords do not match';
      } else {
        _confirmPasswordError = null;
      }
    });
  }

  bool _canSubmit() {
    return _nameError == null &&
           _phoneError == null &&
           _emailError == null &&
           _passwordError == null &&
           _confirmPasswordError == null &&
           _nameController.text.isNotEmpty &&
           _emailController.text.isNotEmpty &&
           _passwordController.text.isNotEmpty &&
           _confirmPasswordController.text.isNotEmpty &&
           _agreeToTerms &&
           !_isLoading;
  }

  Future<void> _handleSignup() async {
    if (!_canSubmit()) return;
    
    print('🔐 SIGNUP: Button clicked - starting registration process');
    
    // CRITICAL: Set loading state immediately to prevent router redirects
    setState(() {
      _isLoading = true;
    });
    
    print('🔄 STATE: [SignupScreen] - Loading state set to true immediately');

    try {
      print('🔐 SIGNUP: Extracting user data for registration');
      
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      final fullName = _nameController.text.trim();
      final phoneNumber = _phoneController.text.trim();
      final phoneNumberOrNull = phoneNumber.isEmpty ? null : phoneNumber;
      
      print('🔐 SIGNUP: Calling userProvider.register() with email: $email');
      print('🔐 SIGNUP: User data - name: $fullName, phone: ${phoneNumber.isNotEmpty ? '[PROVIDED]' : '[EMPTY]'}');
      print('🔐 SIGNUP: Role will be set to customer by default');
      
      // Clear any previous errors before starting
      ref.read(userProvider.notifier).clearError();
      
      // Validate data one more time before submission
      if (email.isEmpty || password.isEmpty || fullName.isEmpty) {
        throw Exception('Please fill in all required fields');
      }
      
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        throw Exception('Please enter a valid email address');
      }
      
      if (password.length < 8) {
        throw Exception('Password must be at least 8 characters long');
      }
      
      // Use userProvider for real authentication - this will set provider loading state
      await ref.read(userProvider.notifier).register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumberOrNull,
      );
      
      print('🔄 STATE: [SignupScreen] - Registration API call completed');
      
      // Wait a moment for state to propagate and stabilize
      await Future.delayed(const Duration(milliseconds: 400));
      
      // Check if registration was successful by reading current state
      final userState = ref.read(userProvider);
      
      print('🔄 STATE: [SignupScreen] - Post-registration state check');
      print('🔄 STATE: [SignupScreen] - User: ${userState.user?.email ?? 'null'}');
      print('🔄 STATE: [SignupScreen] - Error: ${userState.error ?? 'none'}');
      print('🔄 STATE: [SignupScreen] - Provider Loading: ${userState.isLoading}');
      
      if (userState.user != null) {
        print('✅ SUCCESS: [SignupScreen] - Registration successful, user: ${userState.user!.email} (${userState.user!.role})');
        
        if (mounted) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully! Welcome to Beautify!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
        
        print('🌐 ROUTER: [SignupScreen] - Router will handle redirect to appropriate home');
        // Router will handle redirect automatically - don't manually navigate
        
      } else if (userState.error != null) {
        print('🚨 ERROR: [SignupScreen] - Registration failed with error: ${userState.error}');
        
        // Parse API validation errors for better user experience
        String errorMessage = _parseApiError(userState.error!);
        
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
          
          // Set specific field errors if validation failed
          _setFieldErrorsFromApiResponse(userState.error!);
        }
      } else {
        print('🚨 WARNING: [SignupScreen] - Registration completed but no user or error in state');
        
        // If no user and no error, something went wrong with state management
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Registration failed - please try again'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
      
    } catch (error) {
      print('🚨 ERROR: [SignupScreen] - Registration failed with exception: $error');
      
      if (mounted) {
        String errorMessage = 'Registration failed';
        
        // Parse common error messages for better user experience
        if (error.toString().contains('already exists') || error.toString().contains('already registered')) {
          errorMessage = 'An account with this email already exists';
          _setFieldErrorsFromApiResponse('Email already exists');
        } else if (error.toString().contains('Role must be customer or merchant')) {
          errorMessage = 'Invalid user role - please try again';
        } else if (error.toString().contains('Network') || error.toString().contains('network')) {
          errorMessage = 'Network error. Please check your connection';
        } else if (error.toString().contains('timeout')) {
          errorMessage = 'Request timed out. Please try again';
        } else if (error.toString().contains('validation') || error.toString().contains('valid')) {
          errorMessage = 'Please check your information and try again';
        } else if (error.toString().contains('required fields')) {
          errorMessage = error.toString();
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
                // Don't call _handleSignup() recursively - let user try again manually
              },
            ),
          ),
        );
      }
    } finally {
      // Always ensure loading state is cleared
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        print('🔄 STATE: [SignupScreen] - Loading state set to false');
      }
    }
  }

  Future<void> _handleGoogleSignup() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Google signup coming soon!')),
    );
  }

  Future<void> _handleAppleSignup() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Apple signup coming soon!')),
    );
  }

  /// Parse API error response to extract meaningful error messages
  String _parseApiError(String errorString) {
    try {
      // Handle validation errors from the API
      if (errorString.contains('First name must be between 2 and 50 characters')) {
        return 'Please enter a valid name (2-50 characters)';
      }
      if (errorString.contains('Last name must be between 2 and 50 characters')) {
        return 'Please enter a valid last name (2-50 characters)';
      }
      if (errorString.contains('Role must be customer or merchant')) {
        return 'Please select a valid user role';
      }
      if (errorString.contains('Email already exists') || errorString.contains('already registered')) {
        return 'This email is already registered. Try logging in instead.';
      }
      if (errorString.contains('invalid email') || errorString.contains('email format')) {
        return 'Please enter a valid email address';
      }
      if (errorString.contains('password') && errorString.contains('characters')) {
        return 'Password must be at least 8 characters long';
      }
      if (errorString.contains('validation failed') || errorString.contains('Validation failed')) {
        return 'Please check your information and correct any errors';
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
        return 'Please check your information and try again.';
      }
      
      // Clean up generic error messages
      String cleanError = errorString.replaceAll('Exception: ', '').replaceAll('Error: ', '');
      if (cleanError.length > 100) {
        return 'Registration failed. Please try again.';
      }
      
      return cleanError.isEmpty ? 'Registration failed. Please try again.' : cleanError;
    } catch (e) {
      return 'Registration failed. Please try again.';
    }
  }

  /// Set field-specific errors based on API validation response
  void _setFieldErrorsFromApiResponse(String errorString) {
    setState(() {
      // Clear previous errors
      _nameError = null;
      _phoneError = null;
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      
      // Set specific field errors based on API response
      if (errorString.contains('First name must be between 2 and 50 characters')) {
        _nameError = 'Name must be between 2 and 50 characters';
      }
      if (errorString.contains('Email already exists') || errorString.contains('already registered')) {
        _emailError = 'This email is already registered';
      }
      if (errorString.contains('invalid email') || errorString.contains('email format')) {
        _emailError = 'Please enter a valid email address';
      }
      if (errorString.contains('password') && errorString.contains('characters')) {
        _passwordError = 'Password must be at least 8 characters long';
      }
      if (errorString.contains('Role must be customer or merchant')) {
        // This would need UI changes to show role selection error
        print('Role validation error detected');
      }
    });
  }
}

enum PasswordStrength { weak, medium, strong }

class _ValidatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final bool isPassword;
  final TextInputType keyboardType;
  final IconData? prefixIcon;
  final String? error;
  final Function(String) onChanged;
  final Widget? suffix;

  const _ValidatedTextField({
    required this.controller,
    required this.label,
    required this.hintText,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.prefixIcon,
    this.error,
    required this.onChanged,
    this.suffix,
  });

  @override
  State<_ValidatedTextField> createState() => _ValidatedTextFieldState();
}

class _ValidatedTextFieldState extends State<_ValidatedTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          obscureText: widget.isPassword ? _obscureText : false,
          keyboardType: widget.keyboardType,
          onChanged: widget.onChanged,
          style: AppTextStyles.inputText,
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: AppTextStyles.inputHint.copyWith(
              color: AppColors.grey,
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: widget.error != null
                  ? const BorderSide(color: AppColors.error, width: 1)
                  : BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: widget.error != null ? AppColors.error : AppColors.primary,
                width: 2,
              ),
            ),
            prefixIcon: widget.prefixIcon != null
                ? Icon(
                    widget.prefixIcon,
                    color: AppColors.grey,
                    size: 20,
                  )
                : null,
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.grey,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : null,
          ),
        ),
        if (widget.error != null) ...[
          const SizedBox(height: 8),
          Text(
            widget.error!,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.error,
            ),
          ),
        ],
        if (widget.suffix != null) widget.suffix!,
      ],
    );
  }
}

class _SocialSignupButton extends StatelessWidget {
  final IconData? icon;
  final String? imagePath;
  final String label;
  final VoidCallback onTap;

  const _SocialSignupButton({
    this.icon,
    this.imagePath,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.white.withAlpha(51),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.white.withAlpha(77),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              imagePath != null
                  ? Image.asset(
                      imagePath!,
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    )
                  : Icon(
                      icon!,
                      color: AppColors.white,
                      size: 20,
                    ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.buttonMedium.copyWith(
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}