import 'package:flutter/material.dart';


class PaymentCard extends StatelessWidget {
  final String cardNumber;
  final String cardExpiry;
  final double balance;
  final Function(BuildContext) onEdit;

  const PaymentCard({
    Key? key,
    required this.cardNumber,
    required this.cardExpiry,
    required this.balance,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final formattedBalance = '\$${balance.toStringAsFixed(2)}';

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      color: theme.colorScheme.surface,
      child: Column(
        children: [
          ListTile(
            title: Text(
                cardNumber.isEmpty ? 'No card added' : cardNumber,
                style: theme.textTheme.titleSmall
            ),
            subtitle: Text(
                cardExpiry.isEmpty ? 'Add a payment method' : 'Expires $cardExpiry',
                style: theme.textTheme.bodyMedium
            ),
            trailing: IconButton(
              icon: Icon(Icons.edit, color: theme.colorScheme.primary),
              onPressed: () => onEdit(context),
            ),
          ),
          const Divider(height: 0),
          ListTile(
            title: Text('Account Balance', style: theme.textTheme.titleSmall),
            subtitle: Text(
                formattedBalance,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )
            ),
          ),
        ],
      ),
    );
  }
}
