# Android APK readiness tracker

**Current estimate: 59% toward the first installable Android debug APK.**

This is a milestone-weighted estimate, not a prediction of elapsed time and not a claim that an APK already exists. It tracks the first installable test build; a polished release with final art, audio, optimization, signing, and store preparation is a larger goal.

| Milestone | Weight | Completion | Contribution |
|---|---:|---:|---:|
| Core playable prototype and requested ship catalogue | 45% | 70% | 31.5% |
| Automated data, Godot import, and main-scene validation | 20% | 100% | 20% |
| Android export configuration (preset and automated SDK/template setup) | 15% | 50% | 7.5% |
| Successful APK export and artifact verification | 10% | 0% | 0% |
| Install and smoke-test on a real Android device | 10% | 0% | 0% |
| **Total** | **100%** |  | **59%** |

## Verified now

- The catalogue validator requires exactly 35 unique ship IDs, including 33 combat-capable ships and exactly two hospital ships.
- The Python project-data validation passes.
- GitHub Actions run [50492507095](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50492507095) completed successfully. Its Godot import and main-scene launch steps both passed with script/engine-error log checks.
- The project targets Godot 4 and the GL Compatibility renderer, with landscape orientation configured.
- An Android debug export preset now exists with package ID `com.rofpalysteam.battleofthewarshipsworld` and 64-bit ARM selected.
- An Android GitHub Actions workflow now installs Java, Android SDK components, and Godot export templates, then attempts a debug APK export and artifact upload. Its first run is pending; this setup is only partially credited until the APK is produced.

## Still required before an APK exists

1. Configure a reproducible Android export preset and unique application/package identifier.
2. Ensure the matching Godot Android export templates and Android SDK/JDK are available in the build environment.
3. Export an APK and verify the generated artifact rather than assuming a successful editor launch means an APK exists.
4. Install the APK on a real Android device and test launch, touch controls, display orientation, and a complete battle.

## How the percentage changes

A milestone only earns completion credit after its output is present and verified. A green desktop Godot validation run does **not** count as an Android APK build. The estimate will be revised as milestones are completed or regressions are found.
