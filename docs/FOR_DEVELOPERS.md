# For developers
# What is this really (again)?
It's a drop-in combination of a mod loader and well manager, written in pure GML, it's designed so you can simply drag this into any Gamemaker project, and have said project ship with mod support

# How to install
1. Download the latest yymps package
2. Drag the yymps package inside of your gamemaker project
3. Drag the obj_modloader object into an initialization room

That's it! Your project now has mod support!
Now it's time to configure!

# Configuration time!

## Configure the runtime
Firstly though? What is the runtime in this case?

A runtime is basically what allows you to run and execute the mod's code, internally runtime and runner are used interchangeably.

By default RiccyLoader ships with [Catspeak](https://www.katsaii.com/catspeak-lang/), you do not need to do any more configuration.

[GMLive](https://yellowafterlife.itch.io/gamemaker-live) (aka the runtime to run GML code) is paid, however allows you to run full GML code.
Recommended, although not required.
The configuration steps are a little bit more complicated, but still easy:
- Import GMLive's yymps package
- Create an object called obj_gmlive
- TODO
