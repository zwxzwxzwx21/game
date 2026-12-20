//Use avo_death to create this object: the screen freezes, a wave turns its colors around and breaks it like glass

clock = 0;
wave = 0; //Steps since the last wave behind the glass started
tint = 0; //Which color is behind the glass, every repeat of the attack has another one
picture = surface_create(surface_get_width(application_surface), surface_get_height(application_surface));
surface_copy(picture, 0, 0, application_surface); //The last frame with the player
live = -1; //What happens behind the broken glass

//Place of the death on the screen, from 0 to 1. The camera can be turned around its middle
var camera = view_camera[0];
var width = camera_get_view_width(camera);
var height = camera_get_view_height(camera);
var place_x = objAvoController.target_x - camera_get_view_x(camera) - width / 2;
var place_y = objAvoController.target_y - camera_get_view_y(camera) - height / 2;
var turn = camera_get_view_angle(camera);
center_x = clamp(0.5 + (place_x * dcos(turn) + place_y * dsin(turn)) / width, 0.02, 0.98);
center_y = clamp(0.5 + (place_y * dcos(turn) - place_x * dsin(turn)) / height, 0.02, 0.98);

uniforms = {};
var names = ["u_center", "u_aspect", "u_radius", "u_push", "u_split", "u_invert", "u_grey", "u_tint", "u_tint_old"];

for (var i = 0; i < array_length(names); i++) {
	uniforms[$ names[i]] = shader_get_uniform(shdAvoDeath, names[i]);
}

shards = avo_death_shards(center_x, center_y);
