//Use avo_screen_freeze to create this object
picture = -1; //Sprite of the frozen screen
grey = 0;
grey_speed = 0;
fade = 1;
fade_speed = 0;

panel = undefined; //[left, top, right, bottom] of the part of the screen that is being played
panel_style = "";
panel_parts = []; //Walls and water of the panel
clock = 0;

marker = 0; //Circle that shows where the player has been moved to
grey_uniform = shader_get_uniform(shdAvoGrey, "u_grey");
