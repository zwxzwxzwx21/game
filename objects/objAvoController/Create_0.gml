song_inst = -1;
death_steps = 0; //Steps left until the song fades out after a death

//Draws the trails right behind the cherries
depth = layer_get_depth(AVO_LAYER) + 1;

//Seconds of the song, below 0 is before it starts. The first step of the game moves it to the chosen start
time = ((global.avo_start_time > 0) ? global.avo_start_time : -lead_in) - 1 / game_get_speed(gamespeed_fps);

target_x = room_width / 2;
target_y = room_height / 2;

shake_strength = 0;
shake_steps = 1;
shake_left = 0;

timeline = new AvoTimeline(id);
avo_build_timeline(timeline);
timeline.seek(time + 0.001);

if (global.debug_enable) {
	instance_create_depth(0, 0, depth, objAvoDebug);
}
