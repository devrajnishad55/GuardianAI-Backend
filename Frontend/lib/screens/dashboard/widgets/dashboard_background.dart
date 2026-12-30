import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';

class DashboardBackground extends StatelessWidget {
  final Widget child;

  const DashboardBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff081229),
            Color(0xff050816),
            Colors.black,
          ],
        ),
      ),
      child: SafeArea(
        child: child,
      ),
    );
  }
}