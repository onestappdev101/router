import 'package:flutter/foundation.dart';
import '../../data/repositories/home_repository.dart';

class HomeController extends ChangeNotifier {
  final HomeRepository _repository;

  HomeController(this._repository);

  String _greeting = '';
  String get greeting => _greeting;

  int _itemCount = 0;
  int get itemCount => _itemCount;

  List<String> _features = [];
  List<String> get features => _features;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadHomeData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _greeting = await _repository.fetchGreeting();
      _itemCount = await _repository.fetchItemCount();
      _features = await _repository.fetchFeatures();
    } catch (e) {
      _greeting = 'Failed to load data';
      _features = [];
      _itemCount = 0;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
