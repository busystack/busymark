/// An odd run of backslashes escapes the following Markdown delimiter.
/// [start] limits the scan to the current inline field.
bool isMarkdownEscaped(String source, int offset, {int start = 0}) {
  var cursor = offset;
  while (cursor > start && source.codeUnitAt(cursor - 1) == 0x5c) {
    cursor--;
  }
  return (offset - cursor).isOdd;
}
