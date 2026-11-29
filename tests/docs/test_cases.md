# Test Cases

## Test Coverage Summary

| ID | Title | Module | Priority | Automation Status |
|---|---|---|---|---|
| TC-01 | Player Movement and Wall Collision | `o_skeleton`, `_move_and_collide`, `o_wall` | High | Manual |
| TC-02 | Player Roll and Invulnerability During Crow Collision | `o_skeleton`, `o_crow` | High | Manual |
| TC-03 | Three-Hit Player Combo and Combo Window Timing | `o_skeleton`, `animation_hit_frame_range` | High | Manual |
| TC-04 | Prevention of Multiple Damage from a Single Hitbox and Knockback | `o_hitbox`, `o_lifeform`, `knockback_state` | High | Manual |
| TC-05 | Knight AI: Chasing and Switching to Attack Based on Distance | `o_knight` | Medium | Manual |
| TC-06 | Enemy Death, Kill Count Update, and Experience Orb Drops | `o_hitbox`, `o_enemy_parent`, `o_knight`, `o_crow` | High | Manual |
| TC-07 | Experience Attraction and Level-Up with HP Restoration | `o_experience`, `o_skeleton` | Critical | Manual |
| TC-08 | Dynamic Enemy Spawning and On-Screen Enemy Limit | `o_enemy_spawner` | Medium | Manual |
| TC-09 | HUD Rendering and Health Bar Boundary Values | `o_hud` | Medium | Manual |
| TC-10 | Player Death, High Score Saving, and Game Restart | `o_hitbox`, `o_skeleton_bone`, `o_highscore` | Critical | Manual |

*Note: All test cases are marked as Manual because the described procedures involve manual input and observation. No automated test scripts are specified.*

***

## TC-01. Player Movement and Wall Collision

**Priority:** High | **Type:** Functional  
**Modules in code:** `o_skeleton` (Step_0), `_move_and_collide`, `o_wall`

**Preconditions:**
The game is running in the `r_graveyard` room. `o_skeleton` is in the `"move"` state, and an obstacle (`o_wall`) is located nearby.

**Steps:**
1. Hold the D key (or →) while moving through an open area.
2. Hold the A key (or ←) while moving through an open area.
3. Move directly towards an `o_wall` object until the player reaches it.

**Expected Result:**
- The character moves to the right at `run_speed = 2` pixels per frame, `image_xscale = 1`, and the `s_skeleton_run` animation is played.
- The character moves to the left with `image_xscale = -1`.
- When the character reaches `o_wall`, the `_move_and_collide` function prevents the character from passing through the wall. The player's x-coordinate does not enter the `o_wall` collider.

## TC-02. Player Roll and Invulnerability During Crow Collision

**Priority:** High | **Type:** Functional / Combat  
**Modules in code:** `o_skeleton` (state = `"roll"`), `o_crow` (Step_0)

**Preconditions:**
`o_skeleton` is in the `"move"` state with `hp = 25`. An `o_crow` is flying towards the player (`damage = 5`).

**Steps:**
1. Press the roll key (Space / S) when approaching the `o_crow`.
2. Monitor `o_skeleton.hp` and `o_crow.attacked` during the `s_skeleton_roll` animation.
3. Wait until the animation finishes (`animation_end()`).

**Expected Result:**
- The character switches to the `"roll"` state and moves at `roll_speed = 3` in the direction indicated by `image_xscale`.
- While `o_skeleton.state == "roll"`, the collision condition in `o_crow` is not triggered. `o_skeleton.hp` remains 25, and `o_crow.attacked` remains `false`.
- After the roll animation finishes, the character returns to the `"move"` state.

## TC-03. Three-Hit Player Combo and Combo Window Timing

**Priority:** High | **Type:** Functional / Combat  
**Modules in code:** `o_skeleton` (`attack_one`, `attack_two`, `attack_three`), `animation_hit_frame_range`

**Preconditions:**
`o_skeleton` is in the `"move"` state.

**Steps:**
1. Press the attack button (LCtrl / J / LMB) once and do not press it again.
2. Repeat the attack, pressing the button again during frames 2–4 of the `s_skeleton_attack_one` animation, and then during frames 2–4 of the `s_skeleton_attack_two` animation.

**Expected Result:**
- When the attack button is pressed only once, `attack_one` is played. A hitbox is created on frame 0 with `damage = 5` and `knockback = 3`. After the animation finishes, the character returns to the `"move"` state.
- When the attack button is pressed within the correct timing windows, the full combo is performed: `attack_one` (`damage = 5`) → `attack_two` (frame 1, `damage = 5`) → `attack_three` (frame 2, `damage = 8`, `knockback = 8`). After the combo finishes, the character returns to the `"move"` state.

## TC-04. Prevention of Multiple Damage from a Single Hitbox and Knockback

**Priority:** High | **Type:** Integration / Combat  
**Modules in code:** `o_hitbox` (Create_0, Collision_o_lifeform), `knockback_state`

**Preconditions:**
An `o_knight` is located near `o_skeleton` (`hp = 25`, `state = "chase"`).

**Steps:**
1. Perform the player's first attack (`damage = 5`, `knockback = 3`) and hit the `o_knight`.
2. Check how much health is deducted during the lifetime of a single `o_hitbox` (`lifespan = 4` frames).
3. Monitor changes in `knockback_speed` and the enemy's state over the following frames.

**Expected Result:**
- The creator of the hitbox (`creator == o_skeleton`) does not take damage from its own attack.
- The `o_knight` object is added to the `hit_objects` list. Therefore, its health is reduced exactly once per attack (from 25 to 20), rather than on every frame of collision.
- The enemy switches to the `"knockback"` state. Its knockback speed decreases by a factor of 0.65 per frame until it reaches 0. The enemy then returns to the `"chase"` state.

## TC-05. Knight AI: Chasing and Switching to Attack Based on Distance

**Priority:** Medium | **Type:** Functional / AI  
**Modules in code:** `o_knight` (Create_0, Step_0)

**Preconditions:**
Both `o_skeleton` and `o_knight` are present in the scene and are more than 42 pixels apart (`attack_range = 42`).

**Steps:**
1. Observe the behaviour of `o_knight` when it is 100 pixels away from the player.
2. Approach the knight until the distance is 42 pixels or less.
3. Wait until the 4th frame of the `s_knight_attack` animation.

**Expected Result:**
- At a distance greater than 42 pixels, the knight remains in the `"chase"` state, turns to face the player (`image_xscale = sign(o_skeleton.x - x)`), and moves at `chase_speed = 1`.
- At a distance of 42 pixels or less, the knight switches to the `"attack"` state and creates a hitbox on frame 4 with `damage = 10` and `knockback = 4`.

## TC-06. Enemy Death, Kill Count Update, and Experience Orb Drops

**Priority:** High | **Type:** Integration / Progression  
**Modules in code:** `o_hitbox` (Collision_o_lifeform), `o_enemy_parent` (Step_2), `o_knight`, `o_crow`

**Preconditions:**
`o_skeleton.kills = 0`. The scene contains an `o_crow` (`hp = 1`, `experience = 2`) and an `o_knight` (`hp = 25`, `experience = 5`).

**Steps:**
1. Deliver a fatal attack (`hp < 0`) to the `o_crow`.
2. Attack the `o_knight` repeatedly until its `hp < 0`.

**Expected Result:**
- After the crow dies, `o_skeleton.kills` increases by 1. Exactly 2 instances of `o_experience` and 6 `o_feather` particles are spawned.
- After the knight dies, `o_skeleton.kills` reaches 2. The enemy switches to the `"death"` state, and exactly 5 instances of `o_experience` are created in the `"Effects"` layer.

## TC-07. Experience Attraction and Level-Up with HP Restoration

**Priority:** Critical | **Type:** Functional / Progression  
**Modules in code:** `o_experience` (Step_0, Collision_o_skeleton), `o_skeleton`

**Preconditions:**
The player's values are: `level = 1`, `experience = 9`, `max_experience = 10`, `hp = 12`, `max_hp = 25`, `strength = 25`. There are 2 `o_experience` orbs nearby.

**Steps:**
1. Observe how the `o_experience` orbs move relative to the player.
2. Collect both `o_experience` orbs (a total of +2 experience points).

**Expected Result:**
- The orbs accelerate towards `o_skeleton` (`acceleration = 0.25`), up to a maximum speed of `max_speed = 6`.
- When the experience threshold (`experience >= 10`) is reached, the player's level increases to `level = 2`. The remaining experience is preserved (`experience = 1`), the experience threshold is doubled (`max_experience = 20`), `max_hp` increases to 30, current health is restored exactly to the new maximum (`hp = 30`), and `strength` increases to 30.

## TC-08. Dynamic Enemy Spawning and On-Screen Enemy Limit

**Priority:** Medium | **Type:** Boundary / Gameplay Balance  
**Modules in code:** `o_enemy_spawner` (Step_0)

**Preconditions:**
`o_enemy_spawner` is active in the `r_graveyard` room, and no enemies are present (`enemy_count = 0`).

**Steps:**
1. Check enemy spawning when `o_skeleton.kills = 0`.
2. Set `o_skeleton.kills = 8` (`kills / 4 = 2`) and check the number of spawned enemies and their x-coordinates.
3. Set `o_skeleton.kills = 40` (`kills / 4 = 10`) and check the maximum number of enemies in the room.

**Expected Result:**
- When `kills = 0`, the condition `enemy_count < kills / 4` (`0 < 0`) is false, so no enemies spawn.
- When `kills = 8`, 2 enemies (`o_knight` or `o_crow`) spawn within the range `x ∈ [220, room_width - 220]`, at a safe distance of at least 200 pixels from `o_skeleton.x`.
- When `kills = 40`, the `if enemy_count > 5 exit;` limit is triggered. No more than 6 enemies are present on the screen at the same time (`enemy_count <= 6`).

## TC-09. HUD Rendering and Health Bar Boundary Values

**Priority:** Medium | **Type:** UI / Boundary  
**Modules in code:** `o_hud` (Create_0, Draw_64)

**Preconditions:**
The game room is running with `o_hud` and `o_skeleton` present (`hp_width = 198`).

**Steps:**
1. Check the HUD display at full health (`hp = max_hp = 25`), with `kills = 3` and `level = 2`.
2. Check the health bar width after taking damage (`hp = 10`) and after levelling up (`hp = max_hp = 30`).
3. Check how the HUD behaves after `o_skeleton` is destroyed.

**Expected Result:**
- The health bar fills exactly 198 pixels within its frame. The correct counters are displayed: `Kills: 3` and `Level: 2`.
- When HP is lost, the white health bar gradually decreases (`lerp(..., 0.2)`) in proportion to `hp / max_hp`. After a level-up, it returns to exactly 198 pixels in width without exceeding the frame boundaries.
- If `o_skeleton` does not exist, the game does not crash due to an attempt to access a non-existent instance (`if not instance_exists(o_skeleton) exit;`).

## TC-10. Player Death, High Score Saving, and Game Restart

**Priority:** Critical | **Type:** End-to-End / Persistence  
**Modules in code:** `o_hitbox` (Collision_o_lifeform), `o_skeleton_bone`, `o_highscore`

**Preconditions:**
The `save.ini` file contains a previous record: `Highscore = 3`. The player in `r_graveyard` has `kills = 7` and `hp = 5`.

**Steps:**
1. Receive a fatal attack (`damage = 10`, resulting in `hp <= 0`).
2. Wait for `alarm[0]` (60 frames) to trigger in the created `o_skeleton_bone` objects.
3. On the `r_game_over` screen, check the displayed values and press the R key.

**Expected Result:**
- When `hp <= 0`, 10 bones (`o_skeleton_bone`) are created. The values `Kills = 7` and the updated `Highscore = 7` are written to `save.ini`.
- After 60 frames, the game transitions to the `r_game_over` room, where `o_highscore` displays `Kills: 7` and `Highscore: 7`.
- When R is pressed, `game_restart()` is called, and a new game session starts.