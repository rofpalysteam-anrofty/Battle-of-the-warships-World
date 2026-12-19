# Battle of the Warships: World

An original 3D naval-combat game prototype for Android, built with Godot 4.

## Current prototype
- Third-person naval camera and player battleship.
- Keyboard controls for desktop testing and on-screen touch controls for mobile.
- AI target ships, cannon and torpedo projectiles, hit points, and a simple battle HUD.
- The requested 35-vessel historical catalogue: 10 WWI, 12 WWII, and 13 modern-era vessels, each with country, vessel type, conflict context, historical story, and game balance stats.
- The 35-vessel catalogue contains famous combat warships across WWI, WWII, and modern eras, plus exactly two non-combat hospital ships: HMHS Britannic and USNS Mercy. Civilian passenger, cargo, research, icebreaker, and energy vessels are excluded.
- Selectable individual ship profiles with different speed, health, cannon damage, torpedo damage, and role-based procedural silhouettes.
- Expanding cannon and torpedo impact effects, plus a sinking animation when a ship is destroyed.
- Procedurally generated placeholder ship geometry and an animated ocean shader.
- Ship balance profiles stored in JSON and a Python project-data validator run by GitHub Actions.

## Prototype controls
- Move: on-screen directional buttons or keyboard arrow keys.
- Main battery: **FIRE** button or Space.
- Torpedo: **TORPEDO** button (cooldown applies).

## Planned content
- Detailed original 3D models and textures for all 35 catalogue ships.
- More detailed original ship models, materials, audio, water effects, and battle maps.
- Progression, upgrades, missions, and optional multiplayer after the core game is stable.

## Languages and project structure
- **GDScript** (`scripts/`): gameplay, ship behaviour, weapons, and AI.
- **Godot Shader Language** (`shaders/`): animated ocean surface.
- **JSON** (`data/`): 35 historical vessel entries, stories, classifications, and gameplay balance configuration.
- **Python 3** (`tools/`): lightweight project-data validation, also run in CI.

## Run
1. Install Godot 4.3 or newer.
2. Import this repository's `project.godot`.
3. Press **F6/F5** to run the main scene.

## Android APK progress

See [docs/APK_PROGRESS.md](docs/APK_PROGRESS.md) for the milestone-weighted estimate toward the first installable Android debug APK. The current estimate is 52%; this is not an APK build claim.

## Android
Configure the Android export template and SDK in Godot, then add an Android export preset. A signed APK/AAB can only be produced after those local export dependencies and signing settings are configured.

## Important
This is an original project inspired by naval-combat games. It does not contain proprietary code, models, textures, sounds, or configuration files from *Battle of Warships*. Placeholder geometry is generated at runtime and will be replaced with original game assets as development continues.

The requested ~224 MB APK size is a content target, not a guaranteed build size. Final size depends on real ship models, textures, audio, maps, and Android packaging.

## Medical and repair support

- HMHS Britannic and USNS Mercy use a dedicated hospital-ship model with white hull/superstructure and red-cross markings; both remain the only non-combat vessels in the catalogue.
- Enemy waves only include entries marked `combat_capable`, so passenger, cargo, hospital, research, icebreaker, and energy vessels are no longer spawned as hostile warships.
- The **MEDIC SUPPORT** control deploys or recalls an allied hospital ship. It follows the player and restores up to 7% of maximum hull health every four seconds while within support range. Healing never exceeds maximum hull health.
- A green expanding pulse and a medical beacon indicate each repair. The effect is a game mechanic and does not imply the historical vessel was an armed escort.
- Repairs now use the ship health API, clamp to each ship's configured maximum HP, and refresh hull damage visuals. Hospital-ship white medical paint takes priority over era camouflage.


## Version policy

- Initial release target: **1.01.00**.
- Ordinary requested changes and fixes keep the same version name and package identity.
- A new named release/version is created only after explicit owner approval.
- Current development changes are committed directly to this repository and validated by GitHub Actions before an APK artifact is treated as ready.
