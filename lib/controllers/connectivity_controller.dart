import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityController extends ChangeNotifier {
  bool _isOnline = true;
  StreamSubscription<ConnectivityResult>? _subscription;

  ConnectivityController() {
    _init();
  }

  bool get isOnline => _isOnline;

  void _init() {
    _subscription = Connectivity().onConnectivityChanged.listen((result) {
      final online = result != ConnectivityResult.none;
      if (online != _isOnline) {
        _isOnline = online;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
