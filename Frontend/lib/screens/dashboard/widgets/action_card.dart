import 'package:flutter/material.dart';

import 'glass_card.dart';

class ActionCard extends StatelessWidget {

  final IconData icon;

  final String title;

  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    return GlassCard(

      onTap: onTap,

      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            size: 40,
            color: Colors.lightBlueAccent,
          ),

          const SizedBox(height: 15),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          )

        ],
      ),
    );
  }
}