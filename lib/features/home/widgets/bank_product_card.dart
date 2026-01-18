import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../banking/banking_provider.dart';

class BankProductCard extends StatelessWidget {
  final Account account;
  final VoidCallback? onTap;

  const BankProductCard({super.key, required this.account, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // height removed to allow flexibility
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.account_balance,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const Spacer(),
                if (onTap != null)
                  Icon(Icons.chevron_right, color: Colors.grey[400], size: 18),
              ],
            ),
            const Spacer(),
            Text(
              account.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              NumberFormat.simpleCurrency().format(account.balance),
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
