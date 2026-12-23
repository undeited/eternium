local sources = ...
local env = getgenv and getgenv() or _G
if env.EterniumRunning or env.EterniumStarting then
    return
end
assert(type(loadstring) == "function", "This executor does not support loadstring")
assert(type(getgenv) == "function", "This executor does not support getgenv")
env.EterniumStarting = true
local cleanup
local function registerCleanup(fn) cleanup = fn end
local cache = {}
local loading = {}
local function requireModule(name)
    if cache[name] then return cache[name] end
    assert(not loading[name], "Circular module dependency: " .. tostring(name))
    assert(type(sources[name]) == "string", "Missing module: " .. tostring(name))
    loading[name] = true
    local chunk, message = loadstring(sources[name], "@Eternium/" .. name)
    assert(chunk, message)
    local ok, result = pcall(chunk, requireModule)
    loading[name] = nil
    assert(ok, result)
    assert(type(result) == "table", "Invalid module: " .. name)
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
    assert(chunk, message)
    return chunk(requireModule, reloadPath, registerCleanup)
end, function(message)
    if debug and debug.traceback then return debug.traceback(tostring(message), 2) end
    return tostring(message)
end)
env.EterniumStarting = false
if not ok then
    if cleanup then pcall(cleanup) end
    env.EterniumRunning = false

    return nil, result
end
return result
