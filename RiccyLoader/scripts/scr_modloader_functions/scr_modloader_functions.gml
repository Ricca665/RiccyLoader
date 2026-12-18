// define constants that on old verison of GM didn't exist
#macro fa_none 0
#macro sprite_add_ext_error_unknown -1
#macro sprite_add_ext_error_cancelled -2
#macro sprite_add_ext_error_spritenotfound -3
#macro sprite_add_ext_error_loadfailed -4
#macro sprite_add_ext_error_decompressfailed -5
#macro sprite_add_ext_error_setupfailed -6

#macro GM_is_sandboxed IS_SANDBOXXED
#macro _RICCYLOADER_OBJ_GMLIVE asset_get_index(RICCYLOADER_OBJ_GMLIVE_NAME)

#macro _RICCYLOADER_VERSION "1.0.0" // external version aka say changes to UI location etc
#macro _RICCYLOADER_ENGINE_VERSION "1.0" // internal actual engine version aka say changes to mod.json

//#macro _riccyloader_traceyloader_trace repeat (__trace_1(_GMFILE_, ":" + string(_GMLINE_) + ":")) __trace

#region _riccyloader_trace
function _riccyloader_trace() {
    var _msg = "";
    for (var _argi = 0; _argi < argument_count; _argi++) {
        _msg += " " + string(argument[_argi]);
    }
    show_debug_message(_msg);
}

#endregion

enum mod_states{
	choosing = 0,
	running = 1,
}
enum mod_execution_events{
	init_event = -1,
	create_event = 0,
	step_event = 1,
	draw_event = 2,
	draw_gui_event = 3,
	cleanup_event = 4,
	alarm_event = 5,
}

enum hook_registering_states{
	create_hook = 0,
	delete_hook = 1,
}

enum runners{
	gmlive = 0,
	catspeak = 1,
}

globalvar IS_SANDBOXXED;
_riccyloader_trace("RiccyLoader is starting up!");
function mod_constructor(_version, args) constructor{
	create = args.create_func
	step = args.step_func
	cleanup = args.cleanup_func
	version = _version
	name = args.name
	
	if name == noone
		name = "Unknown"
		
	desc = args.desc
	if desc == noone
		desc = "Unknown"
	
	auth = args.author
	if auth == noone
		auth = "Unknown"

	mod_version = args.mod_version
	if mod_version == noone
		mod_version = "1.0.0"
	var mod_idx = noone;
	if struct_exists(args, "mod_index"){
		mod_idx = args.mod_index
	}
	draw = args.draw_func
	draw_gui = args.draw_gui_func
	internal = args.internal
	sprites_to_free = []
	surfaces_to_free = []
	buffers_to_free = []
	audio_to_free = []
	ds_to_free = []
	_alarms = args.alarm_func
	mod_globals = {};
	init = args.init_func;
	alarms_functions = []
	array_copy(alarms_functions, 0, _alarms, 0, array_length(_alarms))
	alarms = array_create(array_length(alarms_functions), -1)
	
	global_array = [];
	
	runtime = args.runtime
	enabled = false
	path_to_mod = args.path_to_mod
	if !internal{
		mod_id = instance_create_depth(0, 0, 0, obj_modobj, {
			"createfunc"	: create,
			"stepfunc"		: step,
			"mod_index"		: mod_idx,
			"draw_func"		: draw,
			"drawgui_func"	: draw_gui,
			"alarm_functions": alarms_functions,
			"cleanup_func" : cleanup,
			"enable"       : false,
		})
	}
}

#region parser & compiler
function parse_and_compile(str, runner, event){
	var _runner = str_to_runner(runner)
	if _runner == undefined
		return function(){_riccyloader_trace("RiccyLoader: Invalid runner")}
	else{
		switch _runner{
			case runners.gmlive:
				if riccyloader_is_gmlive_available
					return gmlive_parse_and_compile(str, event)
				else
					return undefined
				break
			case runners.catspeak:
				if riccyloader_is_catspeak_available
					return catspeak_parse_and_compile(str, event)
				else
					return undefined
				break
			default:
				return function(){}
				break
		}	
	}
}

function catspeak_parse_and_compile(str, event){
	try{
		var parse = Catspeak.parseString(str)
		var compile = Catspeak.compile(parse)
		return compile
	}catch(e){
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, e))
		game_end()
	}
}

function gmlive_parse_and_compile(str, event){
	var s = live_snippet_create(str, global._mod)
	if s == undefined{
		show_message(string("Error occured while compiling mod \"{0}\"'s event {1}:\n{2}", global._mod, event, live_result))
		game_end()
	}
	return s
}
#endregion

#region EXECUTE EVENTS
function __cleanup(mod_index){
	if RICCYLOADER_CLEANUP_FUNCTION != noone
		RICCYLOADER_CLEANUP_FUNCTION()
	while (array_length(global.mods[mod_index].sprites_to_free)){
		var struct = array_pop(global.mods[mod_index].sprites_to_free)
		if struct_exists(struct, "old"){
			sprite_assign(struct.sprite, struct.old)
			if sprite_exists(struct.old)
				sprite_delete(struct.old)
		}else{if sprite_exists(struct){
				sprite_delete(struct)
			}}
	}
	while (array_length(global.mods[mod_index].surfaces_to_free)){
		var surf = array_pop(global.mods[mod_index].surfaces_to_free)
		if surface_exists(surf){
			surface_free(surf)
		}
	}
	while (array_length(global.mods[mod_index].buffers_to_free)){
		var buff = array_pop(global.mods[mod_index].buffers_to_free)
		if buffer_exists(buff){
			buffer_delete(buff)
		}
	}
	while (array_length(global.mods[mod_index].audio_to_free)){
		var audio = array_pop(global.mods[mod_index].audio_to_free)
		if audio_exists(audio){
			audio_stop_sound(audio)
			audio_destroy_stream(audio)
		}
	}
	while (array_length(global.mods[mod_index].ds_to_free)){
		var ds = array_pop(global.mods[mod_index].ds_to_free)
		if ds_exists(ds, ds_type_list)
			ds_list_destroy(ds)
		else if ds_exists(ds, ds_type_queue)
			ds_queue_destroy(ds)
		else if ds_exists(ds, ds_type_map)
			ds_map_destroy(ds)
		else if ds_exists(ds, ds_type_stack)
			ds_stack_destroy(ds)
		else if ds_exists(ds, ds_type_grid)
			ds_grid_destroy(ds)
		else if ds_exists(ds, ds_type_priority)
			ds_priority_destroy(ds)
		else
			_riccyloader_trace("Riccyloader: invalid ds type!", ds, typeof(ds))
	}
	
	for (var i = 0; i < array_length(global.mods[mod_index].alarms); i++){
		global.mods[mod_index].alarms[i] = -1
	}
}

function __disable_mod(mod_index, error_message = ""){
	if !is_string_empty(error_message)
		show_message(error_message)
	global.mods[mod_index].enabled = false;
	__cleanup(mod_index);
}

function __exec(event_type_to_run, mod_index, alarm_index = noone){
	var global_array = []
	var hooks_array = []
	var hooks_queue_array = []
	
	var mod_index_processed_backup = global.mod_index_processed
	var mod_backup = global._mod
	var saved_is_sandboxxed = IS_SANDBOXXED
	var saved_set_alarm = set_mod_alarm
	var saved_get_alarm = get_mod_alarm
	var saved_set_global = set_mod_global
	var saved_get_global = get_mod_global
	var saved_queue_hook_register = riccyloader_queue_hook_register
	var saved_queue_hook_unregister = riccyloader_queue_hook_unregister
	var saved_hooks_list = riccyloader_get_hooks_list
	var saved_hook_apply = riccyloader_apply_hooks
	
	array_copy(global_array, 0, global.mods, 0, array_length(global.mods))
	array_copy(hooks_array, 0, hooks, 0, array_length(hooks))
	array_copy(hooks_queue_array, 0, hooks_queue, 0, array_length(hooks_queue))
	#region execute
	switch event_type_to_run{
		case mod_execution_events.init_event:
			if global.mods[mod_index].init != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].init){
						show_message(string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
			
				}else if is_catspeak(global.mods[mod_index].init){
					try{
						global.mods[mod_index].init()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the init event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				}
			}
			break
		case mod_execution_events.create_event:
			if global.mods[mod_index].create != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				with global.mods[mod_index].mod_id
					if _runner == runners.gmlive{
						if !live_snippet_call(global.mods[mod_index].create){
							show_message(string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
							global.mods[mod_index].enabled = false;
							__cleanup(mod_index)
						}
			
					}else if is_catspeak(global.mods[mod_index].create){
						try{
							global.mods[mod_index].create()
						}catch(e){
							__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the create event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
						}
					}
			}
			break
		case mod_execution_events.step_event:
			if global.mods[mod_index].step != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				with global.mods[mod_index].mod_id{
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].step){
						show_message(string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].step){
					try{
						global.mods[mod_index].step()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the step event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
				}
			}
			break
		case mod_execution_events.cleanup_event:
			if global.mods[mod_index].cleanup != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				
				with global.mods[mod_index].mod_id{
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].cleanup){
						show_message(string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
					}
					
				}else if is_catspeak(global.mods[mod_index].cleanup){
					try{
						global.mods[mod_index].cleanup()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the cleanup event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
				}
			}
			__cleanup(mod_index)
			break
		case mod_execution_events.draw_event:
			if global.mods[mod_index].draw != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				
				with global.mods[mod_index].mod_id{
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw){
						show_message(string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
						global.mods[mod_index].enabled = false;
						__cleanup(mod_index)
					}
				
				}else if is_catspeak(global.mods[mod_index].draw){
					try{
						global.mods[mod_index].draw()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
				}
			}
			break
		case mod_execution_events.draw_gui_event:
			if global.mods[mod_index].draw_gui != noone{
				var _runner = str_to_runner(global.mods[mod_index].runtime)
				
				with global.mods[mod_index].mod_id{
				if _runner == runners.gmlive{
					if !live_snippet_call(global.mods[mod_index].draw_gui){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, live_result))
					}
				
				}else if is_catspeak(global.mods[mod_index].draw_gui){
					try{
						global.mods[mod_index].draw_gui()
					}catch(e){
						__disable_mod(mod_index, string("Mod \"{0}\" threw an error in the draw GUI event, error:\n{1}\n, disabled mod to maintain stability.", global.mods[mod_index].name, e.message))
					}
				}
				}
			}
			break
		case mod_execution_events.alarm_event:
			try{
				var alarm_temp_index = noone;
				for (var _alarm_functions = 0; _alarm_functions < array_length(global.mods[mod_index].mod_id.alarm_functions); _alarm_functions++){
					if global.mods[mod_index].mod_id.alarm_functions[_alarm_functions].index == alarm_index{
						alarm_temp_index = _alarm_functions;
						break;
					}
				}
				
				if (alarm_index == noone || alarm_temp_index == noone){
					throw "Uhhhh, what the fuck?\nHow the fuck did you get alarms without a valid index?\nWhatever...";
				}
				
				with (global.mods[mod_index].mod_id){
					var func = global.mods[mod_index].alarms_functions[alarm_temp_index].mod_function
					var _runner = str_to_runner(global.mods[mod_index].runtime)
					if _runner == runners.gmlive{
						if !live_snippet_call(func){
							show_message(string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nmod disabled to mainain stability", global.mods[mod_index].name, i, live_result))
							global.mods[mod_index].enabled = false;
							__cleanup(mod_index)
							return
						}
					}else if is_catspeak(func){
						func();
					}
				}
				break;
		}catch(e){
			// shit way to try & find out if error is .message or not
			try{
				var _err = string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nMod disabled to mainain stability", 
					global.mods[mod_index].name, 
					alarm_index, 
					e)
			}catch(hiiiiii){
				var _err = string("Mod \"{0}\" threw an error in the alarm {1} event, error:\n{2}\nMod disabled to mainain stability", 
					global.mods[mod_index].name, 
					alarm_index, 
					e.message)
			}
			__disable_mod(mod_index, _err)
		}
		#endregion
	}
	
	if !is_array(global.mods) || !array_equals(global.mods, global_array){ // assume somebody tampered with it
		_riccyloader_trace("RiccyLoader: mods array modified!!")
		if !is_array(global.mods)
			global.mods = []
		for (var i = 0; i < array_length(global.mods); i += 1) {
		    global.mods[i] = noone
		}
		array_resize(global.mods, array_length(global_array))
		var _len = array_length(global_array);
		array_copy(global.mods, 0, global_array, 0, _len);
	}
	
	if !is_array(hooks) || !array_equals(hooks, hooks_array){ // assume somebody tampered with it
		_riccyloader_trace("RiccyLoader: hooks array modified!!")
		if !is_array(hooks)
			hooks = []
		for (var i = 0; i < array_length(hooks); i ++) {
		    hooks[i] = noone
		}
		array_resize(hooks, array_length(hooks_array))
		var _len = array_length(hooks_array);
		array_copy(hooks, 0, hooks_array, 0, _len);
	}
		
	if !is_array(hooks_queue) || !array_equals(hooks_queue, hooks_queue_array){ // assume somebody tampered with it
		_riccyloader_trace("RiccyLoader: hooks queue array modified !!")
		if !is_array(hooks_queue)
			hooks_queue = []
		for (var i = 0; i < array_length(hooks_queue); i ++) {
		    hooks_queue[i] = noone
		}
		array_resize(hooks_queue, array_length(hooks_queue_array))
		var _len = array_length(hooks_queue_array);
		array_copy(hooks_queue, 0, hooks_queue_array, 0, _len);
	}
		
	
	global.mod_index_processed = mod_index_processed_backup
	global._mod = mod_backup
	
	set_mod_alarm = saved_set_alarm
	get_mod_alarm = saved_get_alarm
	set_mod_global = saved_set_global
	get_mod_global = saved_get_global
	riccyloader_apply_hooks = saved_hook_apply
	riccyloader_queue_hook_register = saved_queue_hook_register
	riccyloader_queue_hook_unregister = saved_queue_hook_unregister
	riccyloader_get_hooks_list = saved_hooks_list
	
	IS_SANDBOXXED = saved_is_sandboxxed
}

function execute_mods_events(event_type_to_run, mod_index_temp){
	global.mod_index_processed = mod_index_temp
	var alarm_index = noone;
	if event_type_to_run == mod_execution_events.alarm_event && event_type == ev_alarm{
		alarm_index = event_number
	}
	__exec(event_type_to_run, mod_index_temp, alarm_index)
	global.mod_index_processed = noone
}
#endregion

#region hooks
#macro audio_create_stream_base audio_create_stream 
#macro audio_create_stream audio_create_stream_hook

#macro sprite_add_base sprite_add
#macro sprite_add sprite_add_hook

#macro sprite_add_ext_base sprite_add_ext
#macro sprite_add_ext sprite_add_ext_hook

function audio_create_stream_hook(filename){
	if global.mod_index_processed == noone{
		var s = audio_create_stream_base(filename)
		return s
	}else{
		var sound
		try{
			sound = audio_create_stream_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
			__add_sound(sound)
		}catch(e){
			_riccyloader_trace("RiccyLoader: fuck you for parsing an invalid sound")
			_riccyloader_trace("RiccyLoader: short error", e.message)
			_riccyloader_trace("RiccyLoader: long error", e.longMessage)
			_riccyloader_trace("RiccyLoader: script", e.script)
			_riccyloader_trace("RiccyLoader: stack", e.stacktrace)
			sound = noone;
		}
		return sound
	}
	
}

function sprite_add_hook(fname, imgnumb, removeback, smooth, xorig, yorig){
	if global.mod_index_processed == noone{
		var s = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		return s
	}else{
		var is_base64 = (string_pos(";", fname) > 0) && (string_pos(";base64,", fname) > 0) && (string_pos("data:", fname) > 0)
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_base(fname, imgnumb, removeback, smooth, xorig, yorig)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnumb, removeback, smooth, xorig, yorig)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function sprite_add_ext_hook(fname, imgnum, xorig, yorig, prefetch){
	if global.mod_index_processed == noone{
		var s = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		return s
	}else{
		var is_base64 = string_pos(";", fname) > 0 && string_pos("data:image/png;base64", fname) > 0
		var filename = fname
		var spr;
		if (is_base64){
			spr = sprite_add_ext_base(fname, imgnum, xorig, yorig, prefetch)
		}else{
			if file_exists(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename))
				spr = sprite_add_ext_base(normalize_path(global.mods[global.mod_index_processed].path_to_mod+"\\"+filename), imgnum, xorig, yorig, prefetch)
			else
				spr = -1
		}
		
		return spr
	}
	return -1
}

function set_mod_alarm(index, value){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	global.mods[global.mod_index_processed].alarms[index] = value
}

function get_mod_alarm(index){
	if index >= array_length(global.mods[global.mod_index_processed].alarms){
		show_message(string("Mod \"{0}\" threw an error in the alarm(s) event, error:\nunable to access alarm out of bounds\nmod disabled to mainain stability", global.mods[global.mod_index_processed].name))
		global.mods[global.mod_index_processed].enabled = false;
		__cleanup(global.mod_index_processed)
		return noone
	}
	return global.mods[global.mod_index_processed].alarms[index]
}

function set_mod_global(name, value){
	struct_set(global.mods[global.mod_index_processed].mod_globals, name, value)
}

function get_mod_global(name){
	if !struct_exists(global.mods[global.mod_index_processed].mod_globals, name) return noone
	
	return struct_get(global.mods[global.mod_index_processed].mod_globals, name)
}

globalvar hooks;
globalvar hooks_queue;
globalvar return_value_in_case_register_unregister_fails;

var compilers = check_for_avaiable_compilers();
globalvar riccyloader_is_gmlive_available;
globalvar riccyloader_is_catspeak_available;

hooks = [];
hooks_queue = [];
return_value_in_case_register_unregister_fails = noone;

riccyloader_is_gmlive_available = compilers[0];
riccyloader_is_catspeak_available =  compilers[1];

if !riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
	show_message("No gmlive OR catspeak compiler avaiable, exiting...");
	game_end();
	exit;
}

if !riccyloader_is_gmlive_available || !riccyloader_is_catspeak_available{
	if !riccyloader_is_gmlive_available && riccyloader_is_catspeak_available{
		show_message("No gmlive, but found catspeak. Using catspeak, gmlive mods won't work!");
	}
	if riccyloader_is_gmlive_available && !riccyloader_is_catspeak_available{
		show_message("No catspeak compiler, but found gmlive. Using gmlive, catspeak mods won't work!");
	}
}

function __hook_already_exists(hook_name){
	try{
		for (var i = 0; i < array_length(hooks); i++){
			var hook = hooks[i]
			if hook.name == hook_name
				return true
		}
		return false
	}catch(e){
		e = e; // ignore error warning
		return return_value_in_case_register_unregister_fails
	}
}

function riccyloader_get_hooks_list(){
	return hooks
}

function riccyloader_queue_hook_register(hook_name, func, signature_name=""){
	if variable_global_exists("mod_index_processed"){
		if global.mod_index_processed != noone{
			show_message("nice try...")
			return;
		}
	}
	var can_use_is_callable = true;
	try{
		var s = function(){}
		is_callable(s)
	}catch(e){
		e=e; // ignore error warning
		can_use_is_callable = false;	
	}
	
	// if it exists, use it
	if can_use_is_callable{
		if !is_callable(func){
			_riccyloader_trace("RiccyLoader: Can't register hook, reason: hook doesn't contain function!")
			return return_value_in_case_register_unregister_fails
		}
	} else{
		// LET'S GO GAMBLING!!!!
	}
	
	if __hook_already_exists(hook_name){
		_riccyloader_trace("RiccyLoader: Can't register hook, reason: there is a hook with the same name!");
		return return_value_in_case_register_unregister_fails
	}
	
	if is_string_empty(signature_name){
		signature_name = hook_name;
	}
	
	if string_pos("(", signature_name) <= 0
		signature_name += "("
		
	if string_pos(")", signature_name) <= 0
		signature_name += ")"
	
	array_push(hooks_queue, {
		"name": hook_name,
		"func": func,
		"signature_name": signature_name,
		"action": hook_registering_states.create_hook
	})
	
	// now since we are using gmlive snippets
	// while they are faster
	// they also don't have updates functions
	// soo yeah we have to reload the mods
	// ..... for EVERY hook
	// fuck......
	

	return true
}

function riccyloader_queue_hook_unregister(hook_name){
	//for (var i = 0; i < array_length(hooks); i++){
	//	var hook = hooks[i]
	//	if hook.name == hook_name{
	//		array_delete(hooks, i, 1)
	//		live_function_delete(hook_name)
	//		return true
	//	}
	//}
	//return return_value_in_case_register_unregister_fails
	array_push(hooks_queue, {
		"hook_name": hook_name,
		"action": hook_registering_states.delete_hook
	})
}


function riccyloader_apply_hooks(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
		}
	}
	
	// now recreate the snippets
	with obj_modloader{
		global.mods[array_length(global.mods)-1].create();
	}
	
	hooks_queue = []
}

function _riccyloader_apply_hooks_noreload(){
	for (var i = 0; i < array_length(hooks_queue); i++){
		var hook = hooks_queue[i]
		var action = hook.action
		switch action{
			case hook_registering_states.create_hook:
				var name = hook.name
				var func = hook.func
				var signature = hook.signature_name
				
				if riccyloader_is_gmlive_available
					live_function_add(signature, func);
					
				if riccyloader_is_catspeak_available
					Catspeak.interface.exposeFunction(name, func);
					
				array_push(hooks, {
					"name": name,
					"func": func,
				})

				break;
			case hook_registering_states.delete_hook:
				for (var j = 0; j < array_length(hooks); j++){
					var hook = hooks[j]
					
					if hook.name == hooks_queue[i].hook_name{
						array_delete(hooks, j, 1)
					
						if riccyloader_is_gmlive_available
							live_function_delete(hook.name)
						if riccyloader_is_catspeak_available{
							variable_struct_remove(Catspeak.interface.database, hook.name)
						}
					}
				}
				
				break;
		}
	}
	
	hooks_queue = []
}

#endregion


#region gmlive & catspeak checks
function check_for_avaiable_compilers(){
	var gmlive_exists = false;
	var catspeak_exists = false;
	
#region gmlive check
	var gmlive_obj = _RICCYLOADER_OBJ_GMLIVE
	
	var scr = asset_get_index("GMLive")
	if scr != 1 && script_exists(scr) && gmlive_obj != -1 && object_exists(gmlive_obj){
		//if instance_exists(obj_gmlive)
		_riccyloader_trace("RiccyLoader: Found gmlive");
		gmlive_exists = true;
	}
#endregion

#region catspeak check
	var scr_catspeak_codegen_ind = asset_get_index("scr_catspeak_codegen")
	var scr_catspeak_lang_meow_lexer_ind = asset_get_index("scr_catspeak_lang_meow_lexer")
	if scr_catspeak_codegen_ind != -1 && scr_catspeak_lang_meow_lexer_ind != -1 && script_exists(scr_catspeak_codegen_ind) && script_exists(scr_catspeak_lang_meow_lexer_ind){
		_riccyloader_trace("RiccyLoader: Found catspeak");
		catspeak_exists = true;
	}
#endregion

	return [gmlive_exists, catspeak_exists]
}
#endregion
