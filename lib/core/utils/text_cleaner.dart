class TextCleaner {
  TextCleaner._();

  static String sanitize(String input) {
    String value = input
        .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), ' ')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    value = value.replaceAll(RegExp(r'\n{3,}'), '\n\n');
    value = value.replaceAll(RegExp(r'[ \t]+'), ' ');
    return value.trim();
  }

  static String clampLength(String input, int maxLength) {
    if (input.length <= maxLength) {
      return input;
    }
    return input.substring(0, maxLength);
  }
}
