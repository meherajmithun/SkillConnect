import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../credentials.dart';
import '../ui.dart';
import 'recovery.dart';

Future<bool> requireLogin(BuildContext context, Api api) async {
  if (api.signedIn) return true;
  await Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => AuthScreen(api: api)),
  );
  return api.signedIn;
}

class AuthScreen extends StatefulWidget {
  final Api api;
  final String initialRole;
  final bool roleLocked;
  const AuthScreen({
    super.key,
    required this.api,
    this.initialRole = 'customer',
    this.roleLocked = false,
  });
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final username = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();
  final email = TextEditingController();
  final name = TextEditingController();
  final businessName = TextEditingController();
  final phone = TextEditingController();
  bool register = false;
  bool hide = true;
  bool savePassword = false;
  List<SavedLogin> saved = [];
  late String role;
  @override
  void initState() {
    super.initState();
    role = widget.initialRole;
    loadSaved();
  }

  Future<void> loadSaved() async {
    if (widget.api.demoMode) return;
    try {
      final accounts = await widget.api.savedLogins.load();
      if (mounted) {
        setState(
          () => saved = widget.roleLocked
              ? accounts.where((account) => account.role == role).toList()
              : accounts,
        );
      }
    } catch (_) {
      // A unavailable password store must not prevent manual sign-in.
    }
  }

  String? passwordError(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password.';
    if (!register) return null;
    if (value.length < 8) return 'Use at least 8 characters.';
    if (value.length > 128) return 'Use 128 characters or fewer.';
    if (RegExp(r'^\d+$').hasMatch(value)) {
      return 'Use a password with letters and symbols, not only numbers.';
    }
    final accountDetails = [
      username.text.trim(),
      email.text.trim().split('@').first,
    ].where((part) => part.length >= 4);
    if (accountDetails.any(
      (part) => value.toLowerCase().contains(part.toLowerCase()),
    )) {
      return 'Choose a password that does not contain your account details.';
    }
    return null;
  }

  @override
  void dispose() {
    for (final c in [
      username,
      password,
      confirmPassword,
      email,
      name,
      businessName,
      phone,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        register
            ? 'Create ${role == 'professional' ? 'professional' : 'customer'} account'
            : '${role == 'professional' ? 'Professional' : 'Customer'} sign in',
      ),
    ),
    body: PageBody(
      width: 480,
      children: [
        const Gap(20),
        Text(
          register
              ? role == 'professional'
                    ? 'Put your skills\nto work.'
                    : 'Your next connection\nstarts here.'
              : role == 'professional'
              ? 'Welcome back\nto your business.'
              : 'Welcome back.\nLet’s find the right help.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const Gap(12),
        Text(
          register
              ? role == 'professional'
                    ? 'Create your service profile and start connecting with local customers.'
                    : 'Create a customer account to request quotes and book trusted professionals.'
              : role == 'professional'
              ? 'Sign in to manage your profile, requests and appointments.'
              : 'Sign in to manage quotes, bookings and conversations.',
        ),
        const Gap(28),
        if (widget.roleLocked) ...[_AuthRoleBanner(role: role), const Gap()],
        if (widget.api.demoMode) ...[
          const Text(
            'Offline demo accounts: demo_customer or demo_pro\nPassword: Demo1234!\nUse sample details when creating a local demo account.',
          ),
          const Gap(),
        ],
        if (!register && saved.isNotEmpty) ...[
          const Text('Saved accounts on this device'),
          for (final account in saved)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.key_outlined),
              title: Text(account.identity),
              subtitle: Text(
                account.role == 'professional'
                    ? 'Service provider'
                    : 'Customer',
              ),
              onTap: () => setState(() {
                username.text = account.identity;
                password.text = account.password;
                savePassword = true;
              }),
              trailing: IconButton(
                tooltip: 'Forget saved account',
                icon: const Icon(Icons.close),
                onPressed: () async {
                  try {
                    await widget.api.savedLogins.forget(account.userId);
                    if (username.text == account.identity) password.clear();
                    await loadSaved();
                  } catch (e) {
                    if (context.mounted) showMessage(context, '$e');
                  }
                },
              ),
            ),
          const Gap(),
        ],
        AutofillGroup(
          key: ValueKey(register),
          onDisposeAction: AutofillContextAction.cancel,
          child: Form(
            key: form,
            child: Column(
              children: [
                if (register) ...[
                  if (!widget.roleLocked) ...[
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'customer',
                          label: Text('Find services'),
                          icon: Icon(Icons.search),
                        ),
                        ButtonSegment(
                          value: 'professional',
                          label: Text('Offer services'),
                          icon: Icon(Icons.handyman_outlined),
                        ),
                      ],
                      selected: {role},
                      onSelectionChanged: (v) => setState(() => role = v.first),
                    ),
                    const Gap(),
                  ],
                  TextFormField(
                    controller: name,
                    keyboardType: TextInputType.name,
                    autofillHints: const [AutofillHints.name],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: requiredText,
                  ),
                  const Gap(),
                  if (role == 'professional') ...[
                    TextFormField(
                      controller: businessName,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Company or business name',
                        helperText: 'Customers will see this name in search.',
                      ),
                      validator: requiredText,
                    ),
                    const Gap(),
                  ],
                  TextFormField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [
                      AutofillHints.username,
                      AutofillHints.email,
                    ],
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                    ),
                    validator: (v) =>
                        v != null &&
                            RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(v)
                        ? null
                        : 'Enter a valid email address.',
                  ),
                  const Gap(),
                  TextFormField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Phone number',
                    ),
                    validator: requiredText,
                  ),
                  const Gap(),
                ],
                TextFormField(
                  controller: username,
                  keyboardType: register
                      ? TextInputType.text
                      : TextInputType.emailAddress,
                  autofillHints: register
                      ? null
                      : const [AutofillHints.username, AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: register ? 'Username' : 'Email or username',
                  ),
                  validator: requiredText,
                ),
                const Gap(),
                TextFormField(
                  controller: password,
                  obscureText: hide,
                  autocorrect: false,
                  enableSuggestions: false,
                  textInputAction: TextInputAction.done,
                  autofillHints: [
                    register
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      tooltip: hide ? 'Show password' : 'Hide password',
                      onPressed: () => setState(() => hide = !hide),
                      icon: Icon(
                        hide
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: passwordError,
                ),
                if (register) ...[
                  const Gap(),
                  TextFormField(
                    controller: confirmPassword,
                    obscureText: hide,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: null,
                    decoration: const InputDecoration(
                      labelText: 'Confirm password',
                    ),
                    validator: (v) =>
                        v == password.text ? null : 'Passwords must match.',
                  ),
                ],
                if (!widget.api.demoMode)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Save email and password'),
                    subtitle: const Text(
                      'Suggest this account next time on this device.',
                    ),
                    value: savePassword,
                    onChanged: (value) =>
                        setState(() => savePassword = value ?? false),
                  ),
                const Gap(24),
                SizedBox(
                  width: double.infinity,
                  child: ActionButton(
                    label: register ? 'Create account' : 'Sign in',
                    action: () async {
                      if (!form.currentState!.validate()) return;
                      if (register) {
                        final parts = name.text.trim().split(' ');
                        await widget.api.post('auth/register/', {
                          'username': username.text.trim(),
                          'password': password.text,
                          'email': email.text.trim(),
                          'first_name': parts.first,
                          'last_name': parts.skip(1).join(' '),
                          'phone': phone.text.trim(),
                          'role': role,
                          if (role == 'professional')
                            'business_name': businessName.text.trim(),
                        });
                      }
                      await widget.api.login(
                        register ? email.text.trim() : username.text.trim(),
                        password.text,
                      );
                      if (widget.roleLocked &&
                          widget.api.user?['role'] != role) {
                        final actualRole = widget.api.user?['role'];
                        await widget.api.logout();
                        throw ApiException(
                          actualRole == 'professional'
                              ? 'This is a professional account. Go back and choose “I offer services”.'
                              : 'This is a customer account. Go back and choose “I need a service”.',
                        );
                      }
                      if (!widget.api.demoMode) {
                        try {
                          final user = widget.api.user!;
                          if (savePassword) {
                            await widget.api.savedLogins.save(
                              SavedLogin(
                                email: user['email'],
                                username: user['username'],
                                password: password.text,
                                role: user['role'],
                                userId: user['id'],
                              ),
                            );
                          } else {
                            await widget.api.savedLogins.forget(user['id']);
                          }
                        } catch (_) {
                          if (context.mounted) {
                            showMessage(
                              context,
                              'Signed in, but this device could not save your password.',
                            );
                          }
                        }
                        TextInput.finishAutofillContext(
                          shouldSave: savePassword,
                        );
                      }
                      if (context.mounted) Navigator.pop(context);
                    },
                  ),
                ),
                const Gap(),
                if (!register)
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RecoveryScreen(api: widget.api),
                      ),
                    ),
                    child: const Text('Forgot password?'),
                  ),
                TextButton(
                  onPressed: () {
                    TextInput.finishAutofillContext(shouldSave: false);
                    setState(() => register = !register);
                  },
                  child: Text(
                    register
                        ? 'Already have an account? Sign in'
                        : 'New here? Create an account',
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

String? requiredText(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required.' : null;

class _AuthRoleBanner extends StatelessWidget {
  final String role;
  const _AuthRoleBanner({required this.role});

  @override
  Widget build(BuildContext context) {
    final professional = role == 'professional';
    final color = professional ? teal : blue;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .22)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              professional
                  ? Icons.handyman_rounded
                  : Icons.travel_explore_rounded,
              color: color,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professional ? 'Professional account' : 'Customer account',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  professional
                      ? 'Offer services and manage your work.'
                      : 'Find, book and review local services.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DemoAccountSwitch extends StatelessWidget {
  final Api api;
  const DemoAccountSwitch({super.key, required this.api});
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.switch_account_outlined),
    title: const Text('Switch demo account'),
    subtitle: const Text(
      'Explore both sides of the project with sample accounts.',
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () async {
      final role = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Choose a demo account'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline),
                title: const Text('Customer'),
                subtitle: const Text('Find services, book and review work.'),
                trailing: api.user?['id'] == 1
                    ? const Icon(Icons.check, color: teal)
                    : null,
                onTap: () => Navigator.pop(context, 'customer'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.storefront_outlined),
                title: const Text('Professional'),
                subtitle: const Text(
                  'Manage a business and respond to requests.',
                ),
                trailing: api.user?['id'] == 2
                    ? const Icon(Icons.check, color: teal)
                    : null,
                onTap: () => Navigator.pop(context, 'professional'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );
      if (role != null) await api.switchDemoRole(role);
    },
  );
}

class SavedAccountSwitch extends StatelessWidget {
  final Api api;
  const SavedAccountSwitch({super.key, required this.api});

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const Icon(Icons.switch_account_outlined),
    title: const Text('Switch saved account'),
    subtitle: const Text('Choose a customer or company saved on this phone.'),
    trailing: const Icon(Icons.chevron_right),
    onTap: () async {
      final accounts = (await api.savedLogins.load())
          .where((account) => account.userId != api.user?['id'])
          .toList();
      if (!context.mounted) return;
      if (accounts.isEmpty) {
        showMessage(
          context,
          'No other account is saved. Sign in and choose Save email and password to add one.',
        );
        return;
      }
      final chosen = await showModalBottomSheet<SavedLogin>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SizedBox(
            height: MediaQuery.sizeOf(sheetContext).height * .68,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Text(
                  'Switch account',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const Gap(8),
                const Text('Only accounts saved on this phone appear here.'),
                for (final role in ['customer', 'professional']) ...[
                  SectionTitle(
                    role == 'customer' ? 'Customers' : 'Service providers',
                  ),
                  for (final account in accounts.where(
                    (item) => item.role == role,
                  ))
                    Card(
                      child: ListTile(
                        leading: Icon(
                          role == 'customer'
                              ? Icons.person_outline
                              : Icons.storefront_outlined,
                        ),
                        title: Text(account.username),
                        subtitle: Text(account.email),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => Navigator.pop(sheetContext, account),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      );
      if (chosen == null || !context.mounted) return;
      try {
        await api.switchToSaved(chosen);
        if (context.mounted) {
          showMessage(context, 'Signed in as ${chosen.username}.');
        }
      } catch (error) {
        if (context.mounted) showMessage(context, '$error');
      }
    },
  );
}

class AccountScreen extends StatelessWidget {
  final Api api;
  const AccountScreen({super.key, required this.api});
  @override
  Widget build(BuildContext context) {
    if (!api.signedIn) {
      return PageBody(
        width: 640,
        children: [
          const Gap(36),
          const Center(child: BrandIcon(size: 88)),
          const Gap(24),
          Text(
            'Find skills.\nConnect locally.',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const Gap(),
          const Text(
            'Book trusted local help, track your requests and share your experience. Professionals can start a business profile for free.',
          ),
          const Gap(24),
          FilledButton(
            onPressed: () => requireLogin(context, api),
            child: const Text('Sign in or create an account'),
          ),
          if (api.demoMode) ...[const Gap(), DemoAccountSwitch(api: api)],
          if (api.startupError != null) ...[
            const Gap(),
            Text(api.startupError!),
            ActionButton(label: 'Retry saved session', action: api.initialize),
          ],
        ],
      );
    }
    return PageBody(
      width: 720,
      children: [
        const SectionTitle('Your account'),
        if (api.demoMode) ...[DemoAccountSwitch(api: api), const Gap()],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: blue,
                  child: Text(
                    '${api.user!['first_name']}'.isEmpty
                        ? 'S'
                        : '${api.user!['first_name']}'[0],
                    style: const TextStyle(color: Colors.white, fontSize: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${api.user!['first_name']} ${api.user!['last_name']}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text('${api.user!['email']}'),
                      const Gap(8),
                      Tag(api.isProfessional ? 'Professional' : 'Customer'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(),
        if (!api.demoMode) ...[SavedAccountSwitch(api: api), const Gap()],
        ListTile(
          leading: Icon(
            api.user!['email_verified'] == true
                ? Icons.verified_outlined
                : Icons.mark_email_unread_outlined,
          ),
          title: Text(
            api.user!['email_verified'] == true
                ? 'Email verified'
                : 'Verify your email',
          ),
          subtitle: const Text('Confirm ownership of your email address.'),
          onTap: api.user!['email_verified'] == true
              ? null
              : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        RecoveryScreen(api: api, verification: true),
                  ),
                ),
        ),
        ListTile(
          leading: const Icon(Icons.edit_outlined),
          title: const Text('Edit account details'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EditAccountScreen(api: api)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('Notifications'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NotificationsScreen(api: api)),
          ),
        ),
        ListTile(
          leading: const Icon(Icons.notifications_active_outlined),
          title: Text(
            api.demoMode
                ? 'Try a demo notification'
                : 'Enable device notifications',
          ),
          subtitle: Text(
            api.demoMode
                ? 'Adds a sample update to your local Notifications.'
                : 'Get booking updates even when the app is closed.',
          ),
          onTap: () async {
            try {
              if (api.demoMode) {
                await api.post('demo/notification/', {});
                if (context.mounted) {
                  showMessage(
                    context,
                    'Demo update added. Open Notifications to view it.',
                  );
                }
                return;
              }
              await api.push.enableForUser();
              if (context.mounted) {
                showMessage(context, 'Device notifications enabled.');
              }
            } catch (e) {
              if (context.mounted) showMessage(context, '$e');
            }
          },
        ),
        if (api.user!['is_staff'] == true) ...[
          const Gap(),
          SectionTitle(
            'Administration',
            subtitle: 'Use the browser console to manage SkillConnect.',
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final admin = Uri.parse(api.serverUrl).resolve('../admin/');
              if (!await launchUrl(
                    admin,
                    mode: LaunchMode.externalApplication,
                  ) &&
                  context.mounted) {
                showMessage(context, 'Open $admin in your browser.');
              }
            },
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Open admin console'),
          ),
        ],
        const Gap(28),
        ActionButton(label: 'Sign out', icon: Icons.logout, action: api.logout),
      ],
    );
  }
}

class EditAccountScreen extends StatefulWidget {
  final Api api;
  const EditAccountScreen({super.key, required this.api});
  @override
  State<EditAccountScreen> createState() => _EditAccountScreenState();
}

class _EditAccountScreenState extends State<EditAccountScreen> {
  final form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> fields;
  @override
  void initState() {
    super.initState();
    fields = {
      for (final key in ['first_name', 'last_name', 'email', 'phone'])
        key: TextEditingController(text: '${widget.api.user![key]}'),
    };
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit account')),
    body: PageBody(
      width: 560,
      children: [
        Form(
          key: form,
          child: Column(
            children: [
              for (final e in fields.entries) ...[
                TextFormField(
                  controller: e.value,
                  decoration: InputDecoration(
                    labelText: {
                      'first_name': 'First name',
                      'last_name': 'Last name',
                      'email': 'Email address',
                      'phone': 'Phone number',
                    }[e.key],
                  ),
                  validator: e.key == 'last_name' ? null : requiredText,
                ),
                const Gap(),
              ],
              ActionButton(
                label: 'Save changes',
                action: () async {
                  if (!form.currentState!.validate()) return;
                  final updated = await widget.api.patch(
                    'me/',
                    fields.map((k, v) => MapEntry(k, v.text.trim())),
                  );
                  widget.api.updateUser(updated);
                  if (!widget.api.demoMode) {
                    try {
                      await widget.api.savedLogins.updateAccount(updated);
                    } catch (_) {
                      // Account changes succeeded even if device storage is unavailable.
                    }
                  }
                  if (context.mounted) {
                    showMessage(context, 'Account updated.');
                    Navigator.pop(context);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class NotificationsScreen extends StatelessWidget {
  final Api api;
  const NotificationsScreen({super.key, required this.api});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notifications')),
    body: LoadView<List<Json>>(
      load: () => api.list('notifications/'),
      builder: (rows, reload) => PageBody(
        width: 720,
        children: [
          if (rows.isNotEmpty) ...[
            ActionButton(
              label: 'Mark all as read',
              icon: Icons.done_all,
              action: () async {
                await api.post('notifications/read-all/', {});
                reload();
              },
            ),
            const Gap(),
          ],
          if (rows.isEmpty)
            const EmptyState(
              'You’re all caught up',
              'Updates to your bookings, quotes and promotions will appear here.',
              icon: Icons.notifications_outlined,
            ),
          for (final row in rows)
            Card(
              child: ListTile(
                leading: Icon(
                  row['read'] == true
                      ? Icons.notifications_none
                      : Icons.notifications_active_outlined,
                  color: row['read'] == true
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : Theme.of(context).colorScheme.primary,
                ),
                title: Text('${row['message']}'),
                subtitle: Text(dateLabel(row['created_at'])),
              ),
            ),
        ],
      ),
    ),
  );
}

class StatsGrid extends StatelessWidget {
  final Json data;
  const StatsGrid({super.key, required this.data});
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final e in data.entries)
          Container(
            width: 150,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
              boxShadow: [
                if (!dark)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .03),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        e.value is num
                            ? (e.value is double
                                  ? (e.value as double).toStringAsFixed(1)
                                  : '${e.value}')
                            : '${e.value}',
                        style: Theme.of(context).textTheme.headlineMedium!
                            .copyWith(letterSpacing: -.5),
                      ),
                    ),
                    Icon(
                      switch (e.key) {
                        'rating' => Icons.star_rounded,
                        'total_bookings' ||
                        'bookings' => Icons.event_available_rounded,
                        'views' || 'profile_views' => Icons.visibility_outlined,
                        'quotes' ||
                        'active_quotes' => Icons.chat_bubble_outline_rounded,
                        _ => Icons.analytics_outlined,
                      },
                      size: 20,
                      color: e.key == 'rating'
                          ? (dark ? const Color(0xFFF5C36B) : amber)
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ],
                ),
                const Gap(4),
                Text(
                  e.key.replaceAll('_', ' '),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
