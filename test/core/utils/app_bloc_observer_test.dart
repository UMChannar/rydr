import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/utils/app_bloc_observer.dart';
import 'package:rydr/core/utils/app_logger.dart';

class _MockLogger extends Mock implements AppLogger {}

class _TestCubit extends Cubit<int> {
  _TestCubit() : super(0);

  void fail() => addError(StateError('boom'), StackTrace.current);

  void failWith(Object error) => addError(error, StackTrace.current);
}

sealed class _TestEvent {}

final class _Ping extends _TestEvent {}

class _TestBloc extends Bloc<_TestEvent, int> {
  _TestBloc() : super(0) {
    on<_Ping>((event, emit) => emit(state + 1));
  }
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

  test('does not pass a non-AppException error object', () async {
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
        '_TestCubit error: StateError',
        error: null,
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
    await cubit.close();
  });

  test('passes an AppException error object', () async {
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    const exception = CacheException('x');
    final cubit = _TestCubit();

    cubit.failWith(exception);

    verify(
      () => logger.error(
        any(),
        error: exception,
        stackTrace: any(named: 'stackTrace'),
      ),
    ).called(1);
    await cubit.close();
  });

  test('logs the bloc and event types on events', () async {
    when(() => logger.debug(any())).thenReturn(null);
    final bloc = _TestBloc();

    bloc.add(_Ping());
    await Future<void>.delayed(Duration.zero);

    verify(() => logger.debug('_TestBloc <- _Ping')).called(1);
    await bloc.close();
  });
}
