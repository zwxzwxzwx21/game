song_inst = -1;
death_steps = 0; //Steps left until the song fades out after a death

//Draws the trails right behind the cherries
depth = layer_get_depth(AVO_LAYER) + 1;

//Seconds of the song, below 0 is before it starts. The first step of the game moves it to the chosen start
time = ((global.avo_start_time > 0) ? global.avo_start_time : -lead_in) - 1 / AVO_FPS;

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
cam_follow = 0.1; //How fast the camera follows the player, 1 is right away
cam_fixed = undefined; //[x, y] when the camera doesn't follow the player, see avo_camera_fix
scene_blocks = []; //Invisible blocks of the current attack, see avo_platform
cam_wobble = 0; //How much the camera swings to the sides, see avo_wobble
cam_period = 1;
cam_start = 0;
cam_angle = 0;
camera_set_view_angle(view_camera[0], 0); //The last try could have ended with a turned camera

global.avo_player = objPlayer;
dead = false; //The player died, the same attack goes on forever. See avo_death and avo_loop_attack
dead_slow = 1; //The world gets slower together with the song then
dead_attack = 0; //Number of the attack from the list in scrAvoDebug
dead_progress = 0; //How far it was, from 0 to 1
dead_clock = 0; //Steps since the death
dead_hit = 0; //Counts half beats
dead_count = 0;
loop_from = 0; //First and last second of that attack
loop_to = 0;

strike = noone; //See avo_strike

drawn = false; //Is anything of this try already on the screen
part_now = 0; //Which part of the song is prepared, see avo_new_part
room_empty = false;
removed_blocks = []; //Platforms that can come back, see avo_remove_platforms
removed_sprites = [];
started_here = false; //Did this try start in the middle of the current part, see avo_scene
small_player = false; //The player is a dot, see avo_small_player
mono_alpha = 1; //How much of the black or white player is visible over the normal one
mono_side = undefined; //Color of the player while it matters, 0 is black and 1 is white
global.controls_lock.shoot = false; //Shooting changes the color then

timeline = new AvoTimeline(id);
avo_build_timeline(timeline);
timeline.seek(time + 0.001);

if (global.debug_enable) {
	instance_create_depth(0, 0, depth, objAvoDebug);
}
