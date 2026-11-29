import 'package:rydr/core/error/exceptions.dart';

/// Thrown when a ride already has the review being written.
final class AlreadyRatedException extends ServerException {
  const AlreadyRatedException() : super('Already rated');
}
