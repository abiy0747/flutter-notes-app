

class Note {
  String title;
  String content;
  String category;
  String date;       // store date as String for simplicity
  int colorValue;    // store Color as int

  Note({
    required this.title,
    required this.content,
    required this.category,
    required this.date,
    required this.colorValue,
  });

  // Convert Note object to JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'content': content,
      'category': category,
      'date': date,
      'colorValue': colorValue,
    };
  }

  // Convert JSON to Note object
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      title: json['title'],
      content: json['content'],
      category: json['category'],
      date: json['date'],
      colorValue: json['colorValue'],
    );
  }
}