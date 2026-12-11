import 'package:flutter/material.dart';

import '../api.dart';
import '../ui.dart';

class ServiceDetailsScreen extends StatefulWidget {
  final Api api;
  final Json profile;
  const ServiceDetailsScreen({
    super.key,
    required this.api,
    required this.profile,
  });

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  final form = GlobalKey<FormState>();
  final prices = <int, TextEditingController>{};
  final descriptions = <int, TextEditingController>{};
  final durations = <int, int>{};

  @override
  void initState() {
    super.initState();
    for (final item in widget.profile['categories'] as List) {
      final service = Map<String, dynamic>.from(item);
      final id = service['id'] as int;
      prices[id] = TextEditingController(
        text:
            '${service['starting_price'] ?? widget.profile['starting_price']}',
      );
      descriptions[id] = TextEditingController(
        text: '${service['description'] ?? ''}',
      );
      durations[id] = (service['duration_minutes'] as num?)?.toInt() ?? 60;
    }
  }

  @override
  void dispose() {
    for (final controller in [...prices.values, ...descriptions.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.profile['categories'] as List;
    return Scaffold(
      appBar: AppBar(title: const Text('Your services')),
      body: PageBody(
        width: 760,
        children: [
          Text(
            'Give each service its own details.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const Gap(8),
          const Text(
            'Customers see these prices and descriptions when they compare your company’s services.',
          ),
          const Gap(22),
          if (services.isEmpty)
            const EmptyState(
              'Choose services first',
              'Open Edit business profile and select the work your company offers.',
              icon: Icons.handyman_outlined,
            )
          else
            Form(
              key: form,
              child: Column(
                children: [
                  for (final item in services) ...[
                    _serviceCard(context, Map<String, dynamic>.from(item)),
                    const Gap(12),
                  ],
                  const Gap(12),
                  ActionButton(
                    label: 'Save service details',
                    icon: Icons.check,
                    action: () async {
                      if (!form.currentState!.validate()) return;
                      final values = [
                        for (final item in services)
                          {
                            'category_id': item['id'],
                            'starting_price': prices[item['id']]!.text.trim(),
                            'description': descriptions[item['id']]!.text
                                .trim(),
                            'duration_minutes': durations[item['id']],
                          },
                      ];
                      final result = await widget.api.patch('profile/', {
                        'services': values,
                      });
                      final returned = result['categories'] as List;
                      if (returned.isNotEmpty &&
                          returned.first['duration_minutes'] == null) {
                        throw ApiException(
                          'The server needs the service details update before it can save these fields.',
                        );
                      }
                      if (context.mounted) {
                        showMessage(context, 'Service details saved.');
                        Navigator.pop(context, true);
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

  Widget _serviceCard(BuildContext context, Json service) {
    final id = service['id'] as int;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(serviceIcon(service['icon']), color: teal),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    service['name'],
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const Gap(18),
            TextFormField(
              controller: prices[id],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Starting price (BDT)',
              ),
              validator: (value) {
                final price = num.tryParse(value ?? '');
                return price != null && price.isFinite && price >= 0
                    ? null
                    : 'Enter a valid price.';
              },
            ),
            const Gap(12),
            DropdownButtonFormField<int>(
              initialValue: durations[id],
              decoration: const InputDecoration(
                labelText: 'Typical appointment',
              ),
              items: [
                for (final minutes in [30, 60, 90, 120, 180, 240, 480])
                  DropdownMenuItem(
                    value: minutes,
                    child: Text('$minutes minutes'),
                  ),
              ],
              onChanged: (value) => setState(() => durations[id] = value!),
            ),
            const Gap(12),
            TextFormField(
              controller: descriptions[id],
              maxLength: 500,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'What is included?',
                hintText: 'Describe the work and what customers can expect.',
              ),
              validator: (value) => (value?.trim().isEmpty ?? true)
                  ? 'Describe this service.'
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
