var wh = surface_get_height(application_surface)
var c = c_black
switch state{
	case mod_states.choosing:
		draw_set_halign(fa_left)
		draw_set_valign(fa_top)
		draw_set_font(-1);

		draw_rectangle_color(0, 0, 999999999999, 999999999999, c, c, c, c, false)
		if RICCYLOADER_DRAW_GUI_START_FUNCTION != noone
			RICCYLOADER_DRAW_GUI_START_FUNCTION()
		var s1 = _RICCYLOADER_VERSION
		var s2 = _RICCYLOADER_ENGINE_VERSION
		var s3 = GM_runtime_version
		draw_text(0, 0, string("RiccyLoader version {0}", s1));
		draw_text(0, string_height(" "), string("Engine version: {0}", s2));
		draw_text(0, string_height(" ")*2, string("Gamemaker version: {0}", s3));

		var yy = 120
		draw_set_colour(c_white)
		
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
			//if yy > wh
			//	break
			}
		
		draw_set_colour(c_white)
		var scale = 1.25
		draw_text_transformed(120, yy+string_height(" "), string("Page {0}/{1}", page_index+1, array_length(pages)), scale, scale, 0)
		
		//}else{
		//	draw_text_transformed(120, yy, "No mods installed!", 2, 2, 0)
		//	draw_text_transformed(120, yy+40, "Please install some mods and reload the game!", 1.25, 1.25, 0)
		//}
		if RICCYLOADER_DRAW_GUI_END_FUNCTION != noone
			RICCYLOADER_DRAW_GUI_END_FUNCTION()
		break
	case mod_states.running:
		break
}
