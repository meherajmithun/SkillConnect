import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api.dart';
import '../ui.dart';
import 'account.dart';
import 'activity.dart';

class DiscoverScreen extends StatefulWidget {
  final Api api;
  const DiscoverScreen({super.key, required this.api});
  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  late Future<List<List<Json>>> catalogs;
  Future<Json>? results;
  final search = TextEditingController();
  Timer? searchDebounce;
  int? category, area;
  String sort = 'recommended';
  double rating = 0;
  double? distance;
  bool available = false;
  bool map = false;
  bool showAdvanced = false;
  bool showAllServices = false;
  List<Json> areas = [];
  final Map<int, Json> compare = {};
  int page = 1;
  @override
  void initState() {
    super.initState();
    catalogs = Future.wait([
      widget.api.list('categories/'),
      widget.api.list('areas/'),
    ]);
    find();
  }

  @override
  void dispose() {
    searchDebounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void find({int newPage = 1}) {
    page = newPage;
    final selectedArea = areas.where((a) => a['id'] == area).firstOrNull;
    final areaHasLocation = validBusinessLocation(
      selectedArea?['latitude'] as num?,
      selectedArea?['longitude'] as num?,
    );
    results = widget.api
        .get(
          'professionals/',
          query: {
            'page': page,
            'sort': sort,
            'min_rating': rating,
            if (category != null) 'category': category,
            if (area != null) 'area': area,
            if (available) 'available': true,
            if (search.text.trim().isNotEmpty) 'q': search.text.trim(),
            if (areaHasLocation) ...{
              'lat': selectedArea!['latitude'],
              'lng': selectedArea['longitude'],
            },
            if (distance != null && areaHasLocation) 'max_distance': distance,
          },
        )
        .then((value) => Map<String, dynamic>.from(value));
    // The catalog may still be loading when this request fails.
    results!.ignore();
  }

  void refresh() => setState(() => find());
  void clearFilters() {
    searchDebounce?.cancel();
    search.clear();
    setState(() {
      category = null;
      area = null;
      sort = 'recommended';
      rating = 0;
      distance = null;
      available = false;
      find();
    });
  }

  void reconnect() => setState(() {
    catalogs = Future.wait([
      widget.api.list('categories/'),
      widget.api.list('areas/'),
    ]);
    find();
  });
  void open(Json pro) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ProfileScreen(api: widget.api, id: pro['id']),
    ),
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<List<List<Json>>>(
    future: catalogs,
    builder: (context, snapshot) {
      final connected = snapshot.hasData && !snapshot.hasError;
      final categories = snapshot.data?[0] ?? <Json>[];
      areas = snapshot.data?[1] ?? <Json>[];
      final selectedArea = areas.where((a) => a['id'] == area).firstOrNull;
      final areaHasLocation = validBusinessLocation(
        selectedArea?['latitude'] as num?,
        selectedArea?['longitude'] as num?,
      );
      final advancedCount = [
        rating > 0,
        distance != null,
        sort != 'recommended',
      ].where((enabled) => enabled).length;
      return PageBody(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [night, ocean, Color(0xFF1D4961)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: night.withValues(alpha: .24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Tag('LOCAL PEOPLE. SKILLED HANDS.', color: aqua),
                        const Gap(18),
                        Text(
                          'A little help.\nRight around here.',
                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Colors.white,
                                fontSize: constraints.maxWidth < 450 ? 32 : 44,
                              ),
                        ),
                        const Gap(14),
                        const Text(
                          'From a leaking tap to your next website.\nFind the person who knows how.',
                          style: TextStyle(
                            color: Color(0xFFC9D9EB),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (constraints.maxWidth > 600)
                    SizedBox(
                      width: 250,
                      child: Column(
                        children: [
                          _ConnectionTile(
                            icon: Icons.bolt_rounded,
                            label: 'Fix it',
                            color: const Color(0xFFF5C36B),
                          ),
                          const Icon(Icons.more_vert, color: Color(0xFF6885A5)),
                          _ConnectionTile(
                            icon: Icons.handshake_outlined,
                            label: 'Connect locally',
                            color: aqua,
                          ),
                          const Icon(Icons.more_vert, color: Color(0xFF6885A5)),
                          _ConnectionTile(
                            icon: Icons.code_rounded,
                            label: 'Build it',
                            color: mint,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Gap(16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (icon, title, desc, color) in [
                  (
                    Icons.verified_user_outlined,
                    'Verified Experts',
                    'Screened local pros',
                    blue,
                  ),
                  (
                    Icons.receipt_long_outlined,
                    'Upfront Pricing',
                    'Transparent estimates',
                    teal,
                  ),
                  (
                    Icons.chat_bubble_outline_rounded,
                    'Direct Chat',
                    'Message securely',
                    amber,
                  ),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _FeatureBadge(
                      icon: icon,
                      title: title,
                      subtitle: desc,
                      accentColor: color,
                    ),
                  ),
              ],
            ),
          ),
          if (!connected) ...[
            const Gap(16),
            if (snapshot.hasError)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Could not connect',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const Gap(8),
                      const Text(
                        'Check your internet connection, then try again to load services and professionals.',
                      ),
                      const Gap(8),
                      TextButton.icon(
                        onPressed: reconnect,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                      if (Api.demoAvailable)
                        TextButton.icon(
                          onPressed: widget.api.startDemo,
                          icon: const Icon(Icons.touch_app_outlined),
                          label: const Text('Explore offline demo'),
                        ),
                    ],
                  ),
                ),
              )
            else ...[
              const LinearProgressIndicator(),
              const Gap(8),
              const Text('Connecting to load services and professionals…'),
            ],
          ],
          const Gap(24),
          const SectionTitle(
            'Find a service',
            subtitle: 'Search by service or company, then refine the results.',
          ),
          TextField(
            controller: search,
            enabled: connected,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'AC repair, cleaning, company name',
              labelText: 'Search services',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        searchDebounce?.cancel();
                        search.clear();
                        refresh();
                      },
                    ),
            ),
            onChanged: (_) {
              setState(() {});
              searchDebounce?.cancel();
              searchDebounce = Timer(
                const Duration(milliseconds: 350),
                refresh,
              );
            },
            onSubmitted: (_) {
              searchDebounce?.cancel();
              refresh();
            },
          ),
          const Gap(14),
          DropdownButtonFormField<int>(
            key: ValueKey(area),
            initialValue: areas.any((item) => item['id'] == area) ? area : null,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Service area',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            items: [
              const DropdownMenuItem<int>(
                value: null,
                child: Text('All areas'),
              ),
              for (final item in areas)
                DropdownMenuItem(
                  value: item['id'] as int,
                  child: Text(item['name']),
                ),
            ],
            onChanged: !connected
                ? null
                : (value) {
                    area = value;
                    final chosen = areas
                        .where((item) => item['id'] == value)
                        .firstOrNull;
                    if (!validBusinessLocation(
                      chosen?['latitude'] as num?,
                      chosen?['longitude'] as num?,
                    )) {
                      distance = null;
                      if (sort == 'distance') sort = 'recommended';
                    }
                    refresh();
                  },
          ),
          const Gap(14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All services'),
                selected: category == null,
                onSelected: !connected
                    ? null
                    : (_) {
                        category = null;
                        refresh();
                      },
              ),
              for (final c
                  in showAllServices
                      ? categories
                      : [
                          ...categories.take(4),
                          ...categories
                              .skip(4)
                              .where((c) => c['id'] == category),
                        ])
                ChoiceChip(
                  avatar: Icon(serviceIcon(c['icon']), size: 18),
                  label: Text(c['name']),
                  selected: category == c['id'],
                  onSelected: connected
                      ? (_) {
                          category = category == c['id'] ? null : c['id'];
                          refresh();
                        }
                      : null,
                ),
              if (categories.length > 4)
                TextButton.icon(
                  onPressed: () =>
                      setState(() => showAllServices = !showAllServices),
                  icon: Icon(
                    showAllServices
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    showAllServices
                        ? 'Fewer services'
                        : 'All ${categories.length} services',
                  ),
                ),
            ],
          ),
          const Gap(14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilterChip(
                avatar: const Icon(Icons.bolt_rounded, size: 18),
                label: const Text('Available now'),
                selected: available,
                onSelected: !connected
                    ? null
                    : (value) {
                        available = value;
                        refresh();
                      },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.tune_rounded),
                label: Text(
                  showAdvanced
                      ? 'Hide filters'
                      : advancedCount == 0
                      ? 'More filters'
                      : 'More filters ($advancedCount)',
                ),
                onPressed: () => setState(() => showAdvanced = !showAdvanced),
              ),
              OutlinedButton.icon(
                icon: Icon(map ? Icons.view_list_outlined : Icons.map_outlined),
                label: Text(map ? 'List view' : 'Map view'),
                onPressed: !connected ? null : () => setState(() => map = !map),
              ),
              if (search.text.isNotEmpty ||
                  category != null ||
                  area != null ||
                  rating > 0 ||
                  distance != null ||
                  sort != 'recommended' ||
                  available)
                TextButton(
                  onPressed: clearFilters,
                  child: const Text('Clear filters'),
                ),
            ],
          ),
          if (showAdvanced) ...[
            const Gap(12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) => Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SizedBox(
                            width: constraints.maxWidth < 560
                                ? constraints.maxWidth
                                : 175,
                            child: DropdownButtonFormField<String>(
                              key: ValueKey(sort),
                              isExpanded: true,
                              initialValue: sort,
                              decoration: const InputDecoration(
                                labelText: 'Sort by',
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'recommended',
                                  child: Text('Recommended'),
                                ),
                                DropdownMenuItem(
                                  value: 'rating',
                                  child: Text('Highest rated'),
                                ),
                                DropdownMenuItem(
                                  value: 'distance',
                                  enabled: areaHasLocation,
                                  child: Text('Nearest'),
                                ),
                              ],
                              onChanged: !connected
                                  ? null
                                  : (v) {
                                      sort = v!;
                                      refresh();
                                    },
                            ),
                          ),
                          SizedBox(
                            width: constraints.maxWidth < 560
                                ? constraints.maxWidth
                                : 140,
                            child: DropdownButtonFormField<double>(
                              key: ValueKey(rating),
                              isExpanded: true,
                              initialValue: rating,
                              decoration: const InputDecoration(
                                labelText: 'Rating',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 0,
                                  child: Text('Any rating'),
                                ),
                                DropdownMenuItem(
                                  value: 4,
                                  child: Text('4+ stars'),
                                ),
                                DropdownMenuItem(
                                  value: 4.5,
                                  child: Text('4.5+ stars'),
                                ),
                              ],
                              onChanged: !connected
                                  ? null
                                  : (v) {
                                      rating = v!;
                                      refresh();
                                    },
                            ),
                          ),
                          SizedBox(
                            width: constraints.maxWidth < 560
                                ? constraints.maxWidth
                                : 160,
                            child: DropdownButtonFormField<double>(
                              isExpanded: true,
                              key: ValueKey(distance),
                              initialValue: distance,
                              decoration: const InputDecoration(
                                labelText: 'Distance',
                              ),
                              items: const [
                                DropdownMenuItem<double>(
                                  value: null,
                                  child: Text('Any distance'),
                                ),
                                DropdownMenuItem(
                                  value: 5,
                                  child: Text('Within 5 km'),
                                ),
                                DropdownMenuItem(
                                  value: 10,
                                  child: Text('Within 10 km'),
                                ),
                                DropdownMenuItem(
                                  value: 20,
                                  child: Text('Within 20 km'),
                                ),
                              ],
                              onChanged: !connected || !areaHasLocation
                                  ? null
                                  : (v) {
                                      distance = v;
                                      refresh();
                                    },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (areaHasLocation)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Distances are straight-line estimates from the selected area’s centre.',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          if (area != null && !areaHasLocation)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'This area needs a map center. You can still browse companies by area.',
              ),
            ),
          if (compare.isNotEmpty) ...[
            const Gap(),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: blue.withValues(alpha: .07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text('${compare.length} of 3 profiles selected'),
                  TextButton(
                    onPressed: () => setState(compare.clear),
                    child: const Text('Clear'),
                  ),
                  FilledButton(
                    onPressed: compare.length < 2
                        ? null
                        : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CompareScreen(
                                profiles: compare.values.toList(),
                                api: widget.api,
                              ),
                            ),
                          ),
                    child: const Text('Compare'),
                  ),
                ],
              ),
            ),
          ],
          const Gap(24),
          if (connected)
            FutureBuilder<Json>(
              future: results,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return Column(
                    children: [
                      EmptyState(
                        'Search could not finish',
                        '${snapshot.error}',
                      ),
                      TextButton(
                        onPressed: refresh,
                        child: const Text('Try again'),
                      ),
                    ],
                  );
                }
                final rows = (snapshot.data!['results'] as List).cast<Json>();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      '${snapshot.data!['count']} ${snapshot.data!['count'] == 1 ? 'company' : 'companies'} found',
                      subtitle:
                          'Compare services, experience and customer reviews.',
                    ),
                    if (rows.isEmpty)
                      const EmptyState(
                        'No matches yet',
                        'Try another service or area, or broaden your filters.',
                      ),
                    if (map && rows.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.map_outlined,
                              color: teal,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                areaHasLocation
                                    ? 'Companies near ${selectedArea!['name']}'
                                    : 'Company locations',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 390,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: ProfessionalMap(
                            profiles: rows,
                            onTap: open,
                            offline: widget.api.demoMode,
                            areaCenter: areaHasLocation
                                ? LatLng(
                                    (selectedArea!['latitude'] as num)
                                        .toDouble(),
                                    (selectedArea['longitude'] as num)
                                        .toDouble(),
                                  )
                                : null,
                            areaName: areaHasLocation
                                ? '${selectedArea!['name']}'
                                : null,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          areaHasLocation
                              ? 'Teal marks the ${selectedArea!['name']} area centre. Dotted lines show direct distance, not travel routes. Tap a company pin to view its profile.'
                              : 'Tap a company pin to view its profile. Select a service area to see direct distances.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                      const Gap(),
                    ],
                    LayoutBuilder(
                      builder: (context, c) => Wrap(
                        spacing: 16,
                        children: [
                          for (final pro in rows)
                            SizedBox(
                              width: c.maxWidth > 700
                                  ? (c.maxWidth - 16) / 2
                                  : c.maxWidth,
                              child: ProfessionalCard(
                                profile: pro,
                                onTap: () => open(pro),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Checkbox(
                                      value: compare.containsKey(pro['id']),
                                      semanticLabel:
                                          'Compare ${pro['business_name']}',
                                      onChanged: (v) => setState(() {
                                        if (v == false) {
                                          compare.remove(pro['id']);
                                        } else if (compare.length < 3) {
                                          compare[pro['id']] = pro;
                                        } else {
                                          showMessage(
                                            context,
                                            'Compare up to three companies at a time.',
                                          );
                                        }
                                      }),
                                    ),
                                    const Text('Compare'),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (snapshot.data!['previous'] != null ||
                        snapshot.data!['next'] != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextButton(
                            onPressed: snapshot.data!['previous'] == null
                                ? null
                                : () => setState(() => find(newPage: page - 1)),
                            child: const Text('Previous'),
                          ),
                          Text('Page $page'),
                          TextButton(
                            onPressed: snapshot.data!['next'] == null
                                ? null
                                : () => setState(() => find(newPage: page + 1)),
                            child: const Text('Next'),
                          ),
                        ],
                      ),
                  ],
                );
              },
            ),
        ],
      );
    },
  );
}

class _FeatureBadge extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  const _FeatureBadge({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = dark
        ? switch (accentColor) {
            blue => sky,
            teal => aqua,
            amber => const Color(0xFFF5C36B),
            _ => accentColor,
          }
        : accentColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: dark ? .16 : .1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _ConnectionTile({
    required this.icon,
    required this.label,
    required this.color,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: .35), width: 1.2),
    ),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .18),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ],
    ),
  );
}

class ProfessionalMap extends StatelessWidget {
  final List<Json> profiles;
  final void Function(Json) onTap;
  final bool offline;
  final LatLng? areaCenter;
  final String? areaName;
  const ProfessionalMap({
    super.key,
    required this.profiles,
    required this.onTap,
    this.offline = false,
    this.areaCenter,
    this.areaName,
  });
  @override
  Widget build(BuildContext context) {
    final located = profiles
        .where(
          (p) =>
              p['location_valid'] != false &&
              validBusinessLocation(
                p['latitude'] as num?,
                p['longitude'] as num?,
              ),
        )
        .toList();
    if (located.isEmpty) {
      return const EmptyState(
        'No locations to display',
        'These professionals have not added a map location.',
      );
    }
    final pins = [
      for (final p in located)
        LatLng(
          (p['latitude'] as num).toDouble(),
          (p['longitude'] as num).toDouble(),
        ),
    ];
    final cameraPoints = [?areaCenter, ...pins];
    return FlutterMap(
      key: ValueKey(
        cameraPoints
            .map((point) => '${point.latitude},${point.longitude}')
            .join('|'),
      ),
      options: MapOptions(
        initialCenter: areaCenter ?? pins.first,
        initialZoom: 13,
        initialCameraFit: cameraPoints.length > 1
            ? CameraFit.coordinates(
                coordinates: cameraPoints,
                padding: const EdgeInsets.fromLTRB(56, 90, 56, 90),
                maxZoom: 14,
              )
            : null,
      ),
      children: [
        if (offline)
          GridPaper(
            color: blue.withValues(alpha: .12),
            interval: 80,
            divisions: 1,
            subdivisions: 1,
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: const SizedBox.expand(),
            ),
          ),
        if (!offline)
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.skillconnect.mobile',
          ),
        if (areaCenter != null)
          PolylineLayer(
            polylines: [
              for (final pin in pins)
                Polyline(
                  points: [areaCenter!, pin],
                  strokeWidth: 3,
                  color: blue.withValues(alpha: .75),
                  pattern: const StrokePattern.dotted(),
                ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (areaCenter != null)
              Marker(
                point: areaCenter!,
                width: 108,
                height: 90,
                child: Tooltip(
                  message: '${areaName ?? 'Selected'} area centre',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: teal,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x55091B28), blurRadius: 8),
                          ],
                        ),
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.white,
                          size: 23,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const _MapPinLabel('Area centre', color: teal),
                    ],
                  ),
                ),
              ),
            for (var index = 0; index < located.length; index++)
              Marker(
                point: pins[index],
                width: 104,
                height: 82,
                child: Tooltip(
                  message:
                      '${located[index]['business_name'] ?? 'Company'}${located[index]['distance_km'] is num ? ', ${(located[index]['distance_km'] as num).toStringAsFixed(1)} km from ${areaName ?? 'the selected area'} centre' : ''}',
                  child: Semantics(
                    label:
                        'View ${located[index]['business_name'] ?? 'company'} profile on map',
                    button: true,
                    child: InkWell(
                      onTap: () => onTap(located[index]),
                      borderRadius: BorderRadius.circular(18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x55091B28),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.storefront_outlined,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                          const SizedBox(height: 3),
                          if (areaCenter != null &&
                              located[index]['distance_km'] is num)
                            _MapPinLabel(
                              '${(located[index]['distance_km'] as num).toStringAsFixed(1)} km',
                              color: night,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution(
              offline
                  ? 'Demo locations (offline)'
                  : 'OpenStreetMap contributors',
              onTap: offline
                  ? null
                  : () => launchUrl(
                      Uri.parse('https://www.openstreetmap.org/copyright'),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapPinLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _MapPinLabel(this.label, {required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.white, width: 1.5),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class ProfileScreen extends StatelessWidget {
  final Api api;
  final int id;
  const ProfileScreen({super.key, required this.api, required this.id});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Professional profile')),
    body: LoadView<List<dynamic>>(
      load: () => Future.wait([
        api.get('professionals/$id/'),
        api.list('professionals/$id/reviews/'),
      ]),
      builder: (data, reload) {
        final p = data[0] as Json;
        final categories = p['categories'] as List;
        final address = '${p['business_address'] ?? ''}'.trim();
        final hasLocation =
            p['location_valid'] != false &&
            validBusinessLocation(
              p['latitude'] as num?,
              p['longitude'] as num?,
            );
        return PageBody(
          width: 800,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [night, ocean, Color(0xFF1D4961)],
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: night.withValues(alpha: .24),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: aqua.withValues(alpha: .3)),
                    ),
                    child: Icon(
                      serviceIcon(
                        categories.isEmpty ? null : categories.first['icon'],
                      ),
                      size: 38,
                      color: aqua,
                    ),
                  ),
                  const Gap(16),
                  Text(
                    p['business_name'],
                    style: Theme.of(context).textTheme.headlineMedium!
                        .copyWith(color: Colors.white),
                  ),
                  const Gap(8),
                  Text(
                    '${p['name']} · ${p['experience_years']} years of experience',
                    style: const TextStyle(
                      color: Color(0xFFC9D9EB),
                      fontSize: 15,
                    ),
                  ),
                  const Gap(14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (p['verified'] == true)
                        const Tag(
                          'Verified professional',
                          color: mint,
                          icon: Icons.verified,
                        ),
                      Tag(
                        p['available'] == true
                            ? 'Available for requests'
                            : 'Currently unavailable',
                        color: aqua,
                      ),
                      if ((p['completed_jobs'] as num?) != null)
                        Tag(
                          '${p['completed_jobs']} completed jobs',
                          color: mint,
                          icon: Icons.task_alt_rounded,
                        ),
                      Tag(
                        '${p['review_count']} customer reviews',
                        color: mint,
                        icon: Icons.star_outline_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Gap(24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton.icon(
                  onPressed: p['available'] == true
                      ? () async {
                          if (await requireLogin(context, api) &&
                              context.mounted) {
                            if (api.isProfessional) {
                              showMessage(
                                context,
                                'Use a customer account to book a service.',
                              );
                              return;
                            }
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ServiceRequestScreen(
                                  api: api,
                                  profile: p,
                                  isQuote: false,
                                ),
                              ),
                            );
                            reload();
                          }
                        }
                      : null,
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Book service'),
                ),
                OutlinedButton.icon(
                  onPressed: p['available'] == true
                      ? () async {
                          if (await requireLogin(context, api) &&
                              context.mounted) {
                            if (api.isProfessional) {
                              showMessage(
                                context,
                                'Use a customer account to request a quote.',
                              );
                              return;
                            }
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ServiceRequestScreen(
                                  api: api,
                                  profile: p,
                                  isQuote: true,
                                ),
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.request_quote_outlined),
                  label: const Text('Request quote'),
                ),
                OutlinedButton.icon(
                  onPressed: '${p['phone']}'.isEmpty
                      ? null
                      : () async {
                          if (api.demoMode) {
                            showMessage(
                              context,
                              'Demo contact for ${p['business_name']}. No phone call is placed.',
                            );
                            return;
                          }
                          final phone = Uri(scheme: 'tel', path: p['phone']);
                          if (!await launchUrl(phone) && context.mounted) {
                            showMessage(context, 'Call ${p['phone']}');
                          }
                        },
                  icon: const Icon(Icons.call_outlined),
                  label: const Text('Call'),
                ),
              ],
            ),
            const Gap(24),
            const SectionTitle('About this business'),
            Text(p['bio']),
            const SectionTitle(
              'Services and starting prices',
              subtitle: 'Choose a service to request a booking or quote.',
            ),
            for (final service in categories)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(serviceIcon(service['icon']), color: teal),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              service['name'],
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const Gap(8),
                      Text(
                        'From ${money(service['starting_price'] ?? p['starting_price'])}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if ('${service['description'] ?? ''}'
                          .trim()
                          .isNotEmpty) ...[
                        const Gap(8),
                        Text(service['description']),
                      ],
                      if (service['duration_minutes'] != null) ...[
                        const Gap(6),
                        Text(
                          'Typical appointment: ${service['duration_minutes']} minutes',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            const Text(
              'The final price depends on the work. Request a quote for an estimate.',
            ),
            const SectionTitle('Skills & service areas'),
            Text('${p['skills']}'),
            const Gap(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in p['areas'])
                  Tag(a['name'], color: blue, icon: Icons.location_on_outlined),
              ],
            ),
            const SectionTitle('Previous work'),
            if ((p['portfolio'] as List).isEmpty)
              const Text(
                'This professional has not added portfolio projects yet.',
              ),
            for (final work in p['portfolio'])
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (work['image'] != null && work['image'] != '') ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: PortfolioImage(
                            work['image'],
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox(
                              height: 100,
                              child: Center(
                                child: Icon(Icons.broken_image_outlined),
                              ),
                            ),
                          ),
                        ),
                        const Gap(),
                      ],
                      Text(
                        work['title'],
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      if (work['category_id'] != null) ...[
                        const Gap(4),
                        Text(
                          categories
                                  .where(
                                    (item) => item['id'] == work['category_id'],
                                  )
                                  .firstOrNull?['name'] ??
                              'Company project',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                      const Gap(6),
                      Text(work['description']),
                    ],
                  ),
                ),
              ),
            const SectionTitle('Business location'),
            if (address.isNotEmpty) ...[Text(address), const Gap(10)],
            if (hasLocation) ...[
              SizedBox(
                height: 250,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ProfessionalMap(
                    profiles: [p],
                    onTap: (_) {},
                    offline: api.demoMode,
                  ),
                ),
              ),
              if (!api.demoMode) ...[
                const Gap(10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.directions_outlined),
                  label: const Text('Open location in maps'),
                  onPressed: () {
                    final latitude = p['latitude'];
                    final longitude = p['longitude'];
                    launchUrl(
                      Uri.parse(
                        'https://www.openstreetmap.org/?mlat=$latitude&mlon=$longitude#map=16/$latitude/$longitude',
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
              ],
            ] else
              Text(
                'The company has not confirmed a map pin yet. Service areas: ${(p['areas'] as List).map((a) => a['name']).join(', ')}.',
              ),
            SectionTitle(
              'Customer reviews',
              subtitle:
                  '${(p['rating'] as num?)?.toStringAsFixed(1) ?? 'No rating yet'} · ${p['review_count']} reviews',
            ),
            if ((data[1] as List).isEmpty)
              const Text('No customer reviews yet.'),
            for (final r in data[1])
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
                              r['customer_name'],
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Tag('${r['rating']}/5', icon: Icons.star, color: ink),
                        ],
                      ),
                      const Gap(10),
                      Text(r['comment']),
                    ],
                  ),
                ),
              ),
            const Gap(20),
            TextButton.icon(
              onPressed: () async {
                if (await requireLogin(context, api) && context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReportScreen(api: api, profile: p),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.flag_outlined),
              label: const Text('Report this professional'),
            ),
          ],
        );
      },
    ),
  );
}

class CompareScreen extends StatelessWidget {
  final List<Json> profiles;
  final Api api;
  const CompareScreen({super.key, required this.profiles, required this.api});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Compare professionals')),
    body: PageBody(
      children: [
        const SectionTitle('Choose who fits your job'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: [
              const DataColumn(label: Text('Details')),
              for (final p in profiles)
                DataColumn(
                  label: SizedBox(
                    width: 180,
                    child: Text(p['business_name'], maxLines: 2),
                  ),
                ),
            ],
            rows: [
              for (final field in [
                'Service',
                'Starting price',
                'Experience',
                'Rating',
                'Distance',
                'Verified',
                'Available',
                'Areas',
              ])
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        field,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (final p in profiles)
                      DataCell(
                        SizedBox(
                          width: 180,
                          child: Text(switch (field) {
                            'Service' =>
                              (p['categories'] as List)
                                  .map((c) => c['name'])
                                  .join(', '),
                            'Starting price' => money(p['starting_price']),
                            'Experience' => '${p['experience_years']} years',
                            'Rating' =>
                              '${(p['rating'] as num?)?.toStringAsFixed(1) ?? 'New'} (${p['review_count']} reviews)',
                            'Distance' =>
                              p['distance_km'] == null
                                  ? 'Not available'
                                  : '${p['distance_km']} km',
                            'Verified' =>
                              p['verified'] == true ? 'Yes' : 'Not yet',
                            'Available' =>
                              p['available'] == true ? 'Yes' : 'No',
                            _ =>
                              (p['areas'] as List)
                                  .map((a) => a['name'])
                                  .join(', '),
                          }),
                        ),
                      ),
                  ],
                ),
              DataRow(
                cells: [
                  const DataCell(Text('View work')),
                  for (final p in profiles)
                    DataCell(
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProfileScreen(api: api, id: p['id']),
                          ),
                        ),
                        child: const Text('Open profile'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ReportScreen extends StatefulWidget {
  final Api api;
  final Json profile;
  const ReportScreen({super.key, required this.api, required this.profile});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final reason = TextEditingController();
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Report a concern')),
    body: PageBody(
      width: 600,
      children: [
        SectionTitle(
          widget.profile['business_name'],
          subtitle: 'Explain the concern so our team can investigate.',
        ),
        Form(
          key: form,
          child: TextFormField(
            controller: reason,
            maxLines: 5,
            maxLength: 2000,
            decoration: const InputDecoration(labelText: 'What happened?'),
            validator: requiredText,
          ),
        ),
        const Gap(),
        ActionButton(
          label: 'Send report',
          icon: Icons.flag_outlined,
          action: () async {
            if (!form.currentState!.validate()) return;
            await widget.api.post('reports/', {
              'professional': widget.profile['id'],
              'reason': reason.text.trim(),
            });
            if (context.mounted) {
              showMessage(context, 'Report sent for review.');
              Navigator.pop(context);
            }
          },
        ),
      ],
    ),
  );
}
