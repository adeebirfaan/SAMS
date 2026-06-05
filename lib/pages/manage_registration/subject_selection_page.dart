// SubjectSelectionPage [PKG-SAMS-003-002]
// SDD Algorithm:
// 1. DisplaySubjectList() — load available subjects from Firestore
// 2. captureSubjectSelection() — student selects subjects via checkboxes
// 3. validateSelection() — ensure at least one subject selected
// 4. submitSelectedSubject() → registrationConfirmation
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/registration_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class SubjectSelectionPage extends StatefulWidget {
  final int userID;
  final String fullName;

  const SubjectSelectionPage({
    super.key,
    required this.userID,
    required this.fullName,
  });

  @override
  State<SubjectSelectionPage> createState() => _SubjectSelectionPageState();
}

class _SubjectSelectionPageState extends State<SubjectSelectionPage> {
  final _controller = RegistrationController();

  bool _loading = true;
  List<Subject> _subjects = [];
  final Set<int> _selectedIDs = {};

  @override
  void initState() {
    super.initState();
    // SDD: DisplaySubjectList()
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    try {
      final subjects = await _controller.getAvailableSubjects();
      if (mounted) {
        setState(() {
          _subjects =
              subjects.where((s) => s.subjectStatus == 'Available').toList();
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _proceed() {
    if (_selectedIDs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one subject.'),
          backgroundColor: AppTheme.errorRed,
        ),
      );
      return;
    }
    // SDD: submitSelectedSubject() → registrationConfirmation
    context.go(
      RouteNames.registrationConfirmation,
      extra: {
        'userID': widget.userID,
        'fullName': widget.fullName,
        'selectedSubjectIDs': _selectedIDs.toList(),
        'subjects': _subjects
            .where((s) => _selectedIDs.contains(s.subjectID))
            .map((s) => s.toMap())
            .toList(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Select Subjects'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go(
            RouteNames.openRegistration,
            extra: {'userID': widget.userID, 'fullName': widget.fullName},
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accentTeal))
          : _subjects.isEmpty
              ? const Center(
                  child: Text('No subjects available.',
                      style: AppTheme.bodySecondary))
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                      child: Text(
                        '${_selectedIDs.length} subject(s) selected',
                        style: AppTheme.bodySecondary,
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _subjects.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final subject = _subjects[index];
                          final selected =
                              _selectedIDs.contains(subject.subjectID);
                          return _SubjectCheckCard(
                            subject: subject,
                            selected: selected,
                            onToggle: () => setState(() {
                              if (selected) {
                                _selectedIDs.remove(subject.subjectID);
                              } else {
                                _selectedIDs.add(subject.subjectID);
                              }
                            }),
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: ElevatedButton.icon(
                        style: AppTheme.primaryButtonStyle,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text('Proceed to Confirmation'),
                        onPressed: _proceed,
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _SubjectCheckCard extends StatelessWidget {
  final Subject subject;
  final bool selected;
  final VoidCallback onToggle;

  const _SubjectCheckCard({
    required this.subject,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: selected
          ? AppTheme.accentTeal.withAlpha(20)
          : AppTheme.backgroundSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppTheme.accentTeal : AppTheme.borderColor,
          width: selected ? 1.5 : 0.5,
        ),
      ),
      child: CheckboxListTile(
        value: selected,
        onChanged: (_) => onToggle(),
        activeColor: AppTheme.accentTeal,
        checkColor: AppTheme.backgroundPrimary,
        title: Text(
          '${subject.subjectCode} — ${subject.subjectName}',
          style: AppTheme.heading3,
        ),
        subtitle: Text(
          'Section: ${subject.section ?? '-'}  |  '
          '${subject.creditHour} credit hour(s)'
          '${subject.labGroup != null ? '  |  Lab: ${subject.labGroup}' : ''}',
          style: AppTheme.caption,
        ),
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }
}
