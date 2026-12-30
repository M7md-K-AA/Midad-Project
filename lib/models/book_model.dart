/// Lightweight UI model for a library book.
/// Backend DTOs / BLoC states can replace this model later.
class Book {
  final String id;
  final String title;
  final String? originalTitle;
  final String author;
  final String category;
  final String? coverUrl;
  final double rating;
  final int ratingsCount;
  final int copiesAvailable;
  final int loanDays;
  final String shelf;
  final String language;
  final int editionYear;
  final double price;
  final String synopsis;

  const Book({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.author,
    required this.category,
    this.coverUrl,
    required this.rating,
    this.ratingsCount = 0,
    required this.copiesAvailable,
    this.loanDays = 14,
    required this.shelf,
    required this.language,
    this.editionYear = 2024,
    this.price = 0.0,
    this.synopsis = '',
  });

  bool get isAvailable => copiesAvailable > 0;
}
