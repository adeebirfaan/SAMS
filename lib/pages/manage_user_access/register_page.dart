import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/user_access_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/widgets/loading_indicator.dart';
import '../../core/widgets/error_dialog.dart';
import '../../routes/route_names.dart';

// RegisterPage [PKG-SAMS-001-006]
// SDD Algorithm:
// 1. DisplayRegister() — render registration form
// 2. captureInput() — store FullName, UMPSAID, Email, Password, Role, PhoneNumber
// 3. validateFormat() — check length and format requirements
// 4. submitRegistration() — write new record to database
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey         = GlobalKey<FormState>();
  final _fullNameCtrl    = TextEditingController();
  final _umpsaIDCtrl     = TextEditingController();
  final _emailCtrl       = TextEditingController();
  final _passwordCtrl    = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  final _phoneCtrl       = TextEditingController();
  final _userController  = UserAccessController();

  // SDD attribute: role (VARCHAR)
  String _selectedRole = AppConstants.roleStudent;
  bool _isLoading      = false;
  bool _obscurePass    = true;
  bool _obscureConfirm = true;

  static const List<String> _roles = [
    AppConstants.roleStudent,
    AppConstants.roleLecturer,
    AppConstants.roleFacultyRegistrar,
    AppConstants.roleTreasury,
    AppConstants.rolePusatAdab,
  ];

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _umpsaIDCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPassCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // SDD: validateFormat() — checks length and format requirements
  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
    if (!v.trim().toLowerCase().endsWith('.edu.my') &&
        !v.trim().toLowerCase().contains('umpsa')) {
      return 'Use your UMPSA email address';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  // SDD: submitRegistration() — sends structured data to controller
  Future<void> _submitRegistration() async {
    if (!_formKey.currentState!.validate()) return;
    if (_passwordCtrl.text != _confirmPassCtrl.text) {
      ErrorDialog.show(context, message: 'Passwords do not match');
      return;
    }
    setState(() => _isLoading = true);

    try {
      // SDD: captureInput() fields passed to controller
      await _userController.register(
        fullName:    _fullNameCtrl.text.trim(),
        umpsaID:     _umpsaIDCtrl.text.trim(),
        email:       _emailCtrl.text.trim(),
        password:    _passwordCtrl.text,
        role:        _selectedRole,
        phoneNumber: _phoneCtrl.text.trim().isEmpty
            ? null
            : _phoneCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully'),
          backgroundColor: AppTheme.successGreen,
        ),
      );
      context.go(RouteNames.login);
    } catch (_) {
      if (!mounted) return;
      ErrorDialog.show(context,
          message: 'Registration failed. Please try again.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _field(String label, TextEditingController ctrl,
      {String? Function(String?)? validator,
      TextInputType? keyboardType,
      bool obscure = false,
      VoidCallback? toggleObscure}) {
    return TextFormField(
      controller: ctrl,
      style: AppTheme.bodyPrimary,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: AppTheme.inputDecoration(label).copyWith(
        suffixIcon: toggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppTheme.textHint,
                ),
                onPressed: toggleObscure,
              )
            : null,
      ),
      validator: validator ??
          (v) => (v == null || v.trim().isEmpty)
              ? '$label is required'
              : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    // SDD: DisplayRegister()
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(title: const Text('Register')),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Create Account', style: AppTheme.heading2),
                const SizedBox(height: 4),
                const Text('All fields marked * are required',
                    style: AppTheme.caption),
                const SizedBox(height: 24),

                // SDD: captureInput() — FullName
                _field('Full Name *', _fullNameCtrl),
                const SizedBox(height: 16),

                // SDD: captureInput() — UMPSAID
                _field('UMPSA ID *', _umpsaIDCtrl),
                const SizedBox(height: 16),

                // SDD: captureInput() — Email
                _field('ENTER EMAIL *', _emailCtrl,
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),

                // SDD: captureInput() — Password
                _field('ENTER PASSWORD *', _passwordCtrl,
                    validator: _validatePassword,
                    obscure: _obscurePass,
                    toggleObscure: () =>
                        setState(() => _obscurePass = !_obscurePass)),
                const SizedBox(height: 16),

                // Confirm password
                _field('RE-ENTER PASSWORD *', _confirmPassCtrl,
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Please confirm your password'
                        : null,
                    obscure: _obscureConfirm,
                    toggleObscure: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm)),
                const SizedBox(height: 16),

                // SDD: captureInput() — Role
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  dropdownColor: AppTheme.backgroundTertiary,
                  style: AppTheme.bodyPrimary,
                  decoration: AppTheme.inputDecoration('Role *'),
                  items: _roles
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r),
                          ))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => _selectedRole = v ?? _selectedRole),
                ),
                const SizedBox(height: 16),

                // SDD: captureInput() — PhoneNumber (optional)
                _field('Phone Number (optional)', _phoneCtrl,
                    validator: (_) => null,
                    keyboardType: TextInputType.phone),
                const SizedBox(height: 32),

                // SDD: submitRegistration()
                ElevatedButton(
                  style: AppTheme.primaryButtonStyle,
                  onPressed: _isLoading ? null : _submitRegistration,
                  child: const Text('Sign-Up'),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: () => context.go(RouteNames.login),
                    child: const Text(
                      'Already have an account? Sign-In',
                      style: TextStyle(
                          color: AppTheme.accentTeal, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
