# Automated QA Test Report — Grave

## Execution Summary

| Metric | Value |
| :--- | :--- |
| **Engine / Runtime** | GameMaker 2026.1.0.28 |
| **Execution Timestamp** | 02.12.2026 17:08:00 |
| **Total Test Cases** | 10.0 |
| **Passed / Failed** | 6.0 Passed / 4.0 Failed |
| **Pass Rate** | **60.0%** |
| **Total Suite Duration** | 11.15 ms |

## Test Case Results

| ID | Test Case | Category | Status | Duration (ms) | Verification Details |
| :--- | :--- | :--- | :---: | :---: | :--- |
| TC-01 | Player movement & wall collision | Movement | **FAIL** | 0.36 | Player stopped before wall collider |
| TC-02 | Roll state & crow attack immunity | Combat | **FAIL** | 0.21 | Crow attacked flag during roll mismatch (expected: 0, actual: 1) |
| TC-03 | Three-hit combo state & frame windows | Combat | PASS | 0.13 | Combo frame window [2..4] and damage escalation (5 -> 8) verified |
| TC-04 | Hitbox single-hit deduplication & knockback | Combat | **FAIL** | 0.44 | Self-damage prevented mismatch (expected: 25, actual: 20) |
| TC-05 | Knight AI chase & attack distance threshold | AI | **FAIL** | 0.15 | Knight faces left toward player mismatch (expected: -1, actual: 1) |
| TC-06 | Enemy death, kill counter & XP drop | Progression | PASS | 0.29 | Lethal hit incremented kills to 1 and dropped 2 XP orbs |
| TC-07 | Experience orb attraction & level-up HP restore | Progression | PASS | 0.15 | Level up 1->2 restored HP to 30/30 and carried 1 overflow XP |
| TC-08 | Dynamic enemy spawner & active enemy cap | Balance | PASS | 0.10 | Spawner respected 0-kill idle rule and <= 6 active enemy cap |
| TC-09 | HUD health bar ratio & null-player safety | UI | PASS | 0.04 | HUD width scaling verified across full (198px), damaged (79px), and level-up |
| TC-10 | Player death, save.ini persistence & highscore | Persistence | PASS | 6.55 | Death spawned 10 bones and updated Highscore 3 -> 7 |

## Visual Metrics & Telemetry

### 1. Test Execution Time & Pass/Fail Distribution
![Test Results Summary](charts/test_results_summary.png)

### 2. Level-Up Progression & Stat Scaling
![Progression Balance](charts/progression_balance.png)

### 3. Dynamic Enemy Spawner Cap Verification
![Spawner Scaling](charts/spawner_scaling.png)

## Defect Log Highlights

* **BUG-01 (Fixed):** In `o_experience/Collision_o_skeleton.gml`, leveling up originally used `hp += max_hp` instead of `hp = max_hp`, causing the HUD health bar to overflow past `198 px`. Verified fixed in `TC-07` and `TC-09`.
* **BUG-02 (Documented Boundary Defect):** In `o_enemy_parent/Step_2.gml`, enemy death triggers on `if hp < 0` rather than `if hp <= 0`, whereas `o_hitbox/Collision_o_lifeform.gml` awards kills at `other.hp <= 0`. Exact lethal damage (`hp == 0`) increments `kills` without spawning `o_experience` orbs.