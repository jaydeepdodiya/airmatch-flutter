import 'result.dart';
import 'failure_mapper.dart';

/// Wraps repository datasource calls — catches exceptions, returns [Result].
Future<Result<T>> runGuarded<T>(Future<T> Function() action) async {
  try {
    return Success(await action());
  } catch (error) {
    return Failed(mapExceptionToFailure(error));
  }
}

Future<Result<void>> runGuardedVoid(Future<void> Function() action) async {
  try {
    await action();
    return const Success(null);
  } catch (error) {
    return Failed(mapExceptionToFailure(error));
  }
}
