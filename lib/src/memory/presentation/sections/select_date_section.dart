import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/utils/core_utils.dart';

class SelectDateSection extends StatefulWidget {
  const SelectDateSection({
    required this.onDateSelected,
    required this.selectedDate,
    super.key,
  });

  final Function(DateTime) onDateSelected;
  final DateTime selectedDate;

  @override
  State<SelectDateSection> createState() => _SelectDateSectionState();
}

class _SelectDateSectionState extends State<SelectDateSection> {
  @override
  Widget build(BuildContext context) {
    final selectedDate = widget.selectedDate;
    debugPrint('Building Select Date Section ...........');
    debugPrint('Select Date is => $selectedDate ...........');

    return GestureDetector(
      onTap: () async {
        final selectedDate = widget.selectedDate;
        final picked = await CoreUtils.datePicker(
          context: context,
          selectedDate: selectedDate,
        );
        print('Picked Date => $picked');
        if (picked != null && picked != selectedDate) {
          widget.onDateSelected(picked);
          HapticFeedback.lightImpact();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${selectedDate.year}-${selectedDate.month}-${selectedDate.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: context.color.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: context.color.onSurface.withOpacity(0.4),
            ),
          ],
        ),
      ),
    );
  }
}
