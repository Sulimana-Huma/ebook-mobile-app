class BookVolume {
  final int volumeId;
  final int mainBookId;
  final int vendorId;
  final String title;
  final double price;
  final String? bookPath;
  final String? bookCoverPath;
  final String? description;
  final String? createdAt;
  final String filePath;
  final String bookCover;

  BookVolume({
    required this.volumeId,
    required this.mainBookId,
    required this.vendorId,
    required this.title,
    required this.price,
    this.bookPath,
    this.bookCoverPath,
    this.description,
    this.createdAt,
    required this.filePath,
    required this.bookCover,
  });

  factory BookVolume.fromJson(Map<String, dynamic> json) {
    return BookVolume(
      volumeId: json['volumeId'] ?? json['id'] ?? 0,
      mainBookId: json['mainBookId'] ?? 0,
      vendorId: json['vendorId'] ?? 0,
      title: json['title'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      bookPath: json['bookPath'],
      bookCoverPath: json['bookCoverPath'],
      description: json['description'],
      createdAt: json['createdAt']?.toString(),
      filePath: json['filePath'] ?? '',
      bookCover: json['bookCover'] ?? '',
    );
  }

  /// Convert to Book so the existing reader screen works
  Book toBook() {
    return Book(
      bookId: volumeId,
      vendorId: vendorId,
      title: title,
      price: price,
      filePath: filePath,
      bookCover: bookCover,
      createdAt: createdAt,
    );
  }
}

import 'book.dart'; // add at top of file