# Sandbox
Now to be 100% accurate, it's a "sandbox", because its main job is to try and protect the mods and the runtime itself to a reasonable extent.

What the sandbox protects against:
- Replacing RiccyLoader's internal functions
- Prevent the whole game from crashing in case a mod throws an error

What the sandbox DOES NOT protect against:
- Replacing other's mod code with it's own code
- Bad coding practices:
say you got a function called "global.player_step_event", which you run every frame in the player object.
What a mod could do to just crash the whole game is simply run this code:

```gml
global.player_step_event = function(){
    a = b;
}
```

The reason why this crashes the game is because:
- Your player object runs global.player_step_event()
- Inside of the function a tries to get assigned to b's value
- b is never referenced, and since it runs OUTSIDE of the sandbox it crashes the whole game.

Just keep this in mind for future reference.
