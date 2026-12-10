import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:tadbirrah/core/shared/household/data/models/household_model.dart';
import 'package:tadbirrah/core/shared/household/data/repos/household_repo.dart';

part 'household_state.dart';

class HouseholdCubit extends Cubit<HouseholdState> {
  final HouseholdRepo _householdRepo;
  late final StreamSubscription<HouseholdModel> _householdSub;

  HouseholdCubit({required HouseholdRepo householdRepo})
      : _householdRepo = householdRepo,
        super(const HouseholdState()) {
    _householdSub = _householdRepo.onHouseholdChanged.listen((updated) {
      if (!isClosed) {
        setHousehold(updated);
      }
    });
  }

  Future<void> loadHousehold() async {
    emit(state.copyWith(status: HouseholdStatus.loading));
    final result = await _householdRepo.getHousehold();
    if (isClosed) return;
    result.fold(
      (error) => emit(state.copyWith(
        status: HouseholdStatus.failure,
        errorMessage: error.errorMessage,
      )),
      (household) => emit(state.copyWith(
        status: HouseholdStatus.loaded,
        household: household,
      )),
    );
  }

  Future<bool> updateHousehold(HouseholdModel updated) async {
    emit(state.copyWith(status: HouseholdStatus.updating));
    final result = await _householdRepo.updateHousehold(updated);
    if (isClosed) return false;
    return result.fold(
      (error) {
        emit(state.copyWith(
          status: HouseholdStatus.failure,
          errorMessage: error.errorMessage,
        ));
        return false;
      },
      (household) {
        emit(state.copyWith(
          status: HouseholdStatus.loaded,
          household: household,
        ));
        return true;
      },
    );
  }

  void setHousehold(HouseholdModel household) {
    emit(state.copyWith(
      status: HouseholdStatus.loaded,
      household: household,
    ));
  }

  @override
  Future<void> close() {
    _householdSub.cancel();
    return super.close();
  }
}
