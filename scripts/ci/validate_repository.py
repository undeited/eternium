import os, re, shutil, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(__file__))
from luau_converter import transform

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ROBLOX = set("""
_G _VERSION assert collectgarbage error getmetatable ipairs load next pairs pcall rawequal rawget rawset
require select setmetatable tonumber tostring type unpack xpcall string table math os coroutine utf8 debug bit32
game workspace script Enum Instance Vector2 Vector3 CFrame Color3 UDim UDim2 Rect NumberRange NumberSequence
NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint TweenInfo RaycastParams RaycastResult PhysicalProperties
Ray Region3 Random BrickColor Faces Axes OverlapParams tick time wait task spawn delay typeof
""".split())

def load_list(path):
    with open(path, encoding="utf-8") as f:
        return set(f.read().split())

def lua_files():
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if not d.startswith(".")]
        for name in filenames:
            if name.endswith(".lua"):
                yield os.path.join(dirpath, name)

def read_list(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return f.read()

def chunk_groups():
    mm2 = re.findall(r'"(games/mm2/[^"]+\.lua)"', read_list("games/murder-mystery-2.lua"))
    main_block = re.search(r"MainPartPaths\s*=\s*\{(.*?)\}", read_list("games/fling-things-and-people.lua"), re.S).group(1)
    ftap = re.findall(r'"(games/ftap/scripts/[^"]+\.lua)"', main_block)
    return [("mm2", mm2), ("ftap-main", ftap)]

def read_mm2_module(name):
    direct = os.path.join(ROOT, "games", "mm2", name + ".lua")
    if os.path.isfile(direct):
        with open(direct, encoding="utf-8") as f:
            return f.read()
    folder = os.path.join(ROOT, "games", "mm2", name)
    parts = sorted(name for name in os.listdir(folder) if name.endswith(".lua"))
    return "\n".join(open(os.path.join(folder, part), encoding="utf-8").read() for part in parts)


def find_luac():
    errors = []
    for command in ("luac5.4", "luac"):
        compiler = shutil.which(command)
        if not compiler:
            continue
        try:
            result = subprocess.run([compiler, "-v"], capture_output=True, text=True)
        except OSError as exc:
            errors.append(f"{compiler}: {exc}")
            continue
        if "Lua 5.4" in result.stdout + result.stderr:
            return compiler
    if errors:
        raise RuntimeError("Could not execute Lua compiler: " + "; ".join(errors))
    return None

def check_source(label, source, executor, failures, all_sources, compiler):
    tmp = tempfile.mkdtemp()
    out = os.path.join(tmp, "chunk.lua")
    with open(out, "w", encoding="utf-8") as f:
        f.write(transform(source))
    result = subprocess.run([compiler, "-p", out], capture_output=True, text=True)
    if result.returncode != 0:
        failures.append(f"{label}: syntax error: {result.stderr.strip()}")
        return
    listing = subprocess.run([compiler, "-l", "-p", out], capture_output=True, text=True).stdout
    for name in sorted(set(re.findall(r'_ENV "([^"]+)"', listing))):
        if name in ROBLOX or name in executor:
            continue
        pattern = r"(local\s+(function\s+)?%s\b|local\s+[A-Za-z_, ]*\b%s\b|function\s+([A-Za-z_.:]+[.:])?%s\s*\(|(^|[^.A-Za-z_])%s\s*=[^=]|\.%s\s*=|for\s+[^=]*\b%s\b)" % ((re.escape(name),) * 6)
        if not re.search(pattern, all_sources):
            failures.append(f"{label}: undefined global '{name}'")

def check_auto_update_removed(failures):
    loader = read_list("loader.lua")
    forbidden = (
        "__ETERNIUM_UPDATE_COMMIT",
        "VERSION_URL",
        "MAIN_VERSION_URL",
        "UPDATE_CHECK_DELAY",
        "UPDATE_CHECK_INTERVAL",
        "ResolveReleaseCommit",
        "RunUpdate",
        "CheckForUpdate",
        "task.spawn(RunUpdate",
        "api.github.com/repos/undeited/eternium/commits",
    )
    for value in forbidden:
        if value in loader:
            failures.append(f"loader.lua: automatic update code must be removed ({value})")
    version = read_list("version.txt").strip()
    if 'local EterniumVersion = "' in loader:
        failures.append("loader.lua: version must be read from version.txt, not hardcoded")

def check_rejoin_guard(failures):
    core = read_mm2_module("core")
    controls = read_mm2_module("controls")
    misc = read_mm2_module("misc")
    required = {
        "shared rejoin guard": "local function requestRejoin(useCurrentServer)",
        "teleport failure unlock": "TeleportService.TeleportInitFailed:Connect",
        "teleport state tracking": "LocalPlayer.OnTeleport:Connect",
        "duplicate request prevention": "rejoinState.Pending or now < rejoinState.CooldownUntil",
    }
    for label, value in required.items():
        if value not in core:
            failures.append(f"games/mm2/core.lua: missing rejoin guard requirement: {label}")
    if 'TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)' in controls:
        failures.append("games/mm2/controls.lua: Server Rejoin must use the shared rejoin guard")
    if 'TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)' in misc:
        failures.append("games/mm2/misc.lua: Misc Rejoin must use the shared rejoin guard")
    if "requestRejoin(true)" not in controls or "requestRejoin(true)" not in misc:
        failures.append("MM2 Rejoin buttons must both use the shared rejoin guard")
    if "requestRejoin(false)" not in controls:
        failures.append("MM2 AutoRejoin fallback must use the shared rejoin guard")

def check_korblox(failures):
    effects = read_mm2_module("effects")
    controls = read_mm2_module("controls")
    required = {
        "right Korblox selection": 'table.insert(selected, { side = "Right", assetId = KORBLOX_ASSET_IDS.Korblox })',
        "left Korblox selection": 'table.insert(selected, { side = "Left", assetId = KORBLOX_ASSET_IDS.Korblox2 })',
        "side-specific asset application": "applyKorbloxR15(character, humanoid, roots, state, selection.side)",
        "both-side restoration": 'ipairs({ "Right", "Left" })',
        "independent Korblox settings": "if EterniumVisualSettings.Korblox or EterniumVisualSettings.Korblox2 then applyKorblox() end",
    }
    for label, value in required.items():
        source = controls if label == "independent Korblox settings" else effects
        if value not in source:
            failures.append(f"MM2 Korblox: missing {label}")
    toggle_block = controls.split('VisualsTab:AddToggle({ Title = "Korblox"', 1)[-1].split('VisualsTab:AddSection({ Title = "Sky & Weather" }', 1)[0]
    if 'EterniumVisualSettings.Korblox2 = false' in toggle_block or 'EterniumVisualSettings.Korblox = false' in toggle_block:
        failures.append("MM2 Korblox toggles must not disable each other")


def main():
    try:
        compiler = find_luac()
    except RuntimeError:
        return 1
    if not compiler:
        return 1
    executor = load_list(os.path.join(ROOT, "scripts", "ci", "executor_globals.txt"))
    failures = []
    check_auto_update_removed(failures)
    check_rejoin_guard(failures)
    check_korblox(failures)
    all_sources = ""
    grouped = set()
    groups = chunk_groups()
    for _, files in groups:
        grouped.update(files)
    file_sources = {}
    for path in lua_files():
        rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
        with open(path, encoding="utf-8") as f:
            file_sources[rel] = f.read()
        all_sources += file_sources[rel] + "\n"
    for label, files in groups:
        combined = "\n".join(file_sources[f] for f in files if f in file_sources)
        check_source(label, combined, executor, failures, all_sources, compiler)
    for rel, source in sorted(file_sources.items()):
        if rel in grouped:
            continue
        check_source(rel, source, executor, failures, all_sources, compiler)
    if failures:
        return 1
    return 0

if __name__ == "__main__":
    sys.exit(main())
