import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/user_access_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/loading_indicator.dart';
import '../../core/widgets/error_dialog.dart';
import '../../routes/route_names.dart';

// LoginPage [PKG-SAMS-001-005]
// SDD Algorithm:
// 1. DisplayLogin() — render login form
// 2. captureCredentials() — hold email/password inputs
// 3. submitLogin() — send to Firebase Auth
// 4. routeByRole() — direct to correct dashboard
// E1: Invalid Credentials — display error dialog
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey          = GlobalKey<FormState>();
  final _emailController  = TextEditingController();
  final _passController   = TextEditingController();
  final _userController   = UserAccessController();

  bool _isLoading      = false;
  bool _obscurePassword = true;

  // SDD: captureCredentials()
  String get _email    => _emailController.text.trim();
  String get _password => _passController.text;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }

  // SDD: submitLogin() + routeByRole()
  Future<void> _submitLogin() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final user = await _userController.login(_email, _password);
      if (!mounted) return;

      if (user == null) {
        ErrorDialog.show(context,
            message: AppStrings.invalidEmailOrPassword);
        return;
      }

      // SDD: routeByRole()
      final route = _userController.getDashboardRoute(user.role);
      context.go(route, extra: {
        'userID':   user.userID,
        'fullName': user.fullName,
      });
    } catch (_) {
      if (!mounted) return;
      // SDD E1: Invalid Credentials
      ErrorDialog.show(context,
          message: AppStrings.invalidEmailOrPassword);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayLogin()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: 28, vertical: 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  const Text('Log-in', style: AppTheme.heading1),
                  const SizedBox(height: 8),
                  const Text('Welcome to SAMS',
                      style: AppTheme.bodySecondary),
                  const SizedBox(height: 40),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Forgot Password?',
                          style: TextStyle(
                              color: AppTheme.accentTeal,
                              fontSize: 13)),
                    ),
                  ),
                  const SizedBox(height: 4),

                  // SDD: captureCredentials() — Email
                  TextFormField(
                    controller: _emailController,
                    style: AppTheme.bodyPrimary,
                    decoration: AppTheme.inputDecoration(
                        'ENTER EMAIL',
                        hint: 'your@umpsa.edu.my'),
                    keyboardType: TextInputType.emailAddress,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!v.contains('@')) {
                        return 'Enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // SDD: captureCredentials() — Password
                  TextFormField(
                    controller: _passController,
                    style: AppTheme.bodyPrimary,
                    obscureText: _obscurePassword,
                    decoration:
                        AppTheme.inputDecoration('ENTER PASSWORD').copyWith(
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: AppTheme.textHint,
                        ),
                        onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return 'Password is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),

                  // SDD: submitLogin()
                  ElevatedButton(
                    style: AppTheme.primaryButtonStyle,
                    onPressed: _isLoading ? null : _submitLogin,
                    child: const Text('Sign-In'),
                  ),
                  const SizedBox(height: 16),

                  Center(
                    child: TextButton(
                      onPressed: () => context.go(RouteNames.register),
                      child: const Text(
                        'Sign-Up',
                        style: TextStyle(
                            color: AppTheme.accentTeal, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
