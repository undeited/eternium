local GameScripts = {
    [142823291] = {
        Name = "Murder Mystery 2",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/mm2.lua?v=1.3.6",
    },
    [6961824067] = {
        Name = "Fling Things and People",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/ftap.lua?v=1.3.6",
    },
    [12645083079] = {
        Name = "Giant Simulator: REBORN",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/runtime.lua?v=1.3.6",
    },
    [3623096087] = {
        Name = "Muscle Legends",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/runtime.lua?v=1.3.6",
    },
    [107778070777162] = {
        Name = "Steal an Egg",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/runtime.lua?v=1.3.6",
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

local ExecutionEnvironment
pcall(function()
    if type(getgenv) == "function" then ExecutionEnvironment = getgenv() end
end)
if type(ExecutionEnvironment) ~= "table" then ExecutionEnvironment = type(shared) == "table" and shared or _G end
ExecutionEnvironment.__ETERNIUM_SHOW_ERROR = ShowEterniumError
local UpdateCommit = ExecutionEnvironment.__ETERNIUM_UPDATE_COMMIT
ExecutionEnvironment.__ETERNIUM_UPDATE_COMMIT = nil
local RepoRef = "refs/heads/main"
if type(UpdateCommit) == "string" and #UpdateCommit == 40 and UpdateCommit:match("^%x+$") then
    RepoRef = UpdateCommit
end
ExecutionEnvironment.__ETERNIUM_REF = RepoRef

local function IsNotFoundResponse(Source)
    if type(Source) ~= "string" then
        return false
    end
    local FirstLine = (Source:match("^[^\r\n]*") or Source):lower():gsub("^%s+", "")
    return FirstLine:find("404: not found", 1, true) ~= nil
        or FirstLine == "not found"
        or FirstLine:match('^%{"message"%s*:%s*"not found"') ~= nil
end

local VERSION_URL = "https://raw.githubusercontent.com/undeited/eternium/" .. RepoRef .. "/version.txt?v=1.3.6"
local FALLBACK_VERSION = "1.3.6"

local function NormalizeVersion(Source)
    if type(Source) ~= "string" then
        return nil
    end
    local Version = Source:gsub("^\239\187\191", ""):match("^%s*(.-)%s*$")
    Version = Version:gsub("^[vV]", "")
    if Version == "" or not Version:match("^%d+%.%d+%.%d+[%w%.%+%-]*$") then
        return nil
    end
    return Version
end

local CurrentPlaceId = game.PlaceId
local SelectedGame = GameScripts[CurrentPlaceId]
if not SelectedGame then
    Report("Unsupported PlaceId: " .. tostring(CurrentPlaceId) .. ". Join a supported Eternium game before executing.")
    return
end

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
local VersionFetchSuccess, VersionSource = pcall(function()
    return game:HttpGet(VERSION_URL)
end)
local CurrentVersion = VersionFetchSuccess and NormalizeVersion(VersionSource) or nil
if not CurrentVersion or IsNotFoundResponse(VersionSource) then
    CurrentVersion = FALLBACK_VERSION
    Report("Could not read version.txt. Using fallback version " .. CurrentVersion .. ".")
end
ExecutionEnvironment.__ETERNIUM_VERSION = CurrentVersion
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

local ScriptUrl = (SelectedGame.Url:gsub("refs/heads/main", RepoRef))
local FetchSuccess, ScriptSource = pcall(function()
    return game:HttpGet(ScriptUrl)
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

-- ===== Update detection and in-place update =====
local UPDATE_CHECK_DELAY = 60
local UPDATE_CHECK_INTERVAL = 900
local REPO_API = "https://api.github.com/repos/undeited/eternium"
local RAW_BASE = "https://raw.githubusercontent.com/undeited/eternium/"
local MAIN_VERSION_URL = RAW_BASE .. "refs/heads/main/version.txt"
local HttpService = game:GetService("HttpService")
local UpdateNotifiedVersion = nil
local UpdateInProgress = false

local function FetchText(Url)
    local Requester = request or http_request or (syn and syn.request)
    if type(Requester) == "function" then
        local Ok, Response = pcall(Requester, {
            Url = Url,
            Method = "GET",
            Headers = { ["User-Agent"] = "Eternium-Loader", ["Accept"] = "application/vnd.github+json" },
        })
        if not Ok or type(Response) ~= "table" then
            return nil, tostring(Response)
        end
        local Status = tonumber(Response.StatusCode or Response.Status)
        local Body = Response.Body
        if Status and Status >= 200 and Status < 300 and type(Body) == "string" and Body ~= "" then
            return Body
        end
        return nil, "HTTP " .. tostring(Status or "unknown")
    end
    local Ok, Body = pcall(function() return game:HttpGet(Url) end)
    if Ok and type(Body) == "string" and Body ~= "" and not IsNotFoundResponse(Body) then
        return Body
    end
    return nil, tostring(Body)
end

local function ShowUpdateNotice(Title, Content, Style, Duration)
    if State.UI then
        pcall(function()
            State.UI:Notify({ Title = Title, Content = Content, Style = Style, Duration = Duration })
        end)
    end
end

local function UpdateFailed(Message)
    UpdateInProgress = false
    ShowUpdateNotice("Eternium update failed", Message .. " Your current version is still running.", "Error", 8)
end

local function ResolveReleaseCommit()
    -- The most recent commit that changed version.txt is the release commit.
    local Body, Err = FetchText(REPO_API .. "/commits?path=version.txt&per_page=1")
    if not Body then return nil, "Could not query GitHub (" .. tostring(Err) .. ")." end
    local Ok, Data = pcall(function() return HttpService:JSONDecode(Body) end)
    if not Ok or type(Data) ~= "table" or type(Data[1]) ~= "table" then
        return nil, "GitHub returned an unexpected commit response."
    end
    local Sha = Data[1].sha
    if type(Sha) ~= "string" or #Sha ~= 40 or not Sha:match("^%x+$") then
        return nil, "GitHub returned an invalid commit id."
    end
    return Sha
end

local function RunUpdate(RemoteVersion)
    if UpdateInProgress then return end
    UpdateInProgress = true
    ShowUpdateNotice("Eternium update", "Preparing Eternium " .. RemoteVersion .. "...", "Info", 4)

    local Sha, ResolveError = ResolveReleaseCommit()
    if not Sha then return UpdateFailed(ResolveError) end

    local VersionText, VersionError = FetchText(RAW_BASE .. Sha .. "/version.txt")
    local PinnedVersion = VersionText and NormalizeVersion(VersionText) or nil
    if PinnedVersion ~= RemoteVersion then
        return UpdateFailed("Commit " .. Sha:sub(1, 7) .. " does not match version " .. RemoteVersion .. (VersionError and (" (" .. VersionError .. ")") or "") .. ".")
    end

    local LoaderSource, LoaderError = FetchText(RAW_BASE .. Sha .. "/loader.lua")
    if not LoaderSource then return UpdateFailed("Could not download the loader (" .. tostring(LoaderError) .. ").") end
    local Chunk, CompileError = loadstring(LoaderSource, "@Eternium/loader")
    if type(Chunk) ~= "function" then
        return UpdateFailed("The new loader could not be compiled (" .. tostring(CompileError) .. ").")
    end

    -- Everything is downloaded and checked. Now close the old version and start the pinned one.
    ExecutionEnvironment.__ETERNIUM_UPDATE_COMMIT = Sha
    State.Cleanup()
    local RunOk, RunError = pcall(Chunk)
    if not RunOk then
        Report("Eternium " .. RemoteVersion .. " failed to start: " .. tostring(RunError) .. ". Re-run the loader to start again.")
    end
end

local function CheckForUpdate()
    if not State.Active or UpdateInProgress then return end
    local Body = FetchText(MAIN_VERSION_URL .. "?t=" .. tostring(math.floor(tick())))
    local RemoteVersion = Body and NormalizeVersion(Body) or nil
    if not RemoteVersion or RemoteVersion == CurrentVersion or RemoteVersion == UpdateNotifiedVersion then return end
    UpdateNotifiedVersion = RemoteVersion
    if State.UI then
        pcall(function()
            State.UI:Notify({
                Title = "Eternium update available",
                Content = "Version " .. RemoteVersion .. " is available. You are on " .. CurrentVersion .. ".",
                Style = "Info",
                Duration = 0,
                Buttons = {
                    { Title = "Update now", Callback = function() task.spawn(RunUpdate, RemoteVersion) end },
                    { Title = "Later", Callback = function() end },
                },
            })
        end)
    end
end

task.spawn(function()
    task.wait(UPDATE_CHECK_DELAY)
    while State.Active do
        pcall(CheckForUpdate)
        task.wait(UPDATE_CHECK_INTERVAL)
    end
end)
