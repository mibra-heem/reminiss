import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/views/loading_view.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/core/extensions/datetime_extension.dart';
import 'package:reminiss/src/home/presentation/cubit/home_cubit.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';

class RecentMemoriesSection extends StatelessWidget {
  const RecentMemoriesSection({super.key});

  @override
  Widget build(BuildContext context) {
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
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return const LoadingView();
            } else if (state is HomeError) {
              return const Center(child: Text('Something went wrong'));
            } else if (state is LatestMemoriesLoaded) {
              print('Number of Memories ............. ${state.memories.length}');
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent memories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: context.color.onSurface,
                        ),
                      ),
                      if (state.memories.length > 3)
                        GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteName.memories);
                          },
                          child: Text(
                            'View all',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: context.color.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (state.memories.isEmpty)
                    const Center(child: Text('No memories found'))
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: state.memories.length,
                      itemBuilder: (context, index) {
                        return _buildMemoryCard(context, state.memories[index]);
                      },
                    ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildMemoryCard(BuildContext context, Memory memory) {
    return GestureDetector(
      onTap: HapticFeedback.lightImpact,
      child: Container(
        decoration: BoxDecoration(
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
                  : Colors.green.shade300.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Background gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green.shade300,
                      Colors.teal.shade300,
                    ].map((c) => c.withOpacity(0.3)).toList(),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: CachedNetworkImage(
                  imageUrl: memory.image ?? '',
                  fit: BoxFit.fill,
                  placeholder: (context, url) {
                    return const LoadingView();
                  },
                  errorWidget: (context, url, error) {
                    return const Center(child: Icon(Icons.broken_image_rounded));
                  },
                ),
              ),
              // Bottom overlay
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        memory.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            color: Colors.white70,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${memory.date.monthName} ${memory.date.day}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
