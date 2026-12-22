//A new try, the frames tapped in the last one are shown now
if (array_length(global.avo_taps) > 0) {
	global.avo_last_taps = global.avo_taps;
	global.avo_taps = [];
}

time = 0;
attack_time = 0; //After a death it stays in the attack that is repeated
screen = -1; //Copy of the last frame, it's shown while the game is frozen
toggle_freeze = false;
next_frame = false;
restart = false;
held_frames = 0;
steps = 0; //Since this try started
typing = false;

freeze = function() {
	if (!global.avo_frozen) {
		global.avo_frozen = true;
		global.controls_lock.pause = true;
		avo_pause_song();
	}

	if (!surface_exists(screen)) {
		screen = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
	}

	surface_copy(screen, 0, 0, application_surface);
	instance_deactivate_all(true);
	instance_activate_object(objWorld); //Draws the screen
}

//The controller starts the song again by itself
unfreeze = function() {
	if (global.avo_frozen) {
		global.avo_frozen = false;
		global.avo_stepping = false;
		global.controls_lock.pause = false;
		instance_activate_all();
	}
}
