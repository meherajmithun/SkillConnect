import 'dart:convert';

import 'package:flutter/material.dart';

import 'api.dart';

// Shared brand colors for customer, professional, and staff surfaces.
const night = Color(0xFF091B28);
const ocean = Color(0xFF14374D);
const ink = Color(0xFF132D3F);
const mist = Color(0xFFF3F8FA);
const ice = Color(0xFFF4FAFB);
const blue = Color(0xFF315FD4);
const sky = Color(0xFFACC9FF);
const teal = Color(0xFF087F78);
const aqua = Color(0xFF61D9CD);
const mint = Color(0xFFC0EEE4);
const coral = Color(0xFFB64B3C);
const amber = Color(0xFFB36A0B);
const darkCanvas = Color(0xFF0B1A26);
const darkSurface = Color(0xFF142B3B);
const darkMuted = Color(0xFFAFC4D0);

class PortfolioImage extends StatelessWidget {
  final String source;
  final double? width, height;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;
  const PortfolioImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.errorBuilder,
  });
  @override
  Widget build(BuildContext context) {
    if (source.startsWith('data:image/')) {
      return Image.memory(
        base64Decode(source.split(',').last),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: errorBuilder,
      );
    }
    return Image.network(
      source,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: errorBuilder,
    );
  }
}

class BrandIcon extends StatelessWidget {
  final double size;
  const BrandIcon({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .24),
    child: Image.asset(
      'assets/icon/skillconnect-icon-v3.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      semanticLabel: 'SkillConnect',
    ),
  );
}

ThemeData appTheme({Brightness brightness = Brightness.light}) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: blue, brightness: brightness)
      .copyWith(
        primary: dark ? sky : blue,
        onPrimary: dark ? night : Colors.white,
        primaryContainer: dark
            ? const Color(0xFF233F64)
            : const Color(0xFFE7EDFF),
        onPrimaryContainer: dark ? ice : blue,
        secondary: dark ? aqua : teal,
        onSecondary: dark ? night : Colors.white,
        secondaryContainer: dark
            ? const Color(0xFF164C49)
            : const Color(0xFFE1F5F0),
        onSecondaryContainer: dark ? mint : teal,
        surface: dark ? darkSurface : Colors.white,
        onSurface: dark ? ice : ink,
        onSurfaceVariant: dark ? darkMuted : const Color(0xFF5A7080),
        outline: dark ? const Color(0xFF547084) : const Color(0xFF8098A7),
        outlineVariant: dark
            ? const Color(0xFF345165)
            : const Color(0xFFD8E4EA),
        error: dark ? const Color(0xFFF6A08F) : coral,
      );
  final background = dark ? darkCanvas : mist;
  final outline = scheme.outline;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 38,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
        height: 1.15,
        letterSpacing: -1.5,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
        letterSpacing: -.8,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        letterSpacing: -.4,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        letterSpacing: -.2,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: scheme.onSurface, height: 1.5),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: scheme.onSurface,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: scheme.onSurfaceVariant,
        height: 1.4,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: scheme.onSurface,
      centerTitle: false,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: scheme.primary, width: 1.8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: outline),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: dark ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: .04),
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant, width: 1),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: outline),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      backgroundColor: scheme.surface,
      indicatorColor: scheme.primaryContainer,
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: dark ? ocean : night,
      contentTextStyle: const TextStyle(color: Colors.white),
    ),
  );
}

IconData serviceIcon(String? name) => switch (name) {
  'plumbing' => Icons.plumbing_rounded,
  'bolt' => Icons.bolt_rounded,
  'carpenter' => Icons.carpenter_rounded,
  'format_paint' => Icons.format_paint_rounded,
  'cleaning_services' => Icons.cleaning_services_rounded,
  'build' => Icons.build_rounded,
  'ac_unit' => Icons.ac_unit_rounded,
  'computer' => Icons.computer_rounded,
  'code' => Icons.code_rounded,
  'phone_android' => Icons.phone_android_rounded,
  'palette' => Icons.palette_rounded,
  _ => Icons.handyman_rounded,
};

String money(dynamic value) =>
    'BDT ${num.tryParse('$value')?.toStringAsFixed(2) ?? value}';
bool validBusinessLocation(num? latitude, num? longitude) =>
    latitude != null &&
    longitude != null &&
    latitude.isFinite &&
    longitude.isFinite &&
    latitude >= 20 &&
    latitude <= 27 &&
    longitude >= 87.5 &&
    longitude <= 93;
String dateLabel(dynamic value) {
  final d = DateTime.tryParse('$value')?.toLocal();
  if (d == null) return '—';
  return '${d.day}/${d.month}/${d.year} · ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

class PageBody extends StatelessWidget {
  final List<Widget> children;
  final double width;
  const PageBody({super.key, required this.children, this.width = 1000});
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 400
        ? 16.0
        : screenWidth < 800
        ? 20.0
        : 28.0;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

class Gap extends StatelessWidget {
  final double height;
  const Gap([this.height = 16, Key? key]) : super(key: key);
  @override
  Widget build(BuildContext context) => SizedBox(height: height);
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionTitle(this.title, {super.key, this.subtitle});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 4,
                height: 20,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const Gap(5),
            Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Text(
                subtitle!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Tag(this.text, {super.key, this.color = teal, this.icon});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final effectiveColor = dark
        ? switch (color) {
            ink => theme.colorScheme.onSurface,
            blue => theme.colorScheme.primary,
            teal => theme.colorScheme.secondary,
            coral => theme.colorScheme.error,
            amber => const Color(0xFFF5C36B),
            Colors.grey => darkMuted,
            _ => color,
          }
        : color == Colors.grey
        ? theme.colorScheme.onSurfaceVariant
        : color;
    final isStar = icon == Icons.star_rounded || icon == Icons.star;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: dark ? .14 : .09),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: effectiveColor.withValues(alpha: dark ? .30 : .20),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 14,
              color: isStar
                  ? (dark ? const Color(0xFFF5C36B) : amber)
                  : effectiveColor,
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: effectiveColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: -.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title, message;
  final IconData icon;
  const EmptyState(
    this.title,
    this.message, {
    super.key,
    this.icon = Icons.search_rounded,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: dark ? .24 : .12),
                    accent.withValues(alpha: 0),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: dark ? .35 : .18),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.primary,
                  size: 36,
                ),
              ),
            ),
            const Gap(16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LoadView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(T, VoidCallback) builder;
  const LoadView({super.key, required this.load, required this.builder});
  @override
  State<LoadView<T>> createState() => _LoadViewState<T>();
}

class _LoadViewState<T> extends State<LoadView<T>> {
  late Future<T> future;
  @override
  void initState() {
    super.initState();
    future = widget.load();
  }

  void reload() {
    if (mounted) setState(() => future = widget.load());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return PageBody(
          children: [
            EmptyState(
              'Could not load this page',
              '${snapshot.error}',
              icon: Icons.wifi_off_rounded,
            ),
            Center(
              child: FilledButton(
                onPressed: reload,
                child: const Text('Try again'),
              ),
            ),
          ],
        );
      }
      return widget.builder(snapshot.data as T, reload);
    },
  );
}

class ActionButton extends StatefulWidget {
  final String label;
  final Future<void> Function() action;
  final IconData? icon;
  const ActionButton({
    super.key,
    required this.label,
    required this.action,
    this.icon,
  });
  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool busy = false;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: busy
        ? null
        : () async {
            setState(() => busy = true);
            try {
              await widget.action();
            } catch (e) {
              if (context.mounted) showMessage(context, '$e');
            } finally {
              if (mounted) setState(() => busy = false);
            }
          },
    icon: busy
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(widget.icon ?? Icons.arrow_forward_rounded, size: 18),
    label: Text(busy ? 'Please wait…' : widget.label),
  );
}

class ProfessionalCard extends StatelessWidget {
  final Json profile;
  final VoidCallback onTap;
  final Widget? trailing;
  const ProfessionalCard({
    super.key,
    required this.profile,
    required this.onTap,
    this.trailing,
  });
  @override
  Widget build(BuildContext context) {
    final categories = profile['categories'] as List;
    final name = '${profile['business_name']}';
    final rating = (profile['rating'] as num?)?.toStringAsFixed(1) ?? 'New';
    final address = '${profile['business_address'] ?? ''}'.trim();
    final distance = profile['distance_km'] as num?;
    final locationLabel = address.isNotEmpty
        ? address
        : distance != null
        ? '${distance.toStringAsFixed(1)} km from the selected area'
        : (profile['areas'] as List).map((a) => a['name']).join(' · ');
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final primaryColor = theme.colorScheme.primary;

    final compact = MediaQuery.sizeOf(context).width < 420;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor.withValues(alpha: dark ? .24 : .12),
                          theme.colorScheme.secondary.withValues(
                            alpha: dark ? .18 : .08,
                          ),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: dark ? .35 : .18),
                        width: 1.2,
                      ),
                    ),
                    child: Icon(
                      serviceIcon(
                        categories.isEmpty ? null : categories.first['icon'],
                      ),
                      color: primaryColor,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          categories.map((c) => c['name']).join(' · '),
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!compact) ?trailing,
                ],
              ),
              if (compact && trailing != null) ...[
                const Gap(10),
                Align(alignment: Alignment.centerLeft, child: trailing!),
              ],
              if ('${profile['bio'] ?? ''}'.trim().isNotEmpty) ...[
                const Gap(14),
                Text(
                  '${profile['bio']}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(height: 1.45),
                ),
              ],
              const Gap(14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tag(
                    '$rating (${profile['review_count']})',
                    color: ink,
                    icon: Icons.star_rounded,
                  ),
                  if (profile['verified'] == true)
                    const Tag('Verified', icon: Icons.verified_rounded),
                  if (profile['promoted'] == true)
                    const Tag('Sponsored', color: blue),
                  Tag(
                    profile['available'] == true ? 'Available' : 'Unavailable',
                    color: profile['available'] == true ? teal : Colors.grey,
                  ),
                ],
              ),
              const Gap(14),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: compact
                              ? (MediaQuery.sizeOf(context).width - 160).clamp(
                                  80,
                                  210,
                                )
                              : 360,
                        ),
                        child: Text(
                          locationLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: dark ? .16 : .08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: dark ? .28 : .16),
                      ),
                    ),
                    child: Text(
                      'From ${money(profile['starting_price'])}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
