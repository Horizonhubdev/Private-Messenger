class MessengerId {
  MessengerId._();
  static final RegExp _pattern = RegExp(r'^PM-[A-F0-9]{10}$');

  static bool isValid(String value) => _pattern.hasMatch(value.trim().toUpperCase());

  static String normalize(String value) {
    final normalized = value.trim().toUpperCase();
    if (!_pattern.hasMatch(normalized)) {
      throw const FormatException('Enter a valid Messenger ID, such as PM-0123456789.');
    }
    return normalized;
  }
}
