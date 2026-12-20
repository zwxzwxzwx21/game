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

//Zoom of the camera, it follows the player while it's above 1
cam_zoom = 1;
cam_goal = 1;
cam_x = target_x;
cam_y = target_y;
cam_wobble = 0; //How much the camera swings to the sides, see avo_wobble
cam_period = 1;
cam_start = 0;
cam_angle = 0;
camera_set_view_angle(view_camera[0], 0); //The last try could have ended with a turned camera

drawn = false; //Is anything of this try already on the screen
part_now = 0; //Which part of the song is prepared, see avo_new_part
room_empty = false;
removed_blocks = []; //Platforms that can come back, see avo_remove_platforms
removed_sprites = [];
started_here = false; //Did this try start in the middle of the current part, see avo_scene
small_player = false; //The player is a dot, see avo_small_player
mono_side = undefined; //Color of the player while it matters, 0 is black and 1 is white
global.controls_lock.shoot = false; //Shooting changes the color then

timeline = new AvoTimeline(id);
avo_build_timeline(timeline);
timeline.seek(time + 0.001);

if (global.debug_enable) {
	instance_create_depth(0, 0, depth, objAvoDebug);
}
