import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';

class SaveUserProfileParams extends Equatable {
  const SaveUserProfileParams({required this.uid, required this.draft});

  final String uid;
  final ProfileDraft draft;

  @override
  List<Object?> get props => [uid, draft];
}
