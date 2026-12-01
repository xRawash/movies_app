import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movies_app/core/sources/colors_manager.dart';
import 'package:movies_app/core/utilities/srt_parser.dart';
import 'package:movies_app/core/utils/toast_helper.dart';
import 'package:movies_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:movies_app/features/torrent_player/presentation/cubit/subtitle_cubit.dart';
import 'package:movies_app/features/torrent_player/presentation/cubit/torrent_player_cubit.dart';
import 'package:movies_app/features/torrent_player/presentation/widgets/loading_view.dart';
import 'package:movies_app/features/torrent_player/presentation/widgets/subtitle_picker_sheet.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class TorrentPlayerScreen extends StatefulWidget {
  const TorrentPlayerScreen({
    super.key,
    required this.magnetLink,
    required this.torrentId,
    required this.movie,
  });

  final String torrentId;
  final String magnetLink;
  final MovieEntity movie;

  @override
  State<TorrentPlayerScreen> createState() => _TorrentPlayerScreenState();
}

class _TorrentPlayerScreenState extends State<TorrentPlayerScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  final Map<Object, List<Subtitle>> _subtitleCues = {};
  final Map<Object, SubtitleTrack> _subtitleTracks = {};
  List<Subtitle> _activeSubtitleCues = [];
  bool _initializedVideo = false;
  late final TorrentPlayerCubit _playerCubit;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _playerCubit = context.read<TorrentPlayerCubit>();
    _playerCubit.start(
      movieId: widget.movie.id,
      magnetLink: widget.magnetLink,
      torrentId: widget.torrentId,
    );
  }

  Future<void> _initVideoPlayer(String url, int resumeMs) async {
    if (_initializedVideo) return;
    _initializedVideo = true;

    try {
      final video = VideoPlayerController.networkUrl(Uri.parse(url));
      await video.initialize();

      if (!mounted) {
        await video.dispose();
        return;
      }

      _videoController = video;
      _videoController!.addListener(_onVideoPositionChanged);

      _chewieController = ChewieController(
        videoPlayerController: _videoController!,
        autoPlay: true,
        startAt: resumeMs > 0 ? Duration(milliseconds: resumeMs) : null,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Playback error: $errorMessage',
                style: const TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
        onSubtitleTrackChanged: (track) {
          if (track == null) {
            _activeSubtitleCues = [];
            _chewieController?.setSubtitle([]);
            _chewieController?.showSubtitles = false;
            return;
          }
          final cues = _subtitleCues[track.id];
          if (cues == null) return;
          _activeSubtitleCues = cues;
          _chewieController?.setSubtitle(cues);
          _chewieController?.showSubtitles = true;
        },
        showSubtitles: false,
        subtitleStyle: const SubtitleStyle(
          textStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: Colors.black54),
        ),
        additionalControls: (context) => [
          IconButton(
            tooltip: 'Search subtitles',
            onPressed: _openSubtitlePicker,
            icon: const Icon(Icons.subtitles, color: Colors.white),
          ),
        ],
        overlay: Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ListenableBuilder(
                listenable: _videoController!,
                builder: (context, _) {
                  final subtitle =
                      _getSubtitleAt(_videoController!.value.position);
                  if (subtitle == null) {
                    return const SizedBox.shrink();
                  }
                  return Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: 25,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          subtitle.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );

      setState(() {});
    } catch (_) {
      if (mounted) {
        _playerCubit.reportPlaybackError(
          'Video initialization error or unsupported format.',
        );
      }
    }
  }

  void _onVideoPositionChanged() {
    final video = _videoController;
    if (video == null || !video.value.isInitialized) return;
    if (video.value.position > Duration.zero) {
      final user = context.read<AuthCubit>().state.user;
      if (user != null) {
        _playerCubit.recordWatchHistory(
          currentUser: user,
          movie: widget.movie,
        );
      }
    }
  }

  Subtitle? _getSubtitleAt(Duration position) {
    for (final subtitle in _activeSubtitleCues) {
      if (position >= subtitle.start && position <= subtitle.end) {
        return subtitle;
      }
    }
    return null;
  }

  void _openSubtitlePicker() {
    final subtitleCubit = context.read<SubtitleCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ColorsManager.black,
      builder: (_) => BlocProvider.value(
        value: subtitleCubit,
        child: SubtitlePickerSheet(
          movie: widget.movie,
          onSubtitleSelected: _applySelectedSubtitle,
        ),
      ),
    );
  }

  Future<void> _applySelectedSubtitle(
    String? path,
    SubtitleEntity? subtitle,
  ) async {
    if (path == null || subtitle == null) {
      _chewieController?.selectSubtitleTrack(null);
      return;
    }

    try {
      final cues = await SrtParser.parseFile(path);
      if (!mounted || _chewieController == null || cues.isEmpty) return;

      final track = SubtitleTrack(
        id: path,
        label: subtitle.displayLabel,
        language: subtitle.language,
      );
      _subtitleCues[path] = cues;
      _subtitleTracks[path] = track;
      _chewieController!.setSubtitleTracks(_subtitleTracks.values.toList());
      _chewieController!.selectSubtitleTrack(track);
    } catch (e) {
      if (mounted) {
        ToastHelper.showError('Could not load subtitles: $e');
      }
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    final value = _videoController?.value;
    if (value != null && value.isInitialized) {
      _playerCubit.savePlaybackPosition(
        movieId: widget.movie.id,
        torrentId: widget.torrentId,
        positionMs: value.position.inMilliseconds,
        durationMs: value.duration.inMilliseconds,
      );
    }
    _videoController?.removeListener(_onVideoPositionChanged);
    _chewieController?.dispose();
    _videoController?.dispose();
    _subtitleCues.clear();
    _subtitleTracks.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      extendBody: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<TorrentPlayerCubit, TorrentPlayerState>(
        listener: (context, state) {
          if (state.status == TorrentPlayerStatus.streamReady &&
              state.streamUrl != null) {
            _initVideoPlayer(state.streamUrl!, state.resumePositionMs);
          } else if (state.status == TorrentPlayerStatus.error &&
              state.errorMessage != null) {
            ToastHelper.showError(state.errorMessage!);
          }
          if (state.updatedUser != null) {
            context.read<AuthCubit>().updateUser(state.updatedUser!);
          }
        },
        builder: (context, state) {
          if (state.status == TorrentPlayerStatus.error &&
              state.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ColorsManager.yellow,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Go Back',
                        style: TextStyle(color: ColorsManager.black),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_chewieController != null) {
            return Center(child: Chewie(controller: _chewieController!));
          }

          return const Center(child: LoadingView());
        },
      ),
    );
  }
}
