local function ReadRepoRef()
    local value
    pcall(function() if type(getgenv) == "function" then value = getgenv().__ETERNIUM_REF end end)
    if value == nil then value = _G.__ETERNIUM_REF end
    return type(value) == "string" and value ~= "" and value or "refs/heads/main"
end
local ModuleBaseUrl = "https://raw.githubusercontent.com/undeited/eternium/" .. ReadRepoRef() .. "/"
local function CacheBust(Url)
    return Url .. "?cb=" .. tostring(math.floor(tick() * 1000))
end

local ModulePaths = {
    { Name = "EterniumUI", Path = "libraries/ui.lua" },
    { Name = "Library", Path = "games/ftap/adapter.lua" },
    { Name = "ThemeManager", Path = "games/ftap/theme.lua" },
    { Name = "SaveManager", Path = "games/ftap/saves.lua" },
    { Name = "Bootstrap", Path = "games/ftap/bootstrap.lua" },
}

local MainPartPaths = {
    "games/ftap/scripts/core.lua",
    "games/ftap/scripts/movement.lua",
    "games/ftap/scripts/physics.lua",
    "games/ftap/scripts/blobman.lua",
    "games/ftap/scripts/gameplay.lua",
    "games/ftap/scripts/combat.lua",
    "games/ftap/scripts/visuals.lua",
}

local ModuleSources = {}

local function IsNotFoundResponse(Source)
    if type(Source) ~= "string" then
        return false
    end
    local FirstLine = (Source:match("^[^\r\n]*") or Source):lower():gsub("^%s+", "")
    return FirstLine:find("404: not found", 1, true) ~= nil
        or FirstLine == "not found"
        or FirstLine:match('^%{"message"%s*:%s*"not found"') ~= nil
end

local function DownloadSource(Path, Name)
    local Url = CacheBust(ModuleBaseUrl .. Path)
    local FetchSuccess, Source = pcall(function()
        return game:HttpGet(Url)
    end)
    if not FetchSuccess then
        error("Could not download FTAP file " .. Name .. " (" .. Path .. "): " .. tostring(Source), 0)
    end
    if type(Source) ~= "string" or Source == "" then
        error("FTAP file is empty: " .. Path, 0)
    end
    if IsNotFoundResponse(Source) then
        error("GitHub returned 404 for FTAP file " .. Path .. ". Confirm that this exact lowercase path exists on the main branch.", 0)
    end
    return Source
end

for _, Module in ipairs(ModulePaths) do
    ModuleSources[Module.Name] = DownloadSource(Module.Path, Module.Name)
end

local MainParts = {}
for Index, ModulePath in ipairs(MainPartPaths) do
    MainParts[Index] = DownloadSource(ModulePath, "part " .. tostring(Index))
end
ModuleSources.Main = table.concat(MainParts, "\n")

local CompileSuccess, ExecuteBootstrap, CompileError = pcall(loadstring, ModuleSources.Bootstrap, "@Eternium/FTAP/Bootstrap")
if not CompileSuccess then
    error("Could not compile the FTAP bootstrap: " .. tostring(ExecuteBootstrap), 0)
end
if type(ExecuteBootstrap) ~= "function" then
    error("Could not compile the FTAP bootstrap: " .. tostring(CompileError), 0)
end

local ExecuteSuccess, ExecutionResult, ExecutionError = pcall(ExecuteBootstrap, ModuleSources)
if not ExecuteSuccess then
    error("Could not start FTAP: " .. tostring(ExecutionResult), 0)
end
if ExecutionResult == nil and ExecutionError ~= nil then
    error("FTAP could not initialize: " .. tostring(ExecutionError), 0)
end

return ExecutionResult
