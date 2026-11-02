import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';

enum OnboardingStatus { initial, completing, completed, failure }

final class OnboardingState extends Equatable {
  const OnboardingState({
    this.pageIndex = 0,
    this.status = OnboardingStatus.initial,
    this.failure,
  });

  static const pageCount = 3;

  final int pageIndex;
  final OnboardingStatus status;
  final Failure? failure;

  bool get isLastPage => pageIndex == pageCount - 1;

  /// Omitting [failure] clears it.
  OnboardingState copyWith({
    int? pageIndex,
    OnboardingStatus? status,
    Failure? failure,
  }) => OnboardingState(
    pageIndex: pageIndex ?? this.pageIndex,
    status: status ?? this.status,
    failure: failure,
  );

  @override
  List<Object?> get props => [pageIndex, status, failure];
}
