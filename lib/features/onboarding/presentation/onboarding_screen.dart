import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers.dart';
import 'widgets/welcome_page.dart';
import 'widgets/zip_input_page.dart';
import 'widgets/garden_setup_page.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _checkIfOnboardingNeeded();
  }

  Future<void> _checkIfOnboardingNeeded() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    final hasGarden = prefs.getString('currentGarden') != null;
    if (hasGarden && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      WelcomePage(onNext: _goToNext),
      ZipInputPage(onNext: _goToNext),
      GardenSetupPage(onComplete: _completeOnboarding),
    ];

    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: pages.length,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) => setState(() => _currentPage = index),
        itemBuilder: (context, index) => pages[index],
      ),
    );
  }

  void _goToNext() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _completeOnboarding() async {
    if (mounted) context.go('/home');
  }
}