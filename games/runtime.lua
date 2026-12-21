local function ReadRepoRef()
    local value
    pcall(function() if type(getgenv) == "function" then value = getgenv().__ETERNIUM_REF end end)
    if value == nil then value = _G.__ETERNIUM_REF end
    return type(value) == "string" and value ~= "" and value or "refs/heads/main"
end
local BASE_URL = "https://raw.githubusercontent.com/undeited/eternium/" .. ReadRepoRef() .. "/"
local Profiles = {
    [12645083079] = {
        Key = "gsr",
        Name = "Giant Simulator: REBORN",
        Modules = { "games/gsr/esp.lua", "games/gsr/combat.lua", "games/gsr/autofarm.lua", "games/universal/antifling.lua" },
    },
    [3623096087] = {
        Key = "ml",
        Name = "Muscle Legends",
        Modules = { "games/ml/esp.lua", "games/ml/combat.lua", "games/ml/autofarm.lua", "games/ml/gym.lua", "games/ml/boss.lua", "games/ml/misc.lua", "games/universal/antifling.lua" },
    },
    [107778070777162] = {
        Key = "sae",
        Name = "Steal An Egg",
        Modules = { "games/sae/esp.lua", "games/sae/autofarm.lua", "games/universal/antifling.lua" },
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
    local url = BASE_URL .. path .. ""
    local errors = {}
    for _, methodName in ipairs({ "HttpGet", "HttpGetAsync" }) do
        local method
        pcall(function() method = game[methodName] end)
        if type(method) == "function" then
            local ok, result = pcall(function() return method(game, url) end)
            if ok and type(result) == "string" and result ~= "" then
                if IsNotFound(result) then error("GitHub returned 404 for " .. path, 0) end
                return result
            end
            errors[#errors + 1] = tostring(result)
        end
    end
    error("Could not download " .. path .. ": " .. table.concat(errors, " | "), 0)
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
    Modules = { "games/universal/main.lua", "games/universal/antifling.lua" },
}

local EterniumUI = Execute("libraries/ui.lua")
if type(EterniumUI) ~= "table" or type(EterniumUI.CreateWindow) ~= "function" then
    error("EterniumUI library did not initialize correctly", 0)
end
Environment.EterniumUI = EterniumUI
local Bridge = Execute("libraries/bridge.lua")
local Lifecycle = Execute("libraries/lifecycle.lua")
local Utils = Execute("libraries/utils.lua")
local MathUtils = Execute("libraries/math.lua")

local Hub = {
    Toggles = {},
    WindUI = EterniumUI,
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
eternium = Hub
local storageKey = "__ETERNIUM_STATE_" .. profile.Key:gsub("[^%w]", "_")
local stored = Environment[storageKey]
if type(stored) ~= "table" then stored = _G[storageKey] end
local function mergeState(data)
    if type(data) ~= "table" then return end
    if type(data.toggles) == "table" then
        for key, value in pairs(data.toggles) do Hub.Toggles[key] = value end
    end
    if type(data.theme) == "string" then Hub.CurrentTheme = data.theme end
end
if type(isfile) == "function" and type(readfile) == "function" then
    local ok, data = pcall(function()
        if isfile(Hub.SettingsFile) then return game:GetService("HttpService"):JSONDecode(readfile(Hub.SettingsFile)) end
    end)
    if ok and type(data) == "table" then stored = data end
end
mergeState(stored)
local themes = EterniumUI:ListThemes()
local themeValid = false
for _, name in ipairs(themes) do if name == Hub.CurrentTheme then themeValid = true break end end
if not themeValid then Hub.CurrentTheme = EterniumUI:GetTheme() end

local saveVersion = 0
local function SaveNow()
    local data = { toggles = table.clone(Hub.Toggles), theme = Hub.CurrentTheme or EterniumUI:GetTheme() }
    Environment[storageKey] = data
    _G[storageKey] = data
    if type(writefile) == "function" then
        pcall(function()
            if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder("eternium")) then
                pcall(makefolder, "eternium")
            end
            writefile(Hub.SettingsFile, game:GetService("HttpService"):JSONEncode(data))
        end)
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
function Hub.RestoreStates() return true end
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
Lifecycle(Hub, EterniumUI)
_G.ETERNIUM_WINDOW_VISIBLE = true

local Window = EterniumUI:CreateWindow({
    Name = "Eternium",
    SubTitle = profile.Name,
    Size = UDim2.fromOffset(760, 560),
    SidebarWidth = 188,
    MinimizeKey = Enum.KeyCode.Z,
    SearchEnabled = false,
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
if Window.Frame then
    Hub.Track(Window.Frame:GetPropertyChangedSignal("Visible"):Connect(function()
        _G.ETERNIUM_WINDOW_VISIBLE = Window.Frame.Visible
    end))
end

EterniumUI:OnThemeChanged(function(name)
    Hub.CurrentTheme = name
    Hub.SaveSettings()
end)
local settings = Window:AddTab({ Title = "Settings", Icon = "settings" })
Window:BuildAppearanceSection(settings)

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
Hub.SaveSettings(true)
if failed > 0 then
    pcall(function()
        EterniumUI:Notify({ Title = profile.Name, Content = tostring(loaded) .. " modules loaded; " .. tostring(failed) .. " failed. Check notifications for details.", Duration = 7, Style = "Warning" })
    end)
else
    pcall(function()
        EterniumUI:Notify({ Title = "Eternium", Content = profile.Name .. " loaded successfully.", Duration = 3, Style = "Success" })
    end)
end
return function()
    Hub.Close("loader")
end
