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
