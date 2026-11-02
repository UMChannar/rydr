sealed class UserProfileEvent {
  const UserProfileEvent();
}

/// Starts following the signed-in user and loads their profile.
final class UserProfileSubscriptionRequested extends UserProfileEvent {
  const UserProfileSubscriptionRequested();
}

final class UserProfileUidChanged extends UserProfileEvent {
  const UserProfileUidChanged(this.uid);

  final String? uid;
}

final class UserProfileRetryRequested extends UserProfileEvent {
  const UserProfileRetryRequested();
}
