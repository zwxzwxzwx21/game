//Use avo_screen_freeze to create this object
pictures = []; //Frozen parts of the screen, each one turns grey by itself
fade = 1;
fade_speed = 0;

panel = undefined; //[left, top, right, bottom] of the part of the screen that is being played
panel_style = "";
panel_parts = []; //Walls and water of the panel
clock = 0;

grey_uniform = shader_get_uniform(shdAvoGrey, "u_grey");
