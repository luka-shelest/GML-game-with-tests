///@arg xspeed
///@arg yspeed
function _move_and_collide(){
	var xspeed = argument0;
	var yspeed = argument1;
	if not place_meeting(x+xspeed, y, o_wall){
		x += xspeed;
	}
	else if not place_meeting(x, y+yspeed, o_wall){
		y += yspeed;
	}       

} 