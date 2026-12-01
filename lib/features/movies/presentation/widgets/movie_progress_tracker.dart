import 'package:flutter/material.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/widgets/custom_card.dart';
import 'package:movies_app/features/torrent_player/domain/entities/playback_progress_entity.dart';
import 'package:movies_app/l10n/app_localizations.dart';

class MovieProgressTracker extends StatelessWidget {
  const MovieProgressTracker({
    super.key,
    required this.progress,
    required this.runtimeMinutes,
  });

  final PlaybackProgressEntity progress;
  final int runtimeMinutes;

  String _formatDuration(int ms) {
    final duration = Duration(milliseconds: ms);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fraction = progress.progressFraction(
      fallbackRuntimeMinutes: runtimeMinutes,
    );
    final effectiveDurationMs = progress.durationMs > 0
        ? progress.durationMs
        : runtimeMinutes * 60 * 1000;
    final percent = (fraction * 100).round();

    return CustomCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.history,
                    color: ColorsManager.yellow,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${l10n.stoppedAt} ${_formatDuration(progress.positionMs)}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
              Text(
                effectiveDurationMs > 0
                    ? '${_formatDuration(effectiveDurationMs)} ($percent%)'
                    : '$percent%',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                ColorsManager.yellow,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
