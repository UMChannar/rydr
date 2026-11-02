import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_state.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';

class RoleSelectCubit extends Cubit<RoleSelectState> {
  RoleSelectCubit({required this._setUserRole})
    : super(const RoleSelectState());

  final SetUserRole _setUserRole;

  void roleSelected(UserRole role) {
    if (state.isBusy) return;
    emit(state.copyWith(selected: role));
  }

  Future<void> submitted({required String uid}) async {
    if (state.isBusy) return;
    emit(state.copyWith(status: RoleSelectStatus.submitting));
    final result = await _setUserRole(
      SetUserRoleParams(uid: uid, role: state.selected),
    );
    emit(switch (result) {
      Ok() => state.copyWith(status: RoleSelectStatus.success),
      Err(:final failure) => state.copyWith(
        status: RoleSelectStatus.failure,
        failure: failure,
      ),
    });
  }
}
