import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Something went wrong on our side. Please try again.',
  ]);
}

final class CacheFailure extends Failure {
  const CacheFailure([
    super.message = "We couldn't load your saved data. Please try again.",
  ]);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message =
        'No internet connection. Check your connection and try again.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([
    super.message = "We couldn't sign you in. Please try again.",
  ]);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
