import 'package:flutter/material.dart';
import '../controllers/support_controller.dart';
import '../models/support_model.dart';
import '../widgets/contact_us/support_loading_state.dart';
import '../widgets/contact_us/support_request_card.dart';
import '../widgets/contact_us/support_request_detail.dart';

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
            return SupportErrorState(errorMessage: snapshot.error.toString());
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return SupportEmptyState(
              onCreateRequest: _navigateToCreateRequest,
            );
          }

          return _SupportRequestsList(
            requests: requests,
            onRequestTap: _showRequestDetails,
          );
        },
      ),
    );
  }
}

class _SupportRequestsList extends StatelessWidget {
  final List<SupportRequest> requests;
  final void Function(SupportRequest) onRequestTap;

  const _SupportRequestsList({
    required this.requests,
    required this.onRequestTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return SupportRequestCard(
          request: request,
          onTap: () => onRequestTap(request),
        );
      },
    );
  }
}