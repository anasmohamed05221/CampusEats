import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final String email;
  final VoidCallback onLogout;

  const ProfileScreen({super.key, required this.email, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Image.asset('assets/branding/campuseats-mark-purple.png', height: 80),
          const SizedBox(height: 24),
          Text(
            'Campus student',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('Email'),
              subtitle: Text(email),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This is a demo account. Your cart and orders are kept for this session only and clear when you log out or restart the app.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
