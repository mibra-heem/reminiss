import 'package:flutter/material.dart';
import 'package:reminiss/core/extensions/context_extension.dart';

class HomeStatsCard extends StatelessWidget {
  const HomeStatsCard({super.key});

  @override
  Widget build(BuildContext context) {
    const totalMemories = 24;
    const totalPlaces = 8;
    const totalMonths = 6;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: context.isDark
                  ? Colors.black.withOpacity(0.3)
                  : const Color(0xFF6B73FF).withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: context.isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE8ECFF),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Your memory journey',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: context.color.onSurface,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF6B9D).withOpacity(0.1),
                        const Color(0xFF6B73FF).withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFF6B9D).withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('✨', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Text(
                        'Growing',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: context.color.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context: context,
                    value: totalMemories.toString(),
                    label: 'Memories',
                    isDark: context.isDark,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context: context,
                    value: totalPlaces.toString(),
                    label: 'Places',
                    isDark: context.isDark,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context: context,
                    value: totalMonths.toString(),
                    label: 'Months',
                    isDark: context.isDark,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required bool isDark,
    required BuildContext context,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: isDark ? const Color(0xFFFF6B9D) : const Color(0xFF6B73FF),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: context.color.onSurface.withOpacity(0.6),
          ),
        ),
      ],
    );
  }
}
