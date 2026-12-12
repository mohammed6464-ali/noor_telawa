import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'mushaf_models.dart';

class MushafBookmark {
  final int page;

  /// Set when the bookmark was added from a verse rather than the whole page.
  final VerseKey? verse;
  final DateTime createdAt;

  const MushafBookmark({required this.page, this.verse, required this.createdAt});

  factory MushafBookmark.fromJson(Map<String, dynamic> j) => MushafBookmark(
    page: j['page'] as int,
    verse: j['verse'] == null ? null : VerseKey.parse(j['verse'] as String),
    createdAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int),
  );

  Map<String, dynamic> toJson() => {
    'page': page,
    if (verse != null) 'verse': verse.toString(),
    'at': createdAt.millisecondsSinceEpoch,
  };
}

/// Last read page and bookmarks, persisted locally.
class ReadingProgress extends ChangeNotifier {
  ReadingProgress._();

  static final ReadingProgress instance = ReadingProgress._();

  static const _lastPageKey = 'mushaf_last_page';
  static const _bookmarksKey = 'mushaf_bookmarks';

  int? _lastPage;
  List<MushafBookmark> _bookmarks = const [];
  Future<void>? _loading;

  int? get lastPage => _lastPage;
  List<MushafBookmark> get bookmarks => _bookmarks;

  Future<void> load() {
    return _loading ??= () async {
      final prefs = await SharedPreferences.getInstance();
      _lastPage = prefs.getInt(_lastPageKey);
      final raw = prefs.getString(_bookmarksKey);
      if (raw != null) {
        _bookmarks = (json.decode(raw) as List)
            .map((e) => MushafBookmark.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      notifyListeners();
    }();
  }

  Future<void> setLastPage(int page) async {
    if (_lastPage == page) return;
    _lastPage = page;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastPageKey, page);
  }

  bool isPageBookmarked(int page) =>
      _bookmarks.any((b) => b.page == page && b.verse == null);

  bool isVerseBookmarked(VerseKey verse) => _bookmarks.any((b) => b.verse == verse);

  Future<void> togglePageBookmark(int page) {
    if (isPageBookmarked(page)) {
      _bookmarks = _bookmarks.where((b) => !(b.page == page && b.verse == null)).toList();
    } else {
      _bookmarks = [MushafBookmark(page: page, createdAt: DateTime.now()), ..._bookmarks];
    }
    return _save();
  }

  Future<void> toggleVerseBookmark(VerseKey verse, int page) {
    if (isVerseBookmarked(verse)) {
      _bookmarks = _bookmarks.where((b) => b.verse != verse).toList();
    } else {
      _bookmarks = [MushafBookmark(page: page, verse: verse, createdAt: DateTime.now()), ..._bookmarks];
    }
    return _save();
  }

  Future<void> removeBookmark(MushafBookmark bookmark) {
    _bookmarks = _bookmarks.where((b) => !identical(b, bookmark)).toList();
    return _save();
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bookmarksKey, json.encode(_bookmarks.map((b) => b.toJson()).toList()));
  }
}
