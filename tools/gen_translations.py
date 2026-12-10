import json
import os
import sys

def flatten(d, prefix=''):
    items = []
    for k, v in d.items():
        new_key = f'{prefix}.{k}' if prefix else k
        if isinstance(v, (tuple, list)) and len(v) == 2:
            items.append((new_key, {'ar': v[0], 'en': v[1]}))
        elif isinstance(v, dict) and 'ar' in v and 'en' in v:
            items.append((new_key, v))
        elif isinstance(v, dict):
            items.extend(flatten(v, new_key))
    return items

def build_nested_json(items, lang):
    root = {}
    for key, val in items:
        parts = key.split('.')
        curr = root
        for part in parts[:-1]:
            if part not in curr:
                curr[part] = {}
            curr = curr[part]
        curr[parts[-1]] = val[lang]
    return root

def to_camel_case(s):
    parts = s.split('.')
    res = parts[0]
    for p in parts[1:]:
        res += p[0].upper() + p[1:]
    return res

def main():
    root_dir = sys.argv[1] if len(sys.argv) > 1 else '.'
    sys.path.insert(0, os.path.join(root_dir, 'tools'))
    try:
        from translations_source import T as source
    except ImportError:
        from translations_source import TRANSLATIONS as source

    items = flatten(source)

    ar_json = build_nested_json(items, 'ar')
    en_json = build_nested_json(items, 'en')

    assets_dir = os.path.join(root_dir, 'assets/translations')
    os.makedirs(assets_dir, exist_ok=True)

    with open(os.path.join(assets_dir, 'ar.json'), 'w', encoding='utf-8') as f:
        json.dump(ar_json, f, ensure_ascii=False, indent=2)

    with open(os.path.join(assets_dir, 'en.json'), 'w', encoding='utf-8') as f:
        json.dump(en_json, f, ensure_ascii=False, indent=2)

    loc_dir = os.path.join(root_dir, 'lib/core/localization')
    os.makedirs(loc_dir, exist_ok=True)

    lines = ['abstract final class LocaleKeys {']
    for key, _ in items:
        const_name = to_camel_case(key)
        lines.append(f"  static const String {const_name} = '{key}';")
    lines.append('}')
    lines.append('')

    with open(os.path.join(loc_dir, 'locale_keys.dart'), 'w', encoding='utf-8') as f:
        f.write('\n'.join(lines))

    print(f'Generated translations for {len(items)} keys.')

if __name__ == '__main__':
    main()
