/// The filter of the catalogue — sent to the API as `?subject=`.
enum BookSubject {
  fantasy('fantasy', 'Fantasy'),
  scienceFiction('science_fiction', 'Sci-fi'),
  mystery('mystery', 'Mystery'),
  romance('romance', 'Romance'),
  history('history', 'History'),
  biography('biography', 'Biography');

  const BookSubject(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// For a value read from shared_preferences: unknown → the default.
  static BookSubject fromName(String? name) => values.firstWhere(
    (s) => s.name == name,
    orElse: () => BookSubject.fantasy,
  );
}
