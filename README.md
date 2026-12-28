# Eternium

Run the loader with:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/loader.lua"))()
```

## Automatic game and profile handling

The loader reads the current Roblox PlaceId, selects the matching supported profile, and falls back to the Universal profile for other places. It downloads and initializes the selected modules, retries temporary source-download failures, and continues loading independent profile modules when one module fails. Module failures are reported in Eternium notifications.

When the executor provides `queue_on_teleport`, Eternium queues the loader to run again after a teleport. The next session detects its new PlaceId and loads that game's profile. If the API is unavailable, Eternium still cleans up the old session and reports that cross-place reload depends on the executor's auto-execute feature.

## GUI lifecycle and duplicate prevention

The loader checks the existing Eternium UI's real visibility and backing ScreenGui before deciding whether to block a second launch or clean up an invisible stale instance. While active, it monitors that the interface still has a live GUI backing. Closing or destroying the UI runs registered cleanup handlers. Teleporting away also disconnects the old session's tracked connections and stops its managed tasks.

## Settings

The MM2 and FTAP interfaces use their native automatic configuration loading. Other profiles store settings in the Eternium state file and restore them through each control's setter and callback, so the visual state and the feature's runtime state stay aligned. Toggles, dropdowns, multi-select values, sliders, text inputs, colors, and keybinds are supported by the shared control bridge. Changes are saved automatically. Persistent settings depend on the executor's file APIs; settings remain session-local when those APIs are unavailable. Invalid or unwritable settings files are reported through notifications.

## Assets

At startup the loader synchronizes shared UI and FTAP assets, retries temporary download failures, and reports missing local-storage or file-write support. Some optional visual elements may use built-in fallbacks when local asset storage is unavailable.

## Queue handling

A queue monitor runs across supported and Universal profiles. It checks visible Roblox queue text, keeps the current session intact, and notifies when the queue screen clears. It does not bypass Roblox matchmaking or alter queue positions.

## Compatibility and notifications

The loader verifies the dynamic compilation and HTTP APIs it needs before startup. Individual profiles also check additional executor capabilities and report unavailable optional functions in their Settings interface. Startup, module failures, settings issues, asset synchronization problems, queue completion, and fatal startup errors are surfaced through in-game notifications or the startup error panel rather than console output.

## Cleanup

Eternium disconnects tracked connections, runs module cleanup callbacks, restores supported character and UI state, destroys the GUI, and clears its loader-session state during unload or teleport. Automatic profile reload after teleport depends on `queue_on_teleport` or the executor's auto-execute setting.
