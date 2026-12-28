local GameScripts = {
    [142823291] = {
        Name = "Murder Mystery 2",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/mm2.lua",
    },
    [6961824067] = {
        Name = "Fling Things and People",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/ftap.lua",
    },
    [12645083079] = {
        Name = "Giant Simulator: REBORN",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/profiles.lua",
    },
    [3623096087] = {
        Name = "Muscle Legends",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/profiles.lua",
    },
    [107778070777162] = {
        Name = "Steal an Egg",
        Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/profiles.lua",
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
    HttpGetAvailable = type(game.HttpGet) == "function" or type(game.HttpGetAsync) == "function"
end)
if not HttpGetAvailable then
    Report("This executor does not provide game:HttpGet or game:HttpGetAsync, which Eternium needs to download its modules.")
    return
end

local function CacheBustUrl(Url)
    local Separator = Url:find("?", 1, true) and "&" or "?"
    return Url .. Separator .. "cb=" .. tostring(math.floor(tick() * 1000))
end

local function FetchText(Url, Attempts)
    local Errors = {}
    Attempts = math.max(1, tonumber(Attempts) or 3)
    for Attempt = 1, Attempts do
        for _, MethodName in ipairs({ "HttpGet", "HttpGetAsync" }) do
            local Method
            pcall(function() Method = game[MethodName] end)
            if type(Method) == "function" then
                local Ok, Result = pcall(function() return Method(game, CacheBustUrl(Url)) end)
                if Ok and type(Result) == "string" and Result ~= "" then return Result end
                Errors[#Errors + 1] = MethodName .. " attempt " .. tostring(Attempt) .. ": " .. tostring(Result)
            end
        end
        if Attempt < Attempts then task.wait(0.35 * Attempt) end
    end
    error("Download failed after " .. tostring(Attempts) .. " attempts: " .. table.concat(Errors, " | "), 0)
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
    return FetchText("https://raw.githubusercontent.com/undeited/eternium/" .. RepoRef .. "/version.txt", 2)
end)
local EterniumVersion = (VersionOk and type(VersionText) == "string" and VersionText:match("^%s*(%d+%.%d+%.%d+)%s*$")) or "unknown"
local VersionWarning = not VersionOk and tostring(VersionText) or nil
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
    Url = "https://raw.githubusercontent.com/undeited/eternium/refs/heads/main/games/profiles.lua",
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

local function GetExistingGuiVisibility(State)
    local UI = type(State) == "table" and State.UI or nil
    UI = UI or ExecutionEnvironment.EterniumUI or ExecutionEnvironment.EazyUI or ExecutionEnvironment.Library
    if type(UI) ~= "table" then return nil end

    local Internal = UI._Internal
    if type(Internal) == "table" and type(Internal.EterniumUI_IsVisible) == "function" then
        local Ok, Visible = pcall(Internal.EterniumUI_IsVisible)
        if Ok and type(Visible) == "boolean" then return Visible end
    end

    if type(UI._Windows) == "table" then
        for _, Window in ipairs(UI._Windows) do
            local Frame = Window and Window.Frame
            if Frame then
                local Ok, Visible = pcall(function()
                    local Gui = Frame:FindFirstAncestorOfClass("ScreenGui")
                    if not Gui or not Gui.Parent or not Gui.Enabled or not Frame.Visible then return false end
                    local GroupTransparency = 0
                    pcall(function()
                        GroupTransparency = Frame.GroupTransparency
                    end)
                    if GroupTransparency >= 0.995 then return false end
                    local Size = Frame.AbsoluteSize
                    local Position = Frame.AbsolutePosition
                    local Viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
                    return Size.X > 2 and Size.Y > 2
                        and Position.X < Viewport.X and Position.Y < Viewport.Y
                        and Position.X + Size.X > 0 and Position.Y + Size.Y > 0
                end)
                if Ok and Visible then return true end
            end
        end
        return false
    end

    return nil
end

if type(ExistingState) == "table" and ExistingState.Active then
    if not ExistingState.ExecuteFinished then
        Report("Eternium is already starting. Wait for the current window to finish loading.")
        return
    end

    local ExistingGuiVisible = GetExistingGuiVisibility(ExistingState)
    if ExistingGuiVisible ~= false then
        Report("Eternium is already running. Close the visible Eternium window before running the loader again.")
        return
    end

    local CleanupOk = type(ExistingState.Cleanup) == "function" and pcall(ExistingState.Cleanup)
    if not CleanupOk or ExecutionEnvironment[StateKey] == ExistingState or ExistingState.Active then
        Report("An invisible previous Eternium instance could not be cleaned up. Close it or rejoin before running the loader again.")
        return
    end
else
    local ExistingUI = ExecutionEnvironment.EterniumUI or ExecutionEnvironment.EazyUI or ExecutionEnvironment.Library
    if type(ExistingUI) == "table" then
        local ExistingGuiVisible = GetExistingGuiVisibility({ UI = ExistingUI })
        if ExistingGuiVisible == true then
            Report("Eternium is already running. Close the visible Eternium window before running the loader again.")
            return
        elseif ExistingGuiVisible == false then
            ShutdownUI(ExistingUI)
        end
    end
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

local QueueState = {
    Detected = false,
    StartedAt = nil,
    LastSeenAt = nil,
    Resolved = false,
    NotifiedResolved = false,
}
ExecutionEnvironment.__ETERNIUM_QUEUE_STATE = QueueState

local function IsVisibleQueueLabel(Object)
    local Ok, Visible = pcall(function()
        if Object:IsA("GuiObject") and not Object.Visible then return false end
        local Parent = Object.Parent
        while Parent do
            if Parent:IsA("GuiObject") and not Parent.Visible then return false end
            if Parent:IsA("ScreenGui") then return Parent.Enabled and Parent.Parent ~= nil end
            Parent = Parent.Parent
        end
        return true
    end)
    return Ok and Visible == true
end

local function ReadQueueText()
    local Containers = {}
    pcall(function() table.insert(Containers, game:GetService("CoreGui")) end)
    pcall(function()
        local Player = game:GetService("Players").LocalPlayer
        if Player then table.insert(Containers, Player:FindFirstChildOfClass("PlayerGui")) end
    end)
    for _, Container in ipairs(Containers) do
        if Container then
            local Ok, Descendants = pcall(function() return Container:GetDescendants() end)
            if Ok then
                for _, Object in ipairs(Descendants) do
                    if (Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox")) and IsVisibleQueueLabel(Object) then
                        local Text = ""
                        pcall(function() Text = tostring(Object.Text):lower() end)
                        if Text ~= "" and (
                            Text:find("position in line", 1, true)
                            or Text:find("you are in queue", 1, true)
                            or Text:find("waiting in queue", 1, true)
                            or Text:find("joining queue", 1, true)
                        ) then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function NotifyQueue(Title, Content, Style)
    local UI = State.UI or ExecutionEnvironment.EterniumUI or ExecutionEnvironment.EazyUI or ExecutionEnvironment.Library
    if type(UI) == "table" and type(UI.Notify) == "function" then
        local Ok, Result = pcall(function()
            return UI:Notify({ Title = Title, Content = Content, Duration = 6, Style = Style or "Info" })
        end)
        if Ok and Result ~= false then return true end
    end
    local Ok = pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = Title,
            Text = Content,
            Duration = 6,
        })
    end)
    return Ok
end

local QueueMonitorActive = true
State:RegisterCleanup(function()
    QueueMonitorActive = false
    if ExecutionEnvironment.__ETERNIUM_QUEUE_STATE == QueueState then
        ExecutionEnvironment.__ETERNIUM_QUEUE_STATE = nil
    end
end)

task.spawn(function()
    while QueueMonitorActive and State.Active do
        local InQueue = ReadQueueText()
        local Now = tick()
        if InQueue then
            if not QueueState.Detected or QueueState.Resolved then
                QueueState.Detected = true
                QueueState.StartedAt = Now
                QueueState.NotifiedResolved = false
            end
            QueueState.LastSeenAt = Now
            QueueState.Resolved = false
        elseif QueueState.Detected and not QueueState.Resolved then
            if QueueState.LastSeenAt and Now - QueueState.LastSeenAt >= 4 then
                QueueState.Resolved = true
            end
        end
        if QueueState.Resolved and not QueueState.NotifiedResolved then
            QueueState.NotifiedResolved = NotifyQueue(
                "Queue finished",
                "The queue screen has cleared. Roblox is now handling the game connection.",
                "Success"
            ) == true
        end
        task.wait(1.5)
    end
end)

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
    if type(makefolder) ~= "function" then return false end
    local Current = ""
    for Part in string.gmatch(Path, "([^/]+)/") do
        Current = Current == "" and Part or (Current .. "/" .. Part)
        local Exists = false
        if type(isfolder) == "function" then
            local CheckOk, CheckResult = pcall(isfolder, Current)
            Exists = CheckOk and CheckResult == true
        end
        if not Exists then pcall(makefolder, Current) end
    end
    return true
end

local function SyncAssets()
    local Result = { Written = 0, Failed = {}, Supported = true }
    if type(writefile) ~= "function" or type(makefolder) ~= "function" then
        Result.Supported = false
        Result.Failed[1] = "This executor does not support writefile and makefolder."
        return Result
    end
    for _, Asset in ipairs(AssetFiles) do
        local FolderOk, FolderResult = pcall(EnsureAssetFolder, Asset.Path)
        if not FolderOk or FolderResult == false then
            Result.Failed[#Result.Failed + 1] = Asset.Path .. ": asset folder could not be created."
        else
            local DownloadOk, Data = pcall(FetchText, Asset.Url, 2)
            if not DownloadOk then
                Result.Failed[#Result.Failed + 1] = Asset.Path .. ": " .. tostring(Data)
            elseif type(Data) ~= "string" or Data == "" or IsNotFoundResponse(Data) then
                Result.Failed[#Result.Failed + 1] = Asset.Path .. ": GitHub returned an empty or missing asset."
            else
                local WriteOk, WriteResult = pcall(writefile, Asset.Path, Data)
                if WriteOk and WriteResult ~= false then
                    Result.Written = Result.Written + 1
                else
                    Result.Failed[#Result.Failed + 1] = Asset.Path .. ": could not be saved: " .. tostring(WriteResult)
                end
            end
        end
    end
    return Result
end

local AssetSyncResult = SyncAssets()

local ScriptUrl = (SelectedGame.Url:gsub("refs/heads/main", RepoRef))
local FetchSuccess, ScriptSource = pcall(FetchText, ScriptUrl, 3)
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

ExecutionEnvironment.__ETERNIUM_PROFILE_LOAD = nil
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

local function WrapShutdownMethod(UI, MethodName)
    local Original = UI and UI[MethodName]
    if type(Original) ~= "function" then return end
    UI[MethodName] = function(...)
        if not State.Cleaning and not State.Cleaned then
            State.Cleanup()
            return true
        end
        return Original(...)
    end
end

if type(State.UI) == "table" then
    WrapShutdownMethod(State.UI, "_EterniumShutdown")
    WrapShutdownMethod(State.UI, "Destroy")
end

if not State.UI then
    AbortLoad(SelectedGame.Name .. " returned without registering EterniumUI. Check the UI module and game loader.")
    return
end

local ProfileLoad = ExecutionEnvironment.__ETERNIUM_PROFILE_LOAD
if type(State.UI.Notify) == "function" then
    pcall(function()
        if type(ProfileLoad) == "table" and (tonumber(ProfileLoad.Failed) or 0) > 0 then
            State.UI:Notify({
                Title = "Eternium ready with warnings",
                Content = tostring(ProfileLoad.Loaded or 0) .. "/" .. tostring(ProfileLoad.Total or 0) .. " modules loaded for " .. SelectedGame.Name .. ". Check module error notifications.",
                Duration = 7,
                Style = "Warning",
            })
        else
            local VersionLabel = EterniumVersion ~= "unknown" and (" v" .. EterniumVersion) or ""
            State.UI:Notify({
                Title = "Eternium ready",
                Content = SelectedGame.Name .. " loaded successfully" .. VersionLabel .. ".",
                Duration = 4,
                Style = "Success",
            })
        end
    end)
end

if VersionWarning and type(State.UI.Notify) == "function" then
    pcall(function()
        State.UI:Notify({
            Title = "Version check unavailable",
            Content = "Eternium started, but its version could not be confirmed. " .. VersionWarning,
            Duration = 6,
            Style = "Warning",
        })
    end)
end

if #AssetSyncResult.Failed > 0 and type(State.UI.Notify) == "function" then
    pcall(function()
        State.UI:Notify({
            Title = "Asset synchronization",
            Content = AssetSyncResult.Supported
                and (tostring(AssetSyncResult.Written) .. " assets saved; " .. tostring(#AssetSyncResult.Failed) .. " need attention.")
                or "Local asset storage is unavailable in this executor. Some optional visuals may use fallbacks.",
            Duration = 7,
            Style = "Warning",
        })
    end)
end

local function FindQueueOnTeleport()
    local Candidate
    for _, Name in ipairs({ "queue_on_teleport", "queueonteleport" }) do
        if type(ExecutionEnvironment[Name]) == "function" then return ExecutionEnvironment[Name] end
        if type(_G[Name]) == "function" then return _G[Name] end
    end
    pcall(function()
        if type(syn) == "table" and type(syn.queue_on_teleport) == "function" then
            Candidate = syn.queue_on_teleport
        end
    end)
    return Candidate
end

local QueueReloadQueued = false
local QueueFunction = FindQueueOnTeleport()
if QueueFunction then
    local ReloadUrl = "https://raw.githubusercontent.com/undeited/eternium/" .. RepoRef .. "/loader.lua?cb=" .. tostring(math.floor(tick() * 1000))
    local ReloadSource = string.format([[
repeat task.wait() until game:IsLoaded()
local getter = game.HttpGet or game.HttpGetAsync
assert(type(getter) == "function", "Eternium could not find an HTTP method after teleport")
local source = getter(game, %q)
local run, message = loadstring(source, "@Eternium/TeleportLoader")
assert(type(run) == "function", message or "Eternium could not compile after teleport")
run()
]], ReloadUrl)
    local QueueOk, QueueResult = pcall(QueueFunction, ReloadSource)
    QueueReloadQueued = QueueOk and QueueResult ~= false
    if not QueueReloadQueued and type(State.UI.Notify) == "function" then
        pcall(function()
            State.UI:Notify({
                Title = "Automatic game switching unavailable",
                Content = "This executor could not queue Eternium to restart after teleporting. Use the executor's auto-execute option to load the next game's profile automatically.",
                Duration = 7,
                Style = "Warning",
            })
        end)
    end
elseif type(State.UI.Notify) == "function" then
    pcall(function()
        State.UI:Notify({
            Title = "Automatic game switching limited",
            Content = "This executor does not provide queue_on_teleport. Eternium will clean up on teleport, but profile reload depends on the executor's auto-execute option.",
            Duration = 7,
            Style = "Info",
        })
    end)
end
ExecutionEnvironment.__ETERNIUM_TELEPORT_RELOAD_QUEUED = QueueReloadQueued

local function HasGuiBacking(UI)
    if type(UI) ~= "table" or type(UI._Windows) ~= "table" then return nil end
    if #UI._Windows == 0 then return false end
    for _, Window in ipairs(UI._Windows) do
        local Frame = Window and Window.Frame
        if Frame then
            local Ok, Alive = pcall(function()
                if not Frame.Parent then return false end
                local Gui = Frame:FindFirstAncestorOfClass("ScreenGui")
                return Gui ~= nil and Gui.Parent ~= nil
            end)
            if Ok and Alive then return true end
        end
    end
    return false
end

local GuiMonitorActive = true
State:RegisterCleanup(function() GuiMonitorActive = false end)
task.spawn(function()
    task.wait(3)
    while GuiMonitorActive and State.Active do
        local Backing = HasGuiBacking(State.UI)
        if Backing == false then
            State.Cleanup()
            break
        end
        task.wait(2)
    end
end)

pcall(function()
    local Player = game:GetService("Players").LocalPlayer
    if Player and Player.OnTeleport then
        local Connection = Player.OnTeleport:Connect(function(TeleportState)
            if TeleportState == Enum.TeleportState.Started then
                task.defer(function()
                    if State.Active then State.Cleanup() end
                end)
            end
        end)
        State:RegisterCleanup(function()
            if Connection and Connection.Connected then Connection:Disconnect() end
        end)
    end
end)

if State.StopRequested then
    State.Cleanup()
end

