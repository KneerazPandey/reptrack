import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/legacy.dart';

class RestTimerState {
  final int remainingSeconds;
  final int totalSeconds;
  final bool isRunning;

  const RestTimerState({
    this.remainingSeconds = 0,
    this.totalSeconds = 0,
    this.isRunning = false,
  });

  RestTimerState copyWith({
    int? remainingSeconds,
    int? totalSeconds,
    bool? isRunning,
  }) {
    return RestTimerState(
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalSeconds: totalSeconds ?? this.totalSeconds,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  /// Progress 0.0 → 1.0 (fraction of time left)
  double get progress =>
      totalSeconds == 0 ? 0 : remainingSeconds / totalSeconds;
}

class RestTimerNotifier extends StateNotifier<RestTimerState> {
  Timer? _ticker;

  RestTimerNotifier() : super(const RestTimerState());

  void start({required int seconds}) {
    _cancelTicker();

    if (seconds <= 0) return;

    state = RestTimerState(
      remainingSeconds: seconds,
      totalSeconds: seconds,
      isRunning: true,
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = state.remainingSeconds - 1;
      if (next <= 0) {
        _onComplete();
      } else {
        state = state.copyWith(remainingSeconds: next);
      }
    });
  }

  void addTime(int seconds) {
    if (!state.isRunning) return;
    final newRemaining = state.remainingSeconds + seconds;
    final newTotal = state.totalSeconds + seconds;
    state = state.copyWith(
      remainingSeconds: newRemaining,
      totalSeconds: newTotal,
    );
  }

  void skip() {
    _cancelTicker();
    state = const RestTimerState();
  }

  void cancel() {
    _cancelTicker();
    state = const RestTimerState();
  }

  void _onComplete() {
    _cancelTicker();
    HapticFeedback.heavyImpact();
    // TODO: local notification (later)
    state = const RestTimerState(); // clears state → bar hides
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  void dispose() {
    _cancelTicker();
    super.dispose();
  }
}

final restTimerProvider =
    StateNotifierProvider<RestTimerNotifier, RestTimerState>((ref) {
      return RestTimerNotifier();
    });
