#region Typing the start
if (typing) {
	if (is_pressed(vk_enter)) {
		var start = avo_parse_start(keyboard_string);

		if (start != undefined) {
			global.avo_start_time = max(start, 0);
			restart = true;
		}

		typing = false;
	} else if (is_pressed(global.controls_debug.start)) {
		typing = false;
	}
} else if (is_pressed(global.controls_debug.start)) {
	typing = true;
	keyboard_string = "";
	toggle_freeze = !global.avo_frozen;
}
#endregion

#region Rhythm
if (!typing && !global.avo_frozen && is_pressed(global.controls_debug.tap) && instance_exists(objAvoController) && !objAvoController.dead) {
	avo_tap(objAvoController.time);
}
#endregion

#region Another attack, or another version of attack 13 (see scrAvoLab)
steps++;

//Not right after a restart, the key could still count as pressed and it would restart again and again
if (!typing && steps > 5) {
	var jump = is_pressed(global.controls_debug.attack_next) - is_pressed(global.controls_debug.attack_back);
	var change = is_pressed(global.controls_debug.lab_next) - is_pressed(global.controls_debug.lab_back);

	if (jump != 0) {
		global.avo_start_time = avo_attack_jump(attack_time, jump);
		global.avo_lab = false;
		restart = true;
	} else if (change != 0) {
		global.avo_v13 = (global.avo_v13 + change + AVO_V13_COUNT) % AVO_V13_COUNT;
		global.avo_lab = true;
		global.avo_start_time = AVO_LAB_FROM;
		restart = true;
	} else if (is_pressed(global.controls_debug.lab_end)) {
		global.avo_lab = false;
	} else if (!global.avo_frozen && avo_lab_step()) {
		restart = true;
	}
}
#endregion

#region Speed
if (!typing && is_pressed(global.controls_debug.speed)) {
	avo_next_speed();
}
#endregion

#region Freezing
if (!typing && !restart) {
	if (is_pressed(global.controls_debug.freeze)) {
		toggle_freeze = true;
	}

	held_frames = is_held(global.controls_debug.frame) ? held_frames + 1 : 0;

	if (held_frames == 1 || (held_frames > 20 && held_frames % 3 == 0)) {
		if (global.avo_frozen) {
			next_frame = true;
		} else {
			toggle_freeze = true;
		}
	}
}
#endregion

//The engine can only restart when everything is active
if (restart || is_pressed(global.controls.restart) || is_pressed(global.controls_misc.reset)) {
	typing = false;
	toggle_freeze = false;
	next_frame = false;
	unfreeze();
}
