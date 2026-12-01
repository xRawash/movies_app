import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:libtorrent_flutter/libtorrent_flutter.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/profile_use_cases.dart';
import 'package:movies_app/features/torrent_player/domain/use_cases/torrent_player_use_cases.dart';

enum TorrentPlayerStatus { initial, loading, streamReady, error }

class TorrentPlayerState extends Equatable {
  final TorrentPlayerStatus status;
  final String? streamUrl;
  final int resumePositionMs;
  final double progress;
  final int bufferPct;
  final String? errorMessage;
  final UserEntity? updatedUser;
  final int feedbackId;

  const TorrentPlayerState({
    this.status = TorrentPlayerStatus.initial,
    this.streamUrl,
    this.resumePositionMs = 0,
    this.progress = 0,
    this.bufferPct = 0,
    this.errorMessage,
    this.updatedUser,
    this.feedbackId = 0,
  });

  TorrentPlayerState copyWith({
    TorrentPlayerStatus? status,
    String? streamUrl,
    int? resumePositionMs,
    double? progress,
    int? bufferPct,
    String? errorMessage,
    UserEntity? updatedUser,
    int? feedbackId,
  }) {
    return TorrentPlayerState(
      status: status ?? this.status,
      streamUrl: streamUrl ?? this.streamUrl,
      resumePositionMs: resumePositionMs ?? this.resumePositionMs,
      progress: progress ?? this.progress,
      bufferPct: bufferPct ?? this.bufferPct,
      errorMessage: errorMessage,
      updatedUser: updatedUser ?? this.updatedUser,
      feedbackId: feedbackId ?? this.feedbackId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        streamUrl,
        resumePositionMs,
        progress,
        bufferPct,
        errorMessage,
        updatedUser,
        feedbackId,
      ];
}

@injectable
class TorrentPlayerCubit extends Cubit<TorrentPlayerState> {
  final LibtorrentFlutter _engine;
  final GetResumePositionUseCase _getResumePositionUseCase;
  final SaveResumePositionUseCase _saveResumePositionUseCase;
  final AddMovieToHistoryUseCase _addMovieToHistoryUseCase;

  TorrentPlayerCubit(
    this._engine,
    this._getResumePositionUseCase,
    this._saveResumePositionUseCase,
    this._addMovieToHistoryUseCase,
  ) : super(const TorrentPlayerState());

  int? _torrentNativeId;
  StreamSubscription? _torrentSub;
  StreamSubscription? _streamSub;
  bool _streamStarted = false;
  bool _playbackStarted = false;
  bool _historySaved = false;
  bool _historySaving = false;

  void start({
    required int movieId,
    required String magnetLink,
    required String torrentId,
  }) {
    emit(state.copyWith(
      status: TorrentPlayerStatus.loading,
      resumePositionMs: _getResumePositionUseCase(
        movieId: movieId,
        torrentId: torrentId,
      ),
    ));

    try {
      final id = _engine.addMagnet(magnetLink);
      _torrentNativeId = id;

      _torrentSub = _engine.torrentUpdates.listen((torrents) {
        final t = torrents[id];
        if (t == null || isClosed) return;

        emit(state.copyWith(progress: t.progress));

        if (t.hasMetadata &&
            !_streamStarted &&
            _engine.getFiles(id).isNotEmpty) {
          _streamStarted = true;
          _startStream(id);
        }
      });
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          status: TorrentPlayerStatus.error,
          errorMessage: 'Failed to load torrent. Please try again.',
          feedbackId: state.feedbackId + 1,
        ));
      }
    }
  }

  void _startStream(int nativeTorrentId) {
    try {
      final stream = _engine.startStream(nativeTorrentId);

      _streamSub = _engine.streamUpdates.listen((streams) {
        final s = streams[stream.id];
        if (s == null || isClosed) return;

        emit(state.copyWith(bufferPct: s.bufferPct));

        if (s.isReady && !_playbackStarted) {
          _playbackStarted = true;
          emit(state.copyWith(
            status: TorrentPlayerStatus.streamReady,
            streamUrl: s.url,
          ));
        }
      });
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          status: TorrentPlayerStatus.error,
          errorMessage: 'Failed to stream media. Please try another quality.',
          feedbackId: state.feedbackId + 1,
        ));
      }
    }
  }

  void reportPlaybackError(String message) {
    if (isClosed) return;
    emit(state.copyWith(
      status: TorrentPlayerStatus.error,
      errorMessage: message,
      feedbackId: state.feedbackId + 1,
    ));
  }

  Future<void> recordWatchHistory({
    required UserEntity currentUser,
    required MovieEntity movie,
  }) async {
    if (_historySaved || _historySaving) return;
    _historySaving = true;

    final result = await _addMovieToHistoryUseCase(
      currentUser: currentUser,
      movie: movie,
    );

    _historySaving = false;
    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        _historySaved = true;
        emit(state.copyWith(
          updatedUser: data,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult():
        // Non-blocking: do not interrupt playback if history write fails.
        break;
    }
  }

  Future<void> savePlaybackPosition({
    required int movieId,
    required String torrentId,
    required int positionMs,
    required int durationMs,
  }) async {
    await _saveResumePositionUseCase(
      movieId: movieId,
      torrentId: torrentId,
      positionMs: positionMs,
      durationMs: durationMs,
    );
  }

  @override
  Future<void> close() async {
    await _torrentSub?.cancel();
    await _streamSub?.cancel();
    if (_torrentNativeId != null) {
      _engine.disposeTorrent(_torrentNativeId!);
    }
    return super.close();
  }
}
