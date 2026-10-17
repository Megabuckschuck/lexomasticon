/// The format token replaced by the number in the entry-counter strings.
const String kCountToken = '{count}';

/// Formats an entry count with the singular/plural templates from the
/// design config. A null [count] (not known yet) returns [placeholder].
String formatCount(
  int? count, {
  required String one,
  required String many,
  required String placeholder,
}) {
  if (count == null) {
    return placeholder;
  }
  final String template = count == 1 ? one : many;
  return template.replaceAll(kCountToken, count.toString());
}
