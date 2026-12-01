import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:movies_app/core/errors/failures.dart';
import 'package:movies_app/features/auth/domain/entities/user_entity.dart';
import 'package:movies_app/features/profile/domain/use_cases/profile_use_cases.dart';

enum UpdateProfileStatus { initial, loading, updated, deleted, error }

class UpdateProfileState extends Equatable {
  final UpdateProfileStatus status;
  final String avatarSeed;
  final UserEntity? updatedUser;
  final String? errorMessage;
  final int feedbackId;

  const UpdateProfileState({
    this.status = UpdateProfileStatus.initial,
    this.avatarSeed = 'default',
    this.updatedUser,
    this.errorMessage,
    this.feedbackId = 0,
  });

  bool get isLoading => status == UpdateProfileStatus.loading;

  UpdateProfileState copyWith({
    UpdateProfileStatus? status,
    String? avatarSeed,
    UserEntity? updatedUser,
    String? errorMessage,
    int? feedbackId,
  }) {
    return UpdateProfileState(
      status: status ?? this.status,
      avatarSeed: avatarSeed ?? this.avatarSeed,
      updatedUser: updatedUser ?? this.updatedUser,
      errorMessage: errorMessage,
      feedbackId: feedbackId ?? this.feedbackId,
    );
  }

  @override
  List<Object?> get props => [
        status,
        avatarSeed,
        updatedUser,
        errorMessage,
        feedbackId,
      ];
}

@injectable
class UpdateProfileCubit extends Cubit<UpdateProfileState> {
  final UpdateProfileUseCase _updateProfileUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;

  UpdateProfileCubit(
    this._updateProfileUseCase,
    this._deleteAccountUseCase,
  ) : super(const UpdateProfileState());

  void initAvatarSeed(String seed) {
    emit(state.copyWith(avatarSeed: seed.isEmpty ? 'default' : seed));
  }

  void changeAvatarSeed(String seed) {
    emit(state.copyWith(avatarSeed: seed));
  }

  Future<void> updateAccount({
    required UserEntity currentUser,
    required String newName,
    required String newPhone,
  }) async {
    if (state.isLoading) return;
    emit(state.copyWith(status: UpdateProfileStatus.loading));

    final result = await _updateProfileUseCase(
      currentUser: currentUser,
      name: newName,
      phone: newPhone,
      avatarSeed: state.avatarSeed,
    );

    switch (result) {
      case Success(:final data):
        emit(state.copyWith(
          status: UpdateProfileStatus.updated,
          updatedUser: data,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: UpdateProfileStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }

  Future<void> deleteAccount() async {
    if (state.isLoading) return;
    emit(state.copyWith(status: UpdateProfileStatus.loading));

    final result = await _deleteAccountUseCase();

    switch (result) {
      case Success():
        emit(state.copyWith(
          status: UpdateProfileStatus.deleted,
          feedbackId: state.feedbackId + 1,
        ));
      case ErrorResult(:final failure):
        emit(state.copyWith(
          status: UpdateProfileStatus.error,
          errorMessage: failure.message,
          feedbackId: state.feedbackId + 1,
        ));
    }
  }
}
