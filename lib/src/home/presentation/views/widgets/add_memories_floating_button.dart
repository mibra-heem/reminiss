import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/resources/colors.dart';
import 'package:reminiss/core/config/route_config.dart';

class AddMemoriesFloatingButton extends StatelessWidget {
  const AddMemoriesFloatingButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      // width: 60,
      // height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: Colours.primaryGradient,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: FloatingActionButton(
        onPressed: () {
          // Navigate to add memory
          context.pushNamed(RouteName.addMemory);
          HapticFeedback.lightImpact();
        },
        elevation: 0,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 32),
      ),
    );
  }
}
