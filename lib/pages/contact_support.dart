import 'package:flutter/material.dart';
import '../controllers/support_controller.dart';
import '../widgets/contact_us/priority_selector.dart';
import '../widgets/contact_us/support_form_fields.dart';
import '../widgets/contact_us/support_header.dart';
import '../widgets/contact_us/support_submit_button.dart';

class ContactSupportPage extends StatefulWidget {
  const ContactSupportPage({Key? key}) : super(key: key);

  @override
  State<ContactSupportPage> createState() => _ContactSupportPageState();
}

class _ContactSupportPageState extends State<ContactSupportPage> {
  final SupportController _supportController = SupportController();
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();

  String _selectedPriority = 'medium';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitSupportRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await _supportController.submitSupportRequest(
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
        priority: _selectedPriority,
      );

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Support request submitted successfully! We\'ll get back to you soon.'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 4),
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          _showErrorSnackBar('Failed to submit support request. Please try again.');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Error: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _onPriorityChanged(String priority) {
    setState(() {
      _selectedPriority = priority;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        title: Text('Contact Support', style: theme.textTheme.titleLarge),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SupportHeaderCard(),
              const SizedBox(height: 24),

              PrioritySelector(
                selectedPriority: _selectedPriority,
                onPriorityChanged: _onPriorityChanged,
              ),
              const SizedBox(height: 20),

              SupportFormFields(
                subjectController: _subjectController,
                messageController: _messageController,
              ),
              const SizedBox(height: 24),

              SupportSubmitButton(
                isSubmitting: _isSubmitting,
                onPressed: _submitSupportRequest,
              ),
              const SizedBox(height: 16),


            ],
          ),
        ),
      ),
    );
  }
}