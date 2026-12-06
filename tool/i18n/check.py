#!/usr/bin/env python3
"""Confere as traduções de conteúdo (assets/i18n/<idioma>/*.json) contra o português.

  python3 tool/i18n/check.py            # todos os idiomas
  python3 tool/i18n/check.py it fr      # só alguns

Regras: mesma estrutura do arquivo em português (assets/data/<arquivo>.json);
campos técnicos idênticos; listas de objetos com o mesmo tamanho; listas de
texto (parágrafos) podem mudar de tamanho só em textos oficiais de terceiros.
"""
import json, os, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PT = os.path.join(ROOT, 'assets', 'data')
I18N = os.path.join(ROOT, 'assets', 'i18n')
LANGS = ['la', 'it', 'fr', 'es']
FIXED = {'id', 'order', 'kind', 'group', 'number', 'image', 'images', 'set', 'mystery', 'instagram'}
OPTIONAL_NEW = {'short_title', 'source', 'source_url', 'translation_note'}
OFFICIAL = {'via_sacra_papa_francisco.json', 'via_sacra_sao_josemaria.json', 'com_os_santos.json', 'guia_contemplacao.json',
            'via_sacra_melodia-santo-afonso.json'}  # it = original italiano; la = latim já no texto-fonte


def walk(pt, tr, path, free, errs):
    if isinstance(pt, dict):
        if not isinstance(tr, dict):
            errs.append(f'{path}: devia ser objeto'); return
        for k in pt:
            if k not in tr:
                errs.append(f'{path}.{k}: faltando')
            elif k in FIXED:
                if pt[k] != tr[k]: errs.append(f'{path}.{k}: campo técnico mudou ({pt[k]!r} → {tr[k]!r})')
            else:
                walk(pt[k], tr[k], f'{path}.{k}', free, errs)
        for k in tr:
            if k not in pt and k not in OPTIONAL_NEW: errs.append(f'{path}.{k}: campo novo não previsto')
    elif isinstance(pt, list):
        if not isinstance(tr, list):
            errs.append(f'{path}: devia ser lista'); return
        texts = all(isinstance(x, str) for x in pt)
        if len(pt) != len(tr) and not (texts and free):
            errs.append(f'{path}: {len(tr)} itens, português tem {len(pt)}')
        for i, (a, b) in enumerate(zip(pt, tr)):
            walk(a, b, f'{path}[{i}]', free, errs)
    elif isinstance(pt, str):
        if not isinstance(tr, str): errs.append(f'{path}: devia ser texto')
        elif pt.strip() and not tr.strip(): errs.append(f'{path}: vazio')
    elif pt != tr and not isinstance(pt, (int, float)):
        errs.append(f'{path}: valor mudou')


def main(langs):
    bad = 0
    for lang in langs:
        d = os.path.join(I18N, lang)
        if not os.path.isdir(d):
            print(f'[{lang}] sem pasta'); continue
        for f in sorted(os.listdir(d)):
            if not f.endswith('.json'): continue
            errs = []
            try:
                tr = json.load(open(os.path.join(d, f)))
            except Exception as e:
                print(f'[{lang}] {f}: JSON inválido: {e}'); bad += 1; continue
            if not os.path.exists(os.path.join(PT, f)):
                print(f'[{lang}] {f}: não existe em português'); bad += 1; continue
            walk(json.load(open(os.path.join(PT, f))), tr, f, f in OFFICIAL, errs)
            print(f'[{lang}] {f}: ' + ('ok' if not errs else f'{len(errs)} problema(s)'))
            for e in errs[:15]: print('    ', e)
            bad += bool(errs)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:] or LANGS)
