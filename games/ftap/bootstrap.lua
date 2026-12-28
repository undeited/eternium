local sources = ...
local env = getgenv and getgenv() or _G
if env.EterniumRunning or env.EterniumStarting then
    error("Fling Things and People is already starting or running.", 0)
end
assert(type(loadstring) == "function", "This executor does not support loadstring")
assert(type(getgenv) == "function", "This executor does not support getgenv")
env.EterniumStarting = true
local cleanupHandlers = {}
local cleaned = false
local function registerCleanup(fn)
    if type(fn) == "function" then
        cleanupHandlers[#cleanupHandlers + 1] = fn
        return true
    end
    return false
end
local function cleanup()
    if cleaned then return end
    cleaned = true
    for index = #cleanupHandlers, 1, -1 do
        pcall(cleanupHandlers[index])
    end
    table.clear(cleanupHandlers)
    env.EterniumRunning = false
    env.EterniumStarting = false
    env.LoadTime = nil
end
local cache = {}
local loading = {}
local function requireModule(name)
    if cache[name] then return cache[name] end
    assert(not loading[name], "Circular module dependency: " .. tostring(name))
    assert(type(sources[name]) == "string", "Missing module: " .. tostring(name))
    loading[name] = true
    local chunk, message = loadstring(sources[name], "@Eternium/" .. name)
    if type(chunk) ~= "function" then
        loading[name] = nil
        error(message or ("Could not compile module " .. tostring(name)), 0)
    end
    local ok, result = pcall(chunk, requireModule)
    loading[name] = nil
    if not ok then error(result, 0) end
    if type(result) ~= "table" then error("Invalid module: " .. tostring(name), 0) end
    cache[name] = result
    return result
end
local reloadPath
local ok, result = xpcall(function()
    if type(writefile) == "function" and type(readfile) == "function" then
        local success = pcall(function()
            local lines = { "local sources = {}" }
            for _, name in ipairs({ "EterniumUI", "Library", "ThemeManager", "SaveManager", "Main", "Bootstrap" }) do
                lines[#lines + 1] = string.format("sources[%q] = %q", name, sources[name])
            end
            lines[#lines + 1] = 'local run, message = loadstring(sources.Bootstrap, "@Eternium/Bootstrap"); assert(run, message); return run(sources)'
            writefile("eternium.lua", table.concat(lines, "\n"))
            assert(type(readfile("eternium.lua")) == "string")
        end)
        if success then reloadPath = "eternium.lua" end
    end
    local chunk, message = loadstring(sources.Main, "@Eternium/Main")
    assert(type(chunk) == "function", message or "Could not compile the FTAP main module")
    return chunk(requireModule, reloadPath, registerCleanup)
end, function(message)
    if debug and debug.traceback then return debug.traceback(tostring(message), 2) end
    return tostring(message)
end)
env.EterniumStarting = false
if not ok then
    cleanup()
    error(result, 0)
end
return cleanup
