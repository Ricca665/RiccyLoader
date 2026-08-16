var wh = surface_get_height(application_surface)

switch state{
	case mod_states.choosing:
		var yy = 120
		draw_set_colour(c_white)
		//if (mods_installed){
		for (var i = 0; i < array_length(pages[page_index]); i++;){
			if i == fake_selection{
				draw_set_colour(c_yellow)
			}
		
			var index = pages[page_index][i]
			draw_text_transformed(120, yy, global.mods[index].name, 2, 2, 0)
			draw_set_colour(c_white)
			if !global.mods[index].internal{
				var desc = string("Description: {0}", global.mods[index].desc)
				var auth = string("Author: {0}", global.mods[index].auth)
				var mod_ver = string("Mod Version: ", global.mods[index].mod_version)
				var enabled = string("Enabled: {0}", global.mods[index].enabled ? "Yes" : "No")
				draw_text_transformed(160, yy+40, desc, 1.25, 1.25, 0)
				draw_text_transformed(160, yy+60, auth, 1.25, 1.25, 0)
				draw_text_transformed(160, yy+80, mod_ver, 1.25, 1.25, 0)
				draw_text_transformed(160, yy+100, enabled, 1.25, 1.25, 0)
			}
			yy += 120
			if yy > wh
				break
			}
		
		draw_set_colour(c_white)
		//}else{
		//	draw_text_transformed(120, yy, "No mods installed!", 2, 2, 0)
		//	draw_text_transformed(120, yy+40, "Please install some mods and reload the game!", 1.25, 1.25, 0)
		//}
		break
	case mod_states.running:
		execute_mods_events(mod_execution_events.draw_gui_event)
		//draw_text(120, 120, global.mods[0].alarms)
		break
}
