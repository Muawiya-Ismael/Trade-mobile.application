import 'package:flutter/material.dart';

class PrioritySelector extends StatelessWidget {
  final String selectedPriority;
  final ValueChanged<String> onPriorityChanged;

  const PrioritySelector({
    Key? key,
    required this.selectedPriority,
    required this.onPriorityChanged,
  }) : super(key: key);

  static const List<Map<String, String>> _priorityOptions = [
    {'value': 'low', 'label': 'Low', 'description': 'General inquiries'},
    {'value': 'medium', 'label': 'Medium', 'description': 'Account or payment issues'},
    {'value': 'high', 'label': 'High', 'description': 'Urgent technical problems'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority Level',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: _priorityOptions.map((option) {
                return _PriorityOption(
                  value: option['value']!,
                  label: option['label']!,
                  description: option['description']!,
                  selectedValue: selectedPriority,
                  onChanged: onPriorityChanged,
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _PriorityOption extends StatelessWidget {
  final String value;
  final String label;
  final String description;
  final String selectedValue;
  final ValueChanged<String> onChanged;

  const _PriorityOption({
    required this.value,
    required this.label,
    required this.description,
    required this.selectedValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RadioListTile<String>(
      title: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        description,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        ),
      ),
      value: value,
      groupValue: selectedValue,
      onChanged: (newValue) => onChanged(newValue!),
      activeColor: theme.colorScheme.primary,
      contentPadding: EdgeInsets.zero,
    );
  }
}