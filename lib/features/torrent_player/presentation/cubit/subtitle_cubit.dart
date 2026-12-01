import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/torrent_player/domain/entities/subtitle_entity.dart';
import 'package:movies_app/features/torrent_player/domain/use_cases/torrent_player_use_cases.dart';

enum SubtitleStatus { initial, loading, loaded, error }

class SubtitleState extends Equatable {
  final SubtitleStatus status;
  final List<SubtitleEntity> subtitles;
  final String? downloadingUrl;
  final String? selectedSubtitlePath;
  final SubtitleEntity? selectedSubtitle;
  final String? errorMessage;
  final int selectionId;

  const SubtitleState({
    this.status = SubtitleStatus.initial,
    this.subtitles = const [],
    this.downloadingUrl,
    this.selectedSubtitlePath,
    this.selectedSubtitle,
    this.errorMessage,
    this.selectionId = 0,
  });

  bool get isLoading => status == SubtitleStatus.loading;
  bool get hasActiveDownload => downloadingUrl != null;

  bool isDownloadingSubtitle(SubtitleEntity subtitle) =>
      downloadingUrl == subtitle.downloadUrl;

  SubtitleState copyWith({
    SubtitleStatus? status,
    List<SubtitleEntity>? subtitles,
    String? downloadingUrl,
    bool clearDownloadingUrl = false,
    String? selectedSubtitlePath,
    bool clearSelectedSubtitle = false,
    SubtitleEntity? selectedSubtitle,
    String? errorMessage,
    int? selectionId,
  }) {
    return SubtitleState(
      status: status ?? this.status,
      subtitles: subtitles ?? this.subtitles,
      downloadingUrl:
          clearDownloadingUrl ? null : (downloadingUrl ?? this.downloadingUrl),
      selectedSubtitlePath: clearSelectedSubtitle
          ? null
          : (selectedSubtitlePath ?? this.selectedSubtitlePath),
      selectedSubtitle: clearSelectedSubtitle
          ? null
          : (selectedSubtitle ?? this.selectedSubtitle),
      errorMessage: errorMessage,
      selectionId: selectionId ?? this.selectionId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        subtitles,
        downloadingUrl,
        selectedSubtitlePath,
        selectedSubtitle,
        errorMessage,
        selectionId,
      ];
}

@injectable
class SubtitleCubit extends Cubit<SubtitleState> {
  final SearchSubtitlesUseCase _searchSubtitlesUseCase;
  final DownloadSubtitleUseCase _downloadSubtitleUseCase;
  int _searchRequestId = 0;

  SubtitleCubit(
    this._searchSubtitlesUseCase,
    this._downloadSubtitleUseCase,
  ) : super(const SubtitleState());

  Future<void> searchSubtitles({
    required String title,
    required int year,
    String? imdbId,
    required String language,
  }) async {
    final requestId = ++_searchRequestId;
    emit(state.copyWith(
      status: SubtitleStatus.loading,
      subtitles: const [],
    ));

    final result = await _searchSubtitlesUseCase(
      title: title,
      year: year,
      imdbId: imdbId,
      language: language,
    );

    if (isClosed || requestId != _searchRequestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: SubtitleStatus.loaded,
          subtitles: data,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: SubtitleStatus.error,
          errorMessage: failure.message,
        ));
    }
  }

  Future<void> downloadSubtitle(SubtitleEntity subtitle) async {
    if (state.hasActiveDownload) return;

    emit(state.copyWith(downloadingUrl: subtitle.downloadUrl));

    final result = await _downloadSubtitleUseCase(subtitle);
    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          clearDownloadingUrl: true,
          selectedSubtitlePath: data,
          selectedSubtitle: subtitle,
          selectionId: state.selectionId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          clearDownloadingUrl: true,
          errorMessage: failure.message,
        ));
    }
  }

  void turnOffSubtitles() {
    emit(state.copyWith(
      clearSelectedSubtitle: true,
      selectionId: state.selectionId + 1,
    ));
  }
}
