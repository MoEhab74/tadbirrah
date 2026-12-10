import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/features/auth/data/repos/auth_repo.dart';

part 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._authRepo) : super(const ForgotPasswordState());

  final AuthRepo _authRepo;
  Timer? _resendTimer;

  Future<void> sendOtp({
    required String email,
    required String sentMessage,
  }) async {
    final trimmed = email.trim();
    emit(state.copyWith(
      email: trimmed,
      isLoading: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await _authRepo.sendPasswordResetOtp(email: trimmed);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isLoading: false,
        errorMessage: err.errorMessage,
      )),
      (_) {
        _startResendCooldown();
        emit(state.copyWith(
          step: 2,
          isLoading: false,
          feedbackMessage: sentMessage,
        ));
      },
    );
  }

  Future<void> resendOtp({required String sentMessage}) async {
    if (!state.canResend || state.email.isEmpty) return;

    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await _authRepo.sendPasswordResetOtp(email: state.email);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isLoading: false,
        errorMessage: err.errorMessage,
      )),
      (_) {
        _startResendCooldown();
        emit(state.copyWith(
          isLoading: false,
          feedbackMessage: sentMessage,
        ));
      },
    );
  }

  Future<void> verifyOtp({
    required String token,
    required String verifiedMessage,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await _authRepo.verifyPasswordResetOtp(
      email: state.email,
      token: token.trim(),
    );
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isLoading: false,
        errorMessage: err.errorMessage,
      )),
      (_) {
        _stopResendTimer();
        emit(state.copyWith(
          step: 3,
          isLoading: false,
          feedbackMessage: verifiedMessage,
        ));
      },
    );
  }

  Future<void> updatePassword({
    required String newPassword,
    required String successMessage,
  }) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      clearFeedback: true,
    ));

    final result = await _authRepo.updatePassword(newPassword: newPassword);
    if (isClosed) return;

    result.fold(
      (err) => emit(state.copyWith(
        isLoading: false,
        errorMessage: err.errorMessage,
      )),
      (_) => emit(state.copyWith(
        isLoading: false,
        isCompleted: true,
        feedbackMessage: successMessage,
      )),
    );
  }

  void goToStep(int step) {
    if (step < 1 || step > 3 || state.isLoading) return;
    emit(state.copyWith(
      step: step,
      clearError: true,
      clearFeedback: true,
    ));
  }

  void _startResendCooldown() {
    _stopResendTimer();
    emit(state.copyWith(resendSeconds: 60));
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (isClosed) {
        _stopResendTimer();
        return;
      }
      if (state.resendSeconds > 1) {
        emit(state.copyWith(resendSeconds: state.resendSeconds - 1));
      } else {
        _stopResendTimer();
        emit(state.copyWith(resendSeconds: 0));
      }
    });
  }

  void _stopResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = null;
  }

  @override
  Future<void> close() {
    _stopResendTimer();
    return super.close();
  }
}
