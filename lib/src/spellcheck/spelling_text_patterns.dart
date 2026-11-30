/// Visible addresses are not prose in either Source or rich editor fields.
final spellingPlainAddress = RegExp(
  r'''(?:https?|ftp)://[^\s<>()]+|www\.[^\s<>()]+|[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}''',
  caseSensitive: false,
);

final _nonbreakingSpaces = RegExp('[\u00a0\u202f]');

/// Spelling treats these characters as word separators with the same width in
/// UTF-16, so their authored coordinates stay valid in the prose projection.
String spellingProseSpaces(String text) =>
    text.replaceAll(_nonbreakingSpaces, ' ');

// Keyboard input and program output follow the same prose policy as code.
const spellingTechnicalHtmlInlineTags = {'kbd', 'samp'};
