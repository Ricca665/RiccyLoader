function __add_sprite(sprite){
	array_push(global.mods[global.mod_index_processed].sprites_to_free, sprite);
}
function __add_surface(surface){
	array_push(global.mods[global.mod_index_processed].surfaces_to_free, surface);
}
function __add_buffer(buffer){
	array_push(global.mods[global.mod_index_processed].buffers_to_free, buffer);
}
function __add_sound(sound){
	array_push(global.mods[global.mod_index_processed].audio_to_free, sound);
}
function __add_ds(ds){
	array_push(global.mods[global.mod_index_processed].ds_to_free, ds);
}

function configure_gmlive_functions(){
	//_riccyloader_trace(object_get_name(object_index))
	if object_index != _RICCYLOADER_OBJ_GMLIVE{
		_riccyloader_trace("RiccyLoader: WARNING: configure_gmlive_functions used out of scope!")
		exit;
	}else{
		_riccyloader_trace("RiccyLoader: Creating hooks & polyfills for GMLIVE...");
		live_function_add("struct_exists(struct, name)", struct_exists)
		live_function_add("struct_get(struct, name)", struct_get)
		live_function_add("struct_set(struct, name)", struct_set)
		live_function_add("struct_get_names(struct, name)", struct_get_names)
		live_function_add("struct_names_count(struct_id)", struct_names_count)
		live_function_add("struct_remove(struct, name)", struct_remove);
		
		live_function_add("array_contains(array, value, offset=0)", array_contains)	
		live_function_add("array_contains_ext(array, values, matchall=false, offset=0, length=undefined)", array_contains_ext)	
		live_function_add("array_concat()", array_concat)	
		live_function_add("array_first(array)", array_first)	
		live_function_add("array_last(array)", array_contains)	
		live_function_add("array_get_index(array, value, offset=0, length=undefined)", array_get_index)	
		live_function_add("array_any(array, func, offset=0, length=undefined)", array_any)	
		

	    live_function_add("sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig)", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch)", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig)", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_duplicate(ind)", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    live_function_add("sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig)", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    live_function_add("sprite_assign(ind, source)", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
		
		live_function_add("surface_create(w, h, format=surface_rgba8unorm)", function(w, h, format=surface_rgba8unorm){
				// now you might be wondering why not use surface_create directly?
				// by doing this we bypass the strict gamemaker compile check aka
				// "wrong number of arguments for function surface_create"
				// because in some newer versions you can pass a format argument
				// which older versions don't have
				var c = surface_create
				try{
					var surf = c(w, h, format)
				}catch(e){
					e = e; // ignore error warning
					var surf = c(w, h)
				}
				if global.mod_index_processed != noone{
					__add_surface(surf)
				}
				return surf
		})


		live_function_add("surface_create_ext(name, w, h)", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		live_function_add("buffer_create(size, type, alignment)", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		live_function_add("buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		live_function_add("buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
				
		live_function_add("ds_grid_create(w, h)", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		live_function_add("ds_list_create()", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_map_create()", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_priority_create()", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_queue_create()", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		live_function_add("ds_stack_create()", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		live_function_add("audio_create_stream(filename)", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		live_function_add("set_mod_alarm(index, value)", function(index, value){
			return set_mod_alarm(index, value)
		})
		live_function_add("get_mod_alarm(index)", function(index){
			return get_mod_alarm(index)
		})
		
		live_function_add("set_mod_global(name, value)", function(name, value){
			return set_mod_global(name, value)
		})
		live_function_add("get_mod_global(value)", function(value){
			return get_mod_global(value)
		})
		
		live_function_add("instance_destroy([id, execute_event_flag])", function(a, b){
			return instance_destroy(a, b);
		});
		
		// polyfill
		live_variable_add("GM_is_sandboxed*", function(){
			return IS_SANDBOXXED
		})
		
		live_variable_add("RICCYLOADER_GAME_NAME*", function(){
			return RICCYLOADER_GAME_NAME
		})
		
		live_variable_add("fa_none*", function(){
			return fa_none
		})

		live_variable_add("sprite_add_ext_error_unknown*", function(){
			return sprite_add_ext_error_unknown
		})

		live_variable_add("sprite_add_ext_error_cancelled*", function(){
			return sprite_add_ext_error_cancelled
		})

		live_variable_add("sprite_add_ext_error_spritenotfound*", function(){
			return sprite_add_ext_error_spritenotfound
		})

		live_variable_add("sprite_add_ext_error_loadfailed*", function(){
			return sprite_add_ext_error_loadfailed
		})
		
		live_variable_add("sprite_add_ext_error_decompressfailed*", function(){
			return sprite_add_ext_error_decompressfailed
		})

		live_variable_add("sprite_add_ext_error_setupfailed*", function(){
			return sprite_add_ext_error_setupfailed
		})

		live_variable_add("RICCYLOADER_SECURE_MODE*", function(){
			return RICCYLOADER_SECURE_MODE
		})

		_riccyloader_trace("RiccyLoader: INDEXING OK For GMLIVE");
	}
}
global.catspeak_function_replacement_list = []
function configure_catspeak_functions(){
	//_riccyloader_trace(object_get_name(object_index))
	if object_index != obj_modloader{
		_riccyloader_trace("RiccyLoader: WARNING: configure_catspeak_functions used out of scope!")
		exit;
	}else{
		_riccyloader_trace("RiccyLoader: INDEXING for catspeak...")

		_riccyloader_trace("RiccyLoader: Adding CATSPEAK hooks...");
		function add_catspeak_hook(name, func){
			array_push(global.catspeak_function_replacement_list, {"name": name, "func": func})
		}
		
		add_catspeak_hook("sprite_add", function(fname, imgnumb, removeback, smooth, xorig, yorig){
	        var sprite = sprite_add(fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4  && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    })

	    
	    add_catspeak_hook("sprite_add_ext", function(fname, imgnumb, xorig, yorig, prefetch){
	        var sprite = sprite_add_ext(fname, imgnumb, xorig, yorig, prefetch);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_create_from_surface", function(id, x, y, w, h, removeback, smooth, xorig, yorig){
	        var sprite = sprite_create_from_surface(id, x, y, w, h, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != -4 && sprite_exists(sprite))
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_duplicate", function(ind){
	        var sprite = sprite_duplicate(ind);
        
	        if (global.mod_index_processed != -4)
	            __add_sprite(sprite)
        
	        return sprite;
	    });
		
	    add_catspeak_hook("sprite_replace", function(ind, fname, imgnumb, removeback, smooth, xorig, yorig){
	        var old = sprite_duplicate(ind);
	        sprite_replace(ind, fname, imgnumb, removeback, smooth, xorig, yorig);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });
		
	    add_catspeak_hook("sprite_assign", function(ind, source){
	        var old = sprite_duplicate(ind);
        
	        sprite_assign(ind, source);
        
	        if (global.mod_index_processed != noone){
	            array_push(global.mods[global.mod_index_processed].sprites_to_free, {
	                sprite: ind,
	                old: old
	            });
	        }
	    });

		add_catspeak_hook("surface_create", function(w, h){
			var surf = surface_create(w, h)
			
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})


		add_catspeak_hook("surface_create_ext", function(name, w, h){
			var surf = surface_create_ext(name, w, h)
			if global.mod_index_processed != noone{
				__add_surface(surf)
			}
			return surf
		})
		
		add_catspeak_hook("buffer_create", function(size, type, alignment){
			var buff = buffer_create(size, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})		
		
		add_catspeak_hook("buffer_create_from_vertex_buffer", function(vertex_buffer, type, alignment){
			var buff = buffer_create_from_vertex_buffer(vertex_buffer, type, alignment)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("buffer_create_from_vertex_buffer_ext", function(vertex_buffer, type, alignment, start_vertex, num_vertices){
			var buff = buffer_create_from_vertex_buffer_ext(vertex_buffer, type, alignment, start_vertex, num_vertices)
			if global.mod_index_processed != noone{
				__add_buffer(buff)
			}
			return buff
		})
		
		add_catspeak_hook("ds_grid_create", function(w, h){
			var ds = ds_grid_create(w, h)
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		add_catspeak_hook("ds_list_create", function(){
			var ds = ds_list_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_map_create", function(){
			var ds = ds_map_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_priority_create", function(){
			var ds = ds_priority_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_queue_create", function(){
			var ds = ds_queue_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})

		add_catspeak_hook("ds_stack_create", function(){
			var ds = ds_stack_create()
			if global.mod_index_processed != noone{
				__add_ds(ds)
			}
			return ds
		})
		
		add_catspeak_hook("audio_create_stream", function(filename){
			return audio_create_stream(filename)
		})
		
		// mod stuff
		add_catspeak_hook("set_mod_alarm", function(index, value){
			return set_mod_alarm(index, value)
		})
		add_catspeak_hook("get_mod_alarm", function(index){
			return get_mod_alarm(index)
		})
		
		add_catspeak_hook("set_mod_global", function(name, value){
			return set_mod_global(name, value)
		})
		
		add_catspeak_hook("get_mod_global", function(value){
			return get_mod_global(value)
		})
		
		
		// polyfills
		Catspeak.interface.exposeConstant("GM_is_sandboxed", IS_SANDBOXXED)
		Catspeak.interface.exposeConstant("RICCYLOADER_GAME_NAME", RICCYLOADER_GAME_NAME)
		
		for (var i = 0; i < array_length(global.catspeak_function_replacement_list); i++){
			var name = global.catspeak_function_replacement_list[i].name
			var func = global.catspeak_function_replacement_list[i].func
			Catspeak.interface.exposeFunction(name, func);
		}
		_riccyloader_trace("RiccyLoader: CATSPEAK Hooks and indexes OK");
	}
}
