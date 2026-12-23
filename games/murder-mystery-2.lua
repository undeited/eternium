local function ReadRepoRef()
    local value
    pcall(function() if type(getgenv) == "function" then value = getgenv().__ETERNIUM_REF end end)
    if value == nil then value = _G.__ETERNIUM_REF end
    return type(value) == "string" and value ~= "" and value or "refs/heads/main"
end
local ModuleBaseUrl = "https://raw.githubusercontent.com/undeited/eternium/" .. ReadRepoRef() .. "/"
local UIModulePath = "libraries/user-interface.lua"
local function CacheBust(Url)
    return Url .. "?cb=" .. tostring(math.floor(tick() * 1000))
end
local ModulePaths = {
    "games/mm2/core/runtime-and-role-state.lua",
    "games/mm2/esp/player-and-item-esp.lua",
    "games/mm2/effects/character-effects-and-accessories.lua",
    "games/mm2/world/world-visuals-and-physics.lua",
    "games/mm2/farming/coin-auto-farm.lua",
    "games/mm2/movement/movement-and-map-teleports.lua",
    "games/mm2/layout/interface-and-tab-layout.lua",
    "games/mm2/trolling/player-trolling-and-fling.lua",
    "games/mm2/misc/player-utilities-and-protection.lua",
    "games/mm2/controls/player-and-combat-controls.lua",
}

local function IsNotFoundResponse(Source)
    if type(Source) ~= "string" then
        return false
    end
    local FirstLine = (Source:match("^[^\r\n]*") or Source):lower():gsub("^%s+", "")
    return FirstLine:find("404: not found", 1, true) ~= nil
        or FirstLine == "not found"
        or FirstLine:match('^%{"message"%s*:%s*"not found"') ~= nil
end

local function DownloadSource(Path)
    local Url = CacheBust(ModuleBaseUrl .. Path)
    local Errors = {}
    for _, MethodName in ipairs({ "HttpGet", "HttpGetAsync" }) do
        local Method
        pcall(function()
            Method = game[MethodName]
        end)
        if type(Method) == "function" then
            local FetchSuccess, Source = pcall(function()
                return Method(game, Url)
            end)
            if FetchSuccess and type(Source) == "string" and Source ~= "" then
                if IsNotFoundResponse(Source) then
                    error("GitHub returned 404 for " .. Path .. ". Confirm the exact lowercase path exists on the main branch.", 0)
                end
                return Source
            end
            Errors[#Errors + 1] = tostring(Source)
        end
    end
    error("Eternium could not download " .. Path .. ": " .. table.concat(Errors, " | "), 0)
end

if type(loadstring) ~= "function" then
    error("Eternium requires an executor that supports loadstring.", 0)
end

local UISource = DownloadSource(UIModulePath)
local UICompileSuccess, UIChunk, UICompileError = pcall(loadstring, UISource, "@Eternium/libraries/user-interface.lua")
if not UICompileSuccess then
    error("Eternium could not compile its UI library: " .. tostring(UIChunk), 0)
end
if type(UIChunk) ~= "function" then
    error("Eternium could not compile its UI library: " .. tostring(UICompileError), 0)
end

local function UIErrorHandler(Message)
    if debug and type(debug.traceback) == "function" then
        return debug.traceback(tostring(Message), 2)
    end
    return tostring(Message)
end

local UIExecuteSuccess, EterniumUI = xpcall(UIChunk, UIErrorHandler)
if not UIExecuteSuccess then
    error("Eternium could not initialize its UI library: " .. tostring(EterniumUI), 0)
end
if type(EterniumUI) ~= "table" then
    error("Eternium's UI library did not return a table.", 0)
end
EterniumUI.Notify = function() end

if type(EterniumUI.CreateWindow) ~= "function" or type(EterniumUI.ListThemes) ~= "function" then
    error("Eternium's UI library is missing required public methods. Replace libraries/user-interface.lua on GitHub main.", 0)
end
local Internal = EterniumUI._Internal
if type(Internal) ~= "table" then
    error("Eternium's UI library is missing its internal helper table. Replace libraries/user-interface.lua on GitHub main.", 0)
end
for _, HelperName in ipairs({ "EterniumUI_Paint", "EterniumUI_AddStroke", "EterniumUI_AddRadius", "EterniumUI_RegTrans" }) do
    if type(Internal[HelperName]) ~= "function" then
        error("Eternium's UI library is missing internal helper " .. HelperName .. ". Replace libraries/user-interface.lua on GitHub main.", 0)
    end
end

local ModuleSources = {}
for _, ModulePath in ipairs(ModulePaths) do
    ModuleSources[#ModuleSources + 1] = "\n" .. DownloadSource(ModulePath)
end

local CombinedSource = "local EterniumUI = ...\n" .. table.concat(ModuleSources, "\n")
local CompileSuccess, ExecuteModules, CompileError = pcall(loadstring, CombinedSource, "@Eternium/MM2")
if not CompileSuccess then
    error("Eternium could not compile its MM2 modules: " .. tostring(ExecuteModules), 0)
end
if type(ExecuteModules) ~= "function" then
    error("Eternium could not compile its MM2 modules: " .. tostring(CompileError), 0)
end

return ExecuteModules(EterniumUI)
