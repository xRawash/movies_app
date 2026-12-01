import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/movies/domain/entities/movie_entity.dart';
import 'package:movies_app/features/movies/domain/use_cases/movie_use_cases.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<MovieEntity> movies;
  final String? errorMessage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.movies = const [],
    this.errorMessage,
  });

  bool get isLoading => status == HomeStatus.loading;

  HomeState copyWith({
    HomeStatus? status,
    List<MovieEntity>? movies,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      movies: movies ?? this.movies,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, movies, errorMessage];
}

@injectable
class HomeCubit extends Cubit<HomeState> {
  final GetHomeMoviesUseCase _getHomeMoviesUseCase;
  int _requestId = 0;

  HomeCubit(this._getHomeMoviesUseCase) : super(const HomeState());

  Future<void> loadMovies() async {
    final currentRequestId = ++_requestId;
    emit(state.copyWith(status: HomeStatus.loading));

    final result = await _getHomeMoviesUseCase();
    if (isClosed || currentRequestId != _requestId) return;

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: HomeStatus.loaded,
          movies: data.take(15).toList(),
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: failure.message,
        ));
    }
  }
}
