import 'package:flutter/foundation.dart';

class AppProvider with ChangeNotifier {
  int _currentIndex = 0;
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isDarkMode = false;

  int get currentIndex => _currentIndex;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isDarkMode => _isDarkMode;

  void setCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}