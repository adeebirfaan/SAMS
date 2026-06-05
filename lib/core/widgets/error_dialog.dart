import 'package:flutter/material.dart';
import '../constants/app_theme.dart';

// ErrorDialog [PKG-SAMS-001-011]
// SDD: DisplayPopUp() + displayError() + closeDialog()
// Reusable modal that displays specific error messages.
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String buttonLabel;
  final VoidCallback? onClose;

  const ErrorDialog({
    super.key,
    this.title = 'Error',
    required this.message,
    this.buttonLabel = 'OK',
    this.onClose,
  });

  // SDD: DisplayPopUp() — static helper to show the dialog from any page
  static Future<void> show(
    BuildContext context, {
    String title = 'Error',
    required String message,
    String buttonLabel = 'OK',
    VoidCallback? onClose,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ErrorDialog(
        title: title,
        message: message,
        buttonLabel: buttonLabel,
        onClose: onClose,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // SDD: displayError() — Populates the modal with specific errorMessage
    return AlertDialog(
      backgroundColor: AppTheme.backgroundSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.borderColor),
      ),
      title: Row(
        children: [
          const Icon(Icons.error_outline,
              color: AppTheme.errorRed, size: 22),
          const SizedBox(width: 8),
          Text(title, style: AppTheme.heading3),
        ],
      ),
      content: Text(message, style: AppTheme.bodySecondary),
      actions: [
        TextButton(
          onPressed: () {
            // SDD: closeDialog()
            Navigator.of(context).pop();
            onClose?.call();
          },
          child: Text(
            buttonLabel,
            style: const TextStyle(color: AppTheme.accentTeal),
          ),
        ),
      ],
    );
  }
}
