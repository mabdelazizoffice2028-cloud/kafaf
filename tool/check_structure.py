#!/usr/bin/env python3
"""Structure gates: strict separation, enforced automatically.
- No lib file over 100 lines.
- Colours (Color(0x..) / Colors.*) only in core/theme/app_colors.dart.
- Arabic UI text only in core/texts, core/config, data/seed, models/category.
- Logic (data/store, data/services) contains no Arabic and no colours.
- UI (features/widgets/app) contains no Arabic literals and no colours.
"""
import os, re, sys
ROOT = os.path.join(os.path.dirname(__file__), '..', 'lib')
ARABIC = re.compile(r'[\u0600-\u06FF]')
COLOR = re.compile(r'(?<![A-Za-z])Color\(0x|(?<![A-Za-z])Colors\.')
TEXT_OK = ('core/texts/', 'core/config/', 'data/seed/',
           'data/models/category.dart')
problems = []
for root, _, files in os.walk(ROOT):
    for f in files:
        if not f.endswith('.dart'):
            continue
        path = os.path.join(root, f)
        rel = os.path.relpath(path, ROOT).replace(os.sep, '/')
        src = open(path, encoding='utf-8').read()
        n = len(src.splitlines())
        if n > 100:
            problems.append(f'{rel}: {n} lines > 100')
        if COLOR.search(src) and rel != 'core/theme/app_colors.dart':
            problems.append(f'{rel}: hardcoded colour outside app_colors')
        if ARABIC.search(src) and not rel.startswith(TEXT_OK):
            problems.append(f'{rel}: Arabic text outside texts/seed/config')
        if rel.startswith(('data/store/', 'data/services/')) and \
                'package:flutter/material' in src:
            problems.append(f'{rel}: logic imports material UI')
        if rel.startswith('data/') and ('features/' in src or
                'widgets/' in src):
            problems.append(f'{rel}: data must not import UI')
        if rel.startswith(('features/', 'widgets/')) and \
                'data/services/image_file_service' in src:
            problems.append(f'{rel}: UI must not do file logic')
print('structure problems:', problems)
sys.exit(1 if problems else 0)
