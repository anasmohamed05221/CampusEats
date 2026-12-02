import 'package:flutter/material.dart';

String formatPickup(BuildContext context, DateTime time) {
  final clock = TimeOfDay.fromDateTime(time).format(context);
  return '${time.day}/${time.month}/${time.year} at $clock';
}
