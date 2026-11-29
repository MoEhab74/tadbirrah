part of 'household_cubit.dart';

enum HouseholdStatus { initial, loading, loaded, updating, failure }

class HouseholdState {
  final HouseholdStatus status;
  final HouseholdModel? household;
  final String? errorMessage;

  const HouseholdState({
    this.status = HouseholdStatus.initial,
    this.household,
    this.errorMessage,
  });

  HouseholdState copyWith({
    HouseholdStatus? status,
    HouseholdModel? household,
    String? errorMessage,
  }) {
    return HouseholdState(
      status: status ?? this.status,
      household: household ?? this.household,
      errorMessage: errorMessage,
    );
  }
}
