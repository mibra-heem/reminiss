import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:reminiss/core/app/widgets/my_field.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/src/memory/domain/entity/memory_entity.dart';
import 'package:reminiss/src/memory/presentation/bloc/memory_bloc.dart';

class MemoriesScreen extends StatefulWidget {
  const MemoriesScreen({super.key});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // View state
  ValueNotifier<bool> isGridView = ValueNotifier(true);
  String selectedFilter = 'All';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<String> filterOptions = [
    'All',
    'This Week',
    'This Month',
    'This Year',
    'With Photos',
    'No Photos',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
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

    // Fetch memories from Supabase
    context.read<MemoryBloc>().add(GetMemoriesEvent());
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    debugPrint('Disposing the Memories screen ........... . . . . . . ');
    super.dispose();
  }

  List<Memory> _getFilteredMemories(List<Memory> memories) {
    var filtered = memories;

    // Apply search filter
    if (searchQuery.isNotEmpty) {
      filtered = filtered.where((memory) {
        final address = memory.location.place ?? '';

        return memory.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
            address.toLowerCase().contains(searchQuery.toLowerCase()) ||
            (memory.description?.toLowerCase().contains(
                  searchQuery.toLowerCase(),
                ) ??
                false);
      }).toList();
    }

    // Apply category filter
    final now = DateTime.now();
    switch (selectedFilter) {
      case 'This Week':
        filtered = filtered
            .where((memory) => now.difference(memory.date).inDays <= 7)
            .toList();
      case 'This Month':
        filtered = filtered
            .where(
              (memory) =>
                  memory.date.month == now.month &&
                  memory.date.year == now.year,
            )
            .toList();
      case 'This Year':
        filtered = filtered
            .where((memory) => memory.date.year == now.year)
            .toList();
      case 'With Photos':
        filtered = filtered.where((memory) => memory.image != null).toList();
      case 'No Photos':
        filtered = filtered.where((memory) => memory.image == null).toList();
    }

    // Sort by date (newest first)
    filtered.sort((a, b) => b.date.compareTo(a.date));
    return filtered;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) return 'Today';
    if (difference.inDays == 1) return 'Yesterday';
    if (difference.inDays < 7) return '${difference.inDays} days ago';

    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F0F23)
          : const Color(0xFFFAFBFF),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              children: [
                // Fixed Header Section
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Column(
                    children: [
                      // App Bar
                      Row(
                        children: [
                          _buildIconButton(
                            icon: Icons.arrow_back_ios_rounded,
                            onPressed: () => Navigator.of(context).pop(),
                            isDark: isDark,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'All Memories',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ),
                          ValueListenableBuilder(
                            valueListenable: isGridView,
                            builder: (context, value, child) {
                              return _buildIconButton(
                                icon: isGridView.value
                                    ? Icons.view_list_rounded
                                    : Icons.grid_view_rounded,
                                onPressed: () {
                                  isGridView.value = !isGridView.value;
                                  HapticFeedback.lightImpact();
                                },
                                isDark: isDark,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Search Bar
                      MyField(
                        hintText: 'Search memories...',
                        required: false,
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            searchQuery = value;
                          });
                        },
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                ),
                                icon: Icon(
                                  Icons.clear_rounded,
                                  color: colorScheme.onSurface.withOpacity(0.5),
                                ),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    searchQuery = '';
                                  });
                                },
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Filter Chips
                      SizedBox(
                        height: 40,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: filterOptions.length,
                          itemBuilder: (context, index) {
                            final filter = filterOptions[index];
                            final isSelected = selectedFilter == filter;

                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == filterOptions.length - 1
                                    ? 0
                                    : 12,
                              ),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    selectedFilter = filter;
                                  });
                                  HapticFeedback.lightImpact();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isSelected
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFFFF6B9D),
                                              Color(0xFFFF8E8E),
                                            ],
                                          )
                                        : null,
                                    color: isSelected
                                        ? null
                                        : isDark
                                        ? const Color(
                                            0xFF1A1A3E,
                                          ).withOpacity(0.8)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? Colors.transparent
                                          : isDark
                                          ? Colors.white.withOpacity(0.1)
                                          : const Color(0xFFE8ECFF),
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: const Color(
                                                0xFFFF6B9D,
                                              ).withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: Text(
                                    filter,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: isSelected
                                          ? Colors.white
                                          : colorScheme.onSurface.withOpacity(
                                              0.7,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Results Count
                      BlocBuilder<MemoryBloc, MemoryState>(
                        buildWhen: (previous, current) {
                          return current is LoadingMemories ||
                              current is MemoriesLoaded ||
                              current is LoadMemoryError;
                        },
                        builder: (context, state) {
                          if (state is MemoriesLoaded) {
                            final filteredList = _getFilteredMemories(
                              state.memories,
                            );
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${filteredList.length} ${filteredList.length == 1 ? 'memory' : 'memories'} found',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ],
                  ),
                ),

                // Scrollable Memories Content
                Expanded(
                  child: BlocBuilder<MemoryBloc, MemoryState>(
                    buildWhen: (previous, current) {
                      return current is LoadingMemories ||
                          current is MemoriesLoaded ||
                          current is LoadMemoryError;
                    },
                    builder: (context, state) {
                      if (state is LoadingMemories) {
                        return _buildLoadingState(isDark);
                      }

                      if (state is LoadMemoryError) {
                        return _buildErrorState(
                          isDark,
                          colorScheme,
                          state.message,
                        );
                      }

                      if (state is MemoriesLoaded) {
                        final filteredList = _getFilteredMemories(
                          state.memories,
                        );

                        if (filteredList.isEmpty) {
                          return _buildEmptyState(isDark, colorScheme);
                        }

                        return ValueListenableBuilder(
                          valueListenable: isGridView,
                          builder: (context, value, child) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: isGridView.value
                                  ? MasonryGridView.count(
                                      padding: const EdgeInsets.only(
                                        bottom: 100,
                                      ),
                                      physics: const BouncingScrollPhysics(),
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 20,
                                      mainAxisSpacing: 20,
                                      itemCount: filteredList.length,
                                      itemBuilder: (context, index) {
                                        final memory = filteredList[index];
                                        return _buildGridMemoryCard(memory);
                                      },
                                    )
                                  : ListView.builder(
                                      padding: const EdgeInsets.only(
                                        bottom: 100,
                                      ),
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: filteredList.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: _buildMemoryListCard(
                                            filteredList[index],
                                          ),
                                        );
                                      },
                                    ),
                            );
                          },
                        );
                      }

                      // Initial state or unknown state
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B9D).withOpacity(0.2),
                  const Color(0xFF6B73FF).withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF6B9D),
                strokeWidth: 2,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Loading memories...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    bool isDark,
    ColorScheme colorScheme,
    String message,
  ) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.red.withOpacity(0.2),
                  Colors.orange.withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Center(
              child: Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: Colors.red,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<MemoryBloc>().add(GetMemoriesEvent());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B9D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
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

  Widget _buildGridMemoryCard(Memory memory) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // Navigate to memory detail
        context.pushNamed(
          RouteName.memory,
          extra: memory,
        );
      },
      child: Container(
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
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image or placeholder
            AspectRatio(
              aspectRatio: 1.25,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  gradient: memory.image != null
                      ? null
                      : LinearGradient(
                          colors: [
                            const Color(0xFFFF6B9D).withOpacity(0.3),
                            const Color(0xFF6B73FF).withOpacity(0.3),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                ),
                child: memory.image != null
                    ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: memory.image!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) => const Center(
                            child: Icon(Icons.error, color: Colors.red),
                          ),
                        ),
                      )
                    : const Center(
                        child: Icon(
                          Icons.photo_camera_rounded,
                          size: 32,
                          color: Colors.white70,
                        ),
                      ),
              ),
            ),

            // Content - Dynamic height based on content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title - Dynamic lines
                  Text(
                    memory.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Description if available - Max 2 lines
                  if (memory.description != null &&
                      memory.description!.isNotEmpty) ...[
                    Text(
                      memory.description!,
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurface.withOpacity(0.6),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                  ],

                  // Location
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 12,
                        color: colorScheme.onSurface.withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          memory.location.place ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurface.withOpacity(0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Date
                  Text(
                    _formatDate(memory.date),
                    style: TextStyle(
                      fontSize: 12,
                      color: context.isDark
                          ? const Color(0xFFFF6B9D)
                          : const Color(0xFF6B73FF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemoryListCard(Memory memory) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // Navigate to memory detail
        context.pushNamed(
          RouteName.memory,
          extra: memory,
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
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
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image thumbnail
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: memory.image != null
                    ? null
                    : LinearGradient(
                        colors: [
                          const Color(0xFFFF6B9D).withOpacity(0.3),
                          const Color(0xFF6B73FF).withOpacity(0.3),
                        ],
                      ),
              ),
              child: memory.image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: memory.image!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            const Center(child: CircularProgressIndicator()),
                        errorWidget: (context, url, error) => const Center(
                          child: Icon(Icons.error, color: Colors.red),
                        ),
                      ),
                    )
                  : const Center(
                      child: Icon(
                        Icons.photo_camera_rounded,
                        size: 24,
                        color: Colors.white70,
                      ),
                    ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memory.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (memory.description != null)
                    Text(
                      memory.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.5),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          memory.location.place ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withOpacity(0.5),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        _formatDate(memory.date),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.isDark
                              ? const Color(0xFFFF6B9D)
                              : const Color(0xFF6B73FF),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.all(48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFFF6B9D).withOpacity(0.2),
                  const Color(0xFF6B73FF).withOpacity(0.2),
                ],
              ),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Center(
              child: Icon(
                Icons.search_off_rounded,
                size: 36,
                color: Color(0xFFFF6B9D),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No memories found',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            searchQuery.isNotEmpty
                ? 'Try adjusting your search or filters'
                : 'Start creating memories to see them here',
            style: TextStyle(
              fontSize: 16,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
