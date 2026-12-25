import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/assessment.dart';
import '../../domain/models/talk_deck.dart';

/// The Items and Advice shipped in assets/content (docs/ASSESSMENT.md).
/// Parsed once per language and kept in memory.
class ContentRepository {
  ContentRepository([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _assessments = <String, Future<AssessmentContent>>{};
  final _advice = <String, Future<AdviceLibrary>>{};
  final _talkDecks = <String, Future<TalkDeck>>{};

  static String _lang(String locale) => locale == 'zh' ? 'zh' : 'en';

  Future<AssessmentContent> assessment(String locale) =>
      _assessments.putIfAbsent(
        _lang(locale),
        () async => AssessmentContent.fromJson(
          await _json('assets/content/assessment.${_lang(locale)}.json'),
        ),
      );

  Future<AdviceLibrary> advice(String locale) => _advice.putIfAbsent(
    _lang(locale),
    () async => AdviceLibrary.fromJson(
      await _json('assets/content/advice.${_lang(locale)}.json'),
    ),
  );

  Future<TalkDeck> talkDeck(String locale) => _talkDecks.putIfAbsent(
    _lang(locale),
    () async => TalkDeck.fromJson(
      await _json('assets/content/talk_deck.${_lang(locale)}.json'),
    ),
  );

  // Not loadString: above 50 KB it decodes in an isolate, which never
  // completes in widget tests. Files are read once, so main-thread decoding is fine.
  Future<Map<String, dynamic>> _json(String path) async =>
      jsonDecode(utf8.decode(Uint8List.sublistView(await _bundle.load(path))))
          as Map<String, dynamic>;
}
