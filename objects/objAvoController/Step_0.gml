//The debug tool and a death can slow the whole game down
game_set_speed(AVO_FPS * global.avo_speed * dead_slow, gamespeed_fps);

#region Song slowing down after a death
if (death_steps > 0) {
	death_steps = max(death_steps - 1 / dead_slow, 0); //The same length even though the game gets slower
	var left = death_steps / AVO_DEATH_STEPS;
	dead_slow = lerp(AVO_DEATH_SLOW, 1, left);

	if (audio_exists(song_inst)) {
		if (audio_is_paused(song_inst) && !global.avo_frozen) {
			audio_resume_sound(song_inst);
		}

		//The pitch also changes the speed, like a record player losing power
		audio_sound_pitch(song_inst, lerp(AVO_DEATH_PITCH, 1, left) * global.avo_speed);
		audio_sound_gain(song_inst, left, 0);

		if (death_steps == 0) {
			audio_pause_sound(song_inst);
		}
	}

	if (death_steps == 0 && global.death_music) {
		audio_play_sound(bgmGameOver, 0, false, 0.5);
	}
}
#endregion

//The first frame has to be drawn before the attacks start. Otherwise the ones that take a picture of the screen
//would still get the previous try, for example the broken glass after a death
if (!drawn) {
	exit;
}

target_x = AVO_PLAYER.x;
target_y = AVO_PLAYER.y;

#region Clock
time += 1 / AVO_FPS;

//After a death there is no song to follow, the attack starts again when it's over
if (dead) {
	if (time >= loop_to - 0.02) {
		avo_loop_attack();
	} else {
		timeline.update(time);
	}

	exit;
}

//While frozen the song stays paused
if (audio_exists(song) && time >= 0 && time < audio_sound_length(song) && !global.avo_frozen) {
	if (audio_exists(song_inst) && audio_is_paused(song_inst)) {
		audio_sound_set_track_position(song_inst, time);
		audio_resume_sound(song_inst);
	} else if (!audio_exists(song_inst) || !audio_is_playing(song_inst)) {
		//Also gets here after unmuting the music
		if (!global.display.mute_music) {
			song_inst = audio_play_sound(song, 100, false, 1, time);
			global.current_music = song_inst; //The engine pauses this one when the player dies
		}
	} else {
		audio_sound_pitch(song_inst, global.avo_speed);

		//The game and the sound never run at exactly the same speed, so stay close to the sound
		var drift = audio_sound_get_track_position(song_inst) - time;

		if (abs(drift) > 0.25) {
			audio_sound_set_track_position(song_inst, time);
		} else {
			time += clamp(drift * 0.1, -0.004, 0.004);
		}
	}
}
#endregion

if (mono_side != undefined && is_pressed(global.controls.shoot)) {
	mono_side = 1 - mono_side;
	audio_play_sound(sndShoot, 0, false);
}

timeline.update(time);
