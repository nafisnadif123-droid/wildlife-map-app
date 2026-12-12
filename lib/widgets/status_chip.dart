import 'package:flutter/material.dart';
import '../models/animal_model.dart';

/// Label kecil status konservasi (CR, EN, ...), berwarna sesuai status.
class StatusChip extends StatelessWidget {
  final ConservationStatus status;
  final bool showLabel;

  const StatusChip({super.key, required this.status, this.showLabel = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withValues(alpha: 0.6)),
      ),
      child: Text(
        showLabel ? '${status.code} · ${status.label}' : status.code,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: status.color),
      ),
    );
  }
}
