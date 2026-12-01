import 'package:equatable/equatable.dart';

class PlaybackProgressEntity extends Equatable {
  final int positionMs;
  final int durationMs;

  const PlaybackProgressEntity({
    required this.positionMs,
    required this.durationMs,
  });

  bool get isUnfinished =>
      positionMs > 0 && (durationMs <= 0 || (durationMs - positionMs) >= 10000);

  double progressFraction({int fallbackRuntimeMinutes = 0}) {
    final effectiveDurationMs = durationMs > 0
        ? durationMs
        : (fallbackRuntimeMinutes > 0 ? fallbackRuntimeMinutes * 60 * 1000 : 0);
    if (effectiveDurationMs <= 0) return 0.0;
    return (positionMs / effectiveDurationMs).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [positionMs, durationMs];
}
