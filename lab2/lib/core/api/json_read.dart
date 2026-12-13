/// Typed reads from a JSON object. A wrong type is a [FormatException]
/// that names the field — the repository turns it into a
/// BadResponseException("shelf: field "pagesRead": expected num, got String").
/// No `!`, no bare `as` on server data.
extension JsonRead on Map<String, dynamic> {
  /// A field that must be there with type [T].
  T req<T extends Object>(String key) {
    final v = this[key];
    if (v is T) return v;
    throw FormatException(_wrong<T>(key, v));
  }

  /// A field that may be missing or null.
  T? opt<T extends Object>(String key) {
    final v = this[key];
    if (v == null || v is T) return v as T?;
    throw FormatException(_wrong<T>(key, v));
  }

  /// A list whose every element is a [T]; missing or null → empty.
  List<T> listOf<T extends Object>(String key) {
    final v = this[key];
    if (v == null) return const [];
    if (v is! List<dynamic>) throw FormatException(_wrong<List<T>>(key, v));
    return [
      for (final (i, e) in v.indexed)
        if (e is T) e else throw FormatException(_wrong<T>('$key[$i]', e)),
    ];
  }

  static String _wrong<T>(String key, Object? v) =>
      'field "$key": expected $T, got ${v.runtimeType}';
}
