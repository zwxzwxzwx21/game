//Use avo_death to create this object: the screen freezes, a wave turns its colors around and breaks it like glass

clock = 0;
picture = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
surface_copy(picture, 0, 0, application_surface); //The last frame with the player
live = -1; //What happens behind the broken glass

//Place of the death, from 0 to 1
var camera = view_camera[0];
center_x = clamp((objAvoController.target_x - camera_get_view_x(camera)) / camera_get_view_width(camera), 0.02, 0.98);
center_y = clamp((objAvoController.target_y - camera_get_view_y(camera)) / camera_get_view_height(camera), 0.02, 0.98);

uniforms = {};
var names = ["u_center", "u_aspect", "u_radius", "u_push", "u_split", "u_invert", "u_grey"];

for (var i = 0; i < array_length(names); i++) {
	uniforms[$ names[i]] = shader_get_uniform(shdAvoDeath, names[i]);
}

shards = avo_death_shards(center_x, center_y);
