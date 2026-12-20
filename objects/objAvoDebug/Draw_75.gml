#region Timer
//The controller can't be read while it's frozen
if (instance_exists(objAvoController)) {
	time = objAvoController.time;
}

var right = display_get_gui_width() - 12;
draw_set_color(c_white);
draw_set_halign(fa_right);

draw_set_font(fntMenu2);
draw_text_outline(right, 4, avo_format_time(time), c_black);

draw_set_font(fntMenu3);
draw_text_outline(right, 32, (global.debug_god_mode ? "GOD MODE   " : "") + ((global.avo_speed != 1) ? $"SPEED {round(global.avo_speed * 100)}%   " : "") + $"Frame {avo_time_to_frame(time)}", c_black);

global.avo_debug_text = [ $"Frame {avo_time_to_frame(time)}", $"Attack {avo_attack_name((instance_exists(objAvoController) && objAvoController.dead) ? objAvoController.loop_from : time)}"];
draw_text_outline(right, 52, global.avo_debug_text[1], c_black);

if (typing) {
	var start = avo_parse_start(keyboard_string);
	var preview = (start != undefined) ? $"= {avo_format_time(start)}, frame {avo_time_to_frame(start)}" : "740 = frame, 14.8 = time";
	draw_text_outline(right, 72, $"Start from: {keyboard_string}_", c_black);
	draw_text_outline(right, 92, preview, c_black);
	draw_text_outline(right, 112, "Enter = start, F8 = cancel", c_black);
} else if (global.avo_frozen) {
	draw_text_outline(right, 72, "F7 = next frame, F6 = play", c_black);
} else if (global.overlay) {
	draw_text_outline(right, 72, $"Starts from {avo_format_time(global.avo_start_time)}", c_black);
	draw_text_outline(right, 92, $"Cherries: {instance_number(objAvoCherry)}", c_black);
}

draw_set_halign(fa_left);
#endregion

#region Freezing
//It's the last event of a frame, so a frame is always either fully done or not at all
if (!global.avo_frozen || global.avo_stepping) {
	var controls = struct_get_names(global.controls);

	for (var i = 0; i < array_length(controls); i++) {
		var control = global.controls[$ controls[i]];
		global.avo_last_held[$ string(control)] = is_held(control);
	}
}

if (global.avo_stepping) {
	global.avo_stepping = false;
	freeze();
}

if (toggle_freeze) {
	if (global.avo_frozen) {
		unfreeze();
	} else {
		freeze();
	}
} else if (next_frame && global.avo_frozen) {
	global.avo_stepping = true;
	instance_activate_all();
}

toggle_freeze = false;
next_frame = false;
#endregion
