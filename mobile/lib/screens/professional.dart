import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../api.dart';
import '../ui.dart';
import 'account.dart';
import 'discover.dart';
import 'calendar.dart';
import 'location_picker.dart';
import 'service_details.dart';

import 'package:url_launcher/url_launcher.dart';

class BusinessScreen extends StatelessWidget {
  final Api api;
  const BusinessScreen({super.key, required this.api});
  @override
  Widget build(BuildContext context) => LoadView<List<dynamic>>(
    load: () => Future.wait([
      api.get('profile/'),
      api.get('analytics/'),
      api.get('commission/'),
      api.get('slots/', query: {'page': 1}),
    ]),
    builder: (data, reload) {
      final p = data[0] as Json;
      final commission = data[2] as Json;
      final commissionLocked = commission['locked'] == true;
      final hasBalance = (num.tryParse('${commission['balance']}') ?? 0) > 0;
      return PageBody(
        width: 800,
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(
              MediaQuery.sizeOf(context).width < 400 ? 20 : 26,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0B504C), Color(0xFF086B64), teal],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: teal.withValues(alpha: .24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Tag('YOUR LOCAL BUSINESS', color: mint),
                const Gap(),
                Text(
                  p['business_name'],
                  style: Theme.of(context).textTheme.headlineMedium!
                      .copyWith(color: Colors.white),
                ),
                const Gap(8),
                const Text(
                  'Make your skills easier to find.',
                  style: TextStyle(color: Colors.white),
                ),
                const Gap(),
                Text(
                  'Services: ${(p['categories'] as List).map((c) => c['name']).join(', ')}\nAreas: ${(p['areas'] as List).map((a) => '${a['name']}, ${a['city'] ?? 'Dhaka'}').join(' · ')}',
                  style: const TextStyle(color: Colors.white),
                ),
                const Gap(14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Tag(
                      p['available'] == true ? 'Taking requests' : 'Paused',
                      color: mint,
                      icon: Icons.bolt_rounded,
                    ),
                    Tag(
                      p['location_valid'] == true
                          ? 'Location visible'
                          : 'Add map location',
                      color: mint,
                      icon: Icons.location_on_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Gap(20),
          _BusinessSetupCard(
            api: api,
            profile: p,
            hasSlots:
                data[3] is Map &&
                (data[3]['results'] as List?)?.isNotEmpty == true,
            onUpdated: reload,
          ),
          const Gap(24),
          const SectionTitle('Business at a glance'),
          StatsGrid(data: data[1]),
          const Gap(20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Text(
                        'Commission settlement',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Tag(
                        commissionLocked
                            ? 'Action needed'
                            : hasBalance
                            ? 'Payment due'
                            : 'Up to date',
                        color: commissionLocked
                            ? coral
                            : hasBalance
                            ? blue
                            : teal,
                      ),
                    ],
                  ),
                  const Gap(18),
                  Text(
                    'Outstanding balance',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Gap(3),
                  Text(
                    money(commission['balance']),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Gap(16),
                  const Divider(),
                  const Gap(8),
                  Text('Commission rate · ${commission['rate_percent']}%'),
                  const Gap(5),
                  Text(
                    'Daily deadline · ${commission['daily_deadline']} (${commission['timezone']})',
                  ),
                  if (commission['due_at'] != null) ...[
                    const Gap(5),
                    Text('Next payment · ${dateLabel(commission['due_at'])}'),
                  ],
                  const Gap(16),
                  Text(
                    api.demoMode
                        ? 'This is an offline demonstration. No commission is collected.'
                        : commissionLocked
                        ? 'Settle the balance outside the app, then contact an administrator to record the payment. New requests unlock after approval.'
                        : 'Your balance is clear. Completed bookings may add commission here.',
                  ),
                ],
              ),
            ),
          ),
          const Gap(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Available for new requests'),
            subtitle: const Text('Pause requests when your schedule is full.'),
            value: p['available'] == true,
            onChanged: commission['locked'] == true
                ? null
                : (value) async {
                    try {
                      await api.patch('profile/', {'available': value});
                      reload();
                    } catch (e) {
                      if (context.mounted) showMessage(context, '$e');
                    }
                  },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Manage availability calendar'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ManageCalendarScreen(api: api)),
            ),
          ),
          const Gap(),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit business profile'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProfileScreen(api: api, profile: p),
                    ),
                  );
                  reload();
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Service prices and details'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ServiceDetailsScreen(api: api, profile: p),
                    ),
                  );
                  reload();
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('View public profile'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(api: api, id: p['id']),
                  ),
                ),
              ),
            ],
          ),
          if ((p['categories'] as List).isEmpty ||
              (p['areas'] as List).isEmpty) ...[
            const Gap(),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Finish your business setup',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Gap(8),
                    const Text(
                      'Choose at least one service and area. Your business will appear in customer search after these are saved.',
                    ),
                    const Gap(),
                    FilledButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                EditProfileScreen(api: api, profile: p),
                          ),
                        );
                        reload();
                      },
                      child: const Text('Choose services and areas'),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const Gap(24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.campaign_outlined, color: blue, size: 32),
                  const Gap(12),
                  Text(
                    'Get seen in your service area.',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Gap(8),
                  const Text(
                    'Promote a specific service in a specific area. See available packages and current prices before requesting a purchase.',
                  ),
                  const Gap(),
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PromotionScreen(api: api, profile: p),
                      ),
                    ),
                    child: const Text('Explore promotions'),
                  ),
                ],
              ),
            ),
          ),
          const Gap(20),
          LayoutBuilder(
            builder: (context, constraints) {
              final action = TextButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Add project'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPortfolioScreen(api: api, profile: p),
                    ),
                  );
                  reload();
                },
              );
              if (constraints.maxWidth < 420) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [const SectionTitle('Your portfolio'), action],
                );
              }
              return Row(
                children: [
                  const Expanded(child: SectionTitle('Your portfolio')),
                  action,
                ],
              );
            },
          ),
          if ((p['portfolio'] as List).isEmpty)
            const EmptyState(
              'Show what you can do',
              'Add a completed project so customers can see your work.',
              icon: Icons.photo_library_outlined,
            ),
          for (final work in p['portfolio'])
            Card(
              child: ListTile(
                title: Text(work['title']),
                subtitle: Text(work['description']),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPortfolioScreen(
                        api: api,
                        profile: p,
                        project: Map<String, dynamic>.from(work),
                      ),
                    ),
                  );
                  reload();
                },
                leading: work['image'] == null || work['image'] == ''
                    ? const Icon(Icons.work_outline)
                    : PortfolioImage(
                        work['image'],
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.broken_image_outlined),
                      ),
                trailing: IconButton(
                  tooltip: 'Delete project',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete this project?'),
                        content: Text(work['title']),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Keep project'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      try {
                        await api.delete('portfolio/${work['id']}/');
                        reload();
                      } catch (e) {
                        if (context.mounted) showMessage(context, '$e');
                      }
                    }
                  },
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _BusinessSetupCard extends StatelessWidget {
  final Api api;
  final Json profile;
  final bool hasSlots;
  final VoidCallback onUpdated;
  const _BusinessSetupCard({
    required this.api,
    required this.profile,
    required this.hasSlots,
    required this.onUpdated,
  });

  @override
  Widget build(BuildContext context) {
    final categories = profile['categories'] as List;
    final areas = profile['areas'] as List;
    final portfolio = profile['portfolio'] as List;
    final steps = <(String, String, IconData, bool, Widget)>[
      (
        'Company details',
        'Name, introduction and skills',
        Icons.storefront_outlined,
        '${profile['business_name']}'.trim().isNotEmpty &&
            '${profile['bio']}'.trim().isNotEmpty,
        EditProfileScreen(api: api, profile: profile),
      ),
      (
        'Services and areas',
        'Choose everything you offer',
        Icons.grid_view_rounded,
        categories.isNotEmpty && areas.isNotEmpty,
        EditProfileScreen(api: api, profile: profile),
      ),
      (
        'Business location',
        'Add a public address and map pin',
        Icons.location_on_outlined,
        '${profile['business_address'] ?? ''}'.trim().isNotEmpty &&
            profile['location_valid'] == true,
        EditProfileScreen(api: api, profile: profile),
      ),
      (
        'Service prices',
        'Price and description for each service',
        Icons.sell_outlined,
        categories.isNotEmpty &&
            categories.every(
              (item) => '${item['description'] ?? ''}'.trim().isNotEmpty,
            ),
        ServiceDetailsScreen(api: api, profile: profile),
      ),
      (
        'Proof of work',
        'Add a portfolio project',
        Icons.photo_library_outlined,
        portfolio.isNotEmpty,
        AddPortfolioScreen(api: api, profile: profile),
      ),
      (
        'Available times',
        'Publish an appointment customers can choose',
        Icons.event_available_outlined,
        profile['available'] == true && hasSlots,
        ManageCalendarScreen(api: api),
      ),
    ];
    final finished = steps.where((step) => step.$4).length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ocean,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'COMPANY SETUP',
            style: TextStyle(
              color: mint,
              fontSize: 12,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Gap(6),
          Text(
            finished == steps.length
                ? 'Your company is ready to be discovered.'
                : 'Finish your company profile',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white),
          ),
          const Gap(8),
          Text(
            '$finished of ${steps.length} steps complete',
            style: const TextStyle(color: mint),
          ),
          const Gap(12),
          LinearProgressIndicator(
            value: finished / steps.length,
            color: aqua,
            backgroundColor: Colors.white24,
            minHeight: 5,
            borderRadius: BorderRadius.circular(4),
          ),
          const Gap(12),
          for (final step in steps)
            Material(
              color: Colors.transparent,
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(step.$3, color: step.$4 ? aqua : Colors.white),
                title: Text(
                  step.$1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  step.$2,
                  style: const TextStyle(color: darkMuted),
                ),
                trailing: Icon(
                  step.$4 ? Icons.check_circle_rounded : Icons.chevron_right,
                  color: step.$4 ? aqua : Colors.white,
                ),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => step.$5),
                  );
                  onUpdated();
                },
              ),
            ),
        ],
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  final Api api;
  final Json profile;
  const EditProfileScreen({
    super.key,
    required this.api,
    required this.profile,
  });
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final form = GlobalKey<FormState>();
  late final Map<String, TextEditingController> fields;
  late final Set<int> categoryIds, areaIds;
  late Future<List<List<Json>>> catalogs;
  @override
  void initState() {
    super.initState();
    fields = {
      for (final key in [
        'business_name',
        'business_address',
        'bio',
        'skills',
        'experience_years',
        'starting_price',
        'latitude',
        'longitude',
      ])
        key: TextEditingController(
          text:
              (key == 'latitude' || key == 'longitude') &&
                  widget.profile['location_valid'] == false
              ? ''
              : '${widget.profile[key] ?? ''}',
        ),
    };
    categoryIds = (widget.profile['categories'] as List)
        .map((e) => e['id'] as int)
        .toSet();
    areaIds = (widget.profile['areas'] as List)
        .map((e) => e['id'] as int)
        .toSet();
    catalogs = Future.wait([
      widget.api.list('categories/'),
      widget.api.list('areas/'),
    ]);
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
    appBar: AppBar(title: const Text('Edit business profile')),
    body: FutureBuilder<List<List<Json>>>(
      future: catalogs,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return PageBody(
            children: [
              EmptyState('Could not load services', '${snapshot.error}'),
              FilledButton(
                onPressed: () => setState(
                  () => catalogs = Future.wait([
                    widget.api.list('categories/'),
                    widget.api.list('areas/'),
                  ]),
                ),
                child: const Text('Try again'),
              ),
            ],
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        return PageBody(
          width: 640,
          children: [
            Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: fields['business_name'],
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Business name',
                    ),
                    validator: requiredText,
                  ),
                  const Gap(),
                  TextFormField(
                    controller: fields['bio'],
                    maxLength: 2000,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'About your business',
                    ),
                    validator: requiredText,
                  ),
                  const Gap(),
                  TextFormField(
                    controller: fields['skills'],
                    maxLength: 500,
                    decoration: const InputDecoration(
                      labelText: 'Skills',
                      hintText:
                          'For example: wiring, lighting, switchboard repairs',
                    ),
                    validator: requiredText,
                  ),
                  const Gap(),
                  TextFormField(
                    controller: fields['experience_years'],
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Years of experience',
                    ),
                    validator: (v) =>
                        int.tryParse(v ?? '') != null &&
                            int.parse(v!) >= 0 &&
                            int.parse(v) <= 80
                        ? null
                        : 'Enter years from 0 to 80.',
                  ),
                  const Gap(),
                  TextFormField(
                    controller: fields['starting_price'],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Default starting price (BDT)',
                      helperText:
                          'Set separate prices in Service prices and details.',
                    ),
                    validator: (v) =>
                        num.tryParse(v ?? '') != null &&
                            num.parse(v!).isFinite &&
                            num.parse(v) >= 0
                        ? null
                        : 'Enter a valid price.',
                  ),
                  SectionTitle(
                    'Services you offer',
                    subtitle:
                        '${categoryIds.length} selected · choose all services you provide.',
                  ),
                  if (snapshot.data![0].isEmpty)
                    const Text(
                      'No services are configured yet. Refresh the list or ask the administrator to add your service.',
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in snapshot.data![0])
                        FilterChip(
                          avatar: Icon(serviceIcon(c['icon']), size: 16),
                          label: Text(c['name']),
                          selected: categoryIds.contains(c['id']),
                          onSelected: (v) => setState(() {
                            v
                                ? categoryIds.add(c['id'])
                                : categoryIds.remove(c['id']);
                          }),
                        ),
                    ],
                  ),
                  SectionTitle(
                    'Areas you serve',
                    subtitle:
                        '${areaIds.length} selected · customers can request work in these areas.',
                  ),
                  if (snapshot.data![1].isEmpty)
                    const Text(
                      'No areas are configured yet. Refresh the list or ask the administrator to add your area.',
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final a in snapshot.data![1])
                        FilterChip(
                          label: Text('${a['name']}, ${a['city'] ?? 'Dhaka'}'),
                          selected: areaIds.contains(a['id']),
                          onSelected: (v) => setState(() {
                            v ? areaIds.add(a['id']) : areaIds.remove(a['id']);
                          }),
                        ),
                    ],
                  ),
                  const SectionTitle(
                    'Business location',
                    subtitle: 'Customers can see this address and pin on your public profile.',
                  ),
                  TextFormField(
                    controller: fields['business_address'],
                    maxLength: 240,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Street address or nearby landmark',
                      hintText: 'House 12, Road 3, Mirpur, Dhaka',
                    ),
                  ),
                  const Gap(),
                  if (widget.profile['location_valid'] == false &&
                      widget.profile['latitude'] != null)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Your previous map pin is outside Bangladesh. Choose a new location to show customers the correct place.',
                      ),
                    ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.map_outlined),
                    label: Text(
                      fields['latitude']!.text.isEmpty
                          ? 'Choose location on map'
                          : 'Move location pin',
                    ),
                    onPressed: () async {
                      final latitude = double.tryParse(
                        fields['latitude']!.text,
                      );
                      final longitude = double.tryParse(
                        fields['longitude']!.text,
                      );
                      final currentPin =
                          validBusinessLocation(latitude, longitude)
                          ? LatLng(latitude!, longitude!)
                          : null;
                      final areaCenter = snapshot.data![1]
                          .where((a) => areaIds.contains(a['id']))
                          .where(
                            (a) => validBusinessLocation(
                              a['latitude'] as num?,
                              a['longitude'] as num?,
                            ),
                          )
                          .firstOrNull;
                      final center =
                          currentPin ??
                          (areaCenter == null
                              ? const LatLng(23.8103, 90.4125)
                              : LatLng(
                                  (areaCenter['latitude'] as num).toDouble(),
                                  (areaCenter['longitude'] as num).toDouble(),
                                ));
                      final pin = await Navigator.push<LatLng>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BusinessLocationPicker(
                            initialCenter: center,
                            initialPin: currentPin,
                            offline: widget.api.demoMode,
                          ),
                        ),
                      );
                      if (pin != null && context.mounted) {
                        setState(() {
                          fields['latitude']!.text = pin.latitude
                              .toStringAsFixed(6);
                          fields['longitude']!.text = pin.longitude
                              .toStringAsFixed(6);
                        });
                      }
                    },
                  ),
                  if (fields['latitude']!.text.isNotEmpty) ...[
                    const Gap(8),
                    Text(
                      'Pin: ${fields['latitude']!.text}, ${fields['longitude']!.text}',
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() {
                        fields['latitude']!.clear();
                        fields['longitude']!.clear();
                      }),
                      icon: const Icon(Icons.close),
                      label: const Text('Remove map pin'),
                    ),
                  ],
                  TextButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh services and areas'),
                    onPressed: () => setState(
                      () => catalogs = Future.wait([
                        widget.api.list('categories/'),
                        widget.api.list('areas/'),
                      ]),
                    ),
                  ),
                  const Gap(24),
                  ActionButton(
                    label: 'Save business profile',
                    action: () async {
                      if (!form.currentState!.validate()) return;
                      if (categoryIds.isEmpty || areaIds.isEmpty) {
                        showMessage(
                          context,
                          'Select at least one service and area.',
                        );
                        return;
                      }
                      if (fields['latitude']!.text.isEmpty !=
                          fields['longitude']!.text.isEmpty) {
                        showMessage(
                          context,
                          'Add both coordinates or leave both empty.',
                        );
                        return;
                      }
                      await widget.api.patch('profile/', {
                        'business_name': fields['business_name']!.text.trim(),
                        'business_address': fields['business_address']!.text
                            .trim(),
                        'bio': fields['bio']!.text.trim(),
                        'skills': fields['skills']!.text.trim(),
                        'experience_years': int.parse(
                          fields['experience_years']!.text,
                        ),
                        'starting_price': fields['starting_price']!.text.trim(),
                        'latitude': double.tryParse(fields['latitude']!.text),
                        'longitude': double.tryParse(fields['longitude']!.text),
                        'category_ids': categoryIds.toList(),
                        'area_ids': areaIds.toList(),
                      });
                      if (context.mounted) {
                        showMessage(context, 'Business profile saved.');
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class AddPortfolioScreen extends StatefulWidget {
  final Api api;
  final Json? project;
  final Json? profile;
  const AddPortfolioScreen({
    super.key,
    required this.api,
    this.project,
    this.profile,
  });
  @override
  State<AddPortfolioScreen> createState() => _AddPortfolioScreenState();
}

class _AddPortfolioScreenState extends State<AddPortfolioScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  int? categoryId;
  @override
  void initState() {
    super.initState();
    title.text = widget.project?['title'] ?? '';
    description.text = widget.project?['description'] ?? '';
    categoryId = widget.project?['category_id'] as int?;
  }

  final form = GlobalKey<FormState>();
  XFile? image;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.project == null
            ? 'Add portfolio project'
            : 'Edit portfolio project',
      ),
    ),
    body: PageBody(
      width: 640,
      children: [
        const SectionTitle(
          'Let your work speak for itself',
          subtitle:
              'Add a project title, a short description and an optional photo.',
        ),
        Form(
          key: form,
          child: Column(
            children: [
              TextFormField(
                controller: title,
                maxLength: 120,
                decoration: const InputDecoration(labelText: 'Project title'),
                validator: requiredText,
              ),
              const Gap(),
              TextFormField(
                controller: description,
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Project description',
                ),
                validator: requiredText,
              ),
              const Gap(),
              if ((widget.profile?['categories'] as List?)?.isNotEmpty ==
                      true &&
                  (widget.profile!['categories'] as List)
                          .first['duration_minutes'] !=
                      null) ...[
                DropdownButtonFormField<int?>(
                  initialValue: categoryId,
                  decoration: const InputDecoration(
                    labelText: 'Related service',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('General company work'),
                    ),
                    for (final service in widget.profile!['categories'])
                      DropdownMenuItem<int?>(
                        value: service['id'],
                        child: Text(service['name']),
                      ),
                  ],
                  onChanged: (value) => setState(() => categoryId = value),
                ),
                const Gap(),
              ],
              OutlinedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(image == null ? 'Choose a photo' : image!.name),
                onPressed: () async {
                  try {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1600,
                      imageQuality: 85,
                    );
                    if (picked != null &&
                        await picked.length() > 5 * 1024 * 1024) {
                      if (context.mounted) {
                        showMessage(context, 'Use an image smaller than 5 MB.');
                      }
                      return;
                    }
                    if (mounted) setState(() => image = picked);
                  } catch (e) {
                    if (context.mounted) {
                      showMessage(
                        context,
                        'Could not open the photo picker: $e',
                      );
                    }
                  }
                },
              ),
              if (image != null)
                TextButton(
                  onPressed: () => setState(() => image = null),
                  child: const Text('Remove photo'),
                ),
              const Gap(24),
              ActionButton(
                label: widget.project == null
                    ? 'Add project'
                    : 'Save project changes',
                action: () async {
                  if (!form.currentState!.validate()) return;
                  await widget.api.uploadPortfolio(
                    {
                      'title': title.text.trim(),
                      'description': description.text.trim(),
                      if ((widget.profile?['categories'] as List?)
                                  ?.isNotEmpty ==
                              true &&
                          (widget.profile!['categories'] as List)
                                  .first['duration_minutes'] !=
                              null)
                        'category_id': categoryId?.toString() ?? '',
                    },
                    bytes: await image?.readAsBytes(),
                    filename: image?.name,
                    projectId: widget.project?['id'],
                  );
                  if (context.mounted) {
                    showMessage(
                      context,
                      widget.project == null
                          ? 'Project added.'
                          : 'Project updated.',
                    );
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

class PromotionScreen extends StatefulWidget {
  final Api api;
  final Json profile;
  const PromotionScreen({super.key, required this.api, required this.profile});
  @override
  State<PromotionScreen> createState() => _PromotionScreenState();
}

class _PromotionScreenState extends State<PromotionScreen> {
  Future<void> openCheckout(int promotion) async {
    final payment = await widget.api.post('promotions/$promotion/payment/', {});
    final uri = Uri.parse(payment['gateway_url']);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw ApiException(
        'Could not open checkout. Tap Pay now to reopen the payment page.',
      );
    }
  }

  int? category, area, package;
  @override
  void initState() {
    super.initState();
    category = (widget.profile['categories'] as List).firstOrNull?['id'];
    area = (widget.profile['areas'] as List).firstOrNull?['id'];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Promote your business')),
    body: LoadView<List<dynamic>>(
      load: () => Future.wait([
        widget.api.list('packages/'),
        widget.api.list('promotions/'),
        widget.api.get('health/'),
      ]),
      builder: (data, reload) {
        final packages = (data[0] as List).cast<Json>();
        final demo = data[2]['demo_payments'] == true;
        final online = data[2]['online_payments'] == true;
        final sandbox = data[2]['payment_sandbox'] == true;
        if (category == null || area == null) {
          return PageBody(
            children: [
              const EmptyState(
                'Set up your service areas first',
                'Add services and areas in your business profile before purchasing a promotion.',
                icon: Icons.campaign_outlined,
              ),
            ],
          );
        }
        return PageBody(
          width: 800,
          children: [
            Text(
              'Be easier to find.\nRight where you work.',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Gap(),
            const Text(
              'Choose a service, an area and how long to promote your profile. Sponsored results still consider customer ratings, distance and profile quality.',
            ),
            const Gap(24),
            DropdownButtonFormField<int>(
              initialValue: category,
              decoration: const InputDecoration(
                labelText: 'Service to promote',
              ),
              items: [
                for (final c in widget.profile['categories'])
                  DropdownMenuItem(
                    value: c['id'] as int,
                    child: Text(c['name']),
                  ),
              ],
              onChanged: (v) => setState(() => category = v),
            ),
            const Gap(),
            DropdownButtonFormField<int>(
              initialValue: area,
              decoration: const InputDecoration(labelText: 'Promotion area'),
              items: [
                for (final a in widget.profile['areas'])
                  DropdownMenuItem(
                    value: a['id'] as int,
                    child: Text(a['name']),
                  ),
              ],
              onChanged: (v) => setState(() => area = v),
            ),
            const SectionTitle('Choose your duration'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final p in packages)
                  SizedBox(
                    width: 175,
                    child: Card(
                      color: package == p['id']
                          ? Theme.of(context).colorScheme.primaryContainer
                          : Theme.of(context).colorScheme.surface,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() => package = p['id']),
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p['name'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  if (package == p['id'])
                                    const Icon(
                                      Icons.check_circle,
                                      color: blue,
                                      size: 18,
                                    ),
                                ],
                              ),
                              const Gap(),
                              Text(
                                money(p['price']),
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const Gap(8),
                              Text(
                                '${p['days']} ${p['days'] == 1 ? 'day' : 'days'}',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Gap(24),
            Text(
              demo
                  ? 'Demo checkout is enabled. No money is charged; the promotion activates immediately for testing.'
                  : online
                  ? sandbox
                        ? 'Sandbox checkout is enabled for testing. No real money is charged.'
                        : 'Pay securely through SSLCommerz. Your promotion activates after payment verification.'
                  : 'Your purchase stays pending until payment is received and confirmed by the administrator.',
            ),
            const Gap(),
            ActionButton(
              label: demo
                  ? 'Activate demo promotion'
                  : 'Request promotion purchase',
              icon: Icons.campaign_outlined,
              action: () async {
                final selected = packages
                    .where((p) => p['id'] == package)
                    .firstOrNull;
                if (selected == null) {
                  showMessage(context, 'Choose a promotion package.');
                  return;
                }
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Confirm promotion'),
                    content: Text(
                      '${selected['name']} · ${selected['days']} days · ${money(selected['price'])}\n${demo ? 'Demo purchase — no charge.' : 'Activation begins after payment confirmation.'}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Go back'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Confirm'),
                      ),
                    ],
                  ),
                );
                if (confirm != true) return;
                final purchase = await widget.api.post('promotions/', {
                  'package': package,
                  'category': category,
                  'area': area,
                });
                reload();
                if (online && !demo) await openCheckout(purchase['id']);
                if (context.mounted) {
                  showMessage(
                    context,
                    demo
                        ? 'Demo promotion activated.'
                        : online
                        ? 'Return here after checkout and refresh payment status.'
                        : 'Purchase requested. Awaiting payment confirmation.',
                  );
                }
              },
            ),
            const Gap(24),
            const SectionTitle('Your promotions'),
            if ((data[1] as List).isEmpty)
              const Text('You haven’t purchased a promotion yet.'),
            for (final p in data[1])
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${p['package_name']} · ${p['category_name']}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Tag(
                            p['active'] == true
                                ? 'Active'
                                : p['status'] == 'paid'
                                ? 'Expired'
                                : p['status'],
                          ),
                        ],
                      ),
                      const Gap(8),
                      Text('${p['area_name']} · ${money(p['price_paid'])}'),
                      if (p['expires_at'] != null)
                        Text('Expires ${dateLabel(p['expires_at'])}'),
                      if (online && p['status'] == 'pending') ...[
                        const Gap(),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            ActionButton(
                              label: sandbox ? 'Open test checkout' : 'Pay now',
                              icon: Icons.payment_outlined,
                              action: () => openCheckout(p['id']),
                            ),
                            ActionButton(
                              label: 'Refresh payment status',
                              icon: Icons.refresh,
                              action: () async {
                                final payment = await widget.api.get(
                                  'promotions/${p['id']}/payment/',
                                );
                                reload();
                                if (context.mounted) {
                                  showMessage(
                                    context,
                                    payment['status'] == 'paid'
                                        ? 'Payment verified. Promotion activated.'
                                        : payment['status'] == 'review'
                                        ? 'Payment needs administrator review. Please do not pay again.'
                                        : 'Payment status: ${payment['status']}',
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
