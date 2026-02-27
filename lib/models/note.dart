class Note {
  String title;
  String content;
  String category;
  String date;
  int colorValue;

  bool isFavorite; // for heart
  bool isDeleted;  // for Recycle Bin

  Note({
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    required this.colorValue,
    this.isFavorite = false,
    this.isDeleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'date': date,
      'colorValue': colorValue,
      'isFavorite': isFavorite,
      'isDeleted': isDeleted,
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'],
      content: json['content'],
      category: json['category'],
      date: json['date'],
      colorValue: json['colorValue'],
      isFavorite: json['isFavorite'] ?? false,
      isDeleted: json['isDeleted'] ?? false,
    );
  }
}