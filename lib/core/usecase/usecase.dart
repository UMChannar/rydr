import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/result.dart';

abstract interface class UseCase<T, P> {
  Future<Result<T>> call(P params);
}

abstract interface class StreamUseCase<T, P> {
  Stream<Result<T>> call(P params);
}

final class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
