# Doriax UI scene save issue

This repository is a learning project for Doriax: the main menu is the current
milestone, not a completed game. Game.scene is a transition destination.

## Reported behavior

The project author reports that changes to `main_menu_ui_buggy.scene` cannot be
saved from the editor. The exact failure mode (save error, ignored edits, or
changes lost after reopening) has not yet been established. An editor defect is
suspected, not confirmed. This issue has not been independently reproduced.

## Environment and files

- Windows; project metadata records Doriax `v0.8.3-11-g426c1b5a`.
- Project: `project.yaml`.
- Affected file: `main_menu_ui_buggy.scene` (internal name: `main_menu_ui`).
- Parent scene: `main_menu.scene`.
- UI behavior: `scripts/MenuUI.lua`.
- Generated engine/build files and per-user settings are intentionally excluded.

## Suggested reproduction check

1. Open this project in the matching Doriax Editor version.
2. Open `main_menu_ui_buggy.scene` and change a visible property, such as the
   position of `logo_image` or the text on `version_text`.
3. Save the scene and inspect the file diff on disk.
4. Close and reopen the scene; check whether the edit persists.
5. If necessary, repeat after a Play/Stop cycle and compare the results.

Expected: saved edits appear on disk and survive reopening.
Please record the actual result, any console errors, and whether this occurs
before or only after Play. These are investigation steps, not verified repro steps.

## Additional observation

The saved `project.yaml` currently lists `Game.scene` twice. This is preserved
in the snapshot; its relationship to the UI save issue is unknown.
