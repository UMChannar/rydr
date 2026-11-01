import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';

class WatchAuthState implements StreamUseCase<AuthUser?, NoParams> {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  @override
  Stream<Result<AuthUser?>> call(NoParams params) =>
      _repository.watchAuthState();
}
