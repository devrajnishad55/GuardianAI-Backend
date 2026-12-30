import 'package:flutter/material.dart';

import 'glass_card.dart';

class MonitoringCard extends StatelessWidget {

  final bool monitoring;

  final ValueChanged<bool> onChanged;

  const MonitoringCard({
    super.key,
    required this.monitoring,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {

    return GlassCard(

      child: Row(

        children: [

          const Icon(
            Icons.shield,
            color: Colors.lightBlue,
            size: 36,
          ),

          const SizedBox(width: 16),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  "Background Monitoring",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  "Protect your phone automatically",
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),

              ],
            ),
          ),

          Switch(
            value: monitoring,
            onChanged: onChanged,
          )

        ],
      ),
    );
  }
}