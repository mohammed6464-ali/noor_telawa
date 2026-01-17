class HadithModel {
  final String book;
  final int chapterNumber;
  final String chapterTitle;
  final String arabicText;
  final String englishText;
  final String reference;
  final String inBookRef;

  HadithModel({
    required this.book,
    required this.chapterNumber,
    required this.chapterTitle,
    required this.arabicText,
    required this.englishText,
    required this.reference,
    required this.inBookRef,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) {
    return HadithModel(
      book: json['Book'] ?? '',
      chapterNumber: json['Chapter_Number'] ?? 0,
      chapterTitle: json['Chapter_Title_Arabic'] ?? '',
      arabicText: json['Arabic_Text'] ?? '',
      englishText: json['English_Text'] ?? '',
      reference: json['Reference'] ?? '',
      inBookRef: json['In-book reference'] ?? '',
    );
  }
}
