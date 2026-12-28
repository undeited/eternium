local function ReadRepoRef()
    local value
    pcall(function() if type(getgenv) == "function" then value = getgenv().__ETERNIUM_REF end end)
    if value == nil then value = _G.__ETERNIUM_REF end
    return type(value) == "string" and value ~= "" and value or "refs/heads/main"
end
local BASE_URL = "https://raw.githubusercontent.com/undeited/eternium/" .. ReadRepoRef() .. "/"
local function CacheBust(Url)
    return Url .. "?cb=" .. tostring(math.floor(tick() * 1000))
end
local Profiles = {
    [12645083079] = {
        Key = "gsr",
        Name = "Giant Simulator: REBORN",
        Modules = { "games/gsr/players.lua", "games/gsr/combat.lua", "games/gsr/resources.lua", "games/universal/fling.lua" },
    },
    [3623096087] = {
        Key = "ml",
        Name = "Muscle Legends",
        Modules = { "games/ml/players.lua", "games/ml/combat.lua", "games/ml/strength.lua", "games/ml/gym.lua", "games/ml/bosses.lua", "games/ml/automation.lua", "games/universal/fling.lua" },
    },
    [107778070777162] = {
        Key = "sae",
        Name = "Steal An Egg",
        Modules = { "games/sae/eggesp.lua", "games/sae/eggfarm.lua", "games/universal/fling.lua" },
    },
}

local function GetEnvironment()
    if type(getgenv) == "function" then
        local ok, value = pcall(getgenv)
        if ok and type(value) == "table" then return value end
    end
    if type(shared) == "table" then return shared end
    return _G
end
local Environment = GetEnvironment()
local function IsNotFound(source)
    if type(source) ~= "string" then return false end
    local first = (source:match("^[^\r\n]*") or source):lower():gsub("^%s+", "")
    return first:find("404: not found", 1, true) ~= nil or first == "not found"
        or first:match('^%{"message"%s*:%s*"not found"') ~= nil
end
local function Download(path)
    local errors = {}
    for attempt = 1, 3 do
        local url = CacheBust(BASE_URL .. path)
        for _, methodName in ipairs({ "HttpGet", "HttpGetAsync" }) do
            local method
            pcall(function() method = game[methodName] end)
            if type(method) == "function" then
                local ok, result = pcall(function() return method(game, url) end)
                if ok and type(result) == "string" and result ~= "" then
                    if IsNotFound(result) then error("GitHub returned 404 for " .. path, 0) end
                    return result
                end
                errors[#errors + 1] = methodName .. " attempt " .. tostring(attempt) .. ": " .. tostring(result)
            end
        end
        if attempt < 3 then task.wait(0.35 * attempt) end
    end
    error("Could not download " .. path .. " after 3 attempts: " .. table.concat(errors, " | "), 0)
end
local function Execute(path)
    local source = Download(path)
    local chunk, compileError = loadstring(source, "@Eternium/" .. path)
    if type(chunk) ~= "function" then error("Could not compile " .. path .. ": " .. tostring(compileError), 0) end
    local ok, result = pcall(chunk)
    if not ok then error("Could not initialize " .. path .. ": " .. tostring(result), 0) end
    return result
end

local profile = Profiles[game.PlaceId] or {
    Key = "universal",
    Name = "Universal",
    Modules = { "games/universal/features.lua", "games/universal/avatar.lua", "games/universal/fling.lua" },
}

local EterniumUI = Execute("libraries/ui.lua")
if type(EterniumUI) ~= "table" or type(EterniumUI.CreateWindow) ~= "function" then
    error("EterniumUI library did not initialize correctly", 0)
end
Environment.EterniumUI = EterniumUI
local Bridge = Execute("libraries/bridge.lua")
local Lifecycle = Execute("libraries/lifecycle.lua")
local Utils = Execute("libraries/executor.lua")
local MathUtils = Execute("libraries/math.lua")

local function ReadExecutorPath(source, path)
    local current = source
    for segment in string.gmatch(tostring(path), "[^%.]+") do
        if current == nil then return nil end
        local ok, value = pcall(function() return current[segment] end)
        if not ok then return nil end
        current = value
    end
    return current
end

local function GetExecutorValue(name)
    local value = ReadExecutorPath(Environment, name)
    if value == nil then value = ReadExecutorPath(_G, name) end
    if value == nil and type(getfenv) == "function" then
        local ok, env = pcall(getfenv, 0)
        if ok and type(env) == "table" then value = ReadExecutorPath(env, name) end
    end
    return value
end

local function GetExecutorFunction(name)
    local value = GetExecutorValue(name)
    return type(value) == "function" and value or nil
end

local function CheckExecutorFunctions(required)
    local missing = {}
    for _, requirement in ipairs(required or {}) do
        if type(requirement) == "table" then
            local found = false
            for _, alternative in ipairs(requirement) do
                if GetExecutorFunction(alternative) then
                    found = true
                    break
                end
            end
            if not found then missing[#missing + 1] = table.concat(requirement, " / ") end
        elseif not GetExecutorFunction(requirement) then
            missing[#missing + 1] = tostring(requirement)
        end
    end
    return #missing == 0, missing
end

local ExecutorFeatures = {}
local Hub = {
    Toggles = {},
    WindUI = EterniumUI,
    GetExecutorValue = GetExecutorValue,
    GetExecutorFunction = GetExecutorFunction,
    CheckExecutorFunctions = CheckExecutorFunctions,
    ExecutorFeatures = ExecutorFeatures,
    Utils = Utils,
    MathUtils = MathUtils,
    BASE_URL = BASE_URL,
    SettingsFile = "eternium/state_" .. profile.Key .. ".json",
    ToggleKey = "Z",
    Config = {
        colors = {
            innocent = Color3.fromRGB(0, 255, 0),
            murderer = Color3.fromRGB(255, 0, 0),
            sheriff = Color3.fromRGB(0, 100, 255),
        },
        cooldowns = { autoShoot = 0.3, autoKillAll = 1, autoFling = 2 },
        themes = EterniumUI:ListThemes(),
        toggleKey = "Z",
    },
}
function Hub.RegisterExecutorFeature(name, required, description, optional)
    local supported, missing = CheckExecutorFunctions(required)
    local optionalMissing = {}
    for _, api in ipairs(optional or {}) do
        if not GetExecutorFunction(api) then optionalMissing[#optionalMissing + 1] = api end
    end
    local feature = {
        Name = tostring(name),
        Supported = supported,
        Missing = missing,
        OptionalMissing = optionalMissing,
        Description = description or "",
    }
    ExecutorFeatures[feature.Name] = feature
    return supported, feature
end

function Hub.GetExecutorFeature(name)
    return ExecutorFeatures[name]
end

function Hub.GetExecutorSupportReport()
    local names = {}
    for name in pairs(ExecutorFeatures) do names[#names + 1] = name end
    table.sort(names)
    local lines = {}
    for _, name in ipairs(names) do
        local feature = ExecutorFeatures[name]
        local status = feature.Supported and "Available" or ("Unavailable: " .. table.concat(feature.Missing, ", "))
        if #feature.OptionalMissing > 0 then
            status = status .. " | Optional missing: " .. table.concat(feature.OptionalMissing, ", ")
        end
        lines[#lines + 1] = feature.Name .. ": " .. status
        if feature.Description ~= "" then lines[#lines] = lines[#lines] .. " (" .. feature.Description .. ")" end
    end
    if #lines == 0 then return "No executor-specific feature requirements were registered." end
    return table.concat(lines, "\n")
end

eternium = Hub
local adonisBypassModule = nil
Hub.SetAdonisBypass = function(state)
    if state then
        if adonisBypassModule == nil then
            local ok, result = pcall(Execute, "games/universal/adonis.lua")
            if not ok then return false, tostring(result) end
            adonisBypassModule = result
        end
        if type(adonisBypassModule) ~= "table" or adonisBypassModule.Supported == false then
            return false, "This executor does not support the Adonis bypass."
        end
        adonisBypassModule.Start()
        return true
    elseif adonisBypassModule ~= nil and type(adonisBypassModule) == "table" then
        adonisBypassModule.Stop()
    end
    return true
end
local storageKey = "__ETERNIUM_STATE_" .. profile.Key:gsub("[^%w]", "_")
local stored = Environment[storageKey]
if type(stored) ~= "table" then stored = _G[storageKey] end
local settingsLoadError
local function mergeState(data)
    if type(data) ~= "table" then return end
    if type(data.toggles) == "table" then
        for key, value in pairs(data.toggles) do Hub.Toggles[key] = value end
    end
    if type(data.theme) == "string" then Hub.CurrentTheme = data.theme end
end
local canReadSettings, readSettingsFeature = Hub.RegisterExecutorFeature(
    "Settings Loading",
    { "isfile", "readfile" },
    "Persistent settings can be read from disk."
)
local canWriteSettings, writeSettingsFeature = Hub.RegisterExecutorFeature(
    "Settings Saving",
    { "writefile", "makefolder" },
    "Persistent settings can be written to the Eternium folder.",
    { "isfolder" }
)
local missingReadSettings = readSettingsFeature.Missing
local missingWriteSettings = writeSettingsFeature.Missing
Hub.Capabilities = {
    SettingsRead = canReadSettings,
    SettingsWrite = canWriteSettings,
}

if canReadSettings then
    local isfileFunction = Hub.GetExecutorFunction("isfile")
    local readfileFunction = Hub.GetExecutorFunction("readfile")
    local ok, data = pcall(function()
        if isfileFunction(Hub.SettingsFile) then
            local content = readfileFunction(Hub.SettingsFile)
            if type(content) ~= "string" or content == "" then error("Settings file is empty or unreadable.", 0) end
            return game:GetService("HttpService"):JSONDecode(content)
        end
    end)
    if ok and type(data) == "table" then
        stored = data
    elseif not ok then
        settingsLoadError = tostring(data)
    end
end
mergeState(stored)
local themes = EterniumUI:ListThemes()
local themeValid = false
for _, name in ipairs(themes) do if name == Hub.CurrentTheme then themeValid = true break end end
if not themeValid then Hub.CurrentTheme = EterniumUI:GetTheme() end

local saveVersion = 0
local settingsWriteWarningShown = false
local function SaveNow()
    local data = { toggles = table.clone(Hub.Toggles), theme = Hub.CurrentTheme or EterniumUI:GetTheme() }
    Environment[storageKey] = data
    _G[storageKey] = data
    if not canWriteSettings then return true end
    local writefileFunction = Hub.GetExecutorFunction("writefile")
    local makefolderFunction = Hub.GetExecutorFunction("makefolder")
    local isfolderFunction = Hub.GetExecutorFunction("isfolder")
    local ok, err = pcall(function()
        local folderExists = false
        if isfolderFunction then
            local checkOk, checkResult = pcall(isfolderFunction, "eternium")
            folderExists = checkOk and checkResult == true
        end
        if not folderExists and makefolderFunction then pcall(makefolderFunction, "eternium") end
        local encoded = game:GetService("HttpService"):JSONEncode(data)
        local writeResult = writefileFunction(Hub.SettingsFile, encoded)
        if writeResult == false then error("writefile returned false", 0) end
    end)
    if not ok then
        Hub.Capabilities.SettingsWrite = false
        writeSettingsFeature.Supported = false
        writeSettingsFeature.Missing = { "writefile (runtime write failed)" }
        if not settingsWriteWarningShown and EterniumUI and type(EterniumUI.Notify) == "function" then
            settingsWriteWarningShown = true
            pcall(function()
                EterniumUI:Notify({
                    Title = "Settings could not be saved",
                    Content = "The executor's file APIs are present but the settings file could not be written. Settings will remain available for this session. " .. tostring(err),
                    Duration = 7,
                    Style = "Warning",
                })
            end)
        end
        return false, tostring(err)
    end
    return true
end
function Hub.SaveSettings(flush)
    saveVersion = saveVersion + 1
    local version = saveVersion
    if flush == true then return SaveNow() end
    if task and type(task.delay) == "function" then
        task.delay(0.2, function() if version == saveVersion and not Hub.Closed then SaveNow() end end)
    else
        SaveNow()
    end
    return true
end
function Hub.LoadSettings()
    mergeState(Environment[storageKey] or _G[storageKey])
    return Hub.Toggles
end
function Hub.RestoreStates()
    if type(Hub.Toggles) ~= "table" then Hub.Toggles = {} end
    return Hub.Toggles
end
function Hub.ApplyTheme(name)
    for _, available in ipairs(EterniumUI:ListThemes()) do
        if available == name then
            Hub.CurrentTheme = name
            EterniumUI:SetTheme(name)
            Hub.SaveSettings()
            return true
        end
    end
    return false
end
Hub.LoadSettings()
function Hub.GetUniversalSetting(name, default)
    if type(name) ~= "string" or name == "" then return default end
    local value = Hub.Toggles["universal_" .. name]
    if value == nil then return default end
    return value
end
function Hub.SetUniversalSetting(name, value, flush)
    if type(name) ~= "string" or name == "" then return false end
    local valueType = type(value)
    if valueType ~= "boolean" and valueType ~= "number" and valueType ~= "string" then return false end
    if valueType == "number" and (value ~= value or value == math.huge or value == -math.huge) then return false end
    Hub.Toggles["universal_" .. name] = value
    if type(Hub.SaveSettings) == "function" then Hub.SaveSettings(flush == true) end
    return true
end
Lifecycle(Hub, EterniumUI)
_G.ETERNIUM_WINDOW_VISIBLE = true

local Window = EterniumUI:CreateWindow({
    Name = "Eternium",
    SubTitle = profile.Name,
    Size = UDim2.fromOffset(760, 560),
    SidebarWidth = 188,
    MinimizeKey = Enum.KeyCode.Z,
    SearchEnabled = true,
    TwoColumns = true,
    Layout = { TwoColumns = true, PagePadding = 16, ColumnGap = 14, MinColumnWidth = 236 },
    Theme = Hub.CurrentTheme,
    LoadLogo = true,
    AutoLoad = true,
})
if not Window then error("EterniumUI could not create the " .. profile.Name .. " window", 0) end
Bridge(EterniumUI, Window, Hub, profile.Key)
Hub.Window = Window
Hub.HookWindow(Window)
EterniumUI._EterniumShutdown = function()
    Hub.Close("window")
end
if Window.Frame then
    Hub.Track(Window.Frame:GetPropertyChangedSignal("Visible"):Connect(function()
        _G.ETERNIUM_WINDOW_VISIBLE = Window.Frame.Visible
    end))
end

EterniumUI:OnThemeChanged(function(name)
    Hub.CurrentTheme = name
    Hub.SaveSettings()
end)
local loaded, failed = 0, 0
for _, path in ipairs(profile.Modules) do
    local ok, result = pcall(Execute, path)
    if ok then
        loaded = loaded + 1
    else
        failed = failed + 1
        pcall(function()
            EterniumUI:Notify({ Title = "Module failed", Content = path .. ": " .. tostring(result), Duration = 7, Style = "Error" })
        end)
    end
    if task and type(task.wait) == "function" then task.wait(0.04) end
end
local settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
if settings and type(settings.AddSection) == "function" and type(settings.AddParagraph) == "function" then
    settings:AddSection({ Title = "Executor Support" })
    settings:AddParagraph({ Title = "Feature Compatibility", Content = Hub.GetExecutorSupportReport() })
end
Window:BuildAppearanceSection(settings)
Environment.__ETERNIUM_PROFILE_LOAD = {
    Key = profile.Key,
    Name = profile.Name,
    Loaded = loaded,
    Failed = failed,
    Total = #profile.Modules,
}
Hub.SaveSettings(true)
if settingsLoadError then
    EterniumUI:Notify({
        Title = "Settings could not be restored",
        Content = "The saved configuration could not be read. Default settings will be used. " .. settingsLoadError,
        Duration = 7,
        Style = "Warning",
    })
end
if not canReadSettings or not canWriteSettings then
    local missing = {}
    for _, name in ipairs(missingReadSettings) do missing[#missing + 1] = name end
    for _, name in ipairs(missingWriteSettings) do missing[#missing + 1] = name end
    EterniumUI:Notify({
        Title = "Persistent settings limited",
        Content = "Missing executor APIs: " .. table.concat(missing, ", ") .. ". Settings may only be kept for this session.",
        Duration = 7,
        Style = "Warning",
    })
end
return function()
    Hub.Close("loader")
end
