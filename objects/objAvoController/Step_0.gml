#region Practice
if (global.debug_enable) {
	var change = keyboard_check_pressed(vk_add) - keyboard_check_pressed(vk_subtract);

	if (change != 0) {
		global.avo_start_time = max(global.avo_start_time + change, 0);
	}
}
#endregion

//Nothing new happens after the player dies
if (!instance_exists(objPlayer)) {
	exit;
}

target_x = objPlayer.x;
target_y = objPlayer.y;

#region Clock
time += 1 / game_get_speed(gamespeed_fps);

if (audio_exists(song) && time >= 0 && time < audio_sound_length(song)) {
	if (audio_exists(song_inst) && audio_is_playing(song_inst)) {
		//The game and the sound never run at exactly the same speed, so stay close to the sound
		var drift = audio_sound_get_track_position(song_inst) - time;

		if (abs(drift) > 0.25) {
			audio_sound_set_track_position(song_inst, time);
		} else {
			time += clamp(drift * 0.1, -0.004, 0.004);
		}
	} else if (!global.display.mute_music) {
		//Also gets here after unmuting the music
		song_inst = audio_play_sound(song, 100, false, 1, time);
		global.current_music = song_inst; //The engine pauses this one when the player dies
	}
}
#endregion

timeline.update(time);
