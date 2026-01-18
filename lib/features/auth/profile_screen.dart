import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),
            const CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
            const SizedBox(height: 16),
            Text('John Doe', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('john.doe@example.com'),
            const SizedBox(height: 32),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.shield_outlined),
              title: const Text('Marketplace Settings'),
              subtitle: const Text(
                'Privacy, recommendations, and data sharing',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/profile/marketplace-settings'),
            ),
            const Divider(),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  child: const Text('Logout'),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
