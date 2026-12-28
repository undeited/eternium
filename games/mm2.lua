local function ReadRepoRef()
    local value
    pcall(function() if type(getgenv) == "function" then value = getgenv().__ETERNIUM_REF end end)
    if value == nil then value = _G.__ETERNIUM_REF end
    return type(value) == "string" and value ~= "" and value or "refs/heads/main"
end
local ModuleBaseUrl = "https://raw.githubusercontent.com/undeited/eternium/" .. ReadRepoRef() .. "/"
local UIModulePath = "libraries/ui.lua"
local function CacheBust(Url)
    return Url .. "?cb=" .. tostring(math.floor(tick() * 1000))
end
local ModulePaths = {
    "games/mm2/core/runtime.lua",
    "games/mm2/esp/esp.lua",
    "games/mm2/effects/effects.lua",
    "games/mm2/world/world.lua",
    "games/mm2/farming/coins.lua",
    "games/mm2/movement/movement.lua",
    "games/mm2/layout/layout.lua",
    "games/mm2/trolling/trolling.lua",
    "games/mm2/misc/utilities.lua",
    "games/mm2/controls/controls.lua",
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
    local Errors = {}
    for Attempt = 1, 3 do
        local Url = CacheBust(ModuleBaseUrl .. Path)
        for _, MethodName in ipairs({ "HttpGet", "HttpGetAsync" }) do
            local Method
            pcall(function() Method = game[MethodName] end)
            if type(Method) == "function" then
                local FetchSuccess, Source = pcall(function() return Method(game, Url) end)
                if FetchSuccess and type(Source) == "string" and Source ~= "" then
                    if IsNotFoundResponse(Source) then
                        error("GitHub returned 404 for " .. Path .. ". Confirm the exact lowercase path exists on the main branch.", 0)
                    end
                    return Source
                end
                Errors[#Errors + 1] = MethodName .. " attempt " .. tostring(Attempt) .. ": " .. tostring(Source)
            end
        end
        if Attempt < 3 then task.wait(0.35 * Attempt) end
    end
    error("Eternium could not download " .. Path .. " after 3 attempts: " .. table.concat(Errors, " | "), 0)
end

if type(loadstring) ~= "function" then
    error("Eternium requires an executor that supports loadstring.", 0)
end

local UISource = DownloadSource(UIModulePath)
local UICompileSuccess, UIChunk, UICompileError = pcall(loadstring, UISource, "@Eternium/libraries/ui.lua")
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
if type(EterniumUI.CreateWindow) ~= "function" or type(EterniumUI.ListThemes) ~= "function" then
    error("Eternium's UI library is missing required public methods. Replace libraries/ui.lua on GitHub main.", 0)
end
local Internal = EterniumUI._Internal
if type(Internal) ~= "table" then
    error("Eternium's UI library is missing its internal helper table. Replace libraries/ui.lua on GitHub main.", 0)
end
for _, HelperName in ipairs({ "EterniumUI_Paint", "EterniumUI_AddStroke", "EterniumUI_AddRadius", "EterniumUI_RegTrans" }) do
    if type(Internal[HelperName]) ~= "function" then
        error("Eternium's UI library is missing internal helper " .. HelperName .. ". Replace libraries/ui.lua on GitHub main.", 0)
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
