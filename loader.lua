local GameScripts = {
    [142823291] = {
        Name = "Murder Mystery 2",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/murder-mystery-2.lua",
    },
    [6961824067] = {
        Name = "Fling Things and People",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/fling-things-and-people.lua",
    },
    [12645083079] = {
        Name = "Giant Simulator: REBORN",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/game-profile-router.lua",
    },
    [3623096087] = {
        Name = "Muscle Legends",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/game-profile-router.lua",
    },
    [107778070777162] = {
        Name = "Steal an Egg",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/game-profile-router.lua",
    },
}

local function ShowEterniumError(Message)
    local Players = game:GetService("Players")
    local CoreGui = game:GetService("CoreGui")
    local Player = Players.LocalPlayer
    local Parent = CoreGui
    pcall(function()
        if Player then Parent = Player:WaitForChild("PlayerGui", 3) or CoreGui end
    end)
    local Existing = Parent:FindFirstChild("EterniumErrorUI")
    if Existing then Existing:Destroy() end

    local Gui = Instance.new("ScreenGui")
    Gui.Name = "EterniumErrorUI"
    Gui.ResetOnSpawn = false
    Gui.IgnoreGuiInset = true
    Gui.DisplayOrder = 100000
    Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Gui.Parent = Parent

    local Overlay = Instance.new("Frame")
    Overlay.Name = "Overlay"
    Overlay.Size = UDim2.fromScale(1, 1)
    Overlay.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
    Overlay.BackgroundTransparency = 0.3
    Overlay.BorderSizePixel = 0
    Overlay.Parent = Gui

    local Panel = Instance.new("Frame")
    Panel.Name = "ErrorPanel"
    Panel.AnchorPoint = Vector2.new(0.5, 0.5)
    Panel.Position = UDim2.fromScale(0.5, 0.5)
    Panel.Size = UDim2.new(0.88, 0, 0, 220)
    Panel.BackgroundColor3 = Color3.fromRGB(22, 25, 34)
    Panel.BorderSizePixel = 0
    Panel.Parent = Overlay
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Panel
    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(220, 75, 82)
    Stroke.Thickness = 1.5
    Stroke.Parent = Panel

    local Header = Instance.new("TextLabel")
    Header.BackgroundTransparency = 1
    Header.Position = UDim2.new(0, 18, 0, 14)
    Header.Size = UDim2.new(1, -36, 0, 30)
    Header.Font = Enum.Font.GothamBold
    Header.Text = "Eternium encountered an error"
    Header.TextColor3 = Color3.fromRGB(255, 255, 255)
    Header.TextSize = 18
    Header.TextXAlignment = Enum.TextXAlignment.Left
    Header.Parent = Panel

    local Body = Instance.new("TextLabel")
    Body.Name = "ErrorMessage"
    Body.BackgroundTransparency = 1
    Body.Position = UDim2.new(0, 18, 0, 52)
    Body.Size = UDim2.new(1, -36, 1, -112)
    Body.Font = Enum.Font.Gotham
    Body.Text = tostring(Message):sub(1, 3000)
    Body.TextColor3 = Color3.fromRGB(205, 211, 224)
    Body.TextSize = 13
    Body.TextWrapped = true
    Body.TextXAlignment = Enum.TextXAlignment.Left
    Body.TextYAlignment = Enum.TextYAlignment.Top
    Body.Parent = Panel

    local Close = Instance.new("TextButton")
    Close.Name = "Close"
    Close.AnchorPoint = Vector2.new(1, 1)
    Close.Position = UDim2.new(1, -16, 1, -14)
    Close.Size = UDim2.new(0, 92, 0, 32)
    Close.BackgroundColor3 = Color3.fromRGB(178, 55, 64)
    Close.BorderSizePixel = 0
    Close.Font = Enum.Font.GothamSemibold
    Close.Text = "Dismiss"
    Close.TextColor3 = Color3.new(1, 1, 1)
    Close.TextSize = 13
    Close.Parent = Panel
    local ButtonCorner = Instance.new("UICorner")
    ButtonCorner.CornerRadius = UDim.new(0, 7)
    ButtonCorner.Parent = Close
    Close.Activated:Connect(function() Gui:Destroy() end)
end

local function Report(Message)
    local Text = "[Eternium] " .. tostring(Message)
    pcall(ShowEterniumError, Text)
end

if type(loadstring) ~= "function" then
    Report("This executor does not support loadstring, which Eternium needs to load its modules.")
    return
end

local HttpGetAvailable = false
pcall(function()
    HttpGetAvailable = type(game.HttpGet) == "function"
end)
if not HttpGetAvailable then
    Report("This executor does not provide game:HttpGet, which Eternium needs to download its modules.")
    return
end

local ExecutionEnvironment
pcall(function()
    if type(getgenv) == "function" then ExecutionEnvironment = getgenv() end
end)
if type(ExecutionEnvironment) ~= "table" then ExecutionEnvironment = type(shared) == "table" and shared or _G end
ExecutionEnvironment.__ETERNIUM_SHOW_ERROR = ShowEterniumError
local RepoRef = "refs/heads/main"
ExecutionEnvironment.__ETERNIUM_REF = RepoRef
local VersionOk, VersionText = pcall(function()
    return game:HttpGet("https://raw.githubusercontent.com/undeited/eternium/" .. RepoRef .. "/version.txt?cb=" .. tostring(math.floor(tick() * 1000)))
end)
local EterniumVersion = (VersionOk and type(VersionText) == "string" and VersionText:match("^%s*(%d+%.%d+%.%d+)%s*$")) or "unknown"
ExecutionEnvironment.__ETERNIUM_VERSION = EterniumVersion

local function IsNotFoundResponse(Source)
    if type(Source) ~= "string" then
        return false
    end
    local FirstLine = (Source:match("^[^\r\n]*") or Source):lower():gsub("^%s+", "")
    return FirstLine:find("404: not found", 1, true) ~= nil
        or FirstLine == "not found"
        or FirstLine:match('^%{"message"%s*:%s*"not found"') ~= nil
end

local CurrentPlaceId = game.PlaceId
local SelectedGame = GameScripts[CurrentPlaceId] or {
    Name = "Universal",
    Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/game-profile-router.lua",
}

local function GetExecutionEnvironment()
    if type(getgenv) == "function" then
        local Success, Environment = pcall(getgenv)
        if Success and type(Environment) == "table" then
            return Environment
        end
    end
    if type(shared) == "table" then
        return shared
    end
    return _G
end

ExecutionEnvironment = GetExecutionEnvironment()
ExecutionEnvironment.__ETERNIUM_VERSION = EterniumVersion
local StateKey = "__EterniumLoaderState"
local ExistingState = ExecutionEnvironment[StateKey]

local function ClearState(State)
    State.Active = false
    State.Cleaned = true
    if ExecutionEnvironment[StateKey] == State then
        ExecutionEnvironment[StateKey] = nil
    end
end

local function ShutdownUI(UI)
    if type(UI) ~= "table" then
        return
    end
    if type(UI._EterniumShutdown) == "function" then
        pcall(UI._EterniumShutdown)
    elseif type(UI.Unload) == "function" then
        pcall(UI.Unload, UI)
    end
    if type(UI.Destroy) == "function" then
        pcall(UI.Destroy, UI)
    end
end

if type(ExistingState) == "table" and ExistingState.Active then
    Report("Eternium is already running. Close the Eternium window before running the loader again.")
    return
end

local State = {
    Active = true,
    ExecuteFinished = false,
    StopRequested = false,
    Cleaning = false,
    Cleaned = false,
    UI = nil,
    CleanupCallbacks = {},
}
ExecutionEnvironment[StateKey] = State

function State:RegisterCleanup(Callback)
    if type(Callback) ~= "function" or self.Cleaned then
        return false
    end
    table.insert(self.CleanupCallbacks, Callback)
    return true
end

function State.Cleanup()
    if State.Cleaning or State.Cleaned then
        return
    end
    State.Cleaning = true
    State.Active = false
    local Callbacks = State.CleanupCallbacks
    State.CleanupCallbacks = {}
    for Index = #Callbacks, 1, -1 do
        local Callback = Callbacks[Index]
        if type(Callback) == "function" then
            pcall(Callback)
        end
    end
    ShutdownUI(State.UI)
    State.Cleaning = false
    ClearState(State)
end

local function AbortLoad(Message)
    State.ExecuteFinished = true
    if Message then
        Report(Message)
    end
    State.Cleanup()
end

local AssetBase = "https://raw.githubusercontent.com/undeited/eternium/" .. RepoRef .. "/"
local AssetFiles = {
    { Url = AssetBase .. "games/ftap/assets/spinner.png", Path = "Eternium/Assets/ftap/assets/spinner.png" },
    { Url = AssetBase .. "games/ftap/assets/checkerboard.png", Path = "Eternium/Assets/ftap/assets/checkerboard.png" },
    { Url = AssetBase .. "games/ftap/assets/checkmark.png", Path = "Eternium/Assets/ftap/assets/checkmark.png" },
    { Url = AssetBase .. "games/ftap/assets/saturation.png", Path = "Eternium/Assets/ftap/assets/saturation.png" },
    { Url = AssetBase .. "games/ftap/sprites/extended.png", Path = "Eternium/Assets/ftap/sprites/extended.png" },
    { Url = AssetBase .. "games/ftap/sprites/primary.png", Path = "Eternium/Assets/ftap/sprites/primary.png" },
    { Url = "https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/d64d9e669ba2b9aad9491dbbf6a8443b3ffd173d/source.lua", Path = "Eternium/Assets/lucide.lua" },
}

local function EnsureAssetFolder(Path)
    local Current = ""
    for Part in string.gmatch(Path, "([^/]+)/") do
        Current = Current == "" and Part or (Current .. "/" .. Part)
        if not isfolder(Current) then pcall(makefolder, Current) end
    end
end

local function SyncAssets()
    if type(writefile) ~= "function" or type(makefolder) ~= "function" or type(isfolder) ~= "function" then
        return
    end
    for _, Asset in ipairs(AssetFiles) do
        EnsureAssetFolder(Asset.Path)
        local Ok, Data = pcall(function()
            return game:HttpGet(Asset.Url .. "?cb=" .. tostring(math.floor(tick() * 1000)))
        end)
        if Ok and type(Data) == "string" and Data ~= "" and not IsNotFoundResponse(Data) then
            pcall(writefile, Asset.Path, Data)
        end
    end
end
task.spawn(SyncAssets)

local ScriptUrl = (SelectedGame.Url:gsub("refs/heads/main", RepoRef))
local FetchSuccess, ScriptSource = pcall(function()
    return game:HttpGet(ScriptUrl .. "?cb=" .. tostring(math.floor(tick() * 1000)))
end)
if not FetchSuccess then
    AbortLoad("Could not download " .. SelectedGame.Name .. " loader: " .. tostring(ScriptSource))
    return
end
if type(ScriptSource) ~= "string" or ScriptSource == "" then
    AbortLoad("GitHub returned an empty " .. SelectedGame.Name .. " loader.")
    return
end
if IsNotFoundResponse(ScriptSource) then
    AbortLoad("GitHub returned 404 for " .. ScriptUrl .. ". Check the filename and letter case in the repository.")
    return
end

local CompileSuccess, ExecuteScript, CompileError = pcall(loadstring, ScriptSource, "@Eternium/" .. SelectedGame.Name)
if not CompileSuccess then
    AbortLoad("Could not compile the " .. SelectedGame.Name .. " loader: " .. tostring(ExecuteScript))
    return
end
if type(ExecuteScript) ~= "function" then
    AbortLoad("Could not compile the " .. SelectedGame.Name .. " loader: " .. tostring(CompileError))
    return
end

local ExecuteSuccess, ExecutionResult = pcall(ExecuteScript)
State.ExecuteFinished = true
State.UI = ExecutionEnvironment.EterniumUI or ExecutionEnvironment.EazyUI or ExecutionEnvironment.Library
if not ExecuteSuccess then
    AbortLoad(SelectedGame.Name .. " failed to start: " .. tostring(ExecutionResult))
    return
end

if type(ExecutionResult) == "function" then
    State:RegisterCleanup(ExecutionResult)
elseif type(ExecutionResult) == "table" then
    local ResultCleanup = ExecutionResult.Cleanup or ExecutionResult.Shutdown
    if type(ResultCleanup) == "function" then
        State:RegisterCleanup(function()
            ResultCleanup(ExecutionResult)
        end)
    end
end

if State.UI and type(State.UI._EterniumShutdown) == "function" then
    local OriginalShutdown = State.UI._EterniumShutdown
    State.UI._EterniumShutdown = function(...)
        local ShutdownSuccess, ShutdownResult = pcall(OriginalShutdown, ...)
        ClearState(State)
        if not ShutdownSuccess then
            error(ShutdownResult, 0)
        end
        return ShutdownResult
    end
end

if State.UI and type(State.UI.Destroy) == "function" then
    local OriginalDestroy = State.UI.Destroy
    State.UI.Destroy = function(...)
        local Results = table.pack(pcall(OriginalDestroy, ...))
        ClearState(State)
        if not Results[1] then
            error(Results[2], 0)
        end
        return table.unpack(Results, 2, Results.n)
    end
end

if not State.UI then
    AbortLoad(SelectedGame.Name .. " returned without registering EterniumUI. Check the UI module and game loader.")
    return
end
if State.StopRequested then
    State.Cleanup()
end

