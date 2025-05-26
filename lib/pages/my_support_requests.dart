import 'package:flutter/material.dart';
import '../controllers/support_controller.dart';
import '../models/support_model.dart';
import '../widgets/contact_us/support_loading_state.dart';
import '../widgets/contact_us/support_request_card.dart';
import '../widgets/contact_us/support_request_detail.dart';
import '../widgets/confirmation_messages/error_consfirmation_massage.dart';

class MySupportRequestsPage extends StatefulWidget {
  const MySupportRequestsPage({super.key});

  @override
  State<MySupportRequestsPage> createState() => _MySupportRequestsPageState();
}

class _MySupportRequestsPageState extends State<MySupportRequestsPage> {
  final SupportController _supportController = SupportController();

  void _showRequestDetails(SupportRequest request) {
    showDialog(
      context: context,
      builder: (context) => SupportRequestDetailDialog(request: request),
    );
  }

  void _navigateToCreateRequest() {
    Navigator.pushNamed(context, '/support');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: Text('My Support Requests', style: theme.textTheme.titleLarge),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _navigateToCreateRequest,
            tooltip: 'New Support Request',
          ),
        ],
      ),
      body: StreamBuilder<List<SupportRequest>>(
        stream: _supportController.getUserSupportRequestsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SupportLoadingState();
          }

          if (snapshot.hasError) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ErrorConfirmationMassage.show(context, snapshot.error.toString());
            });
            return SupportEmptyState(onCreateRequest: _navigateToCreateRequest);
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return SupportEmptyState(onCreateRequest: _navigateToCreateRequest);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return SupportRequestCard(
                request: request,
                onTap: () => _showRequestDetails(request),
              );
            },
          );
        },
      ),
    );
  }
}

// Helper class for empty state - assuming this exists in your widgets
class SupportEmptyState extends StatelessWidget {
  final VoidCallback onCreateRequest;

  const SupportEmptyState({
    Key? key,
    required this.onCreateRequest,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.support_agent,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No support requests yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first support request',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onCreateRequest,
            icon: const Icon(Icons.add),
            label: const Text('Create Request'),
          ),
        ],
      ),
    );
  }
}