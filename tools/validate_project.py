#!/usr/bin/env python3
"""Lightweight checks for the Battle of the Warships project data."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROFILE_FILE = ROOT / "data" / "ship_profiles.json"
MAIN_FILE = ROOT / "scripts" / "main.gd"
SHIP_FILE = ROOT / "scripts" / "ship.gd"
MEDICAL_FILE = ROOT / "scripts" / "medical_support.gd"
SHIP_COMPONENTS_FILE = ROOT / "scripts" / "ship_components.gd"
AIRCRAFT_FILE = ROOT / "scripts" / "aircraft.gd"
SHADER_FILE = ROOT / "shaders" / "ocean.gdshader"



def validate_johnston_weapon_layout(source: str) -> None:
    """Check weapon counts, coordinates and firing directions, not just feature names."""
    block = source.split(
        "static func _johnston_dd557(parent: Node3D) -> void:", 1
    )[1].split("static func _johnston_signal_details", 1)[0]

    gun_array = (
        block.split("var gun_positions := [", 1)[1].split("]", 1)[0]
        if "var gun_positions := [" in block else ""
    )
    gun_positions = [float(value.strip()) for value in gun_array.split(",") if value.strip()]
    if gun_positions != [-5.7, -3.0, 0.2, 3.45, 5.65]:
        raise SystemExit(f"USS Johnston must have five correctly spaced 5-inch mounts: {gun_positions}")

    torpedo_mounts = re.findall(
        r"_johnston_torpedo_mount\(parent, Vector3\(0, 1\.38, (-?[0-9.]+)\), (-?1\.0)\)",
        block,
    )
    if torpedo_mounts != [("-1.95", "-1.0"), ("2.95", "1.0")]:
        raise SystemExit(f"USS Johnston torpedo banks have invalid positions/directions: {torpedo_mounts}")

    aa_mounts = re.findall(
        r"_johnston_aa_mount\(parent, Vector3\((-?[0-9.]+), 1\.(?:38|45), (-?[0-9.]+)\), (true|false), (-?1\.0)\)",
        block,
    )
    if len(aa_mounts) != 6:
        raise SystemExit(f"USS Johnston must have six AA mounts, found {len(aa_mounts)}")
    twin_count = sum(twin == "true" for _, _, twin, _ in aa_mounts)
    single_count = sum(twin == "false" for _, _, twin, _ in aa_mounts)
    if (twin_count, single_count) != (2, 4):
        raise SystemExit(f"USS Johnston AA configuration invalid: twin={twin_count}, single={single_count}")
    for x_text, z_text, _, facing_text in aa_mounts:
        x, z, facing = float(x_text), float(z_text), float(facing_text)
        if abs(x) > 1.35 or not -5.5 <= z <= 5.5 or facing not in (-1.0, 1.0):
            raise SystemExit(f"USS Johnston AA mount outside deck/firing bounds: {(x, z, facing)}")


def main() -> None:
    profiles = json.loads(PROFILE_FILE.read_text(encoding="utf-8"))
    eras = ("WWI", "WWII", "MODERN")
    for era in eras:
        profile = profiles.get(era)
        if not isinstance(profile, dict):
            raise SystemExit(f"Missing era profile: {era}")
        for field in ("speed", "cannon_damage", "torpedo_damage"):
            if field not in profile or float(profile[field]) <= 0:
                raise SystemExit(f"{era} has invalid {field}")

    ships = profiles.get("ships", [])
    if not isinstance(ships, list) or len(ships) != 35:
        raise SystemExit(f"Expected exactly 35 historical vessels, found {len(ships)}")
    ship_ids = [ship.get("id") for ship in ships]
    if any(not item for item in ship_ids) or len(ship_ids) != len(set(ship_ids)):
        raise SystemExit("Ship catalogue contains missing or duplicate IDs")

    era_counts = {era: 0 for era in eras}
    for ship in ships:
        for field in ("id", "name", "era", "role", "country", "vessel_type", "war_context", "historical_story", "combat_capable", "speed", "cannon_damage", "torpedo_damage", "health"):
            if field not in ship:
                raise SystemExit(f"Ship entry missing {field}: {ship}")
        if ship["era"] not in era_counts:
            raise SystemExit(f"Invalid ship era: {ship['era']}")
        era_counts[ship["era"]] += 1
        for field in ("speed", "cannon_damage", "torpedo_damage", "health"):
            if float(ship[field]) < 0 or (field == "health" and float(ship[field]) <= 0):
                raise SystemExit(f"{ship['id']} has invalid {field}")

    if any(count == 0 for count in era_counts.values()):
        raise SystemExit(f"An era has no ships: {era_counts}")

    expected_ids = set(["hms_dreadnought","sms_emden","hms_queen_mary","sms_goeben","hms_iron_duke","sm_u9","hmhs_britannic","uss_texas_bb35","sms_seydlitz","hms_argus","ijn_yamato","dkm_bismarck","uss_enterprise_cv6","hms_hood","ijn_akagi","uss_missouri_bb63","uss_johnston_dd557","u47","hms_belfast","uss_fletcher_dd445","ijn_i400","hnlms_de_ruyter","uss_gerald_ford_cvn78","kri_rem_331","uss_zumwalt_ddg1000","pyotr_velikiy","hms_queen_elizabeth_r08","type055_nanchang","uss_ohio_ssgn726","hms_daring_d32","uss_nimitz_cvn68","js_maya_ddg179","ins_vikramaditya_r33","usns_mercy_tah19","kri_igusti_ngurah_rai_332"])
    if set(ship_ids) != expected_ids:
        raise SystemExit("Catalogue IDs do not match the requested 35 vessels")
    if any(not isinstance(ship["combat_capable"], bool) for ship in ships):
        raise SystemExit("combat_capable must be a boolean for every vessel")
    hospital_ids = {"hmhs_britannic", "usns_mercy_tah19"}
    if {ship["id"] for ship in ships if ship["role"] == "hospital_ship"} != hospital_ids:
        raise SystemExit("Only HMHS Britannic and USNS Mercy should be hospital ships")
    if any(not ship["combat_capable"] for ship in ships if ship["id"] not in hospital_ids):
        raise SystemExit("All non-hospital catalogue vessels must be combat-capable")
    if any(not ship["historical_story"].strip() for ship in ships):
        raise SystemExit("Every vessel must have a historical story")

    main_source = MAIN_FILE.read_text(encoding="utf-8")
    ship_source = SHIP_FILE.read_text(encoding="utf-8")
    components_source = SHIP_COMPONENTS_FILE.read_text(encoding="utf-8")
    validate_johnston_weapon_layout(components_source)
    medical_source = MEDICAL_FILE.read_text(encoding="utf-8")
    shader_source = SHADER_FILE.read_text(encoding="utf-8")
    aircraft_source = AIRCRAFT_FILE.read_text(encoding="utf-8")
    johnston_block = components_source.split("static func _johnston_dd557(parent: Node3D) -> void:", 1)[1].split("static func _johnston_signal_details", 1)[0]
    johnston_signal_block = components_source.split("static func _johnston_signal_details(parent: Node3D) -> void:", 1)[1].split("static func _johnston_underwater_gear", 1)[0]
    checks = {
        "profile loader": "_load_ship_profiles()" in main_source,
        "historical vessel metadata": all(key in ships[0] for key in ("country", "vessel_type", "war_context", "historical_story", "combat_capable")),
        "medical support script exists": MEDICAL_FILE.exists(),
        "historical vessel HUD": "ship_lore_label.text" in main_source and "profile[\"historical_story\"]" in main_source and "profile[\"war_context\"]" in main_source,
        "hospital ship model": all(ship["role"] == "hospital_ship" for ship in ships if ship["id"] in ("hmhs_britannic", "usns_mercy_tah19")) and "static func _hospital_ship(parent: Node3D)" in components_source,
        "hospital ship healing controller": "func _try_heal_target()" in medical_source and "heal_fraction" in medical_source and "_play_healing_pulse()" in medical_source and 'target.call("repair", requested_amount)' in medical_source,
        "repair restores ship hull visuals": "func repair(amount: float) -> float:" in ship_source and "health / maxf(1.0, max_health)" in ship_source,
        "ship maximum health is configured": "var max_health := 100.0" in ship_source and "player.max_health = player_max_health" in main_source and 'enemy.max_health = float(profile["health"])' in main_source,
        "hospital hull stays white across eras": 'if role == "hospital_ship":\n\t\tcolor = Color(0.90, 0.93, 0.94)' in components_source,
        "medical support toggle": "func _toggle_medical_support()" in main_source and "medical_support.configure(player, player_max_health)" in main_source,
        "civilian vessels excluded from hostile waves": "bool(profile.get(\"combat_capable\", true))" in main_source,
        "ship selection": "func _select_ship(index: int)" in main_source,
        "mobile camera zoom controls": '"ZOOM +"' in main_source and '"ZOOM -"' in main_source and "func _adjust_camera_zoom(amount: float)" in main_source and "func _reset_camera_view()" in main_source,
        "class selection": "func _select_ship_class(class_id: String)" in main_source,
        "ship model rebuild": "func _rebuild_model()" in ship_source,
        "modular procedural shipyard": "ShipComponents.build(self, ship_type, ship_class, is_player, ship_name)" in ship_source and "static func build(parent: Node3D" in components_source and "static func _johnston_dd557(parent: Node3D)" in components_source,
        "USS Johnston close-up bridge and signal details": "static func _johnston_signal_details(parent: Node3D) -> void:" in components_source and "_johnston_signal_details(parent)" in components_source,
        "USS Johnston dedicated single bridge and mast assembly": 'if vessel_name != "USS Johnston (DD-557)":' in components_source and "_bridge(parent, role, era)" in components_source and "_bridge(" not in johnston_block and johnston_block.count("_mast(parent,") == 1 and johnston_block.count("_radar(parent,") == 1,
        "USS Johnston signal details do not duplicate mast or radar": johnston_block.count("_johnston_signal_details(parent)") == 1 and "_mast(" not in johnston_signal_block and "_radar(" not in johnston_signal_block,
        "USS Johnston hull plating and scuppers": "Fletcher-class hull strakes, access plates and scupper openings" in components_source and "opening_index in range(9)" in components_source,
        "USS Johnston five 5-inch mounts and bow/stern training": "var gun_positions := [-5.7, -3.0, 0.2, 3.45, 5.65]" in components_source and "for index in range(gun_positions.size()):" in components_source and "_johnston_5inch_mount(parent, Vector3(0, 1.18 + raised, z), index)" in components_source and "var barrel_direction := -1.0 if index < 2 else 1.0" in components_source and "barrel_direction * PI / 2.0" in components_source,
        "USS Johnston twin quintuple torpedo mounts": components_source.count("_johnston_torpedo_mount(parent, Vector3(") == 2 and "_johnston_torpedo_mount(parent, Vector3(0, 1.38, -1.95), -1.0)" in components_source and "_johnston_torpedo_mount(parent, Vector3(0, 1.38, 2.95), 1.0)" in components_source and "var x := (float(index) - 2.0) * 0.22" in components_source and "facing * 0.78" in components_source,
        "USS Johnston twin shafts and four-blade propellers": "static func _johnston_underwater_gear(parent: Node3D) -> void:" in components_source and "for side in [-1.0, 1.0]:" in components_source and "for blade in range(4):" in components_source and "Vector3(side * 0.78, -0.43, 5.85)" in components_source and "blade_part.rotation.z = angle - PI / 2.0" in components_source,
        "USS Johnston stern rudder": "Vector3(0, -0.38, 6.35)" in components_source and "Vector3(0, -0.42, 6.92)" in components_source,
        "USS Johnston propeller shaft struts and hub caps": "Shaft strut fairings brace each propeller shaft" in components_source and "Vector3(side * 0.78, -0.17, 4.92)" in components_source and "Vector3(side * 0.78, -0.43, 6.02)" in components_source,
        "USS Johnston reinforced rudder stock and stern shoe": "Reinforced rudder stock, balanced rudder blade and lower stern shoe" in components_source and "Vector3(0, -0.16, 6.30)" in components_source and "Vector3(0, -0.82, 6.65)" in components_source,
        "USS Johnston Bofors and Oerlikon AA positions and firing arcs": "_johnston_aa_mount(parent, Vector3(-1.15, 1.45, -4.25), true, -1.0)" in components_source and "_johnston_aa_mount(parent, Vector3(1.15, 1.45, 4.45), true, 1.0)" in components_source and "_johnston_aa_mount(parent, Vector3(-1.22, 1.38, -2.75), false, -1.0)" in components_source and "_johnston_aa_mount(parent, Vector3(1.22, 1.38, 3.75), false, 1.0)" in components_source and "facing * PI / 2.0" in components_source,
        "USS Johnston detailed deck walkways and mooring fittings": "static func _johnston_deck_finish(parent: Node3D) -> void:" in components_source and "_johnston_deck_finish(parent)" in components_source and "for link in range(5):" in components_source and "Mooring bitts at the forecastle and quarterdeck" in components_source,
        "USS Johnston segmented deck-edge safety rails": "Removable safety rails around exposed deck edges" in components_source and "for segment in [[-6.0, -4.85], [-3.65, -2.35], [0.75, 2.15], [4.75, 5.95]]:" in components_source and "Vector3(side * 1.58, 1.52, rail_mid)" in components_source and "Vector3(side * 1.58, 1.39, rail_mid)" in components_source,
        "USS Johnston bridge-side access ladders": "Narrow bridge-side access ladders with evenly spaced metal rungs" in components_source and "for rung in range(6):" in components_source and "Vector3(side * 1.13, 1.72 + float(rung) * 0.13, 1.60)" in components_source,
        "USS Johnston bilge keels and reinforced hull plates": "static func _johnston_hull_finish(parent: Node3D) -> void:" in components_source and "_johnston_hull_finish(parent)" in components_source and "Vector3(side * 1.18, -0.48, 0.05)" in components_source and "Twin bilge keels" in components_source,
        "USS Johnston boot-topping, anti-corrosion paint and hull plating seams": "Fletcher boot-topping and anti-corrosion bands" in components_source and "var boot_top :=" in components_source and "var oxide_red :=" in components_source and "for seam_index in range(1, 8):" in components_source,
        "carrier flight deck": "static func _carrier(parent: Node3D)" in components_source and "_aircraft(parent" in components_source and "_landing_marks" in components_source,
        "submarine visual details": "static func _submarine(parent: Node3D" in components_source and "_periscope(parent" in components_source and "_sonar_dome(parent" in components_source,
        "modern missile ship details": "static func _missile_destroyer(parent: Node3D)" in components_source and "_vls(parent" in components_source and "_ciws(parent" in components_source,
        "era-specific ship materials": "static func _deck_color(era: String)" in components_source and 'if era == "WWI"' in components_source and 'elif era == "MODERN"' in components_source,
        "ocean shader": "shader_type spatial;" in shader_source,
        "ship role silhouettes": "static func _role(parent: Node3D" in components_source and "static func _dimensions(role: String)" in components_source,
        "enemy fleet profiles": "var profile: Dictionary = candidates[candidate_index]" in main_source and "func _start_mission(era: String) -> void:" in main_source and "func _build_enemies() -> void:" in main_source,
        "carrier airstrike": "func launch_airstrike()" in main_source and "strike_hit.emit(target)" in aircraft_source,
        "submarine dive": "func set_submerged(active: bool)" in ship_source and "func toggle_submarine_dive()" in main_source,
        "submarine sonar": "func sonar_ping()" in main_source and "SONAR PING" in main_source,
        "enemy torpedo AI": "enemy_torpedo_timers" in main_source and "func _on_enemy_torpedo_hit(" in main_source,
        "enemy torpedo damage": "torpedo.damage = enemy.torpedo_damage" in main_source and "torpedo.fired_by_player = false" in main_source,
        "air defense ability": "func activate_defense()" in main_source and "defense_time_left = 6.0" in main_source,
        "air defense mitigation": "shell_damage * (0.25 if defense_time_left > 0.0 else 1.0)" in main_source,
        "enemy carrier airstrike": "enemy_airstrike_timers" in main_source and "func _on_enemy_airstrike_hit(" in main_source,
        "enemy aircraft target": "aircraft.target = player" in main_source and "aircraft.damage = 32.0" in main_source,
        "enemy fleet manoeuvres": "Enemy fleet manoeuvres to keep combat distance" in main_source and "flank_direction" in main_source,
        "cannon auto-aim": "func _get_nearest_enemy(max_range: float)" in main_source and "aim_direction = (target.global_position" in main_source,
        "guided missile script": (ROOT / "scripts" / "missile.gd").exists() and "func tick(delta: float)" in (ROOT / "scripts" / "missile.gd").read_text(encoding="utf-8"),
        "player guided missiles": "func fire_guided_missile() -> void:" in main_source and "missile_cooldown = 14.0" in main_source,
        "enemy guided missile AI": "enemy_missile_timers" in main_source and "func _on_enemy_missile_hit(" in main_source,
        "tactical radar display": (ROOT / "scripts" / "radar_display.gd").exists() and "func set_contacts(" in (ROOT / "scripts" / "radar_display.gd").read_text(encoding="utf-8") and "radar_display.set_contacts(blips)" in main_source,
        "automatic CIWS": "func _selected_ship_has_ciws()" in main_source and "ciws_cooldown = 1.2" in main_source,
        "radar scan": "func radar_scan() -> void:" in main_source and "radar_cooldown = 8.0" in main_source and "RADAR SCAN" in main_source,
        "automatic missile point defense": "func _update_point_defense() -> void:" in main_source and "intercepted_missiles += 1" in main_source,
        "manual target lock": "func lock_next_target() -> void:" in main_source and 'lock_btn.text = "LOCK TARGET"' in main_source and "locked_target = candidates[(current_index + 1) % candidates.size()]" in main_source,
        "incoming missile warning": "func _update_threat_warning() -> void:" in main_source and "INCOMING MISSILE" in main_source,
        "submarine stealth radar": 'enemy.ship_type == "submarine" and enemy.is_submerged' in main_source and "radar_display.set_contacts(blips)" in main_source,
        "progressive hull damage": "func _update_damage_appearance() -> void:" in ship_source and "DamageSmoke" in ship_source and "_hull_material.albedo_color" in ship_source,
        "critical hull fire": "func _add_critical_fire() -> void:" in ship_source and "CriticalFireGlow" in ship_source and "hull_ratio <= 0.25" in ship_source,
        "explosion shockwave": "TorusMesh.new()" in (ROOT / "scripts" / "explosion.gd").read_text(encoding="utf-8") and "_shockwave.scale" in (ROOT / "scripts" / "explosion.gd").read_text(encoding="utf-8"),
        "torpedo water wake": "TorpedoWake" in (ROOT / "scripts" / "torpedo.gd").read_text(encoding="utf-8") and "wake_process.color" in (ROOT / "scripts" / "torpedo.gd").read_text(encoding="utf-8"),
        "ship foam wake": "func _add_ship_wake() -> void:" in ship_source and "ShipWake" in ship_source,
        "cannon water splash": "func _spawn_water_splash() -> void:" in (ROOT / "scripts" / "shell.gd").read_text(encoding="utf-8") and "ShellWaterSplash" in (ROOT / "scripts" / "shell.gd").read_text(encoding="utf-8"),
        "selectable era missions": "func _start_mission(era: String) -> void:" in main_source and "_add_mission_button(layer, \"WWI\"" in main_source and "_add_mission_button(layer, \"WWII\"" in main_source and "_add_mission_button(layer, \"MODERN\"" in main_source,
        "mission progress tracking": "mission_destroyed += 1" in main_source and "MISSION COMPLETE" in main_source and "mission_destroyed, mission_total" in main_source,
        "three escalating mission waves": "const MISSION_WAVES := 3" in main_source and "func _advance_mission_wave() -> void:" in main_source and "mission_wave += 1" in main_source and "mission_wave, MISSION_WAVES" in main_source,
        "cannon blocked during mission intermission": "if battle_over and player.health <= 0.0:" in main_source and "if battle_over:\n\t\treturn\n\tif fire_cooldown > 0.0:" in main_source,
        "previous mission projectiles cleared": "for old_projectile in shells:" in main_source and "old_projectile.queue_free()" in main_source and "shells.clear()" in main_source,
        "player ship reset between missions": "player.reset_for_new_mission(player_max_health)" in main_source and "func reset_for_new_mission(new_max_health: float) -> void:" in ship_source and "is_submerged = false" in ship_source and "defense_time_left = 0.0" in main_source,
    }
    failed = [label for label, passed in checks.items() if not passed]
    if failed:
        raise SystemExit("Missing project feature(s): " + ", ".join(failed))

    print(f"Project data checks passed: {len(ships)} ships; " +
          ", ".join(f"{era}={era_counts[era]}" for era in eras))


if __name__ == "__main__":
    main()
