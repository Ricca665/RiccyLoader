# For modders
# What is this really (again)?
It's a drop-in combination of a mod loader and manager, written in pure GML, it's designed so you can simply drag this into any Gamemaker project, and have said project ship with mod support

# How to create your own mod!
The first time you start up a game with RiccyLoader imported, a message is going to appear, telling you that a mods folder got created, along with the path to said folder.

If you skipped the message, it's usually located at either:

`%appdata%\Game Name\mods`

or

`%localappdata%\Game Name\mods`

Enter that directory, and create a new folder, in this folder there are going to be your mods assets.

Firstly though RiccyLoader will run your code in the following order:
- Init -> Runs at RiccyLoader initialization before anything 

Then: 
- Create -> Runs when mod is toggled on (Gamemaker's create event)
- Step -> Runs every frame (Gamemaker's step event)
- Draw & Draw GUI -> Draw sprites (Gamemaker's draw & draw GUI events)
- Alarms (0-11) -> Alarms (Gamemaker's alarms)  ~~(probably broken for now)~~ nvm fixed and now they work like ordinary GameMaker alarms.

And once you disable the mod:
- Cleanup -> Runs when you disable the mod

99% of the time cleanup is not required, as the code will automatically clean up your mess (say ds_lists, etc.)

Now create a file which will contain your code, can be anything you want, as an example we are going to create a file simply named "create.gml", and put in it this code:

```gml
show_message("hi");
```

Now create a mod.json file, containing this:
```json
{
    "version": "1.0",
    "runner": "catspeak",
    "create": "create.gml"
}
```

Here is an explanation:
- Version: Simply indicates which version of RiccyLoader to use
- Runner: specifies which runtime to use, aka between [GMLive (GML)](https://yellowafterlife.itch.io/gamemaker-live) or [Catspeak](https://www.katsaii.com/catspeak-lang/), for this "tutorial" we are going to use Catspeak, as it's universal. Internally it's referenced as ("gmlive" and "catspeak" respectively)

By default, almost every gamemaker function is exported and works as expected, only the more dangerous ones (such as live_function_add, game_end, etc.) are dummied out and won't work IF `RICCYLOADER_SECURE_MODE` is set to "true".
You can check it by simply doing
```gml
if !RICCYLOADER_SECURE_MODE{ // only runs in non-secure enviroments
    game_end();              // this in non-secure enviroments would actually close the game
}
```

And there you have it! Your first mod!
If the project you target has GML (GMLive) support, simply change "catspeak" to "gmlive".

If you want to add more events, here are the mappings you simply need to add:
| Human friendly name    | Internal name you need to add to mod.json |
| -------- | ------- |
| Step  | 'step'    |
| Draw | 'draw'     |
| Draw GUI    | 'draw_gui'    |
| Alarms    | 'alarm{0-11}'    |

Say you want to add the step event, mod.json is now

```json
{
    "version": "1.0",
    "runner": "catspeak",
    "create": "create.gml",
    "step": "your_file_name.gml"
}
```

# Hooks
What are hooks? Well to put it simply hooks are little functions that a game exposes
To use one simply do, regardless of the language
```gml
hook_function();
```
With parameters when needed

# Alarms
Now alarms as of beta4 are now fixed, and work like normal GameMaker alarms
To add one simply add "alarmN", where N is the number of the alarm from 0 to 11
Then you can simply use it as a normal alarm
for example you can set the time for it in another event:
```gml
alarm[N] = 60;
```
And after 60 seconds the script attacked to "alarmN" will run

# To be noted
Now as you may know some older GameMaker versions may lack certain functions (for example room_get_info)
Even though this project is meant to support GameMaker versions >= 2022.0.1.30 onwards, it doesn't MEAN that you can't use them.
First of all, some polyfills (which TL;DR are ports of newer functionality back to old GML) have been written, so for example
you can use 

```gml
array_foreach
```

Even in GameMaker 2022.

ALSO to note the actual version that the GameMaker project runs also matters.
Say you've got a project where the mod menu shows say a 2024 runtime, that means you aren't bound to 2022 functions anymore, but to functions up to that build included.
