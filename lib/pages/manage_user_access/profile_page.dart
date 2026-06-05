import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/user_access_controller.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/loading_indicator.dart';
import '../../core/widgets/error_dialog.dart';
import '../../models/user.dart';
import '../../routes/route_names.dart';

// ProfilePage [PKG-SAMS-001-002]
// SDD Algorithm:
// 1. fetchUserDetails() — retrieves User record using active UserID
// 2. displayProfile() — renders user attributes in view mode
// 3. captureProfileChanges() — switches to edit mode for field updates
// 4. saveProfileChanges() — submits updated record to database
// 5. MapsToLogin() — logout navigates back to login
class ProfilePage extends StatefulWidget {
  final int userID;
  const ProfilePage({super.key, required this.userID});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey        = GlobalKey<FormState>();
  final _controller     = UserAccessController();

  User? _user;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving  = false;

  // Edit controllers — populated when edit mode is entered
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    _fullNameCtrl = TextEditingController();
    _phoneCtrl    = TextEditingController();
    _fetchUser();
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // SDD: fetchUserDetails() — retrieves full user record
  Future<void> _fetchUser() async {
    try {
      final user = await _controller.getUserProfile(widget.userID);
      if (!mounted) return;
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ErrorDialog.show(context, message: 'Failed to load profile.');
    }
  }

  // SDD: captureProfileChanges() — enters edit mode, pre-fills fields
  void _enterEditMode() {
    _fullNameCtrl.text = _user?.fullName ?? '';
    _phoneCtrl.text    = _user?.phoneNumber ?? '';
    setState(() => _isEditing = true);
  }

  // SDD: saveProfileChanges() — submits updated attributes to database
  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    if (_user == null) return;
    setState(() => _isSaving = true);

    try {
      final updated = _user!.copyWith(
        fullName:    _fullNameCtrl.text.trim(),
        phoneNumber: _phoneCtrl.text.trim().isEmpty
            ? null
            : _phoneCtrl.text.trim(),
      );
      final success = await _controller.updateProfile(updated);
      if (!mounted) return;
      if (success) {
        setState(() {
          _user     = updated;
          _isEditing = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.profileUpdated),
            backgroundColor: AppTheme.successGreen,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ErrorDialog.show(context,
          message: 'Failed to save changes. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // SDD: requestLogout() — ends session, MapsToLogin()
  Future<void> _logout() async {
    await _controller.logout();
    if (mounted) context.go(RouteNames.login);
  }

  Widget _infoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: AppTheme.caption),
          ),
          Expanded(
            child: Text(
              value ?? '—',
              style: AppTheme.bodyPrimary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          if (!_isEditing && _user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Profile',
              // SDD: captureProfileChanges()
              onPressed: _enterEditMode,
            ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Logout',
            // SDD: requestLogout()
            onPressed: _logout,
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isSaving,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor:
                      AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
                ),
              )
            : _user == null
                ? const Center(
                    child: Text('Profile not found.',
                        style: AppTheme.bodySecondary))
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Avatar
                          Center(
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppTheme.backgroundTertiary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppTheme.accentTeal,
                                    width: 2),
                              ),
                              child: Center(
                                child: Text(
                                  _user!.fullName.isNotEmpty
                                      ? _user!.fullName[0].toUpperCase()
                                      : '?',
                                  style: AppTheme.heading1.copyWith(
                                      color: AppTheme.accentTeal),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // ── View mode ─────────────────────────────
                          if (!_isEditing) ...[
                            Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // SDD: displayProfile()
                                    _infoRow('Full Name',
                                        _user!.fullName),
                                    const Divider(
                                        color: AppTheme.borderColor),
                                    _infoRow(
                                        'UMPSA ID', _user!.umpsaID),
                                    const Divider(
                                        color: AppTheme.borderColor),
                                    _infoRow('Email', _user!.email),
                                    const Divider(
                                        color: AppTheme.borderColor),
                                    _infoRow('Role', _user!.role),
                                    const Divider(
                                        color: AppTheme.borderColor),
                                    _infoRow('Phone',
                                        _user!.phoneNumber),
                                    const Divider(
                                        color: AppTheme.borderColor),
                                    _infoRow('Status',
                                        _user!.profileStatus),
                                  ],
                                ),
                              ),
                            ),
                          ],

                          // ── Edit mode ─────────────────────────────
                          if (_isEditing) ...[
                            const Text('Edit Profile',
                                style: AppTheme.heading2),
                            const SizedBox(height: 20),

                            // SDD: captureProfileChanges() — FullName
                            TextFormField(
                              controller: _fullNameCtrl,
                              style: AppTheme.bodyPrimary,
                              decoration:
                                  AppTheme.inputDecoration('Full Name *'),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Full name is required'
                                      : null,
                            ),
                            const SizedBox(height: 16),

                            // Read-only fields shown as info
                            _infoRow('UMPSA ID', _user!.umpsaID),
                            _infoRow('Email', _user!.email),
                            _infoRow('Role', _user!.role),
                            const SizedBox(height: 8),

                            // SDD: captureProfileChanges() — PhoneNumber
                            TextFormField(
                              controller: _phoneCtrl,
                              style: AppTheme.bodyPrimary,
                              decoration: AppTheme.inputDecoration(
                                  'Phone Number (optional)'),
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: 28),

                            // SDD: saveProfileChanges()
                            ElevatedButton(
                              style: AppTheme.primaryButtonStyle,
                              onPressed: _isSaving ? null : _saveChanges,
                              child: const Text('Save Changes'),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              style: AppTheme.secondaryButtonStyle,
                              onPressed: () =>
                                  setState(() => _isEditing = false),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }
}
