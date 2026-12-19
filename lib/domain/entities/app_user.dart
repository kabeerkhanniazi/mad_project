/// The signed-in account.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  final String uid;
  final String email;

  /// Empty when the account has no name yet.
  final String displayName;
}
