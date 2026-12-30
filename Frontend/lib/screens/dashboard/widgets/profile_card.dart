import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../models/user_model.dart';
import 'glass_card.dart';

class ProfileCard extends StatelessWidget {
  final UserModel user;

  const ProfileCard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [

          const CircleAvatar(
            radius: 35,
            backgroundColor: AppColors.primary,
            child: Icon(
              Icons.person,
              size: 35,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  user.fullName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  user.email,
                  style: const TextStyle(
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [

                    Icon(
                      user.faceRegistered
                          ? Icons.verified
                          : Icons.warning_amber_rounded,
                      color: user.faceRegistered
                          ? Colors.green
                          : Colors.orange,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      user.faceRegistered
                          ? "Face Registered"
                          : "Face Not Registered",
                      style: TextStyle(
                        color: user.faceRegistered
                            ? Colors.green
                            : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ],
                )

              ],
            ),
          ),
        ],
      ),
    );
  }
}