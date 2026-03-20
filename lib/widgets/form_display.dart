// lib/widgets/form_display.dart

import 'package:flutter/material.dart';

class FormDisplay extends StatelessWidget {
  final List<String> form;

  const FormDisplay({
    super.key,
    this.form = const [],
  });

  Widget _buildFormIcon(String result) {
    IconData icon;
    Color color;

    switch (result) {
      case 'W':
        icon = Icons.check_circle;
        color = Colors.green;
        break;
      case 'D':
        icon = Icons.remove_circle;
        color = Colors.grey;
        break;
      case 'L':
        icon = Icons.cancel;
        color = Colors.red;
        break;
      default:
        return Container();
    }

    return Icon(icon, color: color, size: 20);
  }

  @override
  Widget build(BuildContext context) {
    if (form.isEmpty) {
      return const SizedBox(height: 22);
    }
    
    return Padding(
      // --- IZMENA JE OVDE ---
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "Last result:",
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(width: 8),
          _buildFormIcon(form.first),
        ],
      ),
    );
  }
}