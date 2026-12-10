#macro instance_destroy instance_destroy_hook
#macro instance_destroy_base instance_destroy

function instance_destroy_hook(_id_or_object=self.id, execute_event_flag=true){
	if _id_or_object == all{
		show_message("not a good idea...")
		return false
	}
	
	var ret = false
	with _id_or_object{
		var does_gmlive_exist = object_exists(asset_get_index("obj_gmlive"))
		if object_index == obj_modloader{
			_riccyloader_trace("RiccyLoader: no mods?")
			ret = true
		}
		if does_gmlive_exist{
			if object_index == obj_gmlive{
				_riccyloader_trace("RiccyLoader: no gmlive?")
				ret = true
			}
		}
	}
	
	if ret{
		return false
	}
	
	instance_destroy_base(_id_or_object, execute_event_flag)
	return true
}
