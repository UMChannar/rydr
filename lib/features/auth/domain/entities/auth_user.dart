import 'package:equatable/equatable.dart';

class AuthUser extends Equatable {
  const AuthUser({required this.uid, required this.phoneNumber});

  final String uid;

  /// E.164 format.
  final String phoneNumber;

  @override
  List<Object?> get props => [uid, phoneNumber];
}
