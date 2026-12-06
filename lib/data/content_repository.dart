import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

typedef AssetLoader = Future<String> Function(String path);

/// Reads the bundled prayer content. Via Sacra collections are listed in
/// [viaSacraFiles] in display order; a collection without stations (texts not
/// received yet) is shown as "em breve".
///
/// Texts are read in [language] from `assets/i18n/<language>/` when that
/// translation exists, otherwise in Portuguese from `assets/data/`; each
/// object records which one it got ([contentLanguageKey]).
final class ContentRepository {
  ContentRepository({AssetLoader? loadAsset, String language = 'pt'})
    : _load = loadAsset ?? rootBundle.loadString,
      _language = language;

  final AssetLoader _load;
  String _language;

  String get language => _language;

  /// Switching language drops what was read in the previous one.
  set language(String value) {
    if (value == _language) return;
    _language = value;
    _sets = null;
    _collections = null;
    _anthologies = null;
    _guide = null;
    _saints = null;
    _credits = null;
  }

  /// [path] is the Portuguese file (`assets/data/x.json`).
  Future<Map<String, dynamic>> _json(String path) async {
    if (_language != 'pt') {
      final translated = path.replaceFirst(
        'assets/data/',
        'assets/i18n/$_language/',
      );
      try {
        final json =
            jsonDecode(await _load(translated)) as Map<String, dynamic>;
        return {...json, contentLanguageKey: _language};
      } catch (_) {
        // No translation of this text: fall back to Portuguese.
      }
    }
    final json = jsonDecode(await _load(path)) as Map<String, dynamic>;
    return {...json, contentLanguageKey: 'pt'};
  }

  static const viaSacraFiles = [
    'assets/data/via_sacra_sao_josemaria.json',
    'assets/data/via_sacra_papa_francisco.json',
    'assets/data/via_sacra_melodia-santo-afonso.json',
    'assets/data/via_sacra_melodia-newman.json',
    'assets/data/via_sacra_melodia-madre-teresa.json',
    'assets/data/via_sacra_melodia-champourcin.json',
    'assets/data/via_sacra_melodia-frei-asinello.json',
    'assets/data/via_sacra_breve.json',
  ];

  static const anthologyFiles = ['assets/data/melodia_do_calvario.json'];

  List<MysterySet>? _sets;
  List<ViaSacraCollection>? _collections;
  List<ViaSacraAnthology>? _anthologies;
  Map<String, ArtworkCredit>? _credits;
  Article? _guide;
  List<SaintWork>? _saints;

  /// What the saints wrote on each mystery (read apart from contemplation).
  Future<List<SaintWork>> saintWorks() async {
    if (_saints != null) return _saints!;
    final json = await _json('assets/data/com_os_santos.json');
    return _saints = [
      for (final w in json['works'] as List)
        SaintWork.fromJson({
          ...w as Map<String, dynamic>,
          contentLanguageKey: json[contentLanguageKey],
        }),
    ];
  }

  /// "Contemplar os mistérios", drawn from Rosarium Virginis Mariae.
  Future<Article> contemplationGuide() async =>
      _guide ??= Article.fromJson(
        await _json('assets/data/guia_contemplacao.json'),
      );

  /// Painting credits keyed by image file name, with the title, date and
  /// museum in the app language (`credits_i18n.json`; Portuguese when a
  /// language is missing, the source record when the work is missing).
  Future<Map<String, ArtworkCredit>> artworkCredits() async {
    if (_credits != null) return _credits!;
    try {
      final json = jsonDecode(await _load('assets/data/credits.json')) as Map;
      Map<String, dynamic> local = const {};
      try {
        local =
            jsonDecode(await _load('assets/data/credits_i18n.json'))
                as Map<String, dynamic>;
      } catch (_) {}
      return _credits = {
        for (final e in json.entries)
          e.key as String: ArtworkCredit.fromJson({
            ...e.value as Map<String, dynamic>,
            if (local[e.key] case final Map<String, dynamic> l) ...{
              'title': l[_language] ?? l['pt'] ?? e.value['title'],
              if (l['year'] != null) 'year': l['year'],
              if (l['location'] != null) 'location': l['location'],
            },
          }),
      };
    } catch (_) {
      return _credits = const {};
    }
  }

  Future<List<ViaSacraAnthology>> anthologies() async {
    if (_anthologies != null) return _anthologies!;
    return _anthologies = [
      for (final path in anthologyFiles)
        ViaSacraAnthology.fromJson(await _json(path)),
    ];
  }

  Future<List<MysterySet>> mysterySets() async {
    if (_sets != null) return _sets!;
    final json = await _json('assets/data/rosary.json');
    return _sets = [
      for (final s in json['sets'] as List)
        MysterySet.fromJson(s as Map<String, dynamic>),
    ];
  }

  Future<List<ViaSacraCollection>> viaSacraCollections() async {
    if (_collections != null) return _collections!;
    final list = <ViaSacraCollection>[];
    for (final path in viaSacraFiles) {
      list.add(ViaSacraCollection.fromJson(await _json(path)));
    }
    list.sort((a, b) => a.order.compareTo(b.order));
    return _collections = list;
  }
}
