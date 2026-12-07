import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/widgets/action_card.dart';
import 'package:reminiss/core/config/route_config.dart';

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          ActionCard(
            icon: Icons.grid_view_rounded,
            title: 'View all memories',
            subtitle: 'Browse your complete collection',
            gradient: const [Color(0xFF667EEA), Color(0xFF764BA2)],
            onTap: () {
              context.pushNamed(RouteName.memories);
              HapticFeedback.lightImpact();
            },
          ),
          const SizedBox(height: 12),
          ActionCard(
            icon: Icons.map_rounded,
            title: 'Memory map',
            subtitle: 'Explore memories by location',
            gradient: const [Color(0xFF42E695), Color(0xFF3BB78F)],
            onTap: () {
              context.pushNamed(RouteName.map);
            },
          ),
        ],
      ),
    );
  }
}
