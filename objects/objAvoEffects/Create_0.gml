//Use avo_effects to get this object, it draws in front of everything
flash = 0;
flash_speed = 0;
flash_color = c_white;

marker = 0; //Circle that shows where the player has been moved to
clouds = []; //Dark spots that cover the view
clouds_alpha = 0;
clouds_goal = 0;
cloud_sprite = -1; //Black in the middle, gets see-through smoothly, see avo_cloud_sprite
