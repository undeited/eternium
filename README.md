# Eternium

Run the loader with:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/loader.lua"))()
```

## Universal queue handling

The loader includes a lightweight queue monitor that runs before the selected game profile is started. It looks for Roblox queue text such as `Your position in line`, keeps the current session intact, and reports when the queue screen clears. It does not show a long-wait warning.

Queue admission and teleporting remain controlled by Roblox. Eternium does not attempt to bypass the queue, change the displayed position, or automatically rejoin and risk losing the user's place. The monitor applies to all games launched through the Eternium loader, including supported game profiles and the universal profile.


## Duplicate GUI handling

The loader checks the actual Eternium main window before treating an active session as a duplicate. A visible, on-screen Eternium window prevents a second launch. If the previous session is still marked active but its window is no longer visible, the loader attempts to clean up that stale session before starting a new one. A session that is still initializing is left alone to avoid racing two simultaneous launches.


## Startup notifications

A success notification is shown after the selected profile and Eternium interface finish loading. Startup errors remain visible in an in-game error panel. Queue completion is reported through the Eternium notification system when available.
