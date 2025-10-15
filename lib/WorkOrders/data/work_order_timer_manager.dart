class WorkOrderTimerManager {
  static final WorkOrderTimerManager _instance = WorkOrderTimerManager._internal();
  factory WorkOrderTimerManager() => _instance;

  WorkOrderTimerManager._internal();

  final Map<int, DateTime> _startTimes = {};
  final Map<int, Duration> _elapsedDurations = {};

  bool _isStarted = false;
  bool get isStarted => _isStarted;

  void start(int id, Duration alreadyElapsed) {
    _startTimes[id] = DateTime.now();
    _elapsedDurations[id] = alreadyElapsed;
    _isStarted = true;
  }

  void pause(int id) {
    if (_startTimes.containsKey(id)) {
      final elapsed = DateTime.now().difference(_startTimes[id]!);
      _elapsedDurations[id] =
          (_elapsedDurations[id] ?? Duration.zero) + elapsed;
      _startTimes.remove(id);
    }

    if (_startTimes.isEmpty) {
      _isStarted = false;
    }
  }

  void stop(int id) {
    _startTimes.remove(id);
    _elapsedDurations.remove(id);

    if (_startTimes.isEmpty) {
      _isStarted = false;
    }
  }

  Duration getElapsed(int id) {
    if (_startTimes.containsKey(id)) {
      final elapsed = DateTime.now().difference(_startTimes[id]!);
      return (_elapsedDurations[id] ?? Duration.zero) + elapsed;
    }
    return _elapsedDurations[id] ?? Duration.zero;
  }

  bool isRunning(int id) => _startTimes.containsKey(id);
}
