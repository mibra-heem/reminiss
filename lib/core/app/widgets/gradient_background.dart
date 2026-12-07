import 'package:flutter/material.dart';
// import 'package:reminiss/core/res/colors.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({
    required this.child, super.key,
    this.colors,
    });

  final Widget child;
  final List<Color>? colors;

  @override
  Widget build(BuildContext context) {
    return Container(
        constraints: const BoxConstraints.expand(),
        child: SafeArea(
          child: child,
        ),
      );
  }
}
