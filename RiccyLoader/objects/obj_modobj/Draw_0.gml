if enable{
	if draw_func == noone
		draw_self();
	else
		execute_mods_events(mod_execution_events.draw_event, mod_index)
}
