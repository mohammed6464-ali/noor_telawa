class SurahModel {
  final int id;
  final String titleAr;
  final String titleEn;
  final int count;
  final String type;

  SurahModel({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.count,
    required this.type,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    final rawIndex = json['index'];
    final id = rawIndex is int
        ? rawIndex
        : int.parse(rawIndex.toString());
    return SurahModel(
      id: id,
      titleAr: json['titleAr'] as String,
      titleEn: json['title'] as String,
      count: json['count'] as int,
      type: json['type'] as String,
    );
  }
}
