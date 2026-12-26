bool sameStringMap(Map<String, String?> first, Map<String, String?> second) {
  if (identical(first, second)) return true;
  if (first.length != second.length) {
    return false;
  }
  for (final entry in first.entries) {
    if (!second.containsKey(entry.key) || second[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
