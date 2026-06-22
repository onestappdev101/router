class OnboardingPage {
  final String title;
  final String description;
  final String iconAsset;

  const OnboardingPage({
    required this.title,
    required this.description,
    required this.iconAsset,
  });
}

class OnboardingRepository {
  List<OnboardingPage> getPages() {
    return const [
      OnboardingPage(
        title: 'Welcome to ONEST Router',
        description:
            'Your intelligent routing solution for seamless network management and optimization.',
        iconAsset: 'router',
      ),
      OnboardingPage(
        title: 'Smart Analytics',
        description:
            'Real-time monitoring and analytics to keep your network running at peak performance.',
        iconAsset: 'analytics',
      ),
      OnboardingPage(
        title: 'Easy Management',
        description:
            'Configure, manage, and scale your network infrastructure with just a few taps.',
        iconAsset: 'settings',
      ),
    ];
  }
}
