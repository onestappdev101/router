class HomeRepository {
  Future<String> fetchGreeting() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return 'Welcome to ONEST Router Solution';
  }

  Future<int> fetchItemCount() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return 42;
  }

  Future<List<String>> fetchFeatures() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return [
      'Smart Routing',
      'Real-time Tracking',
      'Analytics Dashboard',
      'Multi-platform Support',
    ];
  }
}
