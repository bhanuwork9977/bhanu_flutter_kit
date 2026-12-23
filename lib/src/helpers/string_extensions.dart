/// Helpful extensions on non-nullable [String].
extension StringExtensions on String {
  /// Capitalizes the first letter of the string.
  String get capitalize {
    final trimmed = trim();
    if (trimmed.isEmpty) return this;
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  /// Capitalizes the first letter of every word.
  String get titleCase {
    final trimmed = trim();
    if (trimmed.isEmpty) return this;
    return trimmed
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? ''
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  /// Returns up to [maxChars] initials from a name (e.g. "Bhanu Singh" -> "BS").
  String initials({int maxChars = 2}) {
    final parts = trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    return parts.take(maxChars).map((p) => p[0].toUpperCase()).join();
  }

  /// Truncates the string to [maxLength] characters with an optional [suffix].
  String truncate(int maxLength, {String suffix = '...'}) {
    if (length <= maxLength) return this;
    if (maxLength <= suffix.length) return suffix.substring(0, maxLength);
    return substring(0, maxLength - suffix.length) + suffix;
  }

  /// Returns `true` if the string contains only whitespace or is empty.
  bool get isBlank => trim().isEmpty;

  /// Returns `true` if the string has at least one non-whitespace character.
  bool get isNotBlank => trim().isNotEmpty;
}

/// Helpful extensions on nullable [String?].
extension NullableStringExtensions on String? {
  /// Returns `true` if the string is `null`, empty, or only whitespace.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;

  /// Returns `true` if the string is non-null and has non-whitespace text.
  bool get isNotNullOrBlank => !isNullOrBlank;

  /// Returns [fallback] when the string is `null` or blank.
  String orDefault(String fallback) => isNullOrBlank ? fallback : this!.trim();
}
