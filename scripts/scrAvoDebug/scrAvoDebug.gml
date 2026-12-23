///Debug tools of the avoidance, they only exist when global.debug_enable is true
//
//	F5		slows the game down: 50%, 25%, 10% and back to the normal speed
//	F6		freezes and unfreezes the game
//	F7		goes one frame forward, hold it to keep going
//	L		writes down the frame, tap it in the rhythm of the song. The frames of every try are in avo_timing.txt
//			in the folder with the saves, and in the next try they flash on the screen when the song gets there
//	F8		type where to start: 740 is a frame, 14.8 or 1:23.1 is a time. Enter confirms, F8 cancels
//	] / [	starts from the next or the last attack
//	N / B	the next or the last version of attack 13, only that attack is played again and again (scrAvoLab).
//	F11		the whole song again, with the chosen version of attack 13

//Every attack uses this instead of objPlayer. After a death it's an invisible ghost, so the attacks can go on
#macro AVO_PLAYER global.avo_player
global.avo_player = objPlayer;

#macro AVO_FPS 50 //The speed that everything is made for, also when the game is slowed down
global.avo_speed = 1; //Speed of the game chosen with F5

global.avo_debug_text = ["", ""]; //Frame and attack, also needed by the pause screen

global.avo_taps = []; //Frames tapped with L in this try
global.avo_last_taps = []; //The same for the last try with any of them

global.avo_start_time = 0; //Second of the song to start from
global.avo_frozen = false; //The game is frozen, it still is while going through a single frame
global.avo_stepping = false; //A single frame is running right now
global.avo_last_held = {}; //Which controls were held in the last frame that really happened

//Bar where every attack starts and its name. The number shown in the corner is the place on this list, from 1
global.avo_attacks = [
	[0, "shapes and circle"],
	[1, "bubbles"],
	[2, "gates"],
	[3, "bouncing balls"],
	[4, "small shapes"],
	[5, "big shapes"],
	[9, "two players"],
	[13, "rectangles"],
	[16, "1 2 3"],
	[17, "rainbow circle"],
	[18, "rainbow"],
	[19, "black and white"],
	[20, "black and white shapes"],
	[21, "evil player"],
	[25, "ball"],
	[27, "cube"],
	[28.883, "platform"],
	[31, "closing circle"],
	[33, "Miku"],
	[36, "rain"],
	[37, "equalizer"],
	[39, "slashes"],
	[41, "snakes"],
	[43, "stopped time"],
	[45, "four circles"],
	[47, "huge circle"],
	[51, "rows of big cherries"],
	[53, "shrinking circle"],
	[59, "shrinking circle, white"],
	[61, "platforms"],
	[65, "arcade, crosses"],
	[67, "arcade, bones"],
	[69, "break"],
	[70, "big cherries"],
	[72, "triangle"],
	[75, "two flowers"],
	[76.9375, "Miku shoots"],
	[78.75, "split screen 2"],
	[77 + 8 / 3, "split screen 3"],
	[81.5625, "ending"]
];

///Which attack from the list happens at a second of the song, from 0
function avo_attack_index(time) {
	var index = 0;

	//A bit earlier, because the first frame of an attack can be a moment before the beat
	while (index < array_length(global.avo_attacks) - 1 && time + 0.02 >= avo_bar(global.avo_attacks[index + 1][0])) {
		index++;
	}

	return index;
}

///Second of the song where the next (1) or the last (-1) attack starts, after the last one is the first one again
function avo_attack_jump(time, change) {
	var count = array_length(global.avo_attacks);
	var index = (avo_attack_index(time) + change + count) % count;
	return (index == 0) ? 0 : avo_bar(global.avo_attacks[index][0]) - 0.01; //0 is with the moment before the song
}

///"6: big shapes"
function avo_attack_name(time) {
	var index = avo_attack_index(time);
	var name = (index == 12) ? global.avo_v13_names[global.avo_v13] : global.avo_attacks[index][1]; //Attack 13 has versions, see scrAvoLab
	return $"{index + 1}: {name}";
}

///Frame and attack on the pause screen, the normal debug text isn't drawn then
function avo_draw_pause() {
	if (global.debug_enable) {
		var right = display_get_gui_width() - 12;
		draw_set_font(fntMenu2);
		draw_set_color(c_white);
		draw_set_halign(fa_right);
		draw_text_outline(right, 4, global.avo_debug_text[0], c_black);
		draw_set_font(fntMenu3);
		draw_text_outline(right, 32, global.avo_debug_text[1], c_black);
		draw_set_halign(fa_left);
	}
}

///Writes down the current frame, called when L is pressed
function avo_tap(time) {
	var frame = avo_time_to_frame(time);
	var file = file_text_open_append("avo_timing.txt");

	if (array_length(global.avo_taps) == 0) {
		file_text_writeln(file);
		file_text_write_string(file, $"Attack {avo_attack_name(time)}");
		file_text_writeln(file);
	}

	array_push(global.avo_taps, frame);
	file_text_write_string(file, $"{frame} ");
	file_text_close(file);
}

///The next speed: 100%, 50%, 25%, 10%
function avo_next_speed() {
	var speeds = [1, 0.5, 0.25, 0.1];
	var index = 0;

	while (speeds[index] != global.avo_speed) {
		index++;
	}

	global.avo_speed = speeds[(index + 1) % 4];
}

///Number of the frame for a second of the song
function avo_time_to_frame(time) {
	return floor(time * AVO_FPS + 0.001);
}

///0:14.80
function avo_format_time(time) {
	var hundredths = floor(abs(time) * 100 + 0.001);
	var text = $"{hundredths div 6000}:{string_format((hundredths % 6000) div 100, 2, 0)}.{string_format(hundredths % 100, 2, 0)}";
	return ((time < 0) ? "-" : "") + string_replace_all(text, " ", "0");
}

///Turns typed text into a second of the song, undefined if it makes no sense
function avo_parse_start(text) {
	try {
		var colon = string_pos(":", text);

		if (colon > 0) {
			return real(string_copy(text, 1, colon - 1)) * 60 + real(string_delete(text, 1, colon));
		}

		if (string_pos(".", text) > 0) {
			return real(text);
		}

		return real(text) / AVO_FPS;
	} catch (_) {
		return undefined;
	}
}

///Keys pressed while the game was frozen count in the next frame, otherwise jumping would be impossible
function avo_step_pressed(control) {
	return (global.avo_stepping && is_held(control) && global.avo_last_held[$ string(control)] == false);
}

function avo_step_released(control) {
	return (global.avo_stepping && !is_held(control) && global.avo_last_held[$ string(control)] == true);
}
