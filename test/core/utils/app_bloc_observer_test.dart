import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/utils/app_bloc_observer.dart';
import 'package:rydr/core/utils/app_logger.dart';

class _MockLogger extends Mock implements AppLogger {}

class _TestCubit extends Cubit<int> {
  _TestCubit() : super(0);

  void fail() => addError(StateError('boom'), StackTrace.current);
}

void main() {
  late _MockLogger logger;
  late BlocObserver previous;

  setUp(() {
    logger = _MockLogger();
    previous = Bloc.observer;
    Bloc.observer = AppBlocObserver(logger);
  });

  tearDown(() => Bloc.observer = previous);

  test('logs errors with the bloc type', () async {
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    final cubit = _TestCubit();

    cubit.fail();

    verify(
      () => logger.error(
        any(that: contains('_TestCubit')),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
    await cubit.close();
  });
}
