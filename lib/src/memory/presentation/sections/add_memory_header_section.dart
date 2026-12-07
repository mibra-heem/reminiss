import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reminiss/core/extensions/context_extension.dart';

class AddMemoryHeaderSection extends StatelessWidget {
  const AddMemoryHeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: context.isDark
                    ? const Color(0xFF1A1A3E).withOpacity(0.8)
                    : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.isDark
                      ? Colors.white.withOpacity(0.1)
                      : const Color(0xFFE8ECFF),
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.isDark
                        ? Colors.black.withOpacity(0.3)
                        : const Color(0xFF6B73FF).withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Memory',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: context.color.onSurface,
                  ),
                ),
                Text(
                  'Capture this special moment',
                  style: TextStyle(
                    fontSize: 14,
                    color: context.color.onSurface.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
