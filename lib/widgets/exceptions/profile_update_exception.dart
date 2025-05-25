class ProfileUpdateException implements Exception {
  final String message;
  ProfileUpdateException(this.message);

  @override
  String toString() => 'ProfileUpdateException: $message';
}
