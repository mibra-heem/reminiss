import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:reminiss/src/home/presentation/cubit/home_cubit.dart';
import 'package:reminiss/src/home/presentation/views/sections/home_header_section.dart';
import 'package:reminiss/src/home/presentation/views/sections/home_stats_card.dart';
import 'package:reminiss/src/home/presentation/views/sections/quick_actions_section.dart';
import 'package:reminiss/src/home/presentation/views/sections/recent_memories_section.dart';
import 'package:reminiss/src/home/presentation/views/widgets/add_memories_floating_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _animationController.forward();

    context.read<HomeCubit>().getLatestMemories();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: const CustomScrollView(
              physics: BouncingScrollPhysics(),
              slivers: [
                // Header Section
                SliverToBoxAdapter(child: HomeHeaderSection()),

                // Stats Card
                SliverToBoxAdapter(child: HomeStatsCard()),
                SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Recent Memories
                SliverToBoxAdapter(child: RecentMemoriesSection()),
                SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Quick Actions
                SliverToBoxAdapter(child: QuickActionsSection()),
                SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: const AddMemoriesFloatingButton(),
    );
  }
}
