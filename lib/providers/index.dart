import 'package:flutter/foundation.dart';

enum SyncStatus {
  updated,
  updating,
  cached,
}

class AppState extends ChangeNotifier {
  bool isLoggedIn = false;
  String username = '';
  SyncStatus syncStatus = SyncStatus.updated;
  int _activeRequests = 0;
  DateTime? lastUpdatedAt;

  void setIsLoggedIn(bool value) {
    isLoggedIn = value;
    notifyListeners();
  }

  void setUsername(String value) {
    username = value;
    notifyListeners();
  }

  void startSync() {
    _activeRequests += 1;
    syncStatus = SyncStatus.updating;
    notifyListeners();
  }

  void finishSyncSuccess() {
    _activeRequests = _activeRequests > 0 ? _activeRequests - 1 : 0;
    lastUpdatedAt = DateTime.now();
    if (_activeRequests == 0) {
      syncStatus = SyncStatus.updated;
    }
    notifyListeners();
  }

  void finishSyncCached() {
    _activeRequests = _activeRequests > 0 ? _activeRequests - 1 : 0;
    if (_activeRequests == 0) {
      syncStatus = SyncStatus.cached;
    }
    notifyListeners();
  }

  void setSyncStatus(SyncStatus status) {
    syncStatus = status;
    if (status == SyncStatus.updated) {
      lastUpdatedAt = DateTime.now();
    }
    notifyListeners();
  }

  void resetValues() {
    isLoggedIn = false;
    username = '';
    syncStatus = SyncStatus.updated;
    _activeRequests = 0;
    notifyListeners();
  }
}
