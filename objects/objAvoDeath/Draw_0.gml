//Everything is drawn over the view, so the positions here are from 0 to 800 and 608 no matter how the camera is set
var camera = view_camera[0];
var view_x = camera_get_view_x(camera);
var view_y = camera_get_view_y(camera);
var zoom = camera_get_view_width(camera) / room_width;
var broken = clock - AVO_DEATH_BREAK; //Steps since it broke
var center_px = center_x * room_width;
var center_py = center_y * room_height;

//What still happens behind the glass, the matrix below would also change the copy
if (broken >= 0) {
	if (!surface_exists(live)) {
		live = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
	}

	surface_copy(live, 0, 0, application_surface);
}

matrix_set(matrix_world, matrix_build(view_x, view_y, 0, 0, 0, 0, zoom, zoom, 1));

#region Behind the glass: what still happens, but dark and cold
if (broken >= 0) {
	//The second, slower wave
	avo_death_shader(broken * 0.045, max(0.05 - broken * 0.0012, 0), max(0.02 - broken * 0.0005, 0.0015), 0, 1);
	draw_surface_stretched(live, 0, 0, room_width, room_height);
	shader_reset();
}
#endregion

if (!surface_exists(picture)) {
	matrix_set(matrix_world, matrix_build_identity());
	exit;
}

var radius = clock * 0.16; //The wave is everywhere after 10 steps

if (broken < 0) {
	#region The frozen picture
	var jolt = 8 * (1 - clock / AVO_DEATH_BREAK);
	avo_death_shader(radius, 0.06, 0.012, 1, 0);
	draw_surface_stretched(picture, random_range(-jolt, jolt) - 10, random_range(-jolt, jolt) - 8, room_width + 20, room_height + 16);
	shader_reset();

	//Cracks grow together with the wave
	for (var i = 0; i < array_length(shards); i++) {
		var points = shards[i].points;
		var count = array_length(points);

		for (var j = 0; j < count; j++) {
			var from = points[j];
			var to = points[(j + 1) % count];
			var from_x = shards[i].x + from[0];
			var from_y = shards[i].y + from[1];
			var to_x = shards[i].x + to[0];
			var to_y = shards[i].y + to[1];

			if (max(point_distance(center_px, center_py, from_x, from_y), point_distance(center_px, center_py, to_x, to_y)) < (radius - 0.15) * room_height) {
				draw_set_alpha(0.45);
				draw_line_width_color(from_x + 1, from_y + 1, to_x + 1, to_y + 1, 2, c_black, c_black);
				draw_set_alpha(0.9);
				draw_line_width_color(from_x, from_y, to_x, to_y, 1, c_white, c_white);
			}
		}
	}

	draw_set_alpha(1);
	#endregion
} else if (array_length(shards) > 0) {
	#region Pieces of the picture fall down
	avo_death_shader(10, 0, 0.006 + 0.0006 * broken, max(1 - broken / 14, 0), 0);
	var texture = surface_get_texture(picture);

	for (var i = 0; i < array_length(shards); i++) {
		avo_death_draw_shard(shards[i], texture);
	}

	shader_reset();

	//Light on the edges
	gpu_set_blendmode(bm_add);

	for (var i = 0; i < array_length(shards); i++) {
		avo_death_draw_edges(shards[i]);
	}

	gpu_set_blendmode(bm_normal);
	#endregion
}

#region Flash in the place of the death
var light = max(1 - clock / 9, 0.6 - abs(broken) / 10, 0);

if (light > 0) {
	gpu_set_blendmode(bm_add);
	draw_circle_color(center_px, center_py, 60 + 380 * light, merge_color(c_black, #C8E0FF, light), c_black, false);
	gpu_set_blendmode(bm_normal);
}
#endregion

matrix_set(matrix_world, matrix_build_identity());
