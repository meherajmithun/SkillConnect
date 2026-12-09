import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../api.dart';

class AdminPanelEntryScreen extends StatefulWidget {
  final Api api;
  const AdminPanelEntryScreen({super.key, required this.api});

  @override
  State<AdminPanelEntryScreen> createState() => _AdminPanelEntryScreenState();
}

class _AdminPanelEntryScreenState extends State<AdminPanelEntryScreen> {
  static const _ink = Color(0xFF10263F);
  late final WebViewController _controller;
  bool _loading = true;
  String? _loadError;

  Uri get _panelUri => Uri.parse(widget.api.serverUrl).resolve('../admin/');

  @override
  void initState() {
    super.initState();
    final allowedOrigin = _panelUri.origin;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            final destination = Uri.tryParse(request.url);
            if (destination == null ||
                destination.origin != allowedOrigin ||
                !{'http', 'https'}.contains(destination.scheme)) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _loadError = null;
            });
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() {
                _loading = false;
                _loadError = 'Could not load the admin console. Check your connection and try again.';
              });
            }
          },
        ),
      )
      ..loadRequest(_panelUri);
  }

  Future<void> _signOut() async {
    await widget.api.logout();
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
            tooltip: 'Reload admin console',
            onPressed: () => _controller.reload(),
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFE8F1F8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              children: [
                const Icon(Icons.verified_user_rounded, size: 17, color: _ink),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Signed in with $roleName access',
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: _loadError == null
                ? WebViewWidget(controller: _controller)
                : Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            size: 42,
                            color: Color(0xFF597087),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _ink),
                          ),
                          const SizedBox(height: 18),
                          FilledButton.icon(
                            onPressed: () => _controller.loadRequest(_panelUri),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
