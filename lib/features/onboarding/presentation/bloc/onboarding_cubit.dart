import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit({required this._completeOnboarding})
    : super(const OnboardingState());

  final CompleteOnboarding _completeOnboarding;

  void pageChanged(int index) => emit(state.copyWith(pageIndex: index));

  /// Used by both Skip and Get started. Ignored while already completing or
  /// completed. Always ends in `completed`: a failed flag write only means the
  /// slides may show again next launch, so it must not block sign-in.
  Future<void> completeRequested() async {
    if (state.status == OnboardingStatus.completing ||
        state.status == OnboardingStatus.completed) {
      return;
    }
    emit(state.copyWith(status: OnboardingStatus.completing));
    final result = await _completeOnboarding(const NoParams());
    emit(switch (result) {
      Ok() => state.copyWith(status: OnboardingStatus.completed),
      Err(:final failure) => state.copyWith(
        status: OnboardingStatus.completed,
        failure: failure,
      ),
    });
  }
}
