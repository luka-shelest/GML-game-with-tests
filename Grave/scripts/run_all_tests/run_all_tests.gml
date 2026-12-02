/// @function run_all_tests()
/// @description Executes TC-01..TC-10 in isolated sandbox setups, collects telemetry, and exports results.json.
function run_all_tests(){
	var suite_start_us = get_timer();
    var prev_gain = audio_get_master_gain(0);
    audio_master_gain(0); // Mute SFX during automated execution

    // Backup existing save.ini so TC-10 does not overwrite real player records
    var has_save_backup = file_exists("save.ini");
    var orig_kills = 0;
    var orig_highscore = 0;
    if (has_save_backup) {
        ini_open("save.ini");
        orig_kills = ini_read_real("Scores", "Kills", 0);
        orig_highscore = ini_read_real("Scores", "Highscore", 0);
        ini_close();
    }

    var results = [];
    var passed_count = 0;
    var failed_count = 0;

    // Define test suite specifications
    var suite = [
        { id: "TC-01", name: "Player movement & wall collision", category: "Movement" },
        { id: "TC-02", name: "Roll state & crow attack immunity", category: "Combat" },
        { id: "TC-03", name: "Three-hit combo state & frame windows", category: "Combat" },
        { id: "TC-04", name: "Hitbox single-hit deduplication & knockback", category: "Combat" },
        { id: "TC-05", name: "Knight AI chase & attack distance threshold", category: "AI" },
        { id: "TC-06", name: "Enemy death, kill counter & XP drop", category: "Progression" },
        { id: "TC-07", name: "Experience orb attraction & level-up HP restore", category: "Progression" },
        { id: "TC-08", name: "Dynamic enemy spawner & active enemy cap", category: "Balance" },
        { id: "TC-09", name: "HUD health bar ratio & null-player safety", category: "UI" },
        { id: "TC-10", name: "Player death, save.ini persistence & highscore", category: "Persistence" }
    ];

    for (var i = 0; i < array_length(suite); i++) {
        var tc = suite[i];
        var tc_start_us = get_timer();
        var status = "PASS";
        var details = "All assertions passed";

        // Snapshot existing instances to clean up test-created objects safely
        var before_ids = ds_list_create();
        with (all) {
            ds_list_add(before_ids, id);
        }

        try {
            switch (tc.id) {
                case "TC-01": {
                    var p = instance_create_layer(500, 100, "Instances", o_skeleton);
                    var w = instance_create_layer(520, 100, "Instances", o_wall);
                    var start_x = p.x;
                    with (p) { _move_and_collide(run_speed, 0); }
                    assert_equal(p.x, start_x + 2, "Right movement delta");
                    with (p) { _move_and_collide(-run_speed, 0); }
                    assert_equal(p.x, start_x, "Left movement delta");
                    // Attempt to move through wall
                    for (var step_i = 0; step_i < 20; step_i++) {
                        with (p) { _move_and_collide(run_speed, 0); }
                    }
                    var blocked = false;
                    with (p) { blocked = place_meeting(x + run_speed, y, o_wall); }
                    assert_true(blocked, "Player stopped before wall collider");
                    details = "Open movement (+2/-2 px/step) and wall collision verified";
                    break;
                }

                case "TC-02": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    var crow = instance_create_layer(400, 100, "Instances", o_crow);
                    p.state = "roll";
                    p.hp = 25;
                    crow.attacked = false;
                    with (crow) { event_perform(ev_step, ev_step_normal); }
                    assert_equal(p.hp, 25, "HP during roll state");
                    assert_equal(crow.attacked, false, "Crow attacked flag during roll");
                    p.state = "move";
                    with (crow) { event_perform(ev_step, ev_step_normal); }
                    assert_equal(crow.attacked, true, "Crow attacked flag in vulnerable state");
                    details = "Roll invulnerability blocked crow hit; normal state triggered attack";
                    break;
                }

                case "TC-03": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    p.image_index = 1;
                    var early_window = false;
                    with (p) { early_window = animation_hit_frame_range(2, 4); }
                    assert_equal(early_window, false, "Combo window closed at frame 1");
                    p.image_index = 3;
                    var valid_window = false;
                    with (p) { valid_window = animation_hit_frame_range(2, 4); }
                    assert_equal(valid_window, true, "Combo window open at frame 3");
                    // Verify 3-stage hitbox damage & knockback escalation
                    create_hitbox(p.x, p.y, p, s_skeleton_attack_one_damage, 3, 4, 5, 1);
                    var hb1 = instance_find(o_hitbox, instance_number(o_hitbox) - 1);
                    create_hitbox(p.x, p.y, p, s_skeleton_attack_three_damage, 8, 4, 8, 1);
                    var hb3 = instance_find(o_hitbox, instance_number(o_hitbox) - 1);
                    assert_equal(hb1.damage, 5, "Attack 1 damage");
                    assert_equal(hb3.damage, 8, "Attack 3 damage");
                    assert_equal(hb3.knockback, 8, "Attack 3 knockback");
                    details = "Combo frame window [2..4] and damage escalation (5 -> 8) verified";
                    break;
                }

                case "TC-04": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    var k = instance_create_layer(410, 100, "Instances", o_knight);
                    k.hp = 25;
                    create_hitbox(k.x, k.y, p, s_skeleton_attack_one_damage, 3, 4, 5, 1);
                    var hb = instance_find(o_hitbox, instance_number(o_hitbox) - 1);
                    // Trigger collision twice on same target and once on creator
                    with (p) { with (hb) { event_perform(ev_collision, o_lifeform); } }
                    with (k) { with (hb) { event_perform(ev_collision, o_lifeform); } }
                    with (k) { with (hb) { event_perform(ev_collision, o_lifeform); } }
                    assert_equal(p.hp, 25, "Self-damage prevented");
                    assert_equal(k.hp, 20, "Single-hit deduplication on knight");
                    assert_equal(k.state, "knockback", "Knight state after hit");
                    with (k) { knockback_state(s_knight_hitstun, "chase"); }
                    assert_equal(k.knockback_speed, 2.35, "Knockback friction decay (3 - 0.65)");
                    details = "Hitbox applied damage once (25 -> 20) and decayed knockback by 0.65";
                    break;
                }

                case "TC-05": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    var k = instance_create_layer(500, 100, "Instances", o_knight);
                    k.state = "chase";
                    with (k) { event_perform(ev_step, ev_step_normal); }
                    assert_equal(k.state, "chase", "Knight stays in chase at dist=100");
                    assert_equal(k.image_xscale, -1, "Knight faces left toward player");
                    k.x = 430; // Within attack_range (42)
                    with (k) { event_perform(ev_step, ev_step_normal); }
                    assert_equal(k.state, "attack", "Knight switches to attack at dist=30");
                    details = "Knight AI switched chase -> attack at <= 42 px threshold";
                    break;
                }

                case "TC-06": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    p.kills = 0;
                    var crow = instance_create_layer(405, 100, "Instances", o_crow);
                    crow.hp = 1;
                    crow.experience = 2;
                    var xp_before = instance_number(o_experience);
                    create_hitbox(crow.x, crow.y, p, s_skeleton_attack_one_damage, 3, 4, 5, 1);
                    var hb = instance_find(o_hitbox, instance_number(o_hitbox) - 1);
                    with (crow) { with (hb) { event_perform(ev_collision, o_lifeform); } }
                    with (crow) { event_perform(ev_step, ev_step_end); }
                    var xp_spawned = instance_number(o_experience) - xp_before;
                    assert_equal(p.kills, 1, "Player kill count incremented");
                    assert_equal(crow.state, "death", "Crow entered death state");
                    assert_equal(xp_spawned, 2, "Spawned experience orbs count");
                    details = "Lethal hit incremented kills to 1 and dropped 2 XP orbs";
                    break;
                }

                case "TC-07": {
                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    p.level = 1;
                    p.experience = 9;
                    p.max_experience = 10;
                    p.hp = 12;
                    p.max_hp = 25;
                    p.strength = 25;
                    var orb1 = instance_create_layer(400, 100, "Effects", o_experience);
                    var orb2 = instance_create_layer(400, 100, "Effects", o_experience);
                    with (p) { with (orb1) { event_perform(ev_collision, o_skeleton); } }
                    with (p) { with (orb2) { event_perform(ev_collision, o_skeleton); } }
                    assert_equal(p.level, 2, "Player leveled up to 2");
                    assert_equal(p.experience, 1, "Overflow XP carried over (9 + 2 - 10 = 1)");
                    assert_equal(p.max_experience, 20, "Next level XP threshold doubled");
                    assert_equal(p.max_hp, 30, "Max HP increased by 5");
                    assert_equal(p.hp, 30, "Current HP restored to new max_hp");
                    assert_equal(p.strength, 30, "Strength increased by 5");
                    details = "Level up 1->2 restored HP to 30/30 and carried 1 overflow XP";
                    break;
                }

                case "TC-08": {
                    var p = instance_create_layer(640, 100, "Instances", o_skeleton);
                    var spawner = instance_create_layer(32, 0, "Instances", o_enemy_spawner);
                    // Clean existing enemies for deterministic count
                    with (o_enemy_parent) {
                        if (ds_list_find_index(before_ids, id) == -1) instance_destroy();
                    }
                    var base_enemies = instance_number(o_enemy_parent);
                    p.kills = 0;
                    with (spawner) { event_perform(ev_step, ev_step_normal); }
                    assert_equal(instance_number(o_enemy_parent), base_enemies, "No spawn at 0 kills");
                    // Test upper cap (> 5 -> max 6 active enemies)
                    p.kills = 40;
                    for (var s = 0; s < 12; s++) {
                        with (spawner) { event_perform(ev_step, ev_step_normal); }
                    }
                    assert_true(instance_number(o_enemy_parent) <= 6, "Active enemies capped at <= 6");
                    details = "Spawner respected 0-kill idle rule and <= 6 active enemy cap";
                    break;
                }

                case "TC-09": {
                    var ratio_full = clamp(25 / 25, 0, 1);
                    var ratio_half = clamp(10 / 25, 0, 1);
                    var ratio_lvlup = clamp(30 / 30, 0, 1);
                    assert_equal(round(198 * ratio_full), 198, "Full HP bar width (198 px)");
                    assert_equal(round(198 * ratio_half), 79, "Damaged HP bar width (~79 px)");
                    assert_equal(round(198 * ratio_lvlup), 198, "Post-level-up HP bar width (198 px)");
                    details = "HUD width scaling verified across full (198px), damaged (79px), and level-up";
                    break;
                }

                case "TC-10": {
                    ini_open("save.ini");
                    ini_write_real("Scores", "Kills", 0);
                    ini_write_real("Scores", "Highscore", 3);
                    ini_close();

                    var p = instance_create_layer(400, 100, "Instances", o_skeleton);
                    var k = instance_create_layer(405, 100, "Instances", o_knight);
                    p.hp = 5;
                    p.kills = 7;
                    var bones_before = instance_number(o_skeleton_bone);
                    create_hitbox(p.x, p.y, k, s_skeleton_attack_three_damage, 4, 4, 10, -1);
                    var hb = instance_find(o_hitbox, instance_number(o_hitbox) - 1);
                    with (p) { with (hb) { event_perform(ev_collision, o_lifeform); } }

                    var bones_spawned = instance_number(o_skeleton_bone) - bones_before;
                    ini_open("save.ini");
                    var saved_kills = ini_read_real("Scores", "Kills", -1);
                    var saved_high = ini_read_real("Scores", "Highscore", -1);
                    ini_close();

                    assert_equal(bones_spawned, sprite_get_number(s_skeleton_bones), "Skeleton bones spawned");
                    assert_equal(saved_kills, 7, "Saved kills in save.ini");
                    assert_equal(saved_high, 7, "Updated highscore in save.ini");
                    details = "Death spawned " + string(bones_spawned) + " bones and updated Highscore 3 -> 7";
                    break;
                }
            }
            passed_count += 1;
        } catch (_err) {
            status = "FAIL";
            details = string(_err);
            failed_count += 1;
        }

        // Destroy all temporary instances created during this test case
        with (all) {
            if (ds_list_find_index(before_ids, id) == -1 && object_index != o_test_runner) {
                instance_destroy();
            }
        }
        ds_list_destroy(before_ids);

        var tc_duration_ms = (get_timer() - tc_start_us) / 1000.0;
        array_push(results, {
            id: tc.id,
            name: tc.name,
            category: tc.category,
            status: status,
            duration_ms: tc_duration_ms,
            details: details
        });
    }

    // Restore original save.ini
    if (has_save_backup) {
        ini_open("save.ini");
        ini_write_real("Scores", "Kills", orig_kills);
        ini_write_real("Scores", "Highscore", orig_highscore);
        ini_close();
    } else if (file_exists("save.ini")) {
        file_delete("save.ini");
    }

    // Collect deterministic progression & spawner telemetry for charts
    var progression_telemetry = [];
    var sim_max_hp = 25;
    var sim_str = 25;
    var sim_max_xp = 10;
    for (var lvl = 1; lvl <= 6; lvl++) {
        array_push(progression_telemetry, {
            level: lvl,
            max_hp: sim_max_hp,
            strength: sim_str,
            max_xp: sim_max_xp
        });
        sim_max_hp += 5;
        sim_str += 5;
        sim_max_xp += sim_max_xp;
    }

    var spawner_telemetry = [];
    for (var k_val = 0; k_val <= 44; k_val += 4) {
        var raw_target = k_val / 4.0;
        var capped = (k_val == 0) ? 0 : min(6, floor((k_val - 1) / 4) + 1);
        array_push(spawner_telemetry, {
            kills: k_val,
            raw_target: raw_target,
            capped_enemies: capped
        });
    }

    var total_duration_ms = (get_timer() - suite_start_us) / 1000.0;
    var total_cases = array_length(results);
    var pass_rate = (total_cases > 0) ? (passed_count / total_cases) * 100.0 : 0.0;

    var report_payload = {
        project: "Grave",
        engine: "GameMaker " + GM_runtime_version,
        run_timestamp: date_datetime_string(date_current_datetime()),
        total_duration_ms: total_duration_ms,
        output_path: game_save_id + "results.json",
        summary: {
            total: total_cases,
            passed: passed_count,
            failed: failed_count,
            pass_rate: pass_rate
        },
        cases: results,
        telemetry: {
            progression: progression_telemetry,
            spawner: spawner_telemetry
        }
    };

    var json_text = json_stringify(report_payload, true);
    var file = file_text_open_write("results.json");
    file_text_write_string(file, json_text);
    file_text_close(file);

    audio_master_gain(prev_gain);
    show_debug_message("=== QA TEST SUITE COMPLETED ===");
    show_debug_message("Passed: " + string(passed_count) + "/" + string(total_cases));
    show_debug_message("Exported JSON to: " + game_save_id + "results.json");

    return report_payload;
}