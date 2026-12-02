# GML-game-with-tests
2D hack-and-slash game reminiscent of Dark Souls. Developing combat mechanics, enemy AI, and a leveling system using GameMaker Studio 2.

In order to play the game, download the "PlayGrave.zip" file.

Controls:
Move Left - A,
Move Right - D,
Roll - K,
Attack - J,
Restart - R

## QA & Automated Testing

This repository includes a dedicated QA suite (`tests/`) combining manual test documentation, an in-engine GML automated test harness, and a Python reporting/visualization pipeline.

### Test Artifacts Structure
* [`tests/docs/test_cases.md`](tests/docs/test_cases.md) — 10 functional, integration, boundary, and persistence test cases (`TC-01`–`TC-10`).
* [`tests/docs/bug_reports.md`](tests/docs/bug_reports.md) — Root-cause defect reports discovered during code review and exploratory testing.
* [`tests/reports/test_report.md`](tests/reports/test_report.md) — Auto-generated execution summary with pass/fail metrics and telemetry charts.
* [`tests/generate_report.py`](tests/generate_report.py) — Python script (`matplotlib`) that parses `results.json` and builds visual QA charts.

### How to Run the Automated Suite
1. Open `Grave/Grave.yyp` in **GameMaker** and run the game (`F5`).
2. Press **`F9`** in `r_graveyard` to execute `run_all_tests()` (press **`F10`** to toggle the on-screen QA overlay). The suite exports `results.json` to GameMaker's save directory.
3. Generate the Markdown report and PNG charts:
   ```bash
   pip install matplotlib
   python tests/generate_report.py
