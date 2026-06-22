import 'package:flutter/foundation.dart';
import '../../data/repositories/onboarding_repository.dart';

class OnboardingController extends ChangeNotifier {
  final OnboardingRepository _repository;

  OnboardingController(this._repository);

  late final List<OnboardingPage> _pages = _repository.getPages();
  List<OnboardingPage> get pages => _pages;

  int _currentPage = 0;
  int get currentPage => _currentPage;

  bool get isLastPage => _currentPage == _pages.length - 1;

  void nextPage() {
    if (!isLastPage) {
      _currentPage++;
      notifyListeners();
    }
  }

  void skipToEnd() {
    _currentPage = _pages.length - 1;
    notifyListeners();
  }

  void goToPage(int index) {
    _currentPage = index;
    notifyListeners();
  }
}
