// it's divided into 3 steps
// 0. Set up the catspeak AND gmlive interface
// 1. Check for folder
// 2. Get all subfolders in mods
// 3. Get all files in those same subfolders
// 4. Parse, compile and cache all files
// 5. Sort them in pages of 3
// 6. Execute the init functions (if it exists)
fake_selection = 0
var evil = [
	// functions
	"file_delete",
    "directory_destroy",
	"directory_create",
	"file_attributes",
	"file_bin_position",
	"directory_exists",
	"window_handle",
	"window_device",
	"window_set_fullscreen",
	"window_set_position",
	"window_set_size",
	"url_open",
	"url_open_full",
	"url_open_ext",
	"game_load",
    "game_end",
	"game_restart", // since you can make a softlock
    "file_rename",
	
	// TODO: Implement custom INI parsing & File parsing for specific mods only
	"ini_open",
	"ini_open_from_string",
	"file_text_open_read",
	"file_text_open_from_string",
	"file_text_open_write",
	"file_text_open_append",
	"file_bin_open",
	"file_copy",
	"get_open_filename",
	"get_open_filename_ext",
	"get_save_filename",
	"get_save_filename_ext",
	"show_error",
	"show_debug_overlay",
	"show_debug_log",
	"gc_enable",
	"gc_target_frame_time",
	"parameter_string",
	"environment_get_variable",
	"clipboard_has_text",
	"clipboard_get_text",
	"clipboard_set_text",
	"external_define", // same here
	"external_call",
	"gml_release_mode",
	"gml_func_add",
	"gml_func_remove",
	"live_function_add", 
	"live_function_remove",
	"exception_unhandled_handler",
	"os_request_permission",
	"os_set_orientation_lock",
	"mac_refresh_receipt_validation", // felt like it
	
	// mod stuff
	"riccyloader_apply_hooks", 
	"_riccyloader_apply_hooks_noreload", 
	"riccyloader_get_hooks_list",
	"riccyloader_queue_hook_register",
	"riccyloader_queue_hook_unregister",
]

var costants = 	[
	"os_version",
	"os_device",
	"os_browser",
	"os_get_info",
	"os_get_region",
]
			
_riccyloader_trace("RiccyLoader: Initializing enviroment")

#region CATSPEAK
if riccyloader_is_catspeak_available && !variable_global_exists("alreadyloaded"){
	Catspeak.interface.exposeConstant("global")
	Catspeak.interface.exposeEverythingIDontCareIfModdersCanEditUsersSaveFilesJustLetMeDoThis = true
	configure_catspeak_functions()
}
#endregion

#region GMLIVE
if (riccyloader_is_gmlive_available && !variable_global_exists("alreadyloaded")){
	if !instance_exists(asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME)){
		with instance_create_depth(0, 0, 0, asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME)){
			configure_gmlive_functions()
		}
	}else{
		with asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME){
			configure_gmlive_functions()
		}
	}
}
#endregion


global.mod_index_processed = noone
if !variable_global_exists("alreadyloaded"){
configure_assets()

if !RICCYLOADER_SECURE_MODE{
	// now we remove the evil functions/costants
	for (var i = 0; i < array_length(costants); i++;){
		var costant = costants[i]
		if riccyloader_is_catspeak_available
			Catspeak.interface.addBanList(costant);
		if riccyloader_is_gmlive_available{
			with _RICCYLOADER_OBJ_GMLIVE{
				live_constant_add(costant, undefined)
			}
		}
	}

	for (var i = 0; i < array_length(evil); i++;){
		var func = evil[i]
		if riccyloader_is_catspeak_available
			Catspeak.interface.addBanList(func);
		if riccyloader_is_gmlive_available{
			with _RICCYLOADER_OBJ_GMLIVE{
				live_function_add(func+"()", function(){show_message("nice try....")})
			}
		}
	}
}

_riccyloader_trace("RiccyLoader: Loading hooks!");
global.alreadyloaded = true;
try{
	riccyloader_hooks_list();
	_riccyloader_apply_hooks_noreload();
}catch(_e){}
}

var func;

current_selection = 0
curr_page = 0

state = mod_states.running
_riccyloader_trace("RiccyLoader: Setting up all mods now!")
global.mods = []
pages = []
var mods_to_run_create_indexes = [];
var generate_generic_mod_invalid_reason = function(valid_mods, i, json){
	show_message(string("The mod \"{0}\" is invalid.\nReason:\n{1}", valid_mods[i], generate_the_reason_why_my_mod_isnt_valid(json)))
}
if !directory_exists(game_save_id+"mods"){
	directory_create(game_save_id+"mods")
	alarm[0] = 15;
}else{
	// util
	// here so it doesn't create conflicts, and we need it literally ONCE
	// from: https://yal.cc/gamemaker-split-string/
	/// string_split(:string, delimiter:string):array<string>
	var _split_string = function(str, delimiter = " "){
		var s = str, d = delimiter;
		var rl = ds_list_create();
		var p = string_pos(d, s), o = 1;
		var dl = string_length(d);
		ds_list_clear(rl);
		if (dl) while (p) {
		    ds_list_add(rl, string_copy(s, o, p - o));
		    o = p + dl;
		    p = string_pos_ext(d, s, o);
		}
		ds_list_add(rl, string_delete(s, 1, o - 1));
		// create an array and store results:
		var rn = ds_list_size(rl);
		var rw = array_create(rn);
		for (p = 0; p < rn; p++) rw[p] = rl[|p];
		ds_list_destroy(rl)
		return rw;
	}
	var curr_engine_version = _RICCYLOADER_ENGINE_VERSION
	_riccyloader_trace("Code is compiled: "+(code_is_compiled() ? "Yes" : "No"))
	var _ver_arr = _split_string(curr_engine_version, ".");
	var major_engine_version = _ver_arr[0]
	var minor_engine_version = _ver_arr[1]
	// get all directories
	var mods_dirs = file_find_first("mods\\*", fa_directory)
	directories = []
	while mods_dirs != ""{
		array_push(directories, mods_dirs)
		mods_dirs = file_find_next()
	}
	file_find_close()
	
	// get files inside of those directories
	var i = 0
	var valid_mods = []
	
	// gather only the folders with a mod.json
	while i < array_length(directories){
		var files = file_find_first("mods\\"+directories[i]+"\\*", fa_none)	
		var exists = false
		while files != ""{
			if files == "mod.json"{
				exists = true
				break
			}
			files = file_find_next()
		}
		file_find_close()
		
		if !exists{
			show_debug_message(string("Invalid mod: {0}", directories[i]))
		}else{
			array_push(valid_mods, "mods\\"+directories[i])
		}
		i++;
	}
	
	var len = array_length(valid_mods)
	for (var i = 0; i < len; i++){
		var file = file_find_first(valid_mods[i]+"\\*", fa_none)
		var create = noone;
		var step = noone;
		var draw = noone;
		var draw_gui = noone;
		var cleanup = noone;
		var mod_json = noone;
		var runtime = noone
		
		while file != ""{
			if string_pos("mod.json", file) > 0{
				mod_json = valid_mods[i]+"\\"+file
				break
			}
			file = file_find_next()
		}
		
		file_find_close()
		var f = read_file(mod_json)
		var json = json_parse(f)
		
		//show_debug_message(f)
		//show_debug_message(json_stringify(json, true))

		if (is_valid_mod(json)){
			// configure and parse mod
			// version validation check
			var version = json.version
			__idx = i
			__m = valid_mods
			function show_err(e="Unknown."){
				show_message(string("Invalid mod: {0}, reason: {1}", __m[__idx], e))
			}
			
			if !is_string(version){
				show_err("Version written in mod.json is not a string!")
				break
			}
			
			var ver_arr = _split_string(string(version), ".")
			
			if array_length(ver_arr) < 2{
				show_err("Version written in mod.json is invalid!")
				break
			}
			
			var do_break = false;
			try{
				var _maj = real(ver_arr[0])
				var _min = real(ver_arr[1])
			
				var engine_major = real(major_engine_version)
				var engine_minor = real(minor_engine_version)
			
				if (_maj > engine_major || (_maj == major_engine_version && _min > minor_engine_version)){
					show_err(string("Version writted in mod.json is too new for this engine: (Mod: {0}.{1}, Engine: {2}.{3})", _maj, _min, major_engine_version, minor_engine_version))
					do_break = true
				}
			}catch(e){
				show_err("Version writted in mod.json is invalid, as it's not in the \"Major.Minor\" format!")
				do_break = true
			}
			if do_break
				break
			
			var runtime = json.runner
			if !is_valid_runner(runtime){
				generate_generic_mod_invalid_reason(valid_mods, i, json)
				break
			}
			var create_func = noone
			var step_func = noone
			var cleanup_func = noone
			var draw_func = noone
			var draw_gui_func = noone
			var init_func = noone
			
			var name = noone
			var desc = noone
			var auth = noone
			var mod_version = noone
			var alarms =  []
			var f, init = noone;
			
			_riccyloader_trace("RiccyLoader: "+f+" is a valid mod!!")
			
			if get_value_from_json(json, "create") != noone{
				if !is_string_empty(json.create){
					create = json.create
				}
			}
			
			if get_value_from_json(json, "init") != noone{
				if !is_string_empty(json.init){
					init = json.init
				}
			}
			
			if get_value_from_json(json, "step") != noone{
				if !is_string_empty(json.step)
					step = json.step
			}
				
			if get_value_from_json(json, "cleanup") != noone{
				if !is_string_empty(json.cleanup)
					cleanup = json.cleanup
			}
			
			if get_value_from_json(json, "name") != noone{
				if !is_string_empty(json.name){
					name = json.name
				}
			}
			if get_value_from_json(json, "description") != noone{
				if !is_string_empty(json.description)
					desc = json.description
			}
			
			if get_value_from_json(json, "author") != noone{
				if !is_string_empty(json.author)
					auth = json.author
			}
			if get_value_from_json(json, "mod_version") != noone{
				if !is_string_empty(json.mod_version)
					mod_version = json.mod_version
			}
			
			if get_value_from_json(json, "draw") != noone{
				if !is_string_empty(json.draw)
					draw = json.draw
			}
			
			if get_value_from_json(json, "draw_gui") != noone{
				if !is_string_empty(json.draw_gui)
					draw_gui = json.draw_gui
			}
			
			for (var __alarm = 0; __alarm <= 12; __alarm++;){
				var n = string("alarm{0}", __alarm)
				if get_value_from_json(json, n) != noone{
					var val = struct_get(json, n)
					if !is_string_empty(val)
						array_push(alarms, {
							"file": val,
							"index": __alarm
						})
				}
			}

			
			global._mod = valid_mods[i]
			
			#region compile shit
			if create != noone{
				var p = valid_mods[i]+"\\"+create
				if file_exists(p){
					f = read_file(p)
					create_func = parse_and_compile(f, runtime, "create")
				}else{
					show_message(string("create event \"{0}\" doesn't exist", p));
				}
			}
			
			if step != noone{
				var p = valid_mods[i]+"\\"+step
				if file_exists(p){
					f = read_file(p)
					step_func = parse_and_compile(f, runtime, "step")
				}else{
					show_message(string("step event \"{0}\" doesn't exist", p));
				}
			}
			
			if cleanup != noone{
				var p = valid_mods[i]+"\\"+cleanup
				if file_exists(p){
					f = read_file(p)
					cleanup_func = parse_and_compile(f, runtime, "cleanup")
				}else{
					show_message(string("cleanup event \"{0}\" doesn't exist", p));
				}
			}
			
			if draw != noone{
				var p = valid_mods[i]+"\\"+draw
				if file_exists(p){
					f = read_file(p)
					draw_func = parse_and_compile(f, runtime, "draw")
				}else{
					show_message(string("draw event \"{0}\" doesn't exist", p));
				}
			}
			
			if draw_gui != noone{
				var p = valid_mods[i]+"\\"+draw_gui
				if file_exists(p){
					f = read_file(p)
					draw_gui_func = parse_and_compile(f, runtime, "draw GUI")
				}else{
					show_message(string("draw GUI event \"{0}\" doesn't exist", p));
				}
			}
			
			if init != noone{
				var p = valid_mods[i]+"\\"+init
				if file_exists(p){
					f = read_file(p)
					init_func = parse_and_compile(f, runtime, "init")
				}else{
					show_message(string("Init event \"{0}\" doesn't exist", p));
				}
			}
			
			var alarm_functions = []
			var verity;
			for (var _alarm = 0; _alarm < array_length(alarms); _alarm++;){
				var p = valid_mods[i]+"\\"+alarms[_alarm].file
				if file_exists(p){
					f = read_file(p)
					verity = parse_and_compile(f, runtime, string("alarm {0}", alarms[_alarm].file))
					array_push(alarm_functions, {"mod_function": verity, "index": alarms[_alarm].index})
				}else{
					show_message(string("alarm {0} event \"{1}\" doesn't exist", _alarm, p))
				}
			}
			// okay so we NEED to separate noone from undefined
			// when the runner you want to use isn't found it will return undefined!
			
			// now here is the thing
			// we know somewhere it didn't like our functions, however we don't know the runner... *yet*
			// just check for the runner, warn the user that the mod won't work and yeah
			var alarms_itsjoeover = false
			for (var _alarms = 0; _alarms < array_length(alarm_functions); _alarms++){
				if alarm_functions[_alarms] == undefined{
					alarms_itsjoeover = true;
					break;
				}
			}
			
			var dontadd = false;
			if create_func == undefined || step_func == undefined || cleanup_func == undefined || draw_func == undefined || draw_gui_func == undefined || init_func == undefined || alarms_itsjoeover{
				var _runner = str_to_runner(runtime)
				switch _runner{
					case runners.gmlive:
						if !riccyloader_is_gmlive_available
							show_message(string("For mod: {0}. GMLive isn't avaiable for this project! Unable to use gmlive as the compiler", (name==noone?"Unknown":name)));
						break;
					case runners.catspeak:
						if !riccyloader_is_catspeak_available
							show_message(string("For mod: {0}. Catspeak isn't avaiable for this project! Unable to use catspeak as the compiler", (name==noone?"Unknown":name)));
						break;
					default:
						show_message(string("Invalid runner: {0}", runtime));
						break;
				}
				dontadd = true;
			}
			#endregion
			
			if !dontadd{
				var _mod_constructor = new mod_constructor(version, {
					"init_func": init_func, 
					"create_func": create_func, 
					"step_func": step_func, 
					"draw_func": draw_func, 
					"draw_gui_func": draw_gui_func, 
					"cleanup_func": cleanup_func, 
					"alarm_func": alarm_functions, 
					"name": name,
					"desc": desc, 
					"author": auth, 
					"mod_version": mod_version, 
					"internal": false, 
					"runtime": runtime,
					"mod_index": array_length(global.mods),
					"path_to_mod": valid_mods[i]
				})
				var p = valid_mods[i]+"\\ENABLED.txt"
				if file_exists(p){
					_mod_constructor.enabled = true;
					array_push(mods_to_run_create_indexes, i);
				}
				array_push(global.mods, _mod_constructor)
						
			}
		}else{
			generate_generic_mod_invalid_reason(valid_mods, i, json)
		}
	}
}

var func_empty = function(){}
var reload_function = function(){
	for (var i = 0; i < array_length(global.mods)-1; i++;){
		var _mod = global.mods[i]
		if instance_exists(global.mods[i].mod_id)
			instance_destroy(global.mods[i].mod_id);
		for (var j = 0; j < array_length(global.mods[i].alarms); j++){
			_mod.alarms[j] = -1
		}
		__exec(mod_execution_events.cleanup_event, i)
		_mod.mod_globals = {}
		if str_to_runner(_mod.runtime) != runners.gmlive
			continue
		if _mod.create != noone{
			live_snippet_destroy(_mod.create)
		}
		if _mod.step != noone{
			live_snippet_destroy(_mod.step)
		}
		if _mod.cleanup != noone{
			live_snippet_destroy(_mod.cleanup)
		}
		if _mod.draw != noone{
			live_snippet_destroy(_mod.draw)
		}
		if _mod.draw_gui != noone{
			live_snippet_destroy(_mod.draw_gui)
		}
		for (var j = 0; j < array_length(global.mods[i].alarms_functions); j++){
			if _mod.alarms_functions[j] != noone
				live_snippet_destroy(_mod.alarms_functions[j].mod_function)
		}
	}
	
	event_perform(ev_create, ev_create)
	current_selection = 0
	fake_selection = 0
	page_index = 0
	state = mod_states.choosing
}

var _mod_constructor = new mod_constructor("1.0.0", {
					"init_func": func_empty, 
					"create_func": reload_function, 
					"step_func": func_empty, 
					"draw_func": func_empty, 
					"draw_gui_func": func_empty, 
					"cleanup_func": func_empty, 
					"alarm_func": [], 
					"name": "Reload mod list",
					"desc": "", 
					"author": "", 
					"mod_version": "", 
					"internal": true, 
					"runtime": noone, 
					"path_to_mod": ""
				});
				
array_push(global.mods, _mod_constructor)

page_index = 0
sel_tracker = 0
mods_temp = []

for (var i = 0; i < array_length(global.mods); i++){
	array_push(mods_temp, global.mods[i])
}

var i = 0
while (array_length(mods_temp) > 0){
	if array_length(mods_temp) >= 3{
		i += 3
		array_push(pages, [i-3, i-2, i-1])
		array_delete(mods_temp, 0, 3)
	}
	else if array_length(mods_temp) >= 2{
		i += 2
		array_push(pages, [i-2, i-1])
		array_delete(mods_temp, 0, 2)
	}
	else if array_length(mods_temp) >= 1{
		i += 1
		array_push(pages, [i-1])
		array_delete(mods_temp, 0, 1)
	}
}

global.mod_index_processed = noone

for (var fa = 0; fa < array_length(global.mods)-1; fa++){
	global.mod_index_processed = fa
	__exec(mod_execution_events.init_event, fa)
}

global.mod_index_processed = noone

for (var fa = 0; fa < array_length(mods_to_run_create_indexes); fa++){
	global.mod_index_processed = mods_to_run_create_indexes[fa];
	__exec(mod_execution_events.create_event, fa)
}
global.mod_index_processed = noone
