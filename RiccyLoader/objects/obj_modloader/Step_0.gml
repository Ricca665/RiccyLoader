if RICCYLOADER_TOGGLE_KEYBIND_FUNCTION() {
	if RICCYLOADER_CAN_TOGGLE_FUNCTION() || state == mod_states.choosing
		toggle_modstate();
}
switch state{
	case mod_states.choosing:
		var up_down = RICCYLOADER_MOVE_KEYBIND_FUNCTION_VERTICALLY();
		var left_right = RICCYLOADER_MOVE_KEYBIND_FUNCTION_HORIZONTALLY();
		//if up_down != 0
		//	_riccyloader_trace("RiccyLoader: YURI");
		
		current_selection += up_down
		fake_selection += up_down
		if (left_right != 0){
			page_index += left_right
			current_selection += 3 * sign(left_right)

			if page_index >= array_length(pages){
				page_index = array_length(pages)-1
				fake_selection = array_length(pages[page_index])-1
			}
			//fake_selection = current_selection % 2 - 1
		}
		if page_index < 0{
			page_index = 0
			fake_selection = 0
		}
		
		page_index = clamp(page_index, 0, array_length(pages)-1)
		current_selection = clamp(current_selection, 0, array_length(global.mods)-1)
		if fake_selection >= array_length(pages[page_index]) && page_index < array_length(pages)-1{
			page_index++;
			if page_index >= array_length(pages){}
			else
				fake_selection = 0
		}
		if fake_selection < 0 && page_index > 0{
			page_index--;
			page_index = clamp(page_index, 0, array_length(pages)-1)
		
			fake_selection = array_length(pages[page_index]) - 1
		}
		if fake_selection < 0 && page_index == 0
			fake_selection = 0
		if fake_selection >= array_length(pages[page_index])
			fake_selection = array_length(pages[page_index]) - 1
		
		enter = RICCYLOADER_ENTER_KEYBIND_FUNCTION();
		
		if enter{
			if !global.mods[current_selection].internal{
				global.mods[current_selection].enabled = !global.mods[current_selection].enabled
				var _p = global.mods[current_selection].path_to_mod+"\\ENABLED.txt"
				if global.mods[current_selection].enabled{
					if !file_exists(_p){
						var s = file_text_open_write(_p)
						file_text_write_string(s, "This is a text file used by RiccyLoader to estabilish whenever a mod has been toggled on or not.\nDo NOT erase this file unless you want to toggle off this mod!")
						file_text_close(s)
					}
					try{
						execute_mods_events(mod_execution_events.create_event, current_selection)
					}catch(e){
						show_message(string("OH SHIT... an internal error has occured, i think that GMLive or similar just spontaneously combusted! idk what to do?????\nError: {0}, stack _riccyloader_trace: {1}\n", e.longMessage, function(e){
							var s = ""
							var t = e.stacktrace;
							for (var i = 0; i < array_length(t); i++){
								var u = t[i]
								s += string(u)+"\n";
							}
							return s
						}(e)
						));
					}
				}else{
					execute_mods_events(mod_execution_events.cleanup_event, current_selection)
					if file_exists(_p)
						file_delete(_p)
				}
			}else{
				global.mods[current_selection].create()
			}
		}
		
		break
	case mod_states.running:
		
		break
}
