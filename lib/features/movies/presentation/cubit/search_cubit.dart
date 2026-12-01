import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart';

enum SearchStatus { initial, loading, loaded, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<MovieEntity> movies;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.movies = const [],
    this.errorMessage,
  });

  bool get isLoading => status == SearchStatus.loading;

  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<MovieEntity>? movies,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      movies: movies ?? this.movies,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, query, movies, errorMessage];
}

@injectable
class SearchCubit extends Cubit<SearchState> {
  final SearchMoviesUseCase _searchMoviesUseCase;
  Timer? _debounce;
  int _requestId = 0;

  SearchCubit(this._searchMoviesUseCase) : super(const SearchState());

  void searchMovies(String value) {
    final trimmed = value.trim();
    _requestId++;
    _debounce?.cancel();

    if (trimmed.isEmpty) {
      emit(const SearchState());
      return;
    }

    emit(state.copyWith(query: trimmed));
    _debounce = Timer(
      const Duration(milliseconds: 600),
      () => _performSearch(trimmed),
    );
  }

  Future<void> _performSearch(String searchQuery) async {
    final currentRequestId = _requestId;
    emit(state.copyWith(status: SearchStatus.loading));

    final result = await _searchMoviesUseCase(searchQuery);
    if (isClosed || currentRequestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: SearchStatus.loaded,
          movies: data,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: SearchStatus.error,
          movies: const [],
          errorMessage: failure.message,
        ));
    }
  }

  void clearSearch() {
    _debounce?.cancel();
    _requestId++;
    emit(const SearchState());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    _requestId++;
    return super.close();
  }
}
