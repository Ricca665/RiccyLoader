function read_file(file_path){
	var file = file_text_open_read(file_path)
	var file_contents = ""
	while !file_text_eof(file){
		file_contents += file_text_readln(file)
	}
	file_text_close(file)
	return file_contents
}

function remove_spaces(str){return string_replace_all(str, " ", "")}
function is_string_empty(str){return remove_spaces(str) == ""}
function is_valid_runner(runnr_str){return runnr_str == "gmlive" || runnr_str == "catspeak"}
function get_value_from_json(json, key){
	if struct_exists(json, key){
		return struct_get(json, key)
	}
	return noone
}
function is_valid_mod(json){
	var is_valid = struct_exists(json, "version") && 
						struct_exists(json, "runner") && 
						(struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "init") ||
						struct_exists(json, "cleanup"))
	return is_valid
}
function normalize_path(str){
	var s = string_replace_all(str, "..", "")
	return s
}
function generate_the_reason_why_my_mod_isnt_valid(json){
	var is_version_valid = struct_exists(json, "version")
	var is_runner_valid = struct_exists(json, "runner")
	
	//var does_create_exists = struct_exists(json, "create")
	//var does_step_exists = struct_exists(json, "step")
	//var does_draw_exists = struct_exists(json, "draw")
	//var does_drawgui_exists = struct_exists(json, "draw_gui")
	//var does_cleanup_exists = struct_exists(json, "cleanup")
	
	var one_event_exists = (struct_exists(json, "create") ||
						struct_exists(json, "step") ||
						struct_exists(json, "draw") ||
						struct_exists(json, "draw_gui") ||
						struct_exists(json, "cleanup"))
							
	if !is_version_valid{
		return "The JSON \"mod.json\" is missing the version key (not the mod version)!"
	}
	
	if !one_event_exists{
		return "No events specified"
	}
	
	if !is_runner_valid{
		return "No runner specified"
	}else{
		var runnr = json.runner
		if !is_valid_runner(runnr)
			return string("Invalid runner: {0}", runnr)
	}
	
	return "Unknown reason."
}
function toggle_modstate(){
	with (obj_modloader){
		if state == mod_states.choosing{
			obj_modloader.state = mod_states.running
		} else {
			obj_modloader.state = mod_states.choosing
		}
	}	
}

function str_to_runner(runner){
	switch runner{
		case "gmlive":
			return runners.gmlive
			break
		case "catspeak":
			return runners.catspeak
			break
		default:
			return undefined
			break
	}
}

function configure_assets(){
	assets = [];
	function add_asset(name, _id){
		array_push(assets, {"name":name,"asset_id":_id})
	}
	
	var func_to_call = [
		object_exists,
		sprite_exists,
		font_exists,
		audio_exists,
		room_exists,
		path_exists,
		timeline_exists
	]
	
	var func_to_get_name = [
		object_get_name,
		sprite_get_name,
		font_get_name,
		audio_get_name,
		room_get_name,
		path_get_name,
		timeline_get_name,
	]
	
	for (var i = 0; i < array_length(func_to_call); i++){
		var _s = 0
		var func_exists = func_to_call[i]
		var func_get_name = func_to_get_name[i]
		while func_exists(_s){
			add_asset(func_get_name(_s), _s)
			_s++;
		}
	}
	
	while (array_length(assets)){
	    f = array_pop(assets);
		if riccyloader_is_gmlive_available
		    live_constant_add(f.name, f.asset_id);
		if riccyloader_is_catspeak_available
			Catspeak.interface.exposeAsset(f.name);
	}
}
