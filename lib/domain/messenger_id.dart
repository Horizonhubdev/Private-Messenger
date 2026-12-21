class MessengerId {
  MessengerId._();

  // Accept legacy 40-bit IDs during migration; all newly issued IDs use 80 bits.
  static final RegExp _pattern = RegExp(r'^PM-(?:[A-F0-9]{10}|[A-F0-9]{20})$');

  static bool isValid(String value) => _pattern.hasMatch(value.trim().toUpperCase());

  static String normalize(String value) {
    final normalized = value.trim().toUpperCase();
    if (!_pattern.hasMatch(normalized)) {
      throw const FormatException('Enter a valid Messenger ID, such as PM-0123456789ABCDEF0123.');
    }
    return normalized;
  }
}
