part of 'forgot_password_cubit.dart';

class ForgotPasswordState {
  const ForgotPasswordState({
    this.step = 1,
    this.email = '',
    this.isLoading = false,
    this.resendSeconds = 0,
    this.isCompleted = false,
    this.errorMessage,
    this.feedbackMessage,
  });

  final int step;
  final String email;
  final bool isLoading;
  final int resendSeconds;
  final bool isCompleted;
  final String? errorMessage;
  final String? feedbackMessage;

  bool get canResend => resendSeconds == 0 && !isLoading;

  ForgotPasswordState copyWith({
    int? step,
    String? email,
    bool? isLoading,
    int? resendSeconds,
    bool? isCompleted,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return ForgotPasswordState(
      step: step ?? this.step,
      email: email ?? this.email,
      isLoading: isLoading ?? this.isLoading,
      resendSeconds: resendSeconds ?? this.resendSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }
}
