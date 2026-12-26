import 'package:flutter/material.dart';

class DemoAccountCard extends StatelessWidget {
  final VoidCallback onUse;

  static const email = 'youssefelalfiy1@gmail.com';
  static const password = '123456';

  const DemoAccountCard({super.key, required this.onUse});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withOpacity(0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.primary.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Demo account', style: TextStyle(fontWeight: FontWeight.w600, color: scheme.primary)),
                const SizedBox(height: 2),
                Text('$email\n$password', style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant, height: 1.4)),
              ],
            ),
          ),
          TextButton(onPressed: onUse, child: const Text('Use it')),
        ],
      ),
    );
  }
}
