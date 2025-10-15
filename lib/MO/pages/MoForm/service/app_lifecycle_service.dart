import 'package:flutter/material.dart';
import 'background_timer_service.dart';

class AppLifecycleService extends WidgetsBindingObserver {
  final BackgroundTimerService _timerService;

  AppLifecycleService(this._timerService);

  void startListening() {
    WidgetsBinding.instance.addObserver(this);
  }

  void stopListening() {
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    _timerService.onAppLifecycleStateChanged(state);
  }
}