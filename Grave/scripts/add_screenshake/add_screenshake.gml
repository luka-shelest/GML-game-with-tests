///@arg intensity
///@arg duration
function add_screenshake(){
	var intensity = argument0;
	var duration = argument1;
	if not instance_exists(o_camera) exit;
	with (o_camera){
		screenshake = intensity;
		alarm[0] = duration;
	}
}