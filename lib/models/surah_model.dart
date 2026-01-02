class SurahModel {
  final String titleAr;
  final String titleEn;
  final int count;
  final String type;

  SurahModel({
    required this.titleAr,
    required this.titleEn,
    required this.count,
    required this.type,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      titleAr: json['titleAr'],
      titleEn: json['title'],
      count: json['count'],
      type: json['type'],
    );
  }
}
