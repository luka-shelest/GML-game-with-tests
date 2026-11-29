//script functions are orange, not bold 
switch (state){
	case "move":
		#region Move State
		if input.right{
			_move_and_collide(run_speed, 0);
			image_xscale = 1;
			sprite_index = s_skeleton_run;
			image_speed = 0.3;
		}
		else if input.left{
			_move_and_collide(-run_speed, 0);
			image_xscale = -1;
			sprite_index = s_skeleton_run;
			image_speed = 0.3;
		}
		if not input.right and not input.left{
			sprite_index = s_skeleton_idle;
			image_speed = 0.2;
		} else {
			if animation_hit_frame(2) or animation_hit_frame(5){
				audio_play_sound(a_footstep, 2, false);
			}
		}
		if input.roll{
			state = "roll"; 
		}  
		if input.attack{
			state = "attack_one";
		}
		#endregion
		break;
		
	case "roll":
		#region Roll State
		set_state_sprite(s_skeleton_roll, 0.3, 0);
		if image_xscale == 1{
			_move_and_collide(roll_speed, 0);
		}
		if image_xscale == -1{
			_move_and_collide(-roll_speed, 0);
		}
		if animation_end(){
			state = "move";
		}
		#endregion
		break;
		
	case "attack_one":
		#region Attack One State
		set_state_sprite(s_skeleton_attack_one, 0.4, 0);
		if animation_hit_frame(0){
			audio_play_sound(a_miss, 2, false);
			create_hitbox(x, y, self, s_skeleton_attack_one_damage, 3, 4, 5, image_xscale);
		}
		if input.attack and animation_hit_frame_range(2, 4){
			state = "attack_two";
		}
		if animation_end(){
			state = "move";
		}
		#endregion
		break;
		
	case "attack_two":
		#region Attack Two State
		set_state_sprite(s_skeleton_attack_two, 0.4, 0);
		if animation_hit_frame(1){
			audio_play_sound(a_miss, 2, false);
			create_hitbox(x, y, self, s_skeleton_attack_two_damage, 3, 4, 5, image_xscale);
		}
		if input.attack and animation_hit_frame_range(2, 4){
			state = "attack_three";
		}
		if animation_end(){
			state = "move";
		}
		#endregion
		break;
	case "attack_three":
		#region Attack Three State
		set_state_sprite(s_skeleton_attack_three, 0.4, 0);
		if animation_hit_frame(2){
			audio_play_sound(a_miss, 2, false);
			create_hitbox(x, y, self, s_skeleton_attack_three_damage, 8, 4, 8, image_xscale);
		}
		if animation_end(){
			state = "move";
		}
		#endregion
		break; 
		
	case "knockback":
		#region Knockback State
		knockback_state(s_skeleton_hitstun, "move");
		#endregion
		break;
		
		default:
		show_debug_message("State "+state+" does not exist");
		state = "move";
		break;
}
