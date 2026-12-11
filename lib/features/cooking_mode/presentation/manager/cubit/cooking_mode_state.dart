part of 'cooking_mode_cubit.dart';

class CookingModeState {
  final RecipeModel? recipe;
  final int servings;
  final int currentStepIndex;
  final int stepTotalSeconds;
  final int remainingSeconds;
  final bool isTimerRunning;
  final bool isCompleting;
  final bool isCompleted;
  final String? latestNote;
  final String? feedbackMessage;
  final String? errorMessage;

  const CookingModeState({
    this.recipe,
    this.servings = 4,
    this.currentStepIndex = 0,
    this.stepTotalSeconds = 300,
    this.remainingSeconds = 300,
    this.isTimerRunning = false,
    this.isCompleting = false,
    this.isCompleted = false,
    this.latestNote,
    this.feedbackMessage,
    this.errorMessage,
  });

  List<String> get steps => recipe?.steps ?? const [];

  int get totalSteps => steps.length;

  String get currentStepText {
    if (steps.isEmpty || currentStepIndex >= steps.length) return '';
    return steps[currentStepIndex];
  }

  bool get isFirstStep => currentStepIndex == 0;

  bool get isLastStep => totalSteps > 0 && currentStepIndex == totalSteps - 1;

  double get progress =>
      totalSteps == 0 ? 0 : (currentStepIndex + 1) / totalSteps;

  int get stepMinutes => (stepTotalSeconds / 60).round();

  /// Formats [remainingSeconds] as MM:SS (e.g. "10:00", "04:35").
  String get formattedTimer {
    final mins = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  double get scaleFactor {
    final base = recipe?.baseServings ?? 4;
    return servings / (base > 0 ? base : 4);
  }

  CookingModeState copyWith({
    RecipeModel? recipe,
    int? servings,
    int? currentStepIndex,
    int? stepTotalSeconds,
    int? remainingSeconds,
    bool? isTimerRunning,
    bool? isCompleting,
    bool? isCompleted,
    String? latestNote,
    String? feedbackMessage,
    bool clearFeedback = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CookingModeState(
      recipe: recipe ?? this.recipe,
      servings: servings ?? this.servings,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      stepTotalSeconds: stepTotalSeconds ?? this.stepTotalSeconds,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isTimerRunning: isTimerRunning ?? this.isTimerRunning,
      isCompleting: isCompleting ?? this.isCompleting,
      isCompleted: isCompleted ?? this.isCompleted,
      latestNote: latestNote ?? this.latestNote,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
