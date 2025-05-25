class AccountDeletionException implements Exception {
  final String message;
  AccountDeletionException(this.message);

  @override
  String toString() => 'AccountDeletionException: $message';
}
