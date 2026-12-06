import 'dart:io';

import 'package:contemplatio/data/content_repository.dart';
import 'package:contemplatio/l10n/strings.dart';
import 'package:flutter_test/flutter_test.dart';

ContentRepository _repo(String language) => ContentRepository(
  loadAsset: (path) => File(path).readAsString(),
  language: language,
);

void main() {
  test('every language has its own mysteries and short Via Sacra', () async {
    for (final s in S.all) {
      final repo = _repo(s.code);
      final sets = await repo.mysterySets();
      expect(sets, hasLength(4), reason: s.code);
      expect(sets.every((x) => x.mysteries.length == 5), isTrue);
      final breve = (await repo.viaSacraCollections()).firstWhere(
        (c) => c.id == 'breve',
      );
      expect(breve.language, s.code, reason: 'breve in ${s.code}');
      expect(breve.stations, hasLength(14));
      expect((await repo.contemplationGuide()).language, s.code);
    }
  });

  test('texts without a translation fall back to Portuguese', () async {
    final collections = await _repo('la').viaSacraCollections();
    final josemaria = collections.firstWhere((c) => c.id == 'sao-josemaria');
    expect(josemaria.language, 'pt');
    expect(josemaria.stations, hasLength(14));
  });

  test('switching language reloads the texts', () async {
    final repo = _repo('pt');
    final pt = (await repo.mysterySets()).first.title;
    repo.language = 'es';
    final es = (await repo.mysterySets()).first.title;
    expect(pt, 'Mistérios Gozosos');
    expect(es, isNot(pt));
  });
}
