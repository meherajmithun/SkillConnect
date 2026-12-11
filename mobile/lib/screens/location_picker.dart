import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui.dart';

class BusinessLocationPicker extends StatefulWidget {
  final LatLng initialCenter;
  final LatLng? initialPin;
  final bool offline;

  const BusinessLocationPicker({
    super.key,
    required this.initialCenter,
    this.initialPin,
    this.offline = false,
  });

  @override
  State<BusinessLocationPicker> createState() => _BusinessLocationPickerState();
}

class _BusinessLocationPickerState extends State<BusinessLocationPicker> {
  LatLng? pin;

  @override
  void initState() {
    super.initState();
    pin = widget.initialPin;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pin your business location')),
    body: Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: pin ?? widget.initialCenter,
            initialZoom: 14,
            minZoom: 6,
            maxZoom: 19,
            onTap: (_, point) {
              if (!validBusinessLocation(point.latitude, point.longitude)) {
                showMessage(context, 'Choose a location in Bangladesh.');
                return;
              }
              setState(() => pin = point);
            },
          ),
          children: [
            if (widget.offline)
              ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: const SizedBox.expand(),
              )
            else
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.skillconnect.mobile',
              ),
            if (pin != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: pin!,
                    width: 52,
                    height: 52,
                    child: const Icon(
                      Icons.location_pin,
                      color: blue,
                      size: 48,
                    ),
                  ),
                ],
              ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  widget.offline
                      ? 'Demo map (offline)'
                      : 'OpenStreetMap contributors',
                  onTap: widget.offline
                      ? null
                      : () => launchUrl(
                          Uri.parse('https://www.openstreetmap.org/copyright'),
                        ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 48,
          child: SafeArea(
            top: false,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      pin == null
                          ? 'Choose a spot on the map'
                          : 'Business pin ready',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Gap(6),
                    Text(
                      pin == null
                          ? 'Tap your office or business location. Customers will see this pin on your public profile.'
                          : '${pin!.latitude.toStringAsFixed(5)}, ${pin!.longitude.toStringAsFixed(5)}',
                    ),
                    const Gap(14),
                    FilledButton.icon(
                      onPressed: pin == null
                          ? null
                          : () => Navigator.pop(context, pin),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Use this location'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
