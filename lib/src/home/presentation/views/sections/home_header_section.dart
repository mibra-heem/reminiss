import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/src/auth/domain/entities/local_user.dart';

class HomeHeaderSection extends StatelessWidget {
  const HomeHeaderSection({super.key});

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final user = context.currentUser ?? const LocalUser.empty();
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFF6B9D), Color(0xFFFF8E8E)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF6B9D).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'R',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Reminiss',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: context.color.onSurface,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildIconButton(
                    context: context,
                    icon: Icons.search_rounded,
                    onPressed: () {},
                    isDark: context.isDark,
                  ),
                  const SizedBox(width: 8),
                  _buildIconButton(
                    context: context,
                    icon: Icons.person_rounded,
                    onPressed: () {
                      context.pushNamed(RouteName.profile);
                    },
                    isDark: context.isDark,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Greeting
          Text(
            '${getGreeting()}, ${user.name}👋',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: context.color.onSurface,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ready to capture another beautiful moment?',
            style: TextStyle(
              fontSize: 16,
              color: context.color.onSurface.withOpacity(0.7),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
    required BuildContext context,
  }) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: Container(
        width: 45,
        height: 45,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : const Color(0xFFE8ECFF),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withOpacity(0.3)
                  : const Color(0xFF6B73FF).withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
    );
  }
}
