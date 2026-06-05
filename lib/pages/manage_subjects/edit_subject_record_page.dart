// EditSubjectRecordPage [PKG-SAMS-004-004]
// SDD Algorithm:
// 1. DisplayEditForm() — pre-fill fields from subject data
// 2. captureSubjectChanges() — user modifies section/labGroup/status
// 3. saveSubjectRecord() — call controller.updateSubjectRecord()
// 4. IF success: pop back to studentSubjectRecord
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../controllers/subject_controller.dart';
import '../../models/subject.dart';
import '../../core/constants/app_theme.dart';
import '../../routes/route_names.dart';

class EditSubjectRecordPage extends StatefulWidget {
  final Subject subject;
  final int userID;
  final String fullName;
  final int studentID;

  const EditSubjectRecordPage({
    super.key,
    required this.subject,
    required this.userID,
    required this.fullName,
    required this.studentID,
  });

  @override
  State<EditSubjectRecordPage> createState() =>
      _EditSubjectRecordPageState();
}

class _EditSubjectRecordPageState extends State<EditSubjectRecordPage> {
  final _controller = SubjectController();
  late final TextEditingController _sectionCtrl;
  late final TextEditingController _labGroupCtrl;
  String? _selectedStatus;
  bool _saving = false;

  final List<String> _statusOptions = ['Available', 'Unavailable'];

  @override
  void initState() {
    super.initState();
    _sectionCtrl =
        TextEditingController(text: widget.subject.section ?? '');
    _labGroupCtrl =
        TextEditingController(text: widget.subject.labGroup ?? '');
    _selectedStatus = widget.subject.subjectStatus ?? 'Available';
  }

  @override
  void dispose() {
    _sectionCtrl.dispose();
    _labGroupCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final updated = Subject(
        subjectID: widget.subject.subjectID,
        subjectCode: widget.subject.subjectCode,
        subjectName: widget.subject.subjectName,
        creditHour: widget.subject.creditHour,
        section: _sectionCtrl.text.trim().isEmpty
            ? null
            : _sectionCtrl.text.trim(),
        labGroup: _labGroupCtrl.text.trim().isEmpty
            ? null
            : _labGroupCtrl.text.trim(),
        subjectStatus: _selectedStatus,
      );
      // SDD: saveSubjectRecord()
      await _controller.updateSubjectRecord(updated);
      if (mounted) {
        context.go(
          RouteNames.studentSubjectRecord,
          extra: {
            'studentID': widget.studentID,
            'userID': widget.userID,
            'fullName': widget.fullName,
          },
        );
      }
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: AppTheme.errorRed,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      appBar: AppBar(
        title: const Text('Edit Subject Record'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _saving
              ? null
              : () => context.go(
                    RouteNames.studentSubjectRecord,
                    extra: {
                      'studentID': widget.studentID,
                      'userID': widget.userID,
                      'fullName': widget.fullName,
                    },
                  ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subject header (read-only)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.backgroundSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.subject.subjectCode,
                      style: AppTheme.caption
                          .copyWith(color: AppTheme.accentTeal)),
                  Text(widget.subject.subjectName,
                      style: AppTheme.heading3),
                  Text('${widget.subject.creditHour} credit hours',
                      style: AppTheme.bodySecondary),
                ],
              ),
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _sectionCtrl,
              style: AppTheme.bodyPrimary,
              decoration: AppTheme.inputDecoration('Section',
                  hint: 'e.g. A, B'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _labGroupCtrl,
              style: AppTheme.bodyPrimary,
              decoration:
                  AppTheme.inputDecoration('Lab Group', hint: 'e.g. L1'),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _selectedStatus,
              style: AppTheme.bodyPrimary,
              dropdownColor: AppTheme.backgroundTertiary,
              decoration: AppTheme.inputDecoration('Subject Status'),
              items: _statusOptions
                  .map((s) =>
                      DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedStatus = v),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              style: AppTheme.primaryButtonStyle,
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.backgroundPrimary)),
                    )
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
