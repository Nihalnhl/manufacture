import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class BackgroundTimerService {
  static final BackgroundTimerService _instance =
      BackgroundTimerService._internal();

  factory BackgroundTimerService() => _instance;

  BackgroundTimerService._internal();

  final Map<int, DateTime> _startTimes = {};
  final Map<int, Duration> _baseDurations = {};
  Timer? _globalTimer;
  final StreamController<Map<int, Duration>> _durationController =
      StreamController<Map<int, Duration>>.broadcast();

  Stream<Map<int, Duration>> get durationStream => _durationController.stream;

  bool _isAppInForeground = true;

  void initialize() {
    _loadPersistedTimers();
    _startGlobalTimer();
    print('BackgroundTimerService initialized');
  }

  void _startGlobalTimer() {
    if (_globalTimer != null) return;

    _globalTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isAppInForeground || kDebugMode) {
        _updateAllDurations();
      }
    });

    _updateAllDurations();
  }

  void _updateAllDurations() {
    final now = DateTime.now();
    final currentDurations = <int, Duration>{};

    _startTimes.forEach((workOrderId, startTime) {
      final elapsedSinceStart = now.difference(startTime);
      final baseDuration = _baseDurations[workOrderId] ?? Duration.zero;
      final totalDuration = baseDuration + elapsedSinceStart;
      currentDurations[workOrderId] = totalDuration;
    });

    _durationController.add(currentDurations);
  }

  Future<void> startWorkOrder(
    int workOrderId, {
    Duration baseDuration = Duration.zero,
  }) async {
    final now = DateTime.now();
    _startTimes[workOrderId] = now;
    _baseDurations[workOrderId] = baseDuration;

    await _persistTimers();

    print(
      'Started timer for work order: $workOrderId at ${now.toIso8601String()}',
    );
    print('Base duration from backend: $baseDuration');

    _updateAllDurations();
  }

  Future<Duration?> stopWorkOrder(int workOrderId) async {
    if (!_startTimes.containsKey(workOrderId)) {
      print('No active timer found for work order: $workOrderId');
      return null;
    }

    final totalDuration = _getCurrentDuration(workOrderId);

    _startTimes.remove(workOrderId);
    _baseDurations.remove(workOrderId);
    await _persistTimers();

    print(
      'Stopped timer for work order: $workOrderId. Total duration: $totalDuration',
    );

    _updateAllDurations();

    return totalDuration;
  }

  Duration _getCurrentDuration(int workOrderId) {
    if (!_startTimes.containsKey(workOrderId)) return Duration.zero;

    final startTime = _startTimes[workOrderId]!;
    final now = DateTime.now();
    final elapsedSinceStart = now.difference(startTime);
    final baseDuration = _baseDurations[workOrderId] ?? Duration.zero;

    return baseDuration + elapsedSinceStart;
  }

  Map<int, Duration> getCurrentDurations() {
    final now = DateTime.now();
    final durations = <int, Duration>{};

    _startTimes.forEach((workOrderId, startTime) {
      final elapsedSinceStart = now.difference(startTime);
      final baseDuration = _baseDurations[workOrderId] ?? Duration.zero;
      durations[workOrderId] = baseDuration + elapsedSinceStart;
    });

    return durations;
  }

  bool isWorkOrderRunning(int workOrderId) {
    return _startTimes.containsKey(workOrderId);
  }

  Duration getBaseDuration(int workOrderId) {
    return _baseDurations[workOrderId] ?? Duration.zero;
  }

  Future<void> _persistTimers() async {
    final prefs = await SharedPreferences.getInstance();

    final startTimeData = <String, dynamic>{};
    _startTimes.forEach((workOrderId, startTime) {
      startTimeData[workOrderId.toString()] = startTime.toIso8601String();
    });

    final baseDurationData = <String, dynamic>{};
    _baseDurations.forEach((workOrderId, duration) {
      baseDurationData[workOrderId.toString()] = duration.inSeconds;
    });

    final startTimeJson = jsonEncode(startTimeData);
    final baseDurationJson = jsonEncode(baseDurationData);

    await prefs.setString('active_timers_start', startTimeJson);
    await prefs.setString('active_timers_base', baseDurationJson);

    print('Persisted ${_startTimes.length} timers with base durations');
  }

  Future<void> _loadPersistedTimers() async {
    final prefs = await SharedPreferences.getInstance();

    final startTimeJson = prefs.getString('active_timers_start');
    final baseDurationJson = prefs.getString('active_timers_base');

    Map<int, DateTime> loadedStartTimes = {};
    Map<int, Duration> loadedBaseDurations = {};

    if (startTimeJson != null && startTimeJson.isNotEmpty) {
      try {
        final Map<String, dynamic> startTimeData = jsonDecode(startTimeJson);
        startTimeData.forEach((key, value) {
          final workOrderId = int.tryParse(key);
          final startTime = DateTime.tryParse(value.toString());

          if (workOrderId != null && startTime != null) {
            loadedStartTimes[workOrderId] = startTime;
          }
        });
      } catch (e) {
        print('Error loading start times: $e');
      }
    }

    if (baseDurationJson != null && baseDurationJson.isNotEmpty) {
      try {
        final Map<String, dynamic> baseDurationData = jsonDecode(
          baseDurationJson,
        );
        baseDurationData.forEach((key, value) {
          final workOrderId = int.tryParse(key);
          final seconds = int.tryParse(value.toString());

          if (workOrderId != null && seconds != null) {
            loadedBaseDurations[workOrderId] = Duration(seconds: seconds);
          }
        });
      } catch (e) {
        print('Error loading base durations: $e');
      }
    }

    _startTimes.addAll(loadedStartTimes);
    _baseDurations.addAll(loadedBaseDurations);

    print(
      'Loaded ${loadedStartTimes.length} start times and ${loadedBaseDurations.length} base durations',
    );

    _updateAllDurations();
  }

  void onAppLifecycleStateChanged(AppLifecycleState state) {
    _isAppInForeground = state == AppLifecycleState.resumed;
    print('App lifecycle changed to: $state');

    if (_isAppInForeground) {
      _loadPersistedTimers();
      _updateAllDurations();
    }
  }

  void dispose() {
    _globalTimer?.cancel();
    _startTimes.clear();
    _baseDurations.clear();
    _durationController.close();
  }

  Duration getDurationForWorkOrder(int workOrderId) {
    return _getCurrentDuration(workOrderId);
  }

  Future<void> clearAllTimers() async {
    _startTimes.clear();
    _baseDurations.clear();
    await _persistTimers();
    _updateAllDurations();
  }

  Set<int> get activeWorkOrderIds => _startTimes.keys.toSet();

  int get activeTimerCount => _startTimes.length;
}
