import 'package:flutter/material.dart';
import '../../core/constants/app_state.dart';

/// ViewModel for the Home tab navigation and general app state.
class HomeController extends ChangeNotifier {
  AppState _state = AppState.idle;
  int _currentTabIndex = 0;
  String? _error;

  AppState get state => _state;
  int get currentTabIndex => _currentTabIndex;
  String? get error => _error;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
