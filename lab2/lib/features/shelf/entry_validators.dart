/// The form's rules — plain functions, so the tests can call them.
/// Each returns the message to show under its field, or null.
abstract final class EntryValidators {
  static String? title(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Enter the title';
    if (t.length > 120) return 'At most 120 characters';
    return null;
  }

  static String? totalPages(String? v) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'A whole number';
    if (n < 1 || n > 20000) return 'Between 1 and 20000';
    return null;
  }

  /// Depends on another field: cannot have read more than the book has.
  static String? pagesRead(String? v, String? total) {
    final n = int.tryParse(v?.trim() ?? '');
    if (n == null) return 'A whole number';
    if (n < 0) return 'Cannot be negative';
    final t = int.tryParse(total?.trim() ?? '');
    if (t != null && n > t) return 'The book has only $t pages';
    return null;
  }

  static String? startedOn(DateTime? v, DateTime today) {
    if (v == null) return 'Pick a date';
    if (v.isAfter(today)) return 'Cannot be in the future';
    return null;
  }

  static String? review(String? v) =>
      (v?.length ?? 0) > 500 ? 'At most 500 characters' : null;
}
