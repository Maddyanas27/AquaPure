import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'delivered' || 'resolved' || 'approved' => Colors.green.shade700,
      'cancelled' || 'rejected' => Colors.red.shade700,
      'shipped' || 'in_progress' || 'assigned' => Colors.indigo,
      'confirmed' => Colors.teal.shade700,
      _ => Colors.orange.shade800,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(titleCase(status),
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
