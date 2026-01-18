import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/profile_icon_button.dart';
import '../auth/providers/auth_provider.dart';
import '../auth/models/user_persona.dart';
import 'swappable_dashboard/views/swappable_dashboard.dart'; // Import DashboardArea
import 'swappable_dashboard/controllers/dashboard_controller.dart'; // Import Provider

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persona = ref.watch(authProvider);
    final isLocked = ref.watch(dashboardProvider.select((s) => s.isLocked));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          TextButton(
            onPressed: () => ref.read(dashboardProvider.notifier).toggleLock(),
            child: Text(
              isLocked ? 'Customize' : 'Done',
              style: TextStyle(
                color: isLocked ? Theme.of(context).primaryColor : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const ProfileIconButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ), // Reduced from bodyLarge
                  ),
                  Text(
                    persona?.name ?? 'Guest',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      // Reduced from headlineMedium
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Persona Specific Widget (Fixed)
            // Persona Specific Widget (Fixed)
            if (persona != null)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: 16.0,
                ), // Reduced bottom padding
                child: _buildPersonaWidget(context, persona),
              ),

            // Customizable Dashboard Area
            const DashboardArea(),

            // Bottom padding
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonaWidget(BuildContext context, UserPersona persona) {
    IconData icon;
    String title;
    String message;
    Color color;

    switch (persona.id) {
      case 'student':
        icon = Icons.school;
        title = 'Student Benefits';
        message = 'Check out the latest discounts for students in your area.';
        color = Colors.orange;
        break;
      case 'professional':
        icon = Icons.trending_up;
        title = 'Investment Update';
        message = 'Your portfolio is up 2.4% this week. View details.';
        color = Colors.blue;
        break;
      case 'family':
        icon = Icons.house;
        title = 'Mortgage Rates';
        message = 'Review our new fixed-rate mortgages tailored for families.';
        color = Colors.green;
        break;
      case 'retiree':
        icon = Icons.beach_access;
        title = 'Pension Planning';
        message = 'Schedule a review with your pension advisor.';
        color = Colors.purple;
        break;
      default:
        icon = Icons.info;
        title = 'Update';
        message = 'Check your latest notifications.';
        color = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12), // Reduced padding
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24), // Reduced icon size
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15, // Slightly reduced font size
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(fontSize: 12),
                ), // Reduced font size
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}
