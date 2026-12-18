// This macro states what game name is this
// Recommended format:
// Game name[: Mod name]
#macro RICCYLOADER_GAME_NAME "GAME_NAME"
#macro RICCYLOADER_OBJ_GMLIVE_NAME "obj_gmlive"

/*
	TO NOTE: This is a function reference
	Say you've got a function that you define as this
	function move_shit(){
		return -keyboard_check_pressed(vk_up) + keyboard_check_pressed(vk_down)
	}
	In the macro you can say define it like this:
	#macro RICCYLOADER_MOVE_KEYBIND_FUNCTION_VERTICALLY move_shit
	
	Regarding the movement functions, most of the time the default one works as is
	And if you want to change the keybind you can just change vk_up for example in global.mapping_up
	and so on
*/

// This takes a function that will either return 1 to move forwards in the menu or -1 to move backwards
#macro RICCYLOADER_MOVE_KEYBIND_FUNCTION_VERTICALLY function(){return -keyboard_check_pressed(vk_up) + keyboard_check_pressed(vk_down)}
#macro RICCYLOADER_MOVE_KEYBIND_FUNCTION_HORIZONTALLY function(){return -keyboard_check_pressed(vk_left) + keyboard_check_pressed(vk_right)}

// This however it's a simple true if enter is pressed, false if it's not pressed
// Same thing with the toggle function
#macro RICCYLOADER_ENTER_KEYBIND_FUNCTION function(){return keyboard_check_pressed(ord("Z"))}
#macro RICCYLOADER_TOGGLE_KEYBIND_FUNCTION function(){return keyboard_check_pressed(ord("U"))}

// This returns true if you can toggle the mod manager on or off
#macro RICCYLOADER_CAN_TOGGLE_FUNCTION function(){return true}

// drawing and on cleanup functions
// these functions run in the draw GUI function, respectively before and after drawing
#macro RICCYLOADER_DRAW_GUI_START_FUNCTION noone
#macro RICCYLOADER_DRAW_GUI_END_FUNCTION noone

// cleanup function that runs always wheneve ra mod is disabled
#macro RICCYLOADER_CLEANUP_FUNCTION noone

/*
This macro is a bit hard to explain, so bear with me
At startup all malicious functions and constants automatically get eradicated (e.g. game_end, directory_destroy, etc)
HOWEVER, this patch gets applied to the gmlive/catspeak level
Therefore if you ACTUALLY NEED to use those functions it's just gonna print "nice try..."
This switch allows you to disable this, making so functions work normally even under GMLIVE
BUT this allows mods to execute these unsafe functions, which... yeah
By default it's set to this:
(parameter_count() ==3 && string_count("GMS2TEMP",parameter_string(2))) || code_is_compiled()
Simply put this is a convinient macro to check if it's running from an IDE, plus "code_is_compiled" so just in case you're running using YYC

Leave this macro as default unless you know what you're doing
*/

#macro RICCYLOADER_SECURE_MODE (parameter_count() ==3 && string_count("GMS2TEMP",parameter_string(2)) || code_is_compiled())

function riccyloader_hooks_list(){
	#region instructions
	// Place your hooks in here!
	// every hook can be "queued" up using this function
	// HOWEVER, in this function you don't have to run riccyloader_apply_hooks, as it's already done for you
	// if you don't know what "riccyloader_apply_hooks" is, ignore that you probably won't even need that anyway
	// this is the queue function:
	// riccyloader_queue_hook_register(hook_name, function, signature_name)
	// and then a mod, once a hook is registered, can simply call the hook with:
	//	hook_name();
	// signature name can be optional if your hook doesn't have any arguments, OR if you don't use GMLive
	// however if it has some, you must parse them as hook_name(arg1, arg2, ...)
	// example of loading hooks here
	/*
		function example_hook1(a, b, c){
			show_message(a);
			show_message(b);
			show_message(c);
		}
		
		function example_hook2(){
			show_message("hell yea twin");
		}
		
		riccyloader_queue_hook_register("example_hook1", example_hook1, "example_hook1(a, b, c)")
		riccyloader_queue_hook_register("example_hook2", example_hook2) // OR riccyloader_queue_hook_register("example_hook2", example_hook2, "example_hook2()")
	*/
	// and later mods can call these function(s) by simply doing hook_name()
	// in this example a mod would call hook1by doing:
	/*
		example_hook1(1, 2, 3);
	*/
	// and hook2 by doing:
	/*
		example_hook2();
	*/
	#endregion
	function example_hook1(a, b, c){
		show_message(a);
		show_message(b);
		show_message(c);
	}
	riccyloader_queue_hook_register("example_hook1", example_hook1, "example_hook1(a, b, c)")
}
