import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../ui.dart';

/// Staff accounts are routed here after the server confirms their staff role.
/// The protected administration panel remains a separate surface from the
/// customer and service-provider app.
class AdminPanelEntryScreen extends StatelessWidget {
  final Api api;
  const AdminPanelEntryScreen({super.key, required this.api});

  Future<void> _openPanel(BuildContext context) async {
    final panel = Uri.parse(api.serverUrl).resolve('../admin/');
    if (!await launchUrl(panel, mode: LaunchMode.externalApplication) &&
        context.mounted) {
      showMessage(context, 'Open $panel in your browser.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = api.user?['admin_role'] as String?;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administration'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async => api.logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: PageBody(
        width: 640,
        children: [
          const Gap(24),
          const Icon(Icons.admin_panel_settings_rounded, size: 48),
          const Gap(16),
          Text(
            'Admin access',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Gap(8),
          Text(
            role == null
                ? 'Your staff account is signed in.'
                : 'Signed in with ${role.replaceAll('_', ' ')} permissions.',
          ),
          const Gap(24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Protected Admin Panel',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Gap(8),
                  const Text(
                    'Manage marketplace operations in the separate staff panel. Your permissions are checked by the server.',
                  ),
                  const Gap(16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openPanel(context),
                      icon: const Icon(Icons.open_in_browser_rounded),
                      label: const Text('Open Admin Panel'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
