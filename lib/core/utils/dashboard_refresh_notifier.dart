import 'package:flutter/foundation.dart';

class DashboardRefreshNotifier extends ChangeNotifier {
  void notifyBorrowCompleted() {
    notifyListeners();
  }

  void notifyReturnCompleted() {
    notifyListeners();
  }
}
