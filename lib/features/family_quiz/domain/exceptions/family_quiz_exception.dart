class FamilyQuizException implements Exception {
  FamilyQuizException(this.message);

  final String message;

  @override
  String toString() => 'FamilyQuizException(message: $message)';
}
