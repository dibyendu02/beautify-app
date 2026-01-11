import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:beautify_app/widgets/custom_text_field.dart';

// Mock classes for testing
@GenerateMocks([AuthService, NavigationService])
import 'login_screen_test.mocks.dart';

// Mock service interfaces
abstract class AuthService {
  Future<AuthResult> login(String email, String password);
  Future<void> logout();
  bool get isLoggedIn;
  User? get currentUser;
}

abstract class NavigationService {
  void navigateToHome();
  void navigateToSignup();
  void navigateToForgotPassword();
  void goBack();
}

// Mock data classes
class AuthResult {
  final bool success;
  final String? error;
  final User? user;
  final String? token;

  AuthResult({
    required this.success,
    this.error,
    this.user,
    this.token,
  });
}

class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;

  User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
  });
}

// Mock Login Screen Widget
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authService = ref.read(authServiceProvider);
      final result = await authService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (result.success) {
        final navigationService = ref.read(navigationServiceProvider);
        navigationService.navigateToHome();
      } else {
        setState(() {
          _errorMessage = result.error ?? 'Login failed';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('login_screen'),
      appBar: AppBar(
        title: const Text('Sign In'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 32),
                // Logo or App Name
                const Icon(
                  Icons.spa,
                  size: 64,
                  color: Colors.purple,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Welcome to Beautify',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Error Message
                if (_errorMessage != null)
                  Container(
                    key: const Key('error_message'),
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                // Email Field
                TextFormField(
                  key: const Key('email_field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  enabled: !_isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'Enter your email address',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Password Field
                TextFormField(
                  key: const Key('password_field'),
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  enabled: !_isLoading,
                  onFieldSubmitted: (_) => _handleLogin(),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Enter your password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      key: const Key('password_toggle'),
                      icon: Icon(
                        _obscurePassword ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Remember Me & Forgot Password
                Row(
                  children: [
                    Checkbox(
                      key: const Key('remember_me_checkbox'),
                      value: _rememberMe,
                      onChanged: _isLoading ? null : (value) {
                        setState(() {
                          _rememberMe = value ?? false;
                        });
                      },
                    ),
                    const Text('Remember me'),
                    const Spacer(),
                    TextButton(
                      key: const Key('forgot_password_button'),
                      onPressed: _isLoading ? null : () {
                        final navigationService = ref.read(navigationServiceProvider);
                        navigationService.navigateToForgotPassword();
                      },
                      child: const Text('Forgot Password?'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Login Button
                ElevatedButton(
                  key: const Key('login_button'),
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isLoading
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Text('Signing In...'),
                          ],
                        )
                      : const Text(
                          'Sign In',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
                const SizedBox(height: 16),

                // Divider
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('OR'),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),

                // Social Login Buttons
                ElevatedButton.icon(
                  key: const Key('google_login_button'),
                  onPressed: _isLoading ? null : () {
                    // Handle Google login
                  },
                  icon: const Icon(Icons.g_mobiledata),
                  label: const Text('Continue with Google'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Colors.grey),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  key: const Key('apple_login_button'),
                  onPressed: _isLoading ? null : () {
                    // Handle Apple login
                  },
                  icon: const Icon(Icons.apple),
                  label: const Text('Continue with Apple'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 32),

                // Sign Up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? "),
                    TextButton(
                      key: const Key('signup_link'),
                      onPressed: _isLoading ? null : () {
                        final navigationService = ref.read(navigationServiceProvider);
                        navigationService.navigateToSignup();
                      },
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Providers for dependency injection
final authServiceProvider = Provider<AuthService>((ref) {
  throw UnimplementedError('AuthService provider not implemented in tests');
});

final navigationServiceProvider = Provider<NavigationService>((ref) {
  throw UnimplementedError('NavigationService provider not implemented in tests');
});

void main() {
  group('Login Screen Widget Tests', () {
    late MockAuthService mockAuthService;
    late MockNavigationService mockNavigationService;

    setUp(() {
      mockAuthService = MockAuthService();
      mockNavigationService = MockNavigationService();
    });

    Widget createTestWidget() {
      return ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(mockAuthService),
          navigationServiceProvider.overrideWithValue(mockNavigationService),
        ],
        child: const MaterialApp(
          home: LoginScreen(),
        ),
      );
    }

    testWidgets('should display all UI elements correctly', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Verify all UI elements are present
      expect(find.byKey(const Key('login_screen')), findsOneWidget);
      expect(find.text('Welcome to Beautify'), findsOneWidget);
      expect(find.byKey(const Key('email_field')), findsOneWidget);
      expect(find.byKey(const Key('password_field')), findsOneWidget);
      expect(find.byKey(const Key('remember_me_checkbox')), findsOneWidget);
      expect(find.byKey(const Key('forgot_password_button')), findsOneWidget);
      expect(find.byKey(const Key('login_button')), findsOneWidget);
      expect(find.byKey(const Key('google_login_button')), findsOneWidget);
      expect(find.byKey(const Key('apple_login_button')), findsOneWidget);
      expect(find.byKey(const Key('signup_link')), findsOneWidget);
    });

    testWidgets('should validate email field correctly', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Try to submit with empty email
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);

      // Enter invalid email
      await tester.enterText(find.byKey(const Key('email_field')), 'invalid-email');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Please enter a valid email address'), findsOneWidget);

      // Enter valid email
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Please enter a valid email address'), findsNothing);
    });

    testWidgets('should validate password field correctly', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Enter valid email first
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');

      // Try to submit with empty password
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Please enter your password'), findsOneWidget);

      // Enter short password
      await tester.enterText(find.byKey(const Key('password_field')), '123');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Password must be at least 6 characters'), findsOneWidget);

      // Enter valid password
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      expect(find.text('Password must be at least 6 characters'), findsNothing);
    });

    testWidgets('should toggle password visibility', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // Find password field using the controller hint or type
      final passwordFields = find.byType(CustomTextField);
      expect(passwordFields, findsAtLeastNWidgets(2)); // email and password fields
      
      // Find the password toggle button by icon
      final passwordToggle = find.byIcon(Icons.visibility_off);
      expect(passwordToggle, findsOneWidget);

      // Enter password in the password field (second CustomTextField)
      final passwordField = find.byType(TextFormField).last;
      await tester.enterText(passwordField, 'password123');

      // Initially password should be obscured (look for visibility_off icon)
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      expect(find.byIcon(Icons.visibility), findsNothing);

      // Tap toggle button
      await tester.tap(passwordToggle);
      await tester.pump();

      // Password should now be visible (look for visibility icon)
      expect(find.byIcon(Icons.visibility), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off), findsNothing);

      // Tap toggle button again
      final newPasswordToggle = find.byIcon(Icons.visibility);
      await tester.tap(newPasswordToggle);
      await tester.pump();

      // Password should be obscured again
      expect(find.byIcon(Icons.visibility_off), findsOneWidget);
      expect(find.byIcon(Icons.visibility), findsNothing);
    });

    testWidgets('should handle remember me checkbox', (tester) async {
      await tester.pumpWidget(createTestWidget());

      final checkbox = find.byKey(const Key('remember_me_checkbox'));

      // Initially unchecked
      var checkboxWidget = tester.widget<Checkbox>(checkbox);
      expect(checkboxWidget.value, isFalse);

      // Tap to check
      await tester.tap(checkbox);
      await tester.pump();

      checkboxWidget = tester.widget<Checkbox>(checkbox);
      expect(checkboxWidget.value, isTrue);

      // Tap to uncheck
      await tester.tap(checkbox);
      await tester.pump();

      checkboxWidget = tester.widget<Checkbox>(checkbox);
      expect(checkboxWidget.value, isFalse);
    });

    testWidgets('should handle successful login', (tester) async {
      // Setup mock response
      when(mockAuthService.login(any, any)).thenAnswer((_) async => AuthResult(
        success: true,
        user: User(
          id: 'user-123',
          email: 'test@example.com',
          firstName: 'John',
          lastName: 'Doe',
        ),
        token: 'mock-token',
      ));

      await tester.pumpWidget(createTestWidget());

      // Fill in form
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');

      // Submit form
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      // Should show loading state
      expect(find.text('Signing In...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Wait for async operation
      await tester.pumpAndSettle();

      // Verify login was called
      verify(mockAuthService.login('test@example.com', 'password123')).called(1);

      // Verify navigation was called
      verify(mockNavigationService.navigateToHome()).called(1);
    });

    testWidgets('should handle login failure', (tester) async {
      // Setup mock response
      when(mockAuthService.login(any, any)).thenAnswer((_) async => AuthResult(
        success: false,
        error: 'Invalid credentials',
      ));

      await tester.pumpWidget(createTestWidget());

      // Fill in form
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'wrongpassword');

      // Submit form
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // Should show error message
      expect(find.byKey(const Key('error_message')), findsOneWidget);
      expect(find.text('Invalid credentials'), findsOneWidget);

      // Should not navigate
      verifyNever(mockNavigationService.navigateToHome());
    });

    testWidgets('should handle navigation to forgot password', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.byKey(const Key('forgot_password_button')));
      await tester.pump();

      verify(mockNavigationService.navigateToForgotPassword()).called(1);
    });

    testWidgets('should handle navigation to signup', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.byKey(const Key('signup_link')));
      await tester.pump();

      verify(mockNavigationService.navigateToSignup()).called(1);
    });

    testWidgets('should disable form during loading', (tester) async {
      // Setup mock to delay response
      when(mockAuthService.login(any, any)).thenAnswer((_) async {
        await Future.delayed(const Duration(seconds: 1));
        return AuthResult(success: true);
      });

      await tester.pumpWidget(createTestWidget());

      // Fill form and submit
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pump();

      // Check that form elements are disabled
      final emailField = tester.widget<TextFormField>(find.byKey(const Key('email_field')));
      final passwordField = tester.widget<TextFormField>(find.byKey(const Key('password_field')));
      final loginButton = tester.widget<ElevatedButton>(find.byKey(const Key('login_button')));
      final checkbox = tester.widget<Checkbox>(find.byKey(const Key('remember_me_checkbox')));

      expect(emailField.enabled, isFalse);
      expect(passwordField.enabled, isFalse);
      expect(loginButton.onPressed, isNull);
      expect(checkbox.onChanged, isNull);
    });

    testWidgets('should submit form with Enter key', (tester) async {
      when(mockAuthService.login(any, any)).thenAnswer((_) async => AuthResult(success: true));

      await tester.pumpWidget(createTestWidget());

      // Fill in form
      await tester.enterText(find.byKey(const Key('email_field')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('password_field')), 'password123');

      // Submit with Enter key on password field
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Verify login was called
      verify(mockAuthService.login('test@example.com', 'password123')).called(1);
    });
  });
}