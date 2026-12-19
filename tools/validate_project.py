#!/usr/bin/env python3
"""Lightweight checks for the Battle of the Warships project data."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROFILE_FILE = ROOT / 'data' / 'ship_profiles.json'
MAIN_FILE = ROOT / 'scripts' / 'main.gd'
SHIP_FILE = ROOT / 'scripts' / 'ship.gd'
SHADER_FILE = ROOT / 'shaders' / 'ocean.gdshader'

def main() -> None:
    profiles = json.loads(PROFILE_FILE.read_text(encoding='utf-8'))
    required = {'WWI', 'WWII', 'MODERN'}
    if not required.issubset(profiles):
        raise SystemExit(f'Missing era profiles: {sorted(required - set(profiles))}')
    ships = profiles.get('ships', [])
    if len(ships) < 35:
        raise SystemExit(f'Expected at least 35 ship types, found {len(ships)}')
    ship_ids = [ship.get('id') for ship in ships]
    if len(ship_ids) != len(set(ship_ids)):
        raise SystemExit('Ship catalogue contains duplicate IDs')
    for ship in ships:
        for field in ('id', 'name', 'era', 'role', 'speed', 'cannon_damage', 'torpedo_damage', 'health'):
            if field not in ship:
                raise SystemExit(f'Ship entry missing {field}: {ship}')
        if ship['era'] not in required:
            raise SystemExit(f"Invalid ship era: {ship['era']}")
    for name, profile in profiles.items():
        for field in ('speed', 'cannon_damage', 'torpedo_damage'):
            if field not in profile or float(profile[field]) <= 0:
                raise SystemExit(f'{name} has invalid {field}')
    main_source = MAIN_FILE.read_text(encoding='utf-8')
    ship_source = SHIP_FILE.read_text(encoding='utf-8')
    shader_source = SHADER_FILE.read_text(encoding='utf-8')
    checks = {
        'profile loader': '_load_ship_profiles()' in main_source,
        'class switching': 'player.set_ship_class(class_id)' in main_source,
        'ship model rebuild': 'func set_ship_class' in ship_source,
        'ocean shader': 'shader_type spatial;' in shader_source,
        '35 ship selector': 'func _select_ship(index: int)' in main_source,
        'ship role silhouettes': 'func _build_type_details()' in ship_source,
    }
    failed = [label for label, passed in checks.items() if not passed]
    if failed:
        raise SystemExit('Missing project feature(s): ' + ', '.join(failed))
    print('Project data checks passed.')

if __name__ == '__main__':
    main()
