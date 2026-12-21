# Eternium

Eternium is a Roblox client-side hub with game-specific profiles and a Universal profile.

## Load

Run the loader with an executor that supports `loadstring` and `game:HttpGet`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/loader.lua"))()
```

The loader checks these startup requirements before downloading the selected profile. The FTAP bootstrap also requires `getgenv`.

## Universal profile

The Universal profile includes:

- Player ESP
- Korblox (right leg) and Korblox 2 (left leg), independently toggleable and combinable on R15 avatars
- WalkSpeed and JumpPower changers
- Walk Fling, with an Anti-Fling-aware contact burst
- Fly, Noclip, and Float
- Anti-Fling protection
- Rejoin Server
- Server Hop, when one of `request`, `http_request`, `syn.request`, or `http.request` is available

The Universal ESP, avatar replacements, movement controls, Walk Fling, Rejoin Server, and Anti-Fling use Roblox services and do not require those optional executor APIs. Korblox replacements require an R15 character and successful Roblox asset loading. Anti-Fling continues protecting against ordinary high-velocity events, but temporarily allows the intentional Walk Fling burst while contact is active. Server Hop is not added to the UI when no supported HTTP request function is available.

## Executor compatibility

Each profile checks feature-specific executor APIs before exposing or running the dependent feature. Missing APIs disable only the features that need them; unrelated modules continue to load. Optional APIs are reported as limitations when a Roblox fallback or another executor API can provide the same behavior.

### Shared profiles (Giant Simulator, Muscle Legends, Steal an Egg, Universal)

- Settings Loading requires `isfile` and `readfile`.
- Settings Saving requires `writefile` and `makefolder`; `isfolder` is optional because the save path can attempt folder creation directly.
- Muscle Legends ClickDetector chest interaction requires either `fireclickdetector` or `getconnections`. ProximityPrompt chests continue to use Roblox prompt input.
- Universal Server Hop requires one of `request`, `http_request`, `syn.request`, or `http.request`.
- The other currently loaded ESP, combat, farming, movement, avatar, Walk Fling, and Anti-Fling modules use Roblox services and do not have additional executor-function requirements.

Open **Settings → Executor Support** to see the detected requirements and any missing optional APIs.

### Murder Mystery 2

- Silent Aim requires `hookmetamethod`, `newcclosure`, `checkcaller`, and `getnamecallmethod`.
- Coin farming and dropped-gun touch pickup require `firetouchinterest`.
- Custom Crosshair requires a working `Drawing.new` implementation. Eternium tests creation and disables the crosshair if the executor cannot create Drawing objects.

Other MM2 features use Roblox services and remain available when one of these optional APIs is missing. The MM2 Settings tab contains its own Executor Support report.

### Fling Things and People

- The bootstrap requires `loadstring` and `getgenv`.
- Raycast Silent Aim requires `hookmetamethod` and `getnamecallmethod`. `newcclosure`, `checkcaller`, and `getrawmetatable` are optional enhancements/fallbacks.
- Position Desync requires `sethiddenproperty`, `setfflag`, and `getfflag`.
- Experimental Kick Improvements requires `sethiddenproperty` and is disabled when that API is missing.
- Anti-Idle uses `getconnections` when available and falls back to Roblox `VirtualUser` input.
- Config Saving requires `writefile`, `isfolder`, and `makefolder`.
- Config Loading requires `readfile` and `isfile`.
- Config Listing requires `listfiles` and `isfolder`.
- Config Deletion requires `delfile` and `isfile`.
- Layout Persistence requires `writefile`, `readfile`, `isfile`, `isfolder`, and `makefolder`.
- Custom Assets require `writefile`, `getcustomasset`, and `game.HttpGet`; `delfile` is optional cleanup.
- Copy Report requires either `setclipboard` or `toclipboard`.
- Queue On Teleport requires `queue_on_teleport`, `queueonteleport`, or `syn.queue_on_teleport`.
- Script Reload After Teleport additionally requires `loadstring`, `readfile`, and `writefile`, plus a successful local loader-file write/read test. The related toggle is disabled when any requirement is missing.
- Server Hop cache reading (`readfile`, optionally `isfile`) and cache writing (`writefile`) are optional; server hopping continues without a local cache.
- Camera Noclip first uses its Roblox property method. `sethiddenproperty` and `hookfunction` (or `replaceclosure`) are only fallback enhancements.
- GUI parenting/protection uses executor helpers when present and falls back to Roblox `CoreGui` parenting when those helpers are absent.

The FTAP Settings tab shows a separate compatibility report. Controls for unavailable features are disabled, and file-backed features are skipped when their file APIs are missing.

### UI library configuration

The shared UI library separately checks config saving, loading, listing, deletion, and clipboard APIs. These controls are capability-gated wherever the appearance/configuration section is available, across the supported profiles. Only the related controls are disabled when a requirement is missing. Logo caching and GUI protection are optional enhancements.

The standalone `games/universal/adonisbypass.lua` file keeps its own required-function guard and exits when its prerequisites are absent; it is not part of the shared feature report.

## Notes

Availability checks verify that required values are functions and, where practical, probe the feature itself. Some executor environments expose incomplete APIs or may reject a call at runtime; those runtime failures are handled where the feature can do so safely.

Supported profiles:

- Murder Mystery 2
- Fling Things and People
- Giant Simulator: REBORN
- Muscle Legends
- Steal an Egg
- Universal (all other places)
