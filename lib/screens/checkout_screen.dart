import 'package:flutter/material.dart';

import '../data/app_session.dart';
import '../utils/format_pickup.dart';
import '../widgets/order_summary.dart';

class CheckoutScreen extends StatefulWidget {
  final AppSession session;

  const CheckoutScreen({super.key, required this.session});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final List<DateTime> pickupTimes = [];
  DateTime? selectedPickup;
  bool orderPlaced = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    for (final minutes in [15, 30, 45, 60]) {
      pickupTimes.add(now.add(Duration(minutes: minutes)));
    }
  }

  Future<void> placeOrder() async {
    if (orderPlaced || !formKey.currentState!.validate()) return;
    setState(() {
      orderPlaced = true;
    });
    try {
      final order = await widget.session.submitOrder(selectedPickup!);
      if (!mounted) return;
      Navigator.pop(context, order);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        orderPlaced = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save order. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final session = widget.session;

    return PopScope(
      canPop: !orderPlaced,
      child: Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Ready between lectures.', style: textTheme.headlineMedium),
              const SizedBox(height: 12),
              Text(
                'Choose a pickup time within the next hour.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: OrderSummary(
                    items: session.cart,
                    total: session.total,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: formKey,
                child: DropdownButtonFormField<DateTime>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pickup time',
                    helperText: ' ',
                    errorMaxLines: 2,
                  ),
                  items: [
                    for (final time in pickupTimes)
                      DropdownMenuItem(
                        value: time,
                        child: Text(
                          formatPickup(context, time),
                          style: textTheme.bodySmall,
                        ),
                      ),
                  ],
                  onChanged: orderPlaced
                      ? null
                      : (value) {
                          setState(() {
                            selectedPickup = value;
                          });
                        },
                  validator: (value) {
                    if (value == null) return 'Please choose a pickup time';
                    if (!value.isAfter(DateTime.now())) {
                      return 'This time has passed. Reopen checkout for new times.';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.storefront_outlined),
                title: Text('University cafeteria'),
                subtitle: Text('Collect your food and pay at the counter.'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: orderPlaced || session.cart.isEmpty
                    ? null
                    : placeOrder,
                child: Text(orderPlaced ? 'Saving order...' : 'Place order'),
              ),
              const SizedBox(height: 16),
              Text(
                'Demo order only. No real order or payment is sent.',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
