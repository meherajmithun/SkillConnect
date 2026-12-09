import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../ui.dart';

class AdminPanelEntryScreen extends StatefulWidget {
  final Api api;
  const AdminPanelEntryScreen({super.key, required this.api});

  @override
  State<AdminPanelEntryScreen> createState() => _AdminPanelEntryScreenState();
}

class _AdminPanelEntryScreenState extends State<AdminPanelEntryScreen> {
  static const _ink = Color(0xFF122B45);
  static const _blue = Color(0xFF315BD6);
  static const _teal = Color(0xFF17A99F);
  bool _opening = false;
  bool _launchFailed = false;

  Uri get _panelUri => Uri.parse(widget.api.serverUrl).resolve('../admin/');

  Future<void> _openPanel() async {
    setState(() {
      _opening = true;
      _launchFailed = false;
    });
    try {
      final opened = await launchUrl(
        _panelUri,
        mode: LaunchMode.externalApplication,
      );
      if (mounted) setState(() => _launchFailed = !opened);
    } catch (_) {
      if (mounted) setState(() => _launchFailed = true);
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Future<void> _copyAddress() async {
    await Clipboard.setData(ClipboardData(text: _panelUri.toString()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin panel address copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.api.user?['admin_role'] as String?;
    final roleName = (role ?? 'super_admin').replaceAll('_', ' ');
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FA),
      appBar: AppBar(
        title: const Text('Administration'),
        backgroundColor: _ink,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async => widget.api.logout(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFE), Color(0xFFEAF1F9)],
          ),
        ),
        child: PageBody(
          width: 680,
          children: [
            const Gap(30),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF10263F), Color(0xFF244C79)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _ink.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _teal.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _teal.withValues(alpha: 0.38)),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: Color(0xFF7CE1D7),
                      size: 30,
                    ),
                  ),
                  const Gap(20),
                  Text(
                    'Admin access',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Gap(10),
                  Text(
                    'Manage marketplace operations in the secure staff console. Your permissions are checked by SkillConnect.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFFD5E2F0),
                      height: 1.45,
                    ),
                  ),
                  const Gap(20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.11),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: Text(
                      roleName.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFFEAF5FF),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(18),
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFDCE5F0)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Open the staff console',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: _ink, fontWeight: FontWeight.w700),
                    ),
                    const Gap(7),
                    const Text(
                      'The admin panel opens in your browser, where you can review users, bookings, reports, and business commissions.',
                      style: TextStyle(color: Color(0xFF61738A), height: 1.45),
                    ),
                    const Gap(18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        onPressed: _opening ? null : _openPanel,
                        icon: _opening
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.open_in_browser_rounded),
                        label: Text(
                          _opening ? 'Opening console…' : 'Open admin panel',
                        ),
                      ),
                    ),
                    if (_launchFailed) ...[
                      const Gap(18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7E8),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0xFFF0D9A8)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Open this address in your browser',
                              style: TextStyle(
                                color: Color(0xFF76521A),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Gap(8),
                            Row(
                              children: [
                                Expanded(
                                  child: SelectableText(
                                    _panelUri.toString(),
                                    style: const TextStyle(
                                      color: _ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Copy address',
                                  onPressed: _copyAddress,
                                  icon: const Icon(Icons.content_copy_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const Gap(30),
          ],
        ),
      ),
    );
  }
}
