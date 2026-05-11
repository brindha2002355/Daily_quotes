// repositories/content_repository.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class ContentRepository {
  static List<Map<String, dynamic>>? _quotes;
  static List<Map<String, dynamic>>? _versesEn;
  static List<Map<String, dynamic>>? _versesTa;

  // ── INIT ────────────────────────────────────────────────────────
  static Future<void> init() async {
    final qRaw = await rootBundle.loadString('assets/quotes.json');
    final eRaw = await rootBundle.loadString('assets/bible_verses_english.json');
    final tRaw = await rootBundle.loadString('assets/bible_verses_tamil.json');

    final qData = json.decode(qRaw) as Map<String, dynamic>;
    _quotes = [];
    for (final section in (qData['sections'] as List)) {
      for (final m in (section['meditations'] as List)) {
        _quotes!.add({
          'number': m['number'],
          'text': m['meditation'],
          // ✅ preview - 2 words மட்டும்
          'preview': _firstWords(m['meditation'] as String, 2),
          'section': section['section'],
        });
      }
    }

    _versesEn = List<Map<String, dynamic>>.from(json.decode(eRaw));
    // ✅ Each verse-க்கும் preview add பண்ணுங்க
    _versesEn = _versesEn!.map((v) => {
      ...v,
      'preview': _firstWords(v['text'] as String, 2),
    }).toList();

    _versesTa = List<Map<String, dynamic>>.from(json.decode(tRaw));
    _versesTa = _versesTa!.map((v) => {
      ...v,
      'preview': _firstWords(v['text'] as String, 2),
    }).toList();

    print("✅ CONTENT LOADED - quotes: ${_quotes!.length}, EN: ${_versesEn!.length}, TA: ${_versesTa!.length}");
  }

  // ✅ 2 words மட்டும் return பண்ணும்
  static String _firstWords(String text, int wordCount) {
    final words = text.split(' ');
    if (words.length <= wordCount) return text;
    return '${words.take(wordCount).join(' ')}...';
  }

  // ── QUOTES ──────────────────────────────────────────────────────
  static Map<String, dynamic> getQuote(int index) =>
      _quotes![index % _quotes!.length];

  // ✅ Preview மட்டும் return பண்ணும்
  static String getQuotePreview(int index) =>
      _quotes![index % _quotes!.length]['preview'] as String;

  static int get quoteCount => _quotes?.length ?? 400;

  // ── ENGLISH BIBLE ───────────────────────────────────────────────
  static Map<String, dynamic> getVerseEn(int index) =>
      _versesEn![index % _versesEn!.length];

  static String getVerseEnPreview(int index) =>
      _versesEn![index % _versesEn!.length]['preview'] as String;

  static int get verseEnCount => _versesEn?.length ?? 1;

  static String formatVerseEnRef(Map<String, dynamic> v) =>
      '${v['book']} ${v['chapter']}:${v['verse']}';

  // ── TAMIL BIBLE ─────────────────────────────────────────────────
  static Map<String, dynamic> getVerseTa(int index) =>
      _versesTa![index % _versesTa!.length];

  static String getVerseTaPreview(int index) =>
      _versesTa![index % _versesTa!.length]['preview'] as String;

  static int get verseTaCount => _versesTa?.length ?? 1;

  static String formatVerseTaRef(Map<String, dynamic> v) =>
      '${v['book']} ${v['chapter']}:${v['verse']}';

  // ── RANDOM INDEX ────────────────────────────────────────────────
  static int randomIndex({
    required int count,
    required int lastIndex,
  }) {
    if (count <= 1) return 0;
    int next;
    do {
      next = Random().nextInt(count);
    } while (next == lastIndex);
    return next;
  }

  // ── NULL CHECK ──────────────────────────────────────────────────
  static bool get isInitialized =>
      _quotes != null && _versesEn != null && _versesTa != null;
}