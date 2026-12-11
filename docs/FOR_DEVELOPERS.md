# For developers
# What is this really (again)?
It's a drop-in combination of a mod loader and manager, written in pure GML, it's designed so you can simply drag this into any Gamemaker project, and have said project ship with mod support

# Getting started
Requirements:
1. A gamemaker version >= 2022.0.1.30
2. (Optional) GMLive

How to install: 
1. Download the latest yymps package
2. Drag the yymps package inside of your gamemaker project
3. Drag the obj_modloader object into an initialization room (preferably the first room of the game)

That's it! Your project now has mod support!
Now it's time to configure!

# Configuration time!

## Configure the runtime
Firstly though? What is the runtime in this case?

A runtime is basically what allows you to run and execute the mod's code, internally runtime and runner are used interchangeably.

By default RiccyLoader ships with [Catspeak](https://www.katsaii.com/catspeak-lang/), you do not need to do any more configuration.

[GMLive](https://yellowafterlife.itch.io/gamemaker-live) (aka the runtime to run GML code) is paid, however allows you to run full GML code, it IS recommended (as it allows you to just use ordinary GML), although not required.
The configuration steps are a little bit more complicated, but still easy:
- Import GMLive's yymps package
- Create an object called obj_gmlive
- Setup your obj_gmlive object normally
Then in your room make sure that the object order is this:
obj_gmlive
obj_modloader

## Configure the hooks
What are hooks? Well to put it simply hooks are little functions that your project exposes to developers
Instructions are in "scr_riccyloader_CHANGEME", located in the project
