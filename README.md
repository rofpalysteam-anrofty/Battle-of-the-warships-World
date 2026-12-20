<!--
  BATTLE OF THE WARSHIPS: WORLD
  Project archive / temporary development pause notice
  Version identity remains 1.01.00. No release was created by this documentation update.
-->

<div align="center">

<img src="assets/dragon_pause.svg" alt="Animated red dragon guarding the project archive" width="100%" />

# <span style="color:#e11d48">BATTLE OF THE WARSHIPS: WORLD</span>

### <span style="color:#b91c1c">TEMPORARY DEVELOPMENT PAUSE • PENGUMUMAN JEDA PENGEMBANGAN</span>

**A naval-combat game prototype built with Godot 4**

[Repository](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World) ·
[Release 1.01.00](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/releases/tag/v1.01.00) ·
[APK progress notes](docs/APK_PROGRESS.md)

</div>

---

> <span style="color:#dc2626"><strong>OFFICIAL NOTICE — DEVELOPMENT TEMPORARILY PAUSED</strong></span>
>
> **Projects that have failed or are currently under development by the current developer will be temporarily paused. This pause may last for some time, possibly even longer than expected. We sincerely apologize for the inconvenience.**
>
> **PENGUMUMAN:** Proyek yang mengalami kegagalan atau masih dalam proses pengembangan oleh pengembang saat ini dihentikan sementara. Masa jeda dapat berlangsung cukup lama, bahkan mungkin lebih lama dari perkiraan. Kami memohon maaf atas ketidaknyamanan ini.
>
> This is a pause notice, not a declaration that the project has been permanently cancelled. The repository and its documented work remain available for reference. No restart date is promised.

<div align="center">

### <span style="color:#ef4444">「 THE FLEET RESTS. THE RECORD REMAINS. 」</span>

*The fleet is silent for now — its work is preserved in the repository.*

</div>

## 1. Project overview

**Battle of the Warships: World** is an original 3D naval-combat prototype for Android, developed with Godot 4. Its goal is to bring historical and modern warships into a playable naval environment, with selectable vessels, ship-class silhouettes, weapons, AI opponents, mobile controls, and a growing set of ship-specific visual details.

The project is an independent prototype. It is inspired by the broad naval-combat genre, but does not include proprietary code, models, textures, sounds, or configuration files from other commercial games.

### Project identity

| Item | Recorded information |
|---|---|
| Repository | `rofpalysteam-anrofty/Battle-of-the-warships-World` |
| Main branch | `main` |
| Engine | Godot 4 (project configured for 4.3+) |
| Main language | GDScript |
| Other project languages | Godot Shader Language, JSON, Python |
| Platform target | Android; desktop testing is also supported |
| Project version identity | `1.01.00` |
| Current public release | `v1.01.00` |
| Development status | **Temporarily paused** |
| Latest documented source milestone | USS Johnston (DD-557) geometry and validation work |
| Version policy | A new named release requires explicit owner approval |

## 2. What has been built and recorded

The repository contains a playable prototype foundation and a number of implemented systems. The list below describes code and data that are present in the project; it is not a claim that every system has received complete real-device QA or final production art.

### Gameplay and battle foundation

- A 3D naval scene with a player-controlled ship.
- Third-person naval camera and a ship model that can be rebuilt from vessel information.
- Keyboard controls for desktop testing and on-screen touch controls for mobile.
- Ship selection and ship-class selection.
- Enemy ships assembled from catalogue profiles.
- Mission/era selection and enemy fleet creation.
- Cannon and torpedo projectile systems, hit points, and battle HUD.
- Ship destruction and sinking presentation.
- Carrier airstrike support in the prototype.
- Submarine dive state and sonar-ping functionality.
- Enemy torpedo behaviour and damage handling.
- Camera zoom controls and a camera-view reset function.
- A procedural ocean shader.

### Vessel catalogue

The data validator checks for **35 unique vessel entries**, with historical metadata and gameplay values. The catalogue is arranged across three eras:

| Era | Entries | Catalogue scope |
|---|---:|---|
| World War I | 10 | Battleships, battlecruisers, submarine, carrier, and hospital ship |
| World War II | 12 | Battleships, carrier, destroyers, cruiser, and submarines |
| Modern | 13 | Aircraft carriers, destroyers, missile ships, submarine, and hospital ship |
| **Total** | **35** | **35 unique vessel IDs** |

The catalogue includes country, vessel type, conflict context, historical story, combat-capable classification, speed, health, cannon damage, and torpedo damage.

#### World War I — 10 vessels

1. HMS Dreadnought
2. SMS Emden
3. HMS Queen Mary
4. SMS Goeben
5. HMS Iron Duke
6. SM U-9
7. HMHS Britannic — hospital ship
8. USS Texas (BB-35)
9. SMS Seydlitz
10. HMS Argus

#### World War II — 12 vessels

1. IJN Yamato
2. German battleship Bismarck
3. USS Enterprise (CV-6)
4. HMS Hood
5. IJN Akagi
6. USS Missouri (BB-63)
7. USS Johnston (DD-557)
8. German submarine U-47
9. HMS Belfast
10. USS Fletcher (DD-445)
11. IJN I-400
12. HNLMS De Ruyter

#### Modern era — 13 vessels

1. USS Gerald R. Ford (CVN-78)
2. KRI REM-331
3. USS Zumwalt (DDG-1000)
4. Pyotr Velikiy
5. HMS Queen Elizabeth (R08)
6. Type 055 Nanchang
7. USS Ohio (SSGN-726)
8. HMS Daring (D32)
9. USS Nimitz (CVN-68)
10. JS Maya (DDG-179)
11. INS Vikramaditya (R33)
12. USNS Mercy — hospital ship
13. KRI I Gusti Ngurah Rai (332)

### Hospital-ship and repair support

The catalogue contains exactly two non-combat hospital ships: **HMHS Britannic** and **USNS Mercy**. The validator checks that these are the hospital-ship entries and that the other catalogue vessels are marked combat-capable.

Recorded medical-support features include:

- A dedicated hospital-ship appearance with a white hull/superstructure and red medical markings.
- A MEDIC SUPPORT control to deploy or recall allied hospital-ship support.
- Following behaviour for the allied support ship.
- A repair mechanic that restores a limited portion of hull health while in support range.
- Health restoration capped at the ship's configured maximum health.
- A visible healing pulse and medical beacon.
- Repair calls routed through the ship health API so hull-damage visuals can refresh.
- Hospital ships excluded from hostile enemy-wave selection.

The repair amount and timing are gameplay mechanics, not statements about the historical vessels' real-world capabilities.

## 3. USS Johnston (DD-557) — latest detailed model work

A substantial set of procedural close-up details has been added specifically for the Fletcher-class destroyer USS Johnston. These details are generated in the modular ship-components code. Their presence is checked by the Python project validator.

### Hull and underwater assembly

- Fletcher-class hull strakes, plating seams, access plates, and scupper openings.
- Boot-topping and anti-corrosion paint bands.
- Twin bilge keels.
- Reinforced hull-side plates and lower-hull fittings.
- Twin propeller shafts and four-blade propellers.
- Shaft-strut fairings and propeller hub caps.
- Reinforced rudder stock, rudder blade, and lower stern shoe.

### Deck and fittings

- Non-slip deck walkways and transverse deck seams.
- Mooring bitts and fittings around the forecastle and quarterdeck.
- Anchor-chain runs and windlass-area details.
- Segmented deck-edge safety rails, with posts and two rail heights.
- Bridge-side access ladders with six evenly spaced rungs on each side.

### Weapons and direction checks

- Five 5-inch main-gun mount positions, with bow/stern barrel orientation handled by mount index.
- Two quintuple torpedo banks with opposite facing directions.
- Six anti-aircraft mount positions: two twin mounts and four single mounts.
- Close-up gun details, including side cheeks, rear access panels, shields, and optical/ring-sight details.
- A Python validator checks mount counts, coordinates, and firing directions rather than only searching for feature names.

**Important:** These are procedural prototype details. They should not be presented as a fully photogrammetric or museum-grade reconstruction. A final visual review from every side, scale verification, material polish, and device-performance testing remain separate quality steps.

## 4. Technical architecture and repository map

The repository is organized around a Godot project, reusable ship-component functions, vessel data, validation scripts, and automated GitHub Actions.

| Path | Recorded purpose |
|---|---|
| `project.godot` | Godot project configuration, version identity, renderer, viewport, and main scene |
| `scenes/` | Godot scene files |
| `scripts/` | GDScript gameplay systems, ship behaviour, weapons, AI, and support systems |
| `scripts/ship_components.gd` | Modular procedural ship geometry and vessel-specific components |
| `data/` | JSON vessel catalogue and balance profiles |
| `shaders/` | Godot shader source, including the animated ocean surface |
| `assets/` | Project visual assets, including the app icon and this pause illustration |
| `tools/` | Python validation utilities |
| `.github/workflows/` | GitHub Actions workflows for project validation and Android debug APK export |
| `docs/` | Project progress and build notes |
| `export_presets.cfg` | Godot export preset configuration |

### Languages

- **GDScript** — gameplay, scene logic, ship systems, AI, weapons, and UI behaviour.
- **Godot Shader Language** — ocean rendering and surface effects.
- **JSON** — ship metadata and balance profiles.
- **Python 3** — repeatable checks of project data and selected model geometry.

### Validation coverage recorded in the repository

The Python validator checks, among other items:

- Era profile data and positive gameplay-stat values.
- Exactly 35 unique vessel IDs and the expected catalogue membership.
- Required historical metadata and non-empty vessel stories.
- Correct hospital-ship classification and combat-capable flags.
- Presence of ship selection, class selection, and ship-model rebuild paths.
- Hospital-ship healing, health caps, and repair visual refresh.
- Mobile camera zoom and camera reset hooks.
- Carrier aircraft, submarine, sonar, enemy torpedo, and ocean shader code paths.
- USS Johnston bridge/mast non-duplication.
- USS Johnston hull, deck, underwater gear, weapons, mount counts, coordinates, and firing directions.

A passing automated validator confirms the checks it runs. It does not replace visual inspection, a complete gameplay test, or testing on physical Android hardware.

## 5. Android build and release record

The repository has a published **Android debug APK** under the existing version identity. This is distinct from a production-signed Play Store release.

<div align="center">

### <span style="color:#16a34a">ANDROID DEBUG APK — BUILD RECORDED SUCCESS</span>

**Version: 1.01.00**

[Open the existing GitHub release](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/releases/tag/v1.01.00) ·
[Download BattleOfTheWarshipsWorld-debug.apk](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/releases/download/v1.01.00/BattleOfTheWarshipsWorld-debug.apk)

</div>

Recorded build information:

- GitHub Actions Android debug APK workflow completed successfully for the documented source state.
- APK asset name: `BattleOfTheWarshipsWorld-debug.apk`.
- Recorded release asset size: approximately 26 MB.
- Existing release tag: `v1.01.00`.
- The build workflow includes Godot project import, Android export setup, APK export, artifact upload, and publication to the existing release.
- This README update does **not** create a new release or change the version.

### What the build record does not prove

- It does not prove installation and smooth operation on every Android device.
- It does not make the debug APK a production-signed release.
- It does not mean all ship models, textures, sound, maps, or effects are final.
- A successful automated build is not the same as a complete real-device smoke test.

See [docs/APK_PROGRESS.md](docs/APK_PROGRESS.md) for the milestone-based APK readiness record.

## 6. Selected development and repair history

The following is a curated record of notable commits visible in the repository history. It is not a claim that this short list contains every commit or every line of code ever changed.

| Commit | Recorded work |
|---|---|
| [211ba2a](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/211ba2a00e04b9d61672496f273b4c2c60f00b2d) | Added a validator guard against duplicated USS Johnston bridge and mast geometry |
| [1416a2e](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/1416a2e123978709ee885ec7e3bb4796d152724d) | Added deck walkways, mooring fittings, bilge keels, and hull details |
| [2419782](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/2419782c7822916f17f23ded1362fa611759657e) | Added validation for USS Johnston deck and hull finishing |
| [884e5a2](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/884e5a21bad982ac1d809ab66188d7086a3d3e9f) | Improved torpedo and AA firing orientations |
| [5f9ee76](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/5f9ee7624e27b14e16c96e4e746d08cc208121c2) | Added validation of USS Johnston weapon firing arcs |
| [b522c75](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/b522c752af8ec1efa8a0850301e728474e2be4d2) | Added close-up shield and sight details to weapons |
| [d14b8b5](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/d14b8b5636ccf7ddb15fde7b80da5bc32b006e14) | Added coordinate and count validation for USS Johnston weapons |
| [c6d9ebe](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/c6d9ebe88ce230cc15c60522e306c32b7a2aa13b) | Made the USS Johnston gun-position check robust |
| [d8853dd](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/d8853dd5550a4076d36ec85298041f0bfe927602) | Fixed validator execution order after a check encountered an uninitialized variable |
| [4c25f98](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/4c25f981fad36f99186d506c108ed01288ce5700) | Added underwater propeller-shaft and rudder details |
| [6f2082e](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/6f2082e9213097b74a0a962785e61f23e8907095) | Added validator checks for underwater geometry |
| [6eca0c3](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/6eca0c311fa330dbf7537fd22bc34b9a18d91110) | Added hull paint bands and plating seams |
| [c05cb58](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/c05cb58c6223ef4e06d461b48e6c37050b6d0668) | Added hull paint and plating validation |
| [a21f0de](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/a21f0de015b74885247eb0eb2a7bfa91c27eff94) | Added segmented deck-edge safety rails |
| [6574bb8](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/6574bb87cec98cf543dc3a93347228dd48a51f80) | Added safety-rail validation |
| [1a9cabb](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/1a9cabbf2ef3d16dc6f65c2b01c1ab6e96c31fa0) | Added bridge-side access ladders |
| [34295e2](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/commit/34295e2bf13f7e44d163828018d0d770e80db7dd) | Added validator checks for bridge-side access ladders |

### Automated checks

The latest recorded runs associated with the above bridge-ladder work completed successfully:

- [Godot project validation — run 50573947897](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50573947897) — success.
- [Godot project validation — run 50573944044](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50573944044) — success.
- [Android APK build — run 50573943917](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50573943917) — success.

## 7. Known unfinished areas and limitations

This section is intentionally transparent. A prototype can contain working systems and still have significant work remaining.

- **Visual production quality:** procedural geometry is not the same as finished high-detail authored assets. Final materials, textures, decals, lighting, and visual polish remain broader project needs.
- **Full model review:** each vessel needs systematic review from top, sides, bow, stern, and underwater angles, including scale and component placement.
- **USS Johnston:** multiple dedicated details and structural checks are recorded, but a final all-angle art review and real-device performance review are not established by code validation alone.
- **Android device QA:** the repository records successful APK export; a comprehensive physical-device launch, touch, battle, and performance test is a separate step.
- **Production release:** the documented APK is a debug build, not a production-signed store package.
- **Audio and content expansion:** final sound design, maps, missions, progression, optimization, and optional multiplayer are not represented as completed production features.
- **Compatibility:** hardware and Android-version differences require testing beyond automated project validation.

## 8. Version and repository policy

- The existing project version remains **1.01.00**.
- Ordinary fixes and documentation changes do not automatically create a new release.
- A new version or named release requires explicit owner approval.
- The pause notice is documentation only. It does not delete project code, remove release assets, or alter the version identity.
- Historical commit links are retained so the work can be inspected and traced.

## 9. Acknowledgement

Thank you to everyone who has followed the project, tested its builds, reviewed its code, or encouraged its development.

We are sorry that development is being paused. The work already recorded in this repository remains part of the project's history. Until development resumes, this README serves as the project's status notice and technical record.

<div align="center">

### <span style="color:#dc2626">⚓ END OF CURRENT DEVELOPMENT LOG ⚓</span>

**THE PROJECT IS PAUSED — THE REPOSITORY REMAINS PRESERVED.**

*Built with Godot 4 · Documented with care · Version 1.01.00*

</div>
