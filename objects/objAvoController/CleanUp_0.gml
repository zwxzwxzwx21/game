if (audio_exists(song_inst)) {
	audio_stop_sound(song_inst);
}

//Shooting works normally again
global.controls_lock.shoot = false;

if (small_player) {
	global.forms.dotkid = false;
}
