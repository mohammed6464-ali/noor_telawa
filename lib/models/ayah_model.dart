class PageAyahRange {
  final int surah;
  final int start;
  final int end;

  PageAyahRange({
    required this.surah,
    required this.start,
    required this.end,
  });

  factory PageAyahRange.fromJson(Map<String, dynamic> json) {
    return PageAyahRange(
      surah: json['surah'],
      start: json['start'],
      end: json['end'],
    );
  }
}
