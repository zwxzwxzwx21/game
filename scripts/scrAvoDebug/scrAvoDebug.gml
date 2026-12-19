///Debug tools of the avoidance, they only exist when global.debug_enable is true
//
//	F6		freezes and unfreezes the game
//	F7		goes one frame forward, hold it to keep going
//	F8		type where to start: 740 is a frame, 14.8 or 1:23.1 is a time. Enter confirms, F8 cancels

global.avo_start_time = 0; //Second of the song to start from
global.avo_frozen = false; //The game is frozen, it still is while going through a single frame
global.avo_stepping = false; //A single frame is running right now
global.avo_last_held = {}; //Which controls were held in the last frame that really happened

///Number of the frame for a second of the song
function avo_time_to_frame(time) {
	return floor(time * game_get_speed(gamespeed_fps) + 0.001);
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

		return real(text) / game_get_speed(gamespeed_fps);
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
