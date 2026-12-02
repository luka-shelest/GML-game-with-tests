// Press F9 at any time during gameplay to execute the automated test suite
if (keyboard_check_pressed(vk_f9)) {
    last_report = run_all_tests();
    overlay_visible = true;
}

// Press F10 to toggle the QA summary overlay
if (keyboard_check_pressed(vk_f10) && last_report != noone) {
    overlay_visible = !overlay_visible;
}