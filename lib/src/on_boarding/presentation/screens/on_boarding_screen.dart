import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:reminiss/core/app/resources/colors.dart';
import 'package:reminiss/core/app/resources/media_res.dart';
import 'package:reminiss/core/config/route_config.dart';
import 'package:reminiss/core/extensions/context_extension.dart';
import 'package:reminiss/src/on_boarding/presentation/cubit/on_boarding_cubit.dart';

class OnboardingData {
  OnboardingData({
    required this.title,
    required this.description,
    required this.lottieAsset,
    required this.primaryColor,
    required this.secondaryColor,
  });
  final String title;
  final String description;
  final String lottieAsset;
  final Color primaryColor;
  final Color secondaryColor;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late AnimationController _buttonAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _buttonScaleAnimation;

  int currentPage = 0;
  bool isLastPage = false;

  final List<OnboardingData> onboardingPages = [
    OnboardingData(
      title: 'Welcome to Reminiss',
      description: 'Your memory diary powered by location & nostalgia.',
      lottieAsset: MediaRes.coupleTakingASelfie,
      primaryColor: Colours.primary,
      secondaryColor: Colours.secondaryLight,
    ),
    OnboardingData(
      title: "Capture Life's Moments",
      description:
          'Store your precious memories with photos & stories that matter to you.',
      lottieAsset: MediaRes.camera,
      primaryColor: Colours.primary,
      secondaryColor: Colours.primaryLight,
    ),
    OnboardingData(
      title: 'Remember Every Place',
      description:
          'Map your memories and revisit the places where your favorite moments happened.',
      lottieAsset: MediaRes.location,
      primaryColor: Colours.secondaryDark,
      secondaryColor: Colours.secondary,
    ),
    OnboardingData(
      title: 'Relive Your Journey',
      description:
          'Browse through your timeline and rediscover the beautiful story of your life.',
      lottieAsset: MediaRes.birthdayCelebration,
      primaryColor: Colours.primary,
      secondaryColor: Colours.secondary,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _buttonAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.ease),
        );

    _buttonScaleAnimation = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(
        parent: _buttonAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _animationController.forward();
    _buttonAnimationController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _buttonAnimationController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (currentPage < onboardingPages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _completeOnboarding();
    }
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  void _completeOnboarding() {
    HapticFeedback.lightImpact();

    context
      ..read<OnBoardingCubit>().cacheFirstTimer()
      ..goNamed(RouteName.signIn);
  }

  void _onPageChanged(int page) {
    setState(() {
      currentPage = page;
      isLastPage = page == onboardingPages.length - 1;
    });

    // Restart animations for new page
    _animationController..reset()
    ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F0F23)
          : const Color(0xFFFAFBFF),
      body: SafeArea(
        child: Column(
          children: [
            // Header with Skip Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo or App Name
                  Text(
                    'Reminiss',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      foreground: Paint()
                        ..shader = const LinearGradient(
                          colors: [
                            Colours.primary,
                            Colours.secondary,
                            Colors.white,
                          ],
                        ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                    ),
                  ),

                  // Skip Button
                  if (!isLastPage)
                    GestureDetector(
                      onTap: _skipOnboarding,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1A1A3E).withOpacity(0.6)
                              : Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withOpacity(0.1)
                                : const Color(0xFFE8ECFF),
                          ),
                        ),
                        child: Text(
                          'Skip',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // Page View Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: onboardingPages.length,
                itemBuilder: (context, index) {
                  final page = onboardingPages[index];
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 40),

                            // Lottie Animation
                            Container(
                              height: screenSize.height * 0.4,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    page.primaryColor.withOpacity(0.1),
                                    page.secondaryColor.withOpacity(0.1),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withOpacity(0.1)
                                      : const Color(0xFFE8ECFF),
                                ),
                              ),
                              child: Center(
                                child: Lottie.asset(
                                  page.lottieAsset,
                                  width: context.width * 0.85,
                                  height: context.width * 0.85,
                                  fit: BoxFit.contain,
                                  repeat: true,
                                  animate: true,
                                ),
                              ),
                            ),

                            const SizedBox(height: 48),

                            // Title
                            Text(
                              page.title,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onSurface,
                                height: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 16),

                            // Description
                            Text(
                              page.description,
                              style: TextStyle(
                                fontSize: 16,
                                color: theme.colorScheme.onSurface.withOpacity(
                                  0.7,
                                ),
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),

                            const Spacer(),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Bottom Section
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      onboardingPages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          gradient: currentPage == index
                              ? LinearGradient(
                                  colors: [
                                    onboardingPages[currentPage].primaryColor,
                                    onboardingPages[currentPage].secondaryColor,
                                  ],
                                )
                              : null,
                          color: currentPage == index
                              ? null
                              : theme.colorScheme.onSurface.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      // Previous Button (if not first page)
                      if (currentPage > 0)
                        Expanded(
                          child: _buildSecondaryButton(
                            'Previous',
                            () {
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            isDark,
                            theme.colorScheme,
                          ),
                        ),

                      if (currentPage > 0) const SizedBox(width: 16),

                      // Next/Get Started Button
                      Expanded(
                        flex: currentPage > 0 ? 1 : 1,
                        child: ScaleTransition(
                          scale: _buttonScaleAnimation,
                          child: _buildPrimaryButton(
                            isLastPage ? 'Get Started' : 'Next',
                            _nextPage,
                            onboardingPages[currentPage].primaryColor,
                            onboardingPages[currentPage].secondaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrimaryButton(
    String text,
    VoidCallback onPressed,
    Color primaryColor,
    Color secondaryColor,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, secondaryColor],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(
    String text,
    VoidCallback onPressed,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1A1A3E).withOpacity(0.8)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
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
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface.withOpacity(0.8),
            ),
          ),
        ),
      ),
    );
  }
}
