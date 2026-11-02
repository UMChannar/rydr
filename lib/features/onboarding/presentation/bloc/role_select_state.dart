import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

enum RoleSelectStatus { initial, submitting, success, failure }

final class RoleSelectState extends Equatable {
  const RoleSelectState({
    this.selected = UserRole.rider,
    this.status = RoleSelectStatus.initial,
    this.failure,
  });

  final UserRole selected;
  final RoleSelectStatus status;
  final Failure? failure;

  /// True while the request runs and after it succeeded (the role guard then
  /// moves the user on), so the button never flashes back to enabled.
  bool get isBusy =>
      status == RoleSelectStatus.submitting ||
      status == RoleSelectStatus.success;

  /// Omitting [failure] clears it.
  RoleSelectState copyWith({
    UserRole? selected,
    RoleSelectStatus? status,
    Failure? failure,
  }) => RoleSelectState(
    selected: selected ?? this.selected,
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [selected, status, failure];
}
