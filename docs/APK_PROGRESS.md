# Android APK readiness tracker

**Current estimate: 76.5% toward the first installable Android debug APK.**

This is a milestone-weighted estimate, not a prediction of elapsed time and not a claim that an APK already exists. It tracks the first installable test build; a polished release with final art, audio, optimization, signing, and store preparation is a larger goal.

| Milestone | Weight | Completion | Contribution |
|---|---:|---:|---:|
| Core playable prototype and requested ship catalogue | 45% | 70% | 31.5% |
| Automated data, Godot import, and main-scene validation | 20% | 100% | 20% |
| Android export configuration (preset and automated SDK/template setup) | 15% | 100% | 15% |
| Successful APK export and artifact verification | 10% | 100% | 10% |
| Install and smoke-test on a real Android device | 10% | 0% | 0% |
| **Total** | **100%** |  | **76.5%** |

## Verified now

- The catalogue validator requires exactly 35 unique ship IDs, including 33 combat-capable ships and exactly two hospital ships.
- Python project-data validation and Godot import/main-scene validation pass.
- GitHub Actions run [50494777527](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50494777527) completed successfully.
- Android debug APK export succeeded in [run 50494777505](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50494777505).
- The generated file was identified as an Android package containing classes.dex; Godot's export process ran APK signing and APK signature verification successfully (v2 and v3).
- The APK artifact `Battle-of-the-Warships-World-Android-debug` was uploaded successfully. Size: 26,782,380 bytes. Artifact ID: `17312417692`. [Download from GitHub Actions](https://github.com/rofpalysteam-anrofty/Battle-of-the-warships-World/actions/runs/50494777505).
- Android export configuration, SDK/JDK setup, Godot templates, and artifact verification are now credited as complete for the first debug APK milestone.

## Still required before device-tested APK milestone

1. Install the generated debug APK on a real Android device.
2. Smoke-test launch, landscape orientation, touch controls, ship selection, and a complete battle.
3. Fix any device-specific crashes, rendering issues, or performance problems found during testing.

## How the percentage changes

A milestone only earns completion credit after its output is present and verified. A green desktop Godot validation run does **not** count as an Android APK build. The estimate will be revised as milestones are completed or regressions are found.
