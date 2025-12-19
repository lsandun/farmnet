import 'package:flutter/material.dart';

class ContactSupportScreen extends StatelessWidget {
  const ContactSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Support')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Icon(Icons.support_agent, size: 100, color: Colors.green),
            const SizedBox(height: 24),
            const Text(
              'How can we help you?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone, color: Colors.green),
                title: const Text('Phone Support'),
                subtitle: const Text('+94 77 123 4567'),
                onTap: () {
                  // Launch Dialer
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.email, color: Colors.green),
                title: const Text('Email Support'),
                subtitle: const Text('support@farmnet.lk'),
                onTap: () {
                  // Launch Email
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.location_on, color: Colors.green),
                title: const Text('Visit Us'),
                subtitle: const Text('123 Green Street, Colombo 03, Sri Lanka'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
