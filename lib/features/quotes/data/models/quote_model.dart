import '../../domain/entities/quote.dart';

class QuoteModel extends Quote {
  const QuoteModel({
    required super.id,
    required super.content,
    required super.author,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      content: json['q'] ?? json['content'] ?? '',
      author: json['a'] ?? json['author'] ?? 'Unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': author,
    };
  }

  QuoteModel copyWith({
    String? id,
    String? content,
    String? author,
  }) {
    return QuoteModel(
      id: id ?? this.id,
      content: content ?? this.content,
      author: author ?? this.author,
    );
  }
}
