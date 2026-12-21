local requireModule, reloadPath, registerCleanup = ...
local compat = { Features = {}, Lookup = {}, Executor = "Unknown" }

do
    local function works(callback, ...)
        if type(callback) ~= "function" then
            return false
        end

        local ok, result = pcall(callback, ...)

        return ok and result ~= nil
    end

    local globals = {
        loadstring = loadstring,
        getgenv = getgenv,
        hookmetamethod = hookmetamethod,
        getnamecallmethod = getnamecallmethod,
        newcclosure = newcclosure,
        checkcaller = checkcaller,
        getrawmetatable = getrawmetatable,
        getcallingscript = getcallingscript,
        hookfunction = hookfunction or replaceclosure,
        cloneref = cloneref or clonereference,
        gethui = gethui or get_hidden_gui,
        protectgui = protectgui or (syn and syn.protect_gui),
        sethiddenproperty = sethiddenproperty,
        setfflag = setfflag,
        getfflag = getfflag,
        getconnections = getconnections,
        writefile = writefile,
        readfile = readfile,
        isfile = isfile,
        isfolder = isfolder,
        makefolder = makefolder,
        listfiles = listfiles,
        delfile = delfile,
        getcustomasset = getcustomasset,
        setclipboard = setclipboard,
        toclipboard = toclipboard,
        queue_on_teleport = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport),
        mouse1click = mouse1click,
        mouse1press = mouse1press,
        mouse1release = mouse1release,
    }

    local httpGetOk, httpGet = pcall(function()
        return game.HttpGet
    end)

    globals.HttpGet = httpGetOk and httpGet or nil

    local verify = {
        newcclosure = function(callback)
            return works(callback, function() end)
        end,
        cloneref = function(callback)
            return works(callback, game)
        end,
        getrawmetatable = function(callback)
            return works(callback, game)
        end,
        checkcaller = function(callback)
            return works(callback)
        end,
    }

    local function available(name)
        local value = globals[name]

        if type(value) ~= "function" then
            return false
        end

        local check = verify[name]

        return not check or check(value)
    end

    local definitions = {
        {
            Name = "Script Loader",
            Needs = { "loadstring", "getgenv", "HttpGet" },
            Note = "The FTAP bootstrap needs dynamic compilation, its execution environment, and game.HttpGet",
        },
        {
            Name = "Raycast Silent Aim",
            Needs = { "hookmetamethod", "getnamecallmethod" },
            Optional = { "newcclosure", "checkcaller", "getrawmetatable" },
        },
        {
            Name = "Position Desync",
            Needs = { "sethiddenproperty", "setfflag", "getfflag" },
        },
        {
            Name = "Experimental Kick Improvements",
            Needs = { "sethiddenproperty" },
            Note = "Controls a hidden character property used by the experimental kick adjustment",
        },
        {
            Name = "Anti-Idle",
            Needs = {},
            Optional = { "getconnections" },
            Note = "Uses getconnections when available and Roblox VirtualUser as a fallback",
        },
        {
            Name = "Config Saving",
            Needs = { "writefile", "isfolder", "makefolder" },
            Note = "Saves settings and autoload selection to disk",
        },
        {
            Name = "Config Loading",
            Needs = { "readfile", "isfile" },
            Note = "Loads saved settings and autoload selection from disk",
        },
        {
            Name = "Config Listing",
            Needs = { "listfiles", "isfolder" },
            Note = "Lists saved config files in the config selector",
        },
        {
            Name = "Config Deletion",
            Needs = { "delfile", "isfile" },
            Note = "Deletes selected saved config files",
        },
        {
            Name = "Layout Persistence",
            Needs = { "writefile", "readfile", "isfile", "isfolder", "makefolder" },
            Note = "Restores and saves window and keybind layout positions",
        },
        {
            Name = "Custom Assets",
            Needs = { "writefile", "getcustomasset", "HttpGet" },
            Optional = { "delfile" },
            Note = "Downloads and registers custom assets; temporary-file cleanup is optional",
        },
        {
            Name = "Clipboard",
            Needs = { { "setclipboard", "toclipboard" } },
        },
        {
            Name = "Queue On Teleport",
            Needs = { "queue_on_teleport" },
            Note = "Used by anti-lag and teleport queue actions",
        },
        {
            Name = "Script Reload After Teleport",
            Needs = { "queue_on_teleport", "loadstring", "readfile", "writefile" },
            Note = "Requires a successfully written and verified local loader file",
        },
        {
            Name = "Server Hop Cache Loading",
            Needs = {},
            Optional = { "readfile", "isfile" },
            Note = "Without these APIs, server lists are fetched without reading a local cache",
        },
        {
            Name = "Server Hop Cache Saving",
            Needs = {},
            Optional = { "writefile" },
            Note = "Without writefile, server hopping works but its cache is not saved",
        },
        {
            Name = "Camera Noclip Fallbacks",
            Needs = {},
            Optional = { "sethiddenproperty", "hookfunction" },
            Minor = true,
            Note = "Camera Noclip tries the Roblox property first; these APIs are fallback enhancements",
        },
        {
            Name = "GUI Protection",
            Needs = {},
            Optional = { "gethui", "cloneref", "protectgui" },
            Minor = true,
            Note = "Uses CoreGui parenting when executor GUI helpers are unavailable",
        },
    }

    for _, definition in ipairs(definitions) do
        local missing = {}
        local limited = {}

        for _, need in ipairs(definition.Needs) do
            if type(need) == "table" then
                local found = false

                for _, alternative in ipairs(need) do
                    if available(alternative) then
                        found = true
                        break
                    end
                end

                if not found then
                    missing[#missing + 1] = table.concat(need, " / ")
                end
            elseif not available(need) then
                missing[#missing + 1] = need
            end
        end

        for _, name in ipairs(definition.Optional or {}) do
            if not available(name) then
                limited[#limited + 1] = name
            end
        end

        definition.Missing = missing
        definition.Limited = limited
        definition.Supported = #missing == 0
        compat.Features[#compat.Features + 1] = definition
        compat.Lookup[definition.Name] = definition
    end

    local reloadFeature = compat.Lookup["Script Reload After Teleport"]
    if reloadFeature and not reloadPath then
        reloadFeature.Supported = false
        reloadFeature.Missing[#reloadFeature.Missing + 1] = "local reload file write/read self-test"
    end

    local identify = identifyexecutor or getexecutorname

    if type(identify) == "function" then
        local ok, name, version = pcall(identify)

        if ok and type(name) == "string" and name ~= "" then
            compat.Executor = version and (name .. " " .. tostring(version)) or name
        end
    end

    compat.IsSupported = function(name)
        local feature = compat.Lookup[name]

        return feature == nil or feature.Supported
    end

    compat.MissingText = function(name)
        local feature = compat.Lookup[name]

        return feature and table.concat(feature.Missing, ", ") or ""
    end

    compat.Describe = function(feature)
        local text

        if not feature.Supported then
            text = feature.Name .. ": missing " .. table.concat(feature.Missing, ", ")

            if feature.Note then
                text = text .. ". " .. feature.Note
            end
        elseif #feature.Limited > 0 then
            text = feature.Name .. ": limited, missing " .. table.concat(feature.Limited, ", ")
        else
            text = feature.Name .. ": supported"
        end

        return text
    end

    compat.Report = function()
        local lines = { "Executor: " .. compat.Executor }

        for _, feature in ipairs(compat.Features) do
            lines[#lines + 1] = compat.Describe(feature)
        end

        return table.concat(lines, "\n")
    end

    compat.Warning = function()
        local names = {}

        for _, feature in ipairs(compat.Features) do
            if not feature.Supported and not feature.Minor then
                names[#names + 1] = feature.Name
            end
        end

        if #names == 0 then
            return nil
        end

        return "Your executor ("
            .. compat.Executor
            .. ") doesn't support everything Eternium uses. Affected: "
            .. table.concat(names, ", ")
            .. ". See Settings > Executor Support for details."
    end
end
local cloneref = cloneref or clonereference or function(value) return value end
local gethui = gethui or get_hidden_gui or function() return game:GetService("CoreGui") end
local function getPlayerFromCharacter(character)
    local ok, result = pcall(function()
        return game:GetService("Players"):GetPlayerFromCharacter(character)
    end)
    if ok then
        return result
    end
    return nil
end
do
    local StarterGui, fn17, flag11, lib, lib2, lib3, options, toggles, Players, Lighting
    local UserInputService, ReplicatedStorage, RunService, PhysicsService, HttpService, terrain, map, alwaysHereTweenedObjects, localPlayer, currentCamera
    local fieldOfView, cFrame, mouse, v17, v18, parent, screenGui, part2, textButton, part3
    local n34, n35, tbl7, fn18, tbl8, tbl9, fn19, tbl10, tbl11
    local tbl12, fn20, tbl13, tbl14, v19, tbl15

    do
        local placeId, now2, scriptKey, fallenPartsDestroyHeight, TextChatService, ContextActionService, GuiService, Stats2, Debris, TeleportService
        local jobId, playerGui, isHeld, inPlot, inOwnedPlot, rbxGeneral, v20, highlight, v21

        do
            local train, v22, selectionBox, particleEmitter

            do
                local bodyVelocity, bodyGyro, v23

                do
                    local str5, TweenService, VirtualInputManager, waypoints, tween

                    do
                        do
                            do
                                repeat
                                    task.wait()
                                until game:IsLoaded()

                                StarterGui = game:GetService("StarterGui")

                                fn17 = function(arg, arg2, arg3)
                                    local title = tostring(arg or "Eternium")
                                    local message = tostring(arg2 or "Notification")
                                    local lower = (title .. " " .. message):lower()
                                    local isError = lower:find("error", 1, true) or lower:find("failed", 1, true) or lower:find("couldn't", 1, true) or lower:find("could not", 1, true) or lower:find("not supported", 1, true)
                                    if isError then
                                        local env = (type(getgenv) == "function" and getgenv()) or (type(shared) == "table" and shared) or _G
                                        if type(env.__ETERNIUM_SHOW_ERROR) == "function" then
                                            pcall(env.__ETERNIUM_SHOW_ERROR, title .. "\n" .. message)
                                            return
                                        end
                                    end
                                    StarterGui:SetCore("SendNotification", {
                                        Title = title,
                                        Text = message,
                                        Duration = arg3 or 5,
                                        Icon = "rbxassetid://79685990879972",
                                    })
                                end

                                placeId = game.PlaceId
                                if placeId ~= 6961824067 then
                                    fn17("Eternium", "This game is not supported; couldn't start the script", 3)
                                    return
                                end

                                if getgenv().EterniumRunning then
                                    fn17("Eternium", "You can't execute the script two times! Unload if you want to restart the script.", 3)
                                    return
                                end
                                getgenv().EterniumRunning = true

                                if not getgenv().LoadTime then
                                    getgenv().LoadTime = tick()
                                end

                                now2 = tick()
                                str5 = "3b71c54a13dfe058e74520a6a802a820c0e9f1cb821b5900a9473111bb622c7e"
                                scriptKey = nil
                                flag11 = false
                                fallenPartsDestroyHeight = (0 / 0)
                            end

                            getgenv().EterniumOriginalFallenHeight = workspace.FallenPartsDestroyHeight
                            pcall(function() workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight end)

                            registerCleanup(function()
                                flag11 = true
                                if lib then pcall(lib.Unload, lib) end
                                if screenGui then pcall(screenGui.Destroy, screenGui) end
                                pcall(function() workspace.FallenPartsDestroyHeight = getgenv().EterniumOriginalFallenHeight end)
                            end)
                            lib = requireModule("Library")
                            lib2 = requireModule("ThemeManager")
                            lib3 = requireModule("SaveManager")
                        end

                        if not lib3 then
                            fn17("Eternium", "Failed to load the UI Library! GitHub might be down/blocked by your ISP. Try using a VPN!", 5)
                            getgenv().EterniumRunning = false
                            return
                        end

                        options = lib.Options
                        toggles = lib.Toggles
                        Players = game:GetService("Players")
                        Lighting = game:GetService("Lighting")
                        UserInputService = game:GetService("UserInputService")
                        ReplicatedStorage = game:GetService("ReplicatedStorage")
                        RunService = game:GetService("RunService")
                        TextChatService = game:GetService("TextChatService")
                        PhysicsService = game:GetService("PhysicsService")
                        ContextActionService = game:GetService("ContextActionService")
                        GuiService = game:GetService("GuiService")
                        Stats2 = game:GetService("Stats")
                        Debris = game:GetService("Debris")
                        TweenService = game:GetService("TweenService")

                        do
                            local CoreGui = game:GetService("CoreGui")
                            VirtualInputManager = game:GetService("VirtualInputManager")
                            TeleportService = game:GetService("TeleportService")
                            HttpService = game:GetService("HttpService")
                            terrain = workspace.Terrain
                            map = workspace:WaitForChild("Map")
                            alwaysHereTweenedObjects = map:WaitForChild("AlwaysHereTweenedObjects")
                            train = alwaysHereTweenedObjects:WaitForChild("Train")
                            waypoints = workspace:WaitForChild("Waypoints")
                            jobId = game.JobId
                            localPlayer = Players.LocalPlayer
                            currentCamera = workspace.CurrentCamera
                            fieldOfView = currentCamera.FieldOfView
                            tween = nil
                            cFrame = nil
                            mouse = localPlayer:GetMouse()
                            v17 = workspace:WaitForChild(localPlayer.Name .. "SpawnedInToys")
                            playerGui = localPlayer:WaitForChild("PlayerGui")
                            isHeld = localPlayer:WaitForChild("IsHeld")
                            inPlot = localPlayer:WaitForChild("InPlot")
                            inOwnedPlot = localPlayer:WaitForChild("InOwnedPlot")
                            local robloxPromptGui = CoreGui:WaitForChild("RobloxPromptGui", 1)

                            if robloxPromptGui then
                                robloxPromptGui:WaitForChild("promptOverlay", 1)
                            end
                        end
                    end

                    local remoteEvent

                    do
                        do
                            local channels = TextChatService:FindFirstChild("TextChannels")
                            rbxGeneral = channels and channels:FindFirstChild("RBXGeneral")
                            v20 = nil
                            v18 = nil
                            remoteEvent = nil
                            v22 = nil
                            parent = nil
                            CFrame.new((0 / 0), (0 / 0), (0 / 0))
                            Vector3.new((0 / 0), (0 / 0), (0 / 0))
                            screenGui = Instance.new("ScreenGui")
                            screenGui.Name = "RSC"
                            screenGui.ResetOnSpawn = false
                            screenGui.IgnoreGuiInset = true
                            screenGui.Parent = gethui()
                            highlight = Instance.new("Highlight")
                            highlight.Enabled = false
                            highlight.FillColor = Color3.fromRGB(255, 0, 0)
                            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                            highlight.FillTransparency = 0
                            highlight.OutlineTransparency = 0
                            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                            selectionBox = Instance.new("SelectionBox")
                            selectionBox.LineThickness = 0.04
                            selectionBox.Transparency = 0
                            selectionBox.SurfaceTransparency = 0.5
                            selectionBox.Color3 = Color3.new(0, 0, 0)
                            selectionBox.Visible = false
                            part2 = Instance.new("Part")
                            part2.Name = "partcieslyes"
                            part2.Transparency = 1
                            part2.CanCollide = false
                            part2.CanQuery = false
                            part2.CanTouch = false
                            part2.Anchored = true
                            part2.Parent = workspace
                            particleEmitter = Instance.new("ParticleEmitter")
                            particleEmitter.Enabled = false
                            particleEmitter.Parent = part2
                            particleEmitter.Shape = Enum.ParticleEmitterShape.Box
                            particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
                            particleEmitter.LightEmission = 0
                            particleEmitter.LightInfluence = 0
                            particleEmitter.ZOffset = 0
                            textButton = Instance.new("TextButton")
                            textButton.BackgroundTransparency = 1
                            textButton.Modal = false
                            textButton.Size = UDim2.fromScale(0, 0)
                            textButton.AnchorPoint = Vector2.zero
                            textButton.Text = ""
                            textButton.ZIndex = -999
                            textButton.Parent = Instance.new("ScreenGui", localPlayer.PlayerGui)
                            part3 = Instance.new("Part")
                            part3.Name = "Safe Platform"
                            part3.Size = Vector3.new(250, 5, 250)

                            do
                                local random = math.random
                                part3.Position = Vector3.new(math.random(-25000, 25000), -500, random(-25000, 25000))
                            end
                        end

                        part3.Anchored = true
                        part3.CanCollide = true
                        part3.Material = Enum.Material.Neon
                        part3.Parent = workspace
                        v21 = nil
                        n34 = 97643101798871
                        n35 = 1
                        tbl7 = nil

                        fn18 = function(arg, arg2, arg3, arg4, arg5)
                            if flag11 or not arg5 and tbl7 and not tbl7.NotificationSettings.Enabled then
                                return
                            end

                            lib:Notify({
                                Title = arg2 or "Eternium",
                                Description = arg,
                                Time = arg4 or 5,
                                SoundId = arg3 or n34,
                                BigIcon = "rbxassetid://79685990879972",
                                Volume = n35,
                                IconColor = Color3.new(1, 1, 1),
                            })
                        end

                        task.delay(5, function()
                            local n36 = math.floor(Stats2.Network.ServerStatsItem["Data Ping"]:GetValue())

                            if n36 > 300 and not flag11 then
                                fn18("You have high ping, so you might have issues while using the script! Your current ping: " .. n36 .. "ms")
                            end
                        end)

                        tbl8 = {
                            WalkSpeed = false,
                            JumpPower = false,
                            InfJump = false,
                            Noclip = false,
                            Flight = false,
                            MoreLineExtend = false,
                            SuperStrength = false,
                            Desync = false,
                            JerkOff = false,
                            LoopTpLocation = false,
                            AutoSeatBlobman = false,
                            FreezeBlobman = false,
                            NetworkOwnerInKick = false,
                            DeleteShurInBlobK = true,
                            AntiGrab = false,
                            GucciAntiGrab = false,
                            AntiBurn = false,
                            AntiExplosion = false,
                            AntiKick = false,
                            AntiKick2 = false,
                            AntiPaint = false,
                            AntiBlobman = false,
                            AutoAntiLag = true,
                            AntiInputLag = false,
                            AntiSticky = false,
                            AntiShurikenLag = false,
                            AntiBanana = false,
                            AntiSnowball = false,
                            AntiVoid = false,
                            AutoReset = true,
                            AutoLeave = true,
                            LoopTP = false,
                            CounterAttack = false,
                            DestroyVoid = false,
                            LoopApplyMethod = false,
                            LoopApplyMethodServer = false,
                            LoopApplyMethodT = false,
                            LoopApplyMethodTServer = false,
                            RagdollInNK = true,
                            RagdollInRG = false,
                            DeleteShurInNK = true,
                            EKI = false,
                            AutoHouse = false,
                            Invisibility = false,
                            GradientLine = false,
                            AutoSlot = false,
                            ControllingSomeone = false,
                            AutoClicker = false,
                            RagdollInAC = true,
                            IndependentACPoses = false,
                            CustomACPoseCenter = false,
                            PlayerESP = false,
                            PCLDESP = false,
                            SmoothPCLD = true,
                            StickyESP = false,
                            BlackholeESP = false,
                            Shaders = false,
                            ChinaHat = false,
                            Zoom = false,
                            SmoothClickTP = false,
                            CustomLine = false,
                            CustomCrosshair = false,
                            CameraNoclip = false,
                            ForcefieldChar = false,
                            CustomBlackHole = false,
                            CustomBlackholeSound = false,
                            BlackholeStaying = false,
                            GOI = false,
                            NonSwimmableWater = false,
                            Grab = false,
                            Aura = false,
                            ExcludeTarget = true,
                            ToyAuras = false,
                            AuraVisualizer = false,
                            ToyAuraVisualizer = false,
                            PositionPrediction = false,
                            DirectGrab = false,
                            LagServer = false,
                            PacketLagServer = false,
                            AutoExplodeTarget = false,
                            AutoExplodeServer = false,
                            FlingAuraTroll = false,
                            CoconutForms = false,
                            BreakAllHoldables = false,
                            HighlightBrokenParts = false,
                            LoopApplyMethodEFServer = false,
                            LoopApplyMethodEF = false,
                            AutoClaimPlot = false,
                            SoundSpam = false,
                            FasterEscape = false,
                            AutoServerHop = false,
                            ServerHopIncludeFull = false,
                            AutoRejoin = false,
                            RejoinWithAntiLag = false,
                            RejoinWithScript = false,
                            OnlyAssignedKeybinds = false,
                            WhitelistedBypass = false,
                            AutoWhitelistFriends = false,
                            ImmunityAntiGrab = false,
                            ImmunityAntiKick = false,
                            ImmunityAntiExplosion = false,
                        }

                        tbl9 = {
                            WalkSpeed = 16,
                            JumpPower = 24,
                            FlightSpeed = 1,
                            SpinSpeed = 15,
                            LineDistance = 0,
                            IncreaseLineDistance = 1,
                            SuperStrength = 400,
                            CounterMethod = "Kill",
                            ExplosionMethod = "BombMissile",
                            MissilesToFire = 1,
                            TargetedLimbAura = "All",
                            TargetedLimbCA = "All",
                            TargetedLimbTE = "All",
                            AutoClickerOffset = CFrame.new(0, 0, -5),
                            AutoClickerTransparency = 0,
                            SelectedACPose = "Default",
                            CustomACPresetName = "",
                            AntiLagSens = 3,
                            InputLgDelay = 0.05,
                            GucciType = "CreatureBlobman",
                            AKType = "Shuriken",
                            AntiInputType = "FoodHamburger",
                            FasterEscape = 3,
                            AGType = "Normal",
                            AILTransparency = 1,
                            UnstickGrab = "All Toys Near",
                            BlobMethod = "Kick",
                            BKMethod = 1,
                            NKOffset = 15,
                            NKDelayMode = "Normal",
                            KickServerMethod = "Circle + Lag",
                            KickFlags = 0,
                            AuraDistance = 25,
                            ToyAuraDistance = 31,
                            CustomLine = "Chain 2",
                            CustomCrosshairSize = 32,
                            CustomCrosshairColor = Color3.new(1, 1, 1),
                            CustomBlackhole = "rbxassetid://9920612764",
                            CustomBHColor = Color3.new(1, 1, 1),
                            CursorIconSize = 20,
                            CursorIconColor = Color3.new(1, 1, 1),
                            ChinaHatColor = Color3.fromRGB(255, 170, 70),
                            ForcefieldColor = Color3.new(1, 1, 1),
                            ZoomFOV = 20,
                            ZoomMinFOV = 10,
                            ZoomMaxFOV = 120,
                            ZoomStep = 5,
                            ZoomCameraSmoothness = 9,
                            WaterYOffset = -4,
                            AspectRatio = 1,
                            TeleportLocation = workspace.Waypoints.BlueHouse,
                            SoundsExternalDelay = 0.1,
                            CustomNotificationSound = "97643101798871",
                            ShiftLockKey = "LeftAlt",
                            IsBarrierBroken = false,
                            LagLines = 11,
                            BlackHoles = 0,
                            Packets = 0.35,
                            PacketPrefix = "RSC | ",
                            PacketDelay = 0.1,
                            LoboStrength = 166.6,
                            AutoServerHopTime = 30,
                            ServerHopMinPlayers = 0,
                            ServerHopMaxPlayers = Players.MaxPlayers,
                            ServerHopSort = "Closest Datacenter",
                            ServerHopRegion = "Automatic",
                        }

                        tbl7 = {
                            Whitelisted = {},
                            SelectedPlayers = {},
                            SelectedPlayersBlob = {},
                            SelectedPlayersExp = {},
                            SelectedPlayersTroll = {},
                            SelectedPlayersAC = {},
                            SelectedPlayersEffect = {},
                            SelectedTeleportPlayers = {},
                            SelectedToysAuraPlayers = {},
                            AdminImmune = {},
                            EterniumUsers = {},
                            PlayerDropdowns = {},
                            PlayerList = Players:GetPlayers(),
                            LineTypes = {
                                Laser = "rbxassetid://8922958725",
                                Chain = "rbxassetid://81358145120405",
                                ["Chain 2"] = "rbxassetid://132910145874066",
                                ["Chain 3"] = "rbxassetid://128466395060514",
                                ["Chain 4"] = "rbxassetid://73368670987191",
                                Pulse = "rbxassetid://82163767314193",
                                Rope = "rbxassetid://78999022056924",
                                Dots = "rbxassetid://9169659357",
                                Bubbles = "rbxassetid://1249690853",
                                Spring = "rbxassetid://18837732116",
                                Gamepass = "rbxassetid://8933355899",
                                ["Non-Gamepass"] = "rbxassetid://8933346550",
                            },
                            AutoClicker = {},
                            AutoClickerTargetPoses = {},
                            SelectedACPoseCenters = {},
                            CustomACPresets = {},
                            ACOffset = {
                                ["Right Leg"] = Vector3.new(0, 1, 0),
                                ["Left Leg"] = Vector3.new(0, 1, 0),
                                ["Right Arm"] = Vector3.new(1, 0.5, 0),
                                ["Left Arm"] = Vector3.new(-1, 0.5, 0),
                                Head = Vector3.new(0, 1, 0),
                            },
                            ACRotation = {
                                ["Right Arm"] = Vector3.zero,
                                ["Left Arm"] = Vector3.zero,
                                ["Right Leg"] = Vector3.zero,
                                ["Left Leg"] = Vector3.zero,
                                Head = Vector3.zero,
                                Torso = Vector3.zero,
                            },
                            AutoClickerPoses = {
                                Default = {
                                    ["Right Arm"] = { 0, 0, 0 },
                                    ["Left Arm"] = { 0, 0, 0 },
                                    ["Right Leg"] = { 0, 0, 0 },
                                    ["Left Leg"] = { 0, 0, 0 },
                                    Head = { 0, 0, 0 },
                                    Torso = { 0, 0, 0 },
                                    BodyPos = { 0, 0, -5 },
                                },
                                ["Shoulder-Sitting"] = {
                                    ["Right Arm"] = { 30, 0, -40 },
                                    ["Left Arm"] = { 30, 0, 40 },
                                    ["Right Leg"] = { 76, 7, 29 },
                                    ["Left Leg"] = { 76, 7, -29 },
                                    Head = { -20, 0, 0 },
                                    Torso = { 8, 0, 0 },
                                    BodyPos = { 0, 2.3, 1 },
                                },
                                ["JoJo Stand"] = {
                                    ["Right Arm"] = { -16, 0.3, -6.7 },
                                    ["Left Arm"] = { -2, 0, 0 },
                                    ["Right Leg"] = { -16, 22.5, -1 },
                                    ["Left Leg"] = { -18.4, 40, -2 },
                                    Head = { -21.9, 17.8, 0 },
                                    Torso = { 9.6, 27.1, 0 },
                                    BodyPos = { -2.8, 1.3, 2.75 },
                                },
                                Blowjob = {
                                    ["Right Arm"] = { 90, 0, 0 },
                                    ["Left Arm"] = { 90, 0, 0 },
                                    ["Right Leg"] = { -95, 0, 15 },
                                    ["Left Leg"] = { -95, 0, -15 },
                                    Head = { -25, 0, 0 },
                                    Torso = { 0, 0, 0 },
                                    BodyPos = { 0, -2.1, -1.4 },
                                },
                                ["Standing Sex"] = {
                                    ["Right Arm"] = { 110, 0, -30 },
                                    ["Left Arm"] = { 110, 0, 30 },
                                    ["Right Leg"] = { 75, 0, 20 },
                                    ["Left Leg"] = { 75, 0, -20 },
                                    Head = { -10, 0, 0 },
                                    Torso = { 0, 0, 0 },
                                    BodyPos = { 0, 0, -1.2 },
                                },
                                ["Doggy-Pose Sex"] = {
                                    ["Right Arm"] = { 100, 0, 0 },
                                    ["Left Arm"] = { 100, 0, 0 },
                                    ["Right Leg"] = { 90, 0, 40 },
                                    ["Left Leg"] = { 90, 0, -40 },
                                    Head = { 90, 0, 0 },
                                    Torso = { 100, -180, 0 },
                                    BodyPos = { 0, -1.4, -1.4 },
                                },
                                ["Missionary Sex"] = {
                                    ["Right Arm"] = { 0, 0, 0 },
                                    ["Left Arm"] = { 0, 0, 0 },
                                    ["Right Leg"] = { 0, 0, 45 },
                                    ["Left Leg"] = { 0, 0, -45 },
                                    Head = { -45, 0, 0 },
                                    Torso = { 90, 0, 0 },
                                    BodyPos = { 0, -1.4, -1.4 },
                                },
                            },
                            KickLogs = {},
                            KickServerCooldowns = setmetatable({}, { __mode = "k" }),
                            KickServerState = { Running = false },
                            Anchored = {},
                            ObjectGroups = {},
                            ObjectStates = {},
                            AnchorSettings = {
                                FillColor = Color3.fromRGB(182, 38, 186),
                                OutlineColor = Color3.new(1, 1, 1),
                                Physics = PhysicalProperties.new(100, 2, 0, 100, 100),
                            },
                            TeleportLocations = {},
                            Inventories = {},
                            TargetMethods = {},
                            PCLD = {},
                            PCLDParts = {},
                            PCLDTracker = {
                                PartStates = {},
                                Players = {},
                                Positions = {},
                                Confirmations = 3,
                                MaxDistance = 6,
                                MinMargin = 0.75,
                            },
                            ParticleSettings = {
                                Enabled = false,
                                BoxSize = 500,
                                Texture = "rbxassetid://242109931",
                                Color = Color3.fromRGB(255, 255, 255),
                                Transparency = 0,
                                ParticleSize = 1,
                                Count = 2500,
                                SpeedMin = 0.5,
                                SpeedMax = 2,
                                LifeTime = 10,
                            },
                            ToysAuraSettings = {
                                Enabled = false,
                                LimitEnabled = false,
                                Limit = 100,
                                OwnInventoryOnly = false,
                                AutoRotate = false,
                                AutoMove = false,
                                Bob = false,
                                RotationSpeed = 1.5,
                                MoveSpeed = 5,
                                BobSpeed = 2,
                                BobHeight = 3,
                                Rotation = Vector3.zero,
                                Offset = CFrame.new(0, 10, 0),
                                Collisions = false,
                                Models = {},
                                Shape = "Circle",
                                Center = CFrame.new(0, 50, 0),
                                CustomPos = CFrame.new(0, 50, 0),
                                Spacing = 1,
                                Radius = 20,
                                Height = 20,
                                Rows = 5,
                                Rotations = 3,
                                Responsiveness = 55,
                                FaceCenter = false,
                                OwnType = "Aura",
                                PosType = "You",
                            },
                            ToyAuras = {},
                            ToyAuraReserved = setmetatable({}, { __mode = "k" }),
                            ToyAuraRoots = setmetatable({}, { __mode = "k" }),
                            AuraVisualSettings = {
                                AuraColor = Color3.fromRGB(255, 80, 80),
                                ToyAuraColor = Color3.fromRGB(80, 180, 255),
                            },
                            Gradients = {
                                Color1 = Color3.fromRGB(255, 0, 0),
                                Color2 = Color3.fromRGB(255, 165, 0),
                                Color3 = Color3.fromRGB(255, 255, 0),
                                Color4 = Color3.fromRGB(0, 255, 0),
                                Color5 = Color3.fromRGB(0, 255, 255),
                                Color6 = Color3.fromRGB(0, 0, 255),
                                Color7 = Color3.fromRGB(170, 0, 255),
                                Color8 = Color3.fromRGB(255, 255, 255),
                                DotColor = Color3.fromRGB(255, 255, 255),
                            },
                            BreakParts = {
                                InnerUFO = function()
                                    local object = alwaysHereTweenedObjects.InnerUFO.Object
                                    return object and object.ObjectModel
                                end,
                                OuterUFO = function()
                                    local object = alwaysHereTweenedObjects.OuterUFO.Object
                                    return object and object.ObjectModel
                                end,
                                CaveCart = function()
                                    local object = alwaysHereTweenedObjects.CaveCart.Object
                                    return object and object.ObjectModel
                                end,
                                Train = function()
                                    local object = alwaysHereTweenedObjects.Train.Object
                                    return object and object.ObjectModel
                                end,
                                ["Flying Rock 1"] = function()
                                    local object = alwaysHereTweenedObjects.SmlDebris.Object
                                    return object and object.ObjectModel
                                end,
                                ["Flying Rock 2"] = function()
                                    local object = alwaysHereTweenedObjects.SmlDebris2.Object
                                    return object and object.ObjectModel
                                end,
                                ["Flying Rock 3"] = function()
                                    local object = alwaysHereTweenedObjects.LrgDebris.Object
                                    return object and object.ObjectModel
                                end,
                                ["Flying Rock 4"] = function()
                                    local object = alwaysHereTweenedObjects.LrgDebris2.Object
                                    return object and object.ObjectModel
                                end,
                            },
                            ESPFonts = {
                                "Gotham",
                                "Arial",
                                "SourceSans",
                                "Code",
                                "Highway",
                                "SciFi",
                                "Arcade",
                                "Fantasy",
                                "Cartoon",
                                "Antique",
                                "Garamond",
                                "Bodoni",
                                "Roboto",
                                "RobotoMono",
                                "Ubuntu",
                            },
                            ESPConfig = {
                                Player = {
                                    Objects = {},
                                    HighlightEnabled = true,
                                    FillColor = Color3.new(1, 0, 0),
                                    OutlineColor = Color3.new(1, 0, 0),
                                    FillTransparency = 1,
                                    OutlineTransparency = 0,
                                    NameEnabled = true,
                                    NameFont = "Arial|Bold",
                                    NameSize = 11,
                                    NameTransparency = 0,
                                    NameOutlineTransparency = 0,
                                    NameColor = Color3.new(1, 1, 1),
                                    NameOutlineColor = Color3.new(0, 0, 0),
                                    NameShowIcon = true,
                                    NameIconSize = 32,
                                    NameYOffset = 2.5,
                                },
                                Server = {
                                    Objects = {},
                                    FillColor = Color3.fromRGB(197, 0, 204),
                                    OutlineColor = Color3.new(0, 0, 0),
                                    OutlineThickness = 0.04,
                                    FillTransparency = 0.5,
                                    OutlineTransparency = 0,
                                    NameEnabled = true,
                                    NameDistance = 25,
                                    NameYOffset = 0,
                                    NameSize = 12,
                                    NameFont = "Arial",
                                    NameColor = Color3.new(1, 1, 1),
                                    NameOutlineColor = Color3.new(0, 0, 0),
                                    NameTransparency = 0,
                                    NameOutlineTransparency = 0,
                                },
                                Sticky = {
                                    Objects = {},
                                    FillColor = Color3.new(1, 0, 0),
                                    OutlineColor = Color3.new(0, 0, 0),
                                    FillTransparency = 0,
                                    OutlineTransparency = 0,
                                    OutlineThickness = 2,
                                },
                                Blackhole = {
                                    Objects = {},
                                    FillColor = Color3.new(0, 1, 1),
                                    OutlineColor = Color3.new(1, 1, 1),
                                    FillTransparency = 0,
                                    OutlineTransparency = 0,
                                    NameEnabled = true,
                                    NameFont = "Arial",
                                    NameYOffset = 5,
                                    NameSize = 13,
                                    NameColor = Color3.new(0, 0, 0),
                                    NameOutlineColor = Color3.new(1, 1, 1),
                                    NameTransparency = 0,
                                    NameOutlineTransparency = 0,
                                },
                            },
                            Sounds = {},
                            Auras = {},
                            Grabs = {},
                            GrabbableParts = {},
                            ToyEffects = {},
                            FailedToys = {},
                            BrokenPlots = {},
                            BrokenParts = setmetatable({}, { __mode = "k" }),
                            BrokenPartHighlight = {
                                FillColor = Color3.fromRGB(0, 170, 255),
                                OutlineColor = Color3.new(1, 1, 1),
                                FillTransparency = 0.7,
                                OutlineTransparency = 0.3,
                            },
                            BreakPartWelds = setmetatable({}, { __mode = "k" }),
                            ShurikenLagWelds = setmetatable({}, { __mode = "k" }),
                            PartOwnerCache = setmetatable({}, { __mode = "k" }),
                            CharacterHighlightAffects = {
                                Character = true,
                                ["Coconut Forms"] = true,
                                ["China Hat"] = true,
                                ["Anti Kick"] = true,
                            },
                            CharacterHighlightParts = setmetatable({}, { __mode = "k" }),
                            CoconutForms = {
                                Selected = {},
                                Order = {},
                                Offsets = {},
                                Models = {},
                                Parts = {},
                                WingRipple = {},
                                Acquiring = {},
                                Names = { "Boobs", "Ass", "Penis", "Wings", "Cape", "67" },
                                Counts = {
                                    Boobs = 2,
                                    Ass = 2,
                                    Penis = 7,
                                    Wings = 12,
                                    Cape = 12,
                                    ["67"] = 13,
                                },
                                Points67 = {
                                    Vector2.new(-1.75, 1.6499999761581421),
                                    Vector2.new(-0.64999997615814209, 1.6499999761581421),
                                    Vector2.new(-1.75, 0.55000001192092896),
                                    Vector2.new(-1.75, -0.55000001192092896),
                                    Vector2.new(-0.64999997615814209, -0.55000001192092896),
                                    Vector2.new(-1.75, -1.6499999761581421),
                                    Vector2.new(-0.64999997615814209, -1.6499999761581421),
                                    Vector2.new(0.5, 1.6499999761581421),
                                    Vector2.new(1.6000000238418579, 1.6499999761581421),
                                    Vector2.new(2.7000000476837158, 1.6499999761581421),
                                    Vector2.new(2.1500000953674316, 0.55000001192092896),
                                    Vector2.new(1.6000000238418579, -0.55000001192092896),
                                    Vector2.new(1.0499999523162842, -1.6499999761581421),
                                },
                                Limit = 13,
                                ShaftLength = 5,
                                ShaftSpacing = 0.9,
                                WingSpacing = 1.1,
                                Transparency = 0.5,
                                Spacing67 = 0.4,
                                Display67 = "Show to Back",
                                CapeMode = "4x3",
                                WingPhase = 0,
                                WingSpeed = 1.4,
                                CapePhase = 0,
                                CapeSpeed = 0,
                                CapeWind = Vector3.zero,
                                Spawning = false,
                                Generation = 0,
                            },
                            AnimationWhitelist = { ["180426354"] = true, ["168268306"] = true },
                            States = {},
                            SpawnQueue = {},
                            SpawnOrder = 0,
                            RuntimeGates = {},
                            RuntimeConnections = {},
                            AutoRejoinBusy = false,
                            CustomAssets = { Files = {}, Requests = {} },
                            RegisteredKeybinds = {},
                            KeybindNames = {},
                            KeybindMenuDefaults = setmetatable({}, { __mode = "k" }),
                            ToggleStates = {},
                            ActiveDraggableButtons = {},
                            CustomCrosshair = { Hidden = {} },
                            NotificationSettings = {
                                Enabled = true,
                                Events = {
                                    ["Kicked Player"] = true,
                                    ["Player Left"] = true,
                                    ["Player Rejoined"] = true,
                                },
                                Templates = {
                                    ["Kicked Player"] = "%kickedPlayer% has been kicked.",
                                    ["Player Left"] = "%leftPlayer% left and was removed from %listCount% list(s).",
                                    ["Player Rejoined"] = "%rejoinedPlayer% rejoined and was restored to %listCount% list(s).",
                                },
                            },
                            ImmunePlayers = {},
                            ImmuneShurikens = {},
                            AntiKickSettings = {
                                Highlight = false,
                                HighlightFill = Color3.new(1, 0, 0),
                                HighlightOutl = Color3.new(1, 1, 1),
                                HighlightFT = 0.5,
                                HighlightOT = 0,
                                Transparency = 0.9,
                            },
                            WaterPartStates = {},
                            WaterParts = {},
                            WaterRegions = {},
                            WaterSettings = {
                                WaterColor = terrain.WaterColor,
                                WaterWaveSize = terrain.WaterWaveSize,
                                WaterWaveSpeed = terrain.WaterWaveSpeed,
                                WaterTransparency = terrain.WaterTransparency,
                                WaterReflectance = terrain.WaterReflectance,
                            },
                            ServerHop = {
                                CachePath = "EterniumServerHop_" .. tostring(placeId) .. ".json",
                                Busy = false,
                                Token = 0,
                                AutoToken = 0,
                                LastFetchError = nil,
                                LastCacheError = nil,
                                Rejected = {},
                                CachedRegions = {},
                                Regions = {},
                                RegionNames = {
                                    "Automatic",
                                    "EU",
                                    "North America",
                                    "South America",
                                    "Asia",
                                    "Oceania",
                                },
                                AutomaticCountry = nil,
                                PlayerCoordinates = nil,
                                ResolvedRegions = {},
                                ContinentCountries = {
                                    EU = " AD AL AT AX BA BE BG BY CH CY CZ DE DK EE ES FI FO FR GB GG GI GR HR HU IE IM IS IT JE LI LT LU LV MC MD ME MK MT NL NO PL PT RO RS RU SE SI SJ SK SM TR UA VA XK ",
                                    ["North America"] = " AG AI AW BB BL BM BQ BS BZ CA CR CU CW DM DO GD GL GP GT HN HT JM KN KY LC MF MQ MS MX NI PA PM PR SV SX TC TT US VC VG VI ",
                                    ["South America"] = " AR BO BR CL CO EC FK GF GY PE PY SR UY VE ",
                                    Asia = " AE AF AM AZ BD BH BN BT CN GE HK ID IL IN IQ IR JO JP KG KH KP KR KW KZ LA LB LK MM MN MO MV MY NP OM PH PK PS QA SA SG SY TH TJ TL TM TW UZ VN YE ",
                                    Oceania = " AS AU CC CK CX FJ FM GU KI MH MP NC NF NR NU NZ PF PG PN PW SB TK TO TV UM VU WF WS ",
                                },
                                CountryCoordinates = {
                                    AX = Vector2.new(60.180000305175781, 19.920000076293945),
                                    BQ = Vector2.new(12.180000305175781, -68.239997863769531),
                                    CW = Vector2.new(12.170000076293945, -68.989997863769531),
                                    BL = Vector2.new(17.899999618530273, -62.830001831054688),
                                    MF = Vector2.new(18.069999694824219, -63.049999237060547),
                                    SX = Vector2.new(18.040000915527344, -63.049999237060547),
                                    SS = Vector2.new(6.880000114440918, 31.309999465942383),
                                },
                            },
                            LimbOffsetsRL = {
                                Head = CFrame.new(0, 1.5, 0),
                                ["Left Arm"] = CFrame.new(-1.5, 0, 0),
                                ["Right Arm"] = CFrame.new(1.5, 0, 0),
                                ["Left Leg"] = CFrame.new(-0.5, -2, 0),
                                ["Right Leg"] = CFrame.new(0.5, -2, 0),
                                Torso = CFrame.new(),
                            },
                            PacketData = {},
                            LineData = {},
                            FlingState = { Method = "PalletLightBrown" },
                        }
                    end

                    do
                        tbl10 = { Workers = {}, Generations = {}, LoopTokens = {}, Epoch = 0 }

                        do
                            local obj = setmetatable({}, { __mode = "k" })

                            table.insert(lib.Signals, Players.PlayerAdded:Connect(function(player)
                                if flag11 then return end
                                tbl7.PlayerList[#tbl7.PlayerList + 1] = player
                            end))

                            table.insert(lib.Signals, Players.PlayerRemoving:Connect(function(player)
                                local v24 = table.find(tbl7.PlayerList, player)

                                if v24 then
                                    table.remove(tbl7.PlayerList, v24)
                                end

                                tbl7.AdminImmune[player] = nil
                            end))

                            local function fn21(arg, arg2, arg3)
                                local v24 = ReplicatedStorage
                                local waitForChild = v24.WaitForChild
                                local str6

                                if arg3 then
                                    str6 = ""
                                else
                                    str6 = "Events"
                                end

                                local v25 = waitForChild(v24, arg .. str6, 0.5)
                                return v25 and v25:WaitForChild(arg2, 0.5)
                            end

                            tbl11 = {
                                SetNetworkOwner = fn21("Grab", "SetNetworkOwner"),
                                CreateGrabLine = fn21("Grab", "CreateGrabLine"),
                                DestroyGrabLine = fn21("Grab", "DestroyGrabLine"),
                                StickyPartEvent = fn21("Player", "StickyPartEvent"),
                                SpawnToy = fn21("MenuToys", "SpawnToyRemoteFunction", true),
                                DestroyToy = fn21("MenuToys", "DestroyToy", true),
                                Struggle = fn21("Character", "Struggle"),
                                RagdollRemote = fn21("Character", "RagdollRemote"),
                                UseFood = fn21("Hold", "Use"),
                                Explode = fn21("Bomb", "BombExplode"),
                                Packet = fn21("Grab", "ExtendGrabLine"),
                            }

                            if waypoints then
                                for _, child in ipairs(waypoints:GetChildren()) do
                                    if child.Name ~= "CharacterWaypoint" then
                                        table.insert(tbl7.TeleportLocations, child)
                                    end
                                end
                            end

                            if getconnections then
                                for _, v24 in pairs(getconnections(localPlayer.Idled)) do
                                    if v24.Disable then
                                        v24:Disable()
                                    elseif v24.Disconnect then
                                        v24:Disconnect()
                                    end
                                end
                            else
                                do
                                    local v24 = cloneref(game:GetService("VirtualUser"))

                                    localPlayer.Idled:Connect(function()
                                        v24:CaptureController()
                                        v24:ClickButton2(Vector2.new())
                                    end)
                                end
                            end

                            table.insert(tbl7.TeleportLocations, workspace.SpawnLocation)
                            table.insert(tbl7.TeleportLocations, part3)
                            tbl12 = {}

                            tbl12.NotifyEvent = function(arg, arg2, arg3)
                                local notificationSettings = tbl7.NotificationSettings
                                if not notificationSettings.Enabled or not notificationSettings.Events[arg] then
                                    return
                                end
                                local str6 = notificationSettings.Templates[arg]
                                if type(str6) ~= "string" then
                                    return
                                end

                                for k, v24 in pairs(arg2) do
                                    str6 = str6:gsub("%%" .. k .. "%%", function()
                                        return tostring(v24)
                                    end)
                                end

                                fn18(str6, arg3 or arg)
                            end

                            fn20 = function(arg)
                                local n36 = arg or 0
                                local heartbeat2 = RunService.Heartbeat
                                local now3 = tick()

                                repeat
                                    heartbeat2:Wait()
                                until n36 <= tick() - now3

                                return true
                            end

                            tbl12.GetRuntimeGate = function(arg)
                                local v24 = tbl7.RuntimeGates[arg]
                                if v24 then
                                    return v24
                                end
                                local bindableEvent = Instance.new("BindableEvent")
                                tbl7.RuntimeGates[arg] = bindableEvent
                                return bindableEvent
                            end

                            tbl12.SetRuntimeToggle = function(arg, arg2)
                                tbl8[arg] = arg2
                                local v24 = tbl7.RuntimeGates[arg]

                                if v24 then
                                    v24:Fire()
                                end
                            end

                            tbl12.WaitForRuntimeToggle = function(arg)
                                if tbl8[arg] then
                                    return true
                                end
                                local v24 = tbl12.GetRuntimeGate(arg)

                                while true do
                                    v24.Event:Wait()
                                    if not (flag11 or tbl8[arg]) then
                                        continue
                                    end
                                    break
                                end

                                return not flag11
                            end

                            tbl12.WakeRuntimeGates = function()
                                for _, runtimeGate in pairs(tbl7.RuntimeGates) do
                                    runtimeGate:Fire()
                                end
                            end

                            tbl12.WakeRuntimeGate = function(arg)
                                local v24 = tbl7.RuntimeGates[arg]

                                if v24 then
                                    v24:Fire()
                                end
                            end

                            tbl12.WaitForRuntimeCondition = function(arg, arg2)
                                if arg2() then
                                    return true
                                end
                                local v24 = tbl12.GetRuntimeGate(arg)

                                while true do
                                    v24.Event:Wait()
                                    local v25 = flag11
                                    local v26

                                    if flag11 then
                                        v26 = v25
                                    else
                                        v26 = arg2()
                                    end

                                    if not v26 then
                                        continue
                                    end
                                    break
                                end

                                return not flag11
                            end

                            tbl12.IsMovementPhysicsEnabled = function()
                                return tbl8.JumpPower or tbl8.Noclip
                            end

                            tbl12.IsToyAuraEffectsEnabled = function()
                                local toysAuraSettings = tbl7.ToysAuraSettings
                                return toysAuraSettings.Enabled and toysAuraSettings.OwnType == "Aura" or tbl8.ToyAuras and next(tbl7.ToyAuras) ~= nil
                            end

                            tbl12.SetRuntimeConnection = function(arg, arg2, arg3, arg4)
                                local v24 = tbl7.RuntimeConnections[arg]

                                if not arg3 then
                                    if v24 then
                                        v24:Disconnect()
                                    end

                                    tbl7.RuntimeConnections[arg] = nil
                                    return
                                end

                                if v24 and v24.Connected then
                                    return
                                end
                                tbl7.RuntimeConnections[arg] = arg2:Connect(arg4)
                            end

                            tbl12.DisconnectRuntimeConnections = function()
                                for k, runtimeConnection in pairs(tbl7.RuntimeConnections) do
                                    runtimeConnection:Disconnect()
                                    tbl7.RuntimeConnections[k] = nil
                                end
                            end

                            tbl12.UpdateKeybindMenu = function()
                                local onlyAssignedKeybinds = not lib.IsMobile and tbl8.OnlyAssignedKeybinds

                                for _, v24 in options, nil, nil do
                                    if not (v24.Type ~= "KeyPicker" or not v24.SetMenuVisibility) then
                                        local v25 = tbl7.KeybindMenuDefaults[v24]

                                        if v25 == nil then
                                            local flag12 = v24.MenuVisible ~= false
                                            tbl7.KeybindMenuDefaults[v24] = flag12
                                            v25 = flag12
                                        end

                                        v24:SetMenuVisibility(v25 and (not onlyAssignedKeybinds or v24.Value ~= "None"))
                                    end
                                end
                            end

                            if listfiles and delfile then
                                local ok, result = pcall(listfiles, ".")

                                if not (ok and type(result) == "table") then
                                    result = {}
                                end

                                for _, v24 in result, nil, nil do
                                    local match, flag12

                                    do
                                        local v25
                                        match, v25 = (v24:match("[^/\\]+$") or v24):match("^(%w+)_(%x+)%.[%w]+$")
                                        flag12 = match and #v25 == 32
                                    end

                                    local match2

                                    if flag12 then
                                        match2 = match:match("^Eternium") or match == "AdminSound"
                                    else
                                        match2 = flag12
                                    end

                                    if match2 then
                                        pcall(delfile, v24)
                                    end
                                end
                            end

                            tbl12.LoadCustomAsset = function(arg, arg2, arg3)
                                if type(arg) ~= "string" or arg == "" then
                                    return nil, "Empty URL"
                                end

                                if not compat.IsSupported("Custom Assets") then
                                    return nil, "Missing executor APIs: " .. compat.MissingText("Custom Assets")
                                end
                                local str6 = (arg2 or "EterniumAsset") .. "_" .. HttpService:GenerateGUID(false):gsub("%-", "") .. (arg3 or "")
                                local ok, result = pcall(game.HttpGet, game, arg)
                                if not ok or type(result) ~= "string" or result == "" then
                                    return nil, "Download failed"
                                end

                                if not pcall(writefile, str6, result) then
                                    if delfile then
                                        pcall(delfile, str6)
                                    end

                                    return nil, "File write failed"
                                end

                                tbl7.CustomAssets.Files[str6] = str6
                                local ok2, result2 = pcall(getcustomasset, str6)
                                if not ok2 or not result2 then
                                    tbl12.ClearCustomAsset(str6)
                                    return nil, "Custom asset registration failed"
                                end
                                task.delay(2, tbl12.ClearCustomAsset, str6)
                                return result2, str6
                            end

                            tbl12.ClearCustomAsset = function(arg)
                                local v24 = tbl7.CustomAssets.Files[arg]

                                if v24 and delfile then
                                    pcall(delfile, v24)
                                end

                                tbl7.CustomAssets.Files[arg] = nil
                            end

                            tbl12.ClearCustomAssets = function()
                                for k in pairs(tbl7.CustomAssets.Requests) do
                                    local requests = tbl7.CustomAssets.Requests
                                    requests[k] = requests[k] + 1
                                end

                                for k in pairs(tbl7.CustomAssets.Files) do
                                    tbl12.ClearCustomAsset(k)
                                end
                            end

                            tbl12.SetCursorIconColor = function(cursorIconColor)
                                tbl9.CursorIconColor = cursorIconColor
                                local cursorIconImage = tbl7.CursorIconImage

                                if not (cursorIconImage and cursorIconImage.Parent) then
                                    for _, v24 in lib.ScreenGui:QueryDescendants("ImageLabel") do
                                        local parent2 = v24.Parent

                                        if v24.ZIndex == 3 and parent2 and parent2:IsA("GuiObject") and parent2.ZIndex == 11000 then
                                            tbl7.CursorIconImage = v24
                                            cursorIconImage = v24
                                            break
                                        end
                                    end
                                end

                                if cursorIconImage then
                                    cursorIconImage.ImageColor3 = cursorIconColor
                                end
                            end

                            tbl12.ResolveAssetInput = function(arg, arg2, arg3, arg4, arg5, arg6)
                                local match = tostring(arg or ""):match("^%s*(.-)%s*$")
                                local customAssets = tbl7.CustomAssets
                                customAssets.Requests[arg2] = (customAssets.Requests[arg2] or 0) + 1
                                local v24 = customAssets.Requests[arg2]

                                if match == "" then
                                    tbl12.ClearCustomAsset(arg2)
                                    arg4(arg5)
                                    return
                                end

                                local str6 = match:lower()
                                local match2 = match:match("^%d+$") or str6:match("^rbxassetid://(%d+)$")

                                if not match2 and str6:find("roblox.com", 1, true) then
                                    match2 = str6:match("[?&]id=(%d+)") or str6:match("/asset/(%d+)") or str6:match("/library/(%d+)")
                                end

                                if match2 then
                                    tbl12.ClearCustomAsset(arg2)
                                    local num

                                    if arg6 then
                                        num = tonumber(match2)
                                    else
                                        num = "rbxassetid://" .. match2
                                    end

                                    arg4(num, false)
                                    return
                                end

                                local str7

                                if arg3 == "sound" then
                                    str7 = ".mp3"
                                else
                                    str7 = "image"
                                end

                                if not str6:match("^https?://") or arg3 == "sound" and not str6:match("%.mp3[?#]?.*$") then
                                    local v25 = fn18
                                    local str8 = ("Enter a Roblox %* ID or a direct %* link."):format(arg3, str7)
                                    v25(str8)
                                    return
                                end

                                local str8 = ".mp3"

                                if arg3 ~= "sound" then
                                    local match3 = (str6:match("^[^?#]+") or str6):match("%.([%w]+)$")

                                    if match3 ~= "png" and match3 ~= "jpg" and match3 ~= "jpeg" and match3 ~= "webp" then
                                        match3 = "png"
                                    end

                                    str8 = "." .. match3
                                end

                                task.spawn(function()
                                    local v25, v26 = tbl12.LoadCustomAsset(match, "Eternium" .. arg2, str8)

                                    if v24 ~= customAssets.Requests[arg2] or flag11 then
                                        v25 = v25 and v26

                                        if v25 then
                                            tbl12.ClearCustomAsset(v26)
                                        end

                                        return
                                    end

                                    if not v25 then
                                        local str9 = arg2:gsub("(%l)(%u)", "%1 %2")
                                        local v27 = fn18
                                        local str10 = ("Couldn't load the %*: %*."):format(str9:lower(), v26)
                                        v27(str10)
                                        return
                                    end

                                    tbl12.ClearCustomAsset(arg2)
                                    customAssets.Files[arg2] = v26
                                    arg4(v25, true)
                                end)
                            end

                            tbl12.Char = function(arg)
                                if arg == nil then
                                    arg = localPlayer
                                end

                                if arg then
                                    if obj[arg] then
                                        local character = obj[arg].Character
                                        local rootPart = obj[arg].RootPart
                                        local humanoid = obj[arg].Humanoid
                                        if character and character.Parent and rootPart and rootPart.Parent and humanoid and humanoid.Parent then
                                            return character, rootPart, humanoid
                                        end
                                        obj[arg] = nil
                                    end

                                    local character = arg.Character

                                    if character then
                                        local realHrp = character:FindFirstChild("realHrp") or character:FindFirstChild("HumanoidRootPart")
                                        local humanoid = character:FindFirstChild("Humanoid")
                                        obj[arg] = { Character = character, RootPart = realHrp, Humanoid = humanoid }
                                        return character, realHrp, humanoid
                                    end
                                end
                            end
                        end
                    end

                    do
                        tbl12.ToggleMotor6D = function(arg, enabled, arg2)
                            if not arg then
                                return
                            end
                            local humanoid = arg:FindFirstChild("Humanoid")
                            local torso = arg:FindFirstChild("Torso")
                            humanoid = humanoid and humanoid:FindFirstChild("Ragdolled")
                            if not torso or not humanoid then
                                return
                            end

                            if not humanoid.Value then
                                for _, v24 in torso:GetChildren() do
                                    if v24:IsA("Motor6D") then
                                        v24.Enabled = enabled
                                    end
                                end
                            end

                            if arg2 and (enabled == false or humanoid.Value) then
                                for _, v24 in { "Left Leg", "Right Leg", "Left Arm", "Right Arm", "Head" }, nil, nil do
                                    local ballSocketConstraint = arg:FindFirstChild(v24)
                                    ballSocketConstraint = ballSocketConstraint and ballSocketConstraint:FindFirstChild("BallSocketConstraint")

                                    if ballSocketConstraint then
                                        ballSocketConstraint.Enabled = enabled
                                    end
                                end
                            end
                        end

                        tbl12.RepositionLimbs = function(arg, arg2)
                            local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart")
                            local torso = arg:FindFirstChild("Torso")
                            if not humanoidRootPart or not torso then
                                return
                            end
                            local neck = torso:FindFirstChild("Neck")
                            if neck and neck.Enabled then
                                return
                            end
                            local lookVector = humanoidRootPart.CFrame.LookVector
                            local vector = Vector3.new(lookVector.X, 0, lookVector.Z)
                            if vector.Magnitude < 0.001 then
                                return
                            end
                            local cframe = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + vector.Unit)

                            for k, v24 in pairs(tbl7.LimbOffsetsRL) do
                                local v25 = arg:FindFirstChild(k)

                                if v25 and v25:IsA("BasePart") then
                                    local cFrame2 = cframe * v24

                                    if v25.CFrame ~= cFrame2 then
                                        v25.CFrame = cFrame2
                                    end

                                    if arg2 then
                                        tbl12.ResetVelocity(v25)
                                    end
                                end
                            end
                        end

                        bodyVelocity = nil
                        bodyGyro = nil
                        v23 = nil

                        tbl12.StopFly = function()
                            if bodyVelocity then
                                bodyVelocity:Destroy()
                                bodyVelocity = nil
                            end

                            if bodyGyro then
                                bodyGyro:Destroy()
                                bodyGyro = nil
                            end

                            local v24, v25, v26 = tbl12.Char()

                            if v26 then
                                v26.PlatformStand = false
                            end
                        end

                        tbl12.StartFly = function(parent2)
                            bodyGyro = Instance.new("BodyGyro")
                            bodyGyro.P = 90000
                            bodyGyro.D = 1000
                            bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                            bodyGyro.CFrame = parent2.CFrame
                            bodyGyro.Parent = parent2
                            bodyVelocity = Instance.new("BodyVelocity")
                            bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                            bodyVelocity.Velocity = Vector3.zero
                            bodyVelocity.Parent = parent2
                        end

                        tbl12.LightPhysicalProperties = PhysicalProperties.new(0.01, 0.01, 0.01, 0.01, 0.01)

                        tbl12.ToggleCollisions = function(arg, canCollide, arg2, arg3)
                            if canCollide == nil then
                                canCollide = false
                            end

                            local lightPhysicalProperties

                            if arg3 then
                                lightPhysicalProperties = tbl12.LightPhysicalProperties
                            else
                                lightPhysicalProperties = nil
                            end

                            for _, child in pairs(arg:GetChildren()) do
                                if child:IsA("BasePart") then
                                    local flag12

                                    if canCollide then
                                        flag12 = child.Name == "Torso" or child.Name == "Head"
                                    else
                                        flag12 = canCollide
                                    end

                                    if flag12 then
                                        if child.CanCollide ~= canCollide then
                                            child.CanCollide = canCollide
                                        end
                                    elseif not canCollide then
                                        if child.CanCollide ~= canCollide then
                                            child.CanCollide = canCollide
                                        end

                                        if not arg2 then
                                            local ragdollLimbPart = child:FindFirstChild("RagdollLimbPart")

                                            if ragdollLimbPart and ragdollLimbPart.CanCollide then
                                                ragdollLimbPart.CanCollide = false
                                            end
                                        end
                                    end

                                    if child.Name ~= "HumanoidRootPart" and child.CustomPhysicalProperties ~= lightPhysicalProperties then
                                        child.CustomPhysicalProperties = lightPhysicalProperties
                                    end
                                end
                            end
                        end

                        tbl12.CreateAlign = function(parent2, arg)
                            local attachment = Instance.new("Attachment")
                            attachment.Name = "RSC"
                            attachment.Parent = parent2
                            local alignPosition = Instance.new("AlignPosition")
                            alignPosition.Mode = 0
                            alignPosition.Name = "RSC"
                            alignPosition.MaxForce = math.huge
                            alignPosition.Responsiveness = 200
                            alignPosition.Parent = parent2
                            alignPosition.Attachment0 = attachment

                            alignPosition.Destroying:Once(function()
                                if attachment then
                                    attachment:Destroy()
                                end
                            end)

                            if arg then
                                local alignOrientation = Instance.new("AlignOrientation")
                                alignOrientation.Mode = 0
                                alignOrientation.Name = "RSC"
                                alignOrientation.MaxTorque = math.huge
                                alignOrientation.Responsiveness = 200
                                alignOrientation.Parent = parent2
                                alignOrientation.Attachment0 = attachment

                                alignOrientation.Destroying:Once(function()
                                    if attachment then
                                        attachment:Destroy()
                                    end
                                end)

                                return alignPosition, alignOrientation
                            end

                            return alignPosition
                        end

                        tbl12.ResetVelocity = function(arg)
                            if not arg or not arg:IsA("BasePart") then
                                return false
                            end

                            if arg.AssemblyAngularVelocity ~= Vector3.zero then
                                arg.AssemblyAngularVelocity = Vector3.zero
                            end

                            if arg.AssemblyLinearVelocity ~= Vector3.zero then
                                arg.AssemblyLinearVelocity = Vector3.zero
                            end

                            return true
                        end

                        tbl12.Teleport = function(arg, cFrame2, arg2, arg3)
                            if not arg or not arg:IsA("BasePart") or not cFrame2 then
                                return false
                            end
                            local v24 = tbl12.Char()
                            local v25 = v24 and arg:IsDescendantOf(v24)

                            if typeof(cFrame2) == "CFrame" then
                                if arg2 then
                                    cFrame2 *= arg2
                                end
                            elseif typeof(cFrame2) == "Vector3" then
                                local cframe = CFrame.new

                                if arg2 then
                                    cFrame2 += arg2.Position
                                end

                                cFrame2 = cframe(cFrame2)
                            else
                                if not (typeof(cFrame2) == "Instance" and cFrame2:IsA("BasePart")) then
                                    return false
                                end

                                if arg2 then
                                    cFrame2 = cFrame2.CFrame * arg2
                                else
                                    cFrame2 = cFrame2.CFrame
                                end
                            end

                            if v25 and (arg.Name == "HumanoidRootPart" or arg.Name == "Torso") and tbl7.States["Anti Grab"] then
                                v22 = cFrame2
                            end

                            if arg.CFrame ~= cFrame2 then
                                arg.CFrame = cFrame2
                            end

                            if arg3 ~= false then
                                tbl12.ResetVelocity(arg)
                            end

                            return true
                        end

                        tbl12.PivotTo = function(arg, arg2, arg3, arg4)
                            if not arg or not arg:IsA("Model") or typeof(arg2) ~= "CFrame" then
                                return false
                            end
                            local n36 = arg2 * arg:GetPivot():Inverse()
                            arg3 = arg3 or arg:QueryDescendants("BasePart")
                            arg4 = arg4 or {}
                            table.clear(arg4)

                            for i, v24 in ipairs(arg3) do
                                local assemblyRootPart = v24:IsDescendantOf(arg) and v24.AssemblyRootPart

                                if assemblyRootPart and not v24.Anchored and not assemblyRootPart.Anchored then
                                    arg4[i] = n36 * v24.CFrame
                                end
                            end

                            for k, v24 in pairs(arg4) do
                                arg3[k].CFrame = v24
                            end

                            return true
                        end

                        tbl12.BPTeleport = function(arg, position)
                            local primaryPart

                            if arg:IsA("Model") then
                                primaryPart = arg.PrimaryPart
                            else
                                primaryPart = arg
                            end

                            if not primaryPart then
                                return
                            end
                            local bodyPosition = primaryPart:FindFirstChildOfClass("BodyPosition")

                            if bodyPosition then
                                bodyPosition:Destroy()
                            end

                            local bodyPosition2 = Instance.new("BodyPosition")
                            bodyPosition2.Position = position
                            bodyPosition2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyPosition2.D = 250
                            bodyPosition2.Parent = primaryPart
                            tbl12.ResetVelocity(arg)

                            task.delay(1, function()
                                bodyPosition2:Destroy()
                            end)
                        end

                        tbl12.GetMagnitude = function(arg, arg2)
                            if not arg or not arg2 then
                                return
                            end
                            return (arg.Position - arg2.Position).Magnitude
                        end

                        tbl12.GetClosestPlayer = function(arg)
                            local huge = math.huge
                            local v24 = nil

                            for _, v25 in pairs(tbl7.PlayerList) do
                                local v26, v27 = tbl12.Char(v25)

                                if v27 then
                                    local magnitude = (v27.Position - arg.Position).Magnitude

                                    if magnitude < huge then
                                        huge = magnitude
                                        v24 = v25
                                    end
                                end
                            end

                            return v24, huge
                        end

                        tbl12.OwnedPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            for _, child in ipairs(plots:GetChildren()) do
                                local plotSign = child:FindFirstChild("PlotSign")
                                if not plotSign then
                                    continue
                                end
                                local thisPlotsOwners = plotSign:FindFirstChild("ThisPlotsOwners")
                                if not thisPlotsOwners then
                                    continue
                                end

                                for _, child2 in pairs(thisPlotsOwners:GetChildren()) do
                                    if child2.Value == arg.Name then
                                        return child
                                    end
                                end
                            end
                        end

                        tbl12.WhichPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            for _, child in pairs(plots:GetChildren()) do
                                local plotArea = child:FindFirstChild("PlotArea")
                                if not plotArea then
                                    continue
                                end
                                local partsInPart = workspace:GetPartsInPart(plotArea)

                                for _, v24 in pairs(partsInPart) do
                                    if getPlayerFromCharacter(v24.Parent) == arg then
                                        local inOwnedPlot2 = arg:FindFirstChild("InOwnedPlot")
                                        return child, inOwnedPlot2 and inOwnedPlot2.Value
                                    end
                                end
                            end
                        end

                        tbl12.CheckPlot = function(arg)
                            local tbl16 = {}
                            local plotArea = arg:FindFirstChild("PlotArea")
                            if not plotArea then
                                return
                            end

                            for _, v24 in pairs(workspace:GetPartsInPart(plotArea)) do
                                local playerFromCharacter = getPlayerFromCharacter(v24.Parent)

                                if playerFromCharacter and not tbl16[playerFromCharacter] and playerFromCharacter:FindFirstChild("InOwnedPlot") and playerFromCharacter.InOwnedPlot.Value == true then
                                    tbl16[playerFromCharacter] = true
                                end
                            end

                            if not next(tbl16) then
                                return nil
                            end
                            return true, tbl16
                        end

                        tbl12.BreakPlot = function(arg)
                            local inPlot2 = nil

                            if arg:IsA("Player") then
                                inPlot2 = arg:FindFirstChild("InPlot")
                                if not inPlot2 then
                                    return
                                end
                                arg = tbl12.WhichPlot(arg)
                                if not arg then
                                    return
                                end
                            end

                            if tbl7.BrokenPlots[arg.Name] then
                                return true
                            end
                            local plotArea = arg:FindFirstChild("PlotArea")
                            if not plotArea then
                                return
                            end
                            local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
                            if not NinjaShuriken then
                                return
                            end
                            local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 0.4)
                            local stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 0.4)
                            local cframe = CFrame.new(1099511627776, 1099511627776, 1099511627776)

                            if arg.Name == "Plot5" then
                                cframe = CFrame.new(2147483648, 2147483648, 2147483648)
                            end

                            if not stickyWeld or not tbl12.SNO(stickyPart) then
                                return
                            end
                            tbl11.StickyPartEvent:FireServer(stickyPart, plotArea, cframe)
                            local now3 = tick()

                            while true do
                                task.wait()
                                if not (stickyWeld.Part1 == plotArea and (not inPlot2 or not inPlot2.Value) or not stickyWeld.Parent or tick() - now3 > 0.8) then
                                    continue
                                end
                                break
                            end

                            if not stickyWeld.Parent or stickyWeld.Part1 ~= plotArea or inPlot2 and inPlot2.Value == true then
                                if NinjaShuriken then
                                    tbl12.DestroyToy(NinjaShuriken)
                                end

                                return false
                            end

                            tbl7.BrokenPlots[arg.Name] = NinjaShuriken

                            NinjaShuriken.Destroying:Once(function()
                                tbl7.BrokenPlots[arg.Name] = nil
                            end)

                            return NinjaShuriken
                        end

                        tbl12.DestroyPlot = function(arg)
                            local plotItems = workspace:FindFirstChild("PlotItems")
                            if not plotItems then
                                return
                            end
                            local v24 = plotItems:FindFirstChild(arg)
                            if not v24 or not next(v24:GetChildren()) then
                                return
                            end
                            local YouDecoy = tbl12.SpawnToy("YouDecoy")
                            if not YouDecoy then
                                return
                            end
                            YouDecoy.Name = "HouseBreakerRSC"
                            local humanoidRootPart = YouDecoy:WaitForChild("HumanoidRootPart", 0.4)
                            if not humanoidRootPart or not tbl12.SNO(humanoidRootPart) then
                                tbl12.DestroyToy(YouDecoy)
                                return false
                            end
                            tbl12.RNO(humanoidRootPart)
                            local bodyVelocity2 = Instance.new("BodyVelocity")
                            bodyVelocity2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyVelocity2.Velocity = Vector3.zero
                            bodyVelocity2.Parent = humanoidRootPart
                            local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
                            bodyAngularVelocity.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                            bodyAngularVelocity.AngularVelocity = Vector3.new(500000, 500000, 500000)
                            bodyAngularVelocity.Parent = humanoidRootPart

                            for _, child in ipairs(v24:GetChildren()) do
                                if not (not child:IsA("Model") or not YouDecoy.Parent) then
                                    local primaryPart = child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")

                                    if primaryPart then
                                        local now3 = tick()

                                        repeat
                                            humanoidRootPart.CFrame = primaryPart.CFrame
                                            task.spawn(tbl12.RepositionLimbs, YouDecoy, true)
                                            RunService.Heartbeat:Wait()
                                        until tick() - now3 > 0.25
                                    end
                                end
                            end

                            bodyVelocity2:Destroy()
                            bodyAngularVelocity:Destroy()
                            tbl12.DestroyToy(YouDecoy)
                        end

                        tbl12.ClaimPlot = function(arg)
                            local plots = workspace:FindFirstChild("Plots")
                            if not plots then
                                return
                            end

                            if tbl12.OwnedPlot(localPlayer) then
                                return
                            end
                            local v24 = plots:FindFirstChild(arg)
                            if not v24 then
                                return
                            end

                            if tbl12.CheckPlot(v24) then
                                return
                            end
                            local plotSign = v24:FindFirstChild("PlotSign")
                            if not plotSign then
                                return
                            end
                            local sign = plotSign:FindFirstChild("Sign")
                            if not sign then
                                return
                            end
                            local plus = sign:FindFirstChild("Plus")
                            if not plus then
                                return
                            end
                            local plusGrabPart = plus:FindFirstChild("PlusGrabPart")
                            if not plusGrabPart then
                                return
                            end
                            tbl12.SNO(plusGrabPart)
                            return plusGrabPart:FindFirstChild("AnchoredPartGrab") and plusGrabPart.AnchoredPartGrab.Value == localPlayer.Name
                        end

                        tbl12.IsNetworkOwner = function(arg)
                            if not (arg and arg:IsA("BasePart")) then
                                return
                            end
                            local assemblyRootPart = arg.AssemblyRootPart or arg
                            return not assemblyRootPart.Anchored and assemblyRootPart.ReceiveAge == 0
                        end

                        tbl12.IsPartOwner = function(arg)
                            if not (arg and arg:IsA("BasePart")) then
                                return
                            end
                            local v24 = tbl7.PartOwnerCache[arg]
                            if v24 and v24.Parent then
                                return v24.Value == localPlayer.Name
                            end
                            local parent2 = arg.Parent
                            local head = arg.Name == "HumanoidRootPart" and parent2 and parent2:FindFirstChild("Head")
                            head = head and head:FindFirstChild("PartOwner")
                            if head and head.Value == localPlayer.Name then
                                tbl7.PartOwnerCache[arg] = head
                                return true
                            end
                            local partOwner = arg:FindFirstChild("PartOwner")
                            if partOwner and partOwner.Value == localPlayer.Name then
                                tbl7.PartOwnerCache[arg] = partOwner
                                return true
                            end
                            parent2 = parent2 and parent2:FindFirstChild("PartOwner", true)
                            if parent2 then
                                tbl7.PartOwnerCache[arg] = parent2
                                return parent2.Value == localPlayer.Name
                            end
                            return false
                        end

                        tbl12.IsProtectedPlayer = function(arg, arg2)
                            local flag12 = tbl7.AdminImmune[arg] == true

                            if not flag12 then
                                flag12 = arg2 == true and ((tbl8.WhitelistedBypass and tbl7.Whitelisted[arg] == true) or tbl7.ImmunePlayers[arg] == true)
                            end

                            return flag12
                        end

                        tbl12.EterniumTag = "MLN-7f3a91c2e5d8"

                        tbl12.RegisterScriptUser = function(player)
                            if typeof(player) == "Instance" and player:IsA("Player") and player ~= localPlayer then
                                tbl7.EterniumUsers[player] = os.clock()
                            end
                        end

                        tbl12.IsScriptUser = function(player)
                            local lastSeen = tbl7.EterniumUsers[player]

                            return lastSeen ~= nil and os.clock() - lastSeen < 90
                        end

                        do
                            local obj = setmetatable({}, { __mode = "k" })

                            tbl12.GetCustomVelocity = function(arg)
                                local now3 = os.clock()
                                local position = arg.Position
                                local v24 = obj[arg]
                                if not v24 then
                                    obj[arg] = { Position = position, Time = now3, Linear = Vector3.zero }
                                    return Vector3.zero
                                end
                                local n36 = now3 - v24.Time
                                if n36 < 0.001 then
                                    return v24.Linear
                                end
                                local n37 = (position - v24.Position) / n36

                                if n36 > 0.25 or n37.Magnitude > 300 then
                                    v24.Linear = Vector3.zero
                                else
                                    v24.Linear = v24.Linear:Lerp(n37, 1 - math.exp(-n36 * 40))

                                    if v24.Linear.Magnitude < 0.05 then
                                        v24.Linear = Vector3.zero
                                    end
                                end

                                v24.Position = position
                                v24.Time = now3
                                return v24.Linear
                            end
                        end
                    end

                    tbl12.PredictCFrame = function(arg, arg2)
                        local cFrame2 = arg2 or arg.CFrame
                        if not tbl8.PositionPrediction then
                            return cFrame2
                        end
                        local n36 = math.clamp(localPlayer:GetNetworkPing(), 0, 0.35)
                        return cFrame2 + tbl12.GetCustomVelocity(arg) * n36
                    end

                    tbl12.Grab = function(arg, arg2)
                        local v24, v25, v26 = tbl12.Char()
                        if not v25 or not v26 or v26.Health == 0 or not arg or not arg.Parent or not arg:IsA("BasePart") then
                            return
                        end
                        local n36 = (arg2 or v25.CFrame) * CFrame.new(0, 1.593, 0)
                        local cframe = tbl12.PredictCFrame(arg)

                        if not tbl8.DirectGrab then
                            cframe = CFrame.new(n36.Position, cframe.Position)
                        end

                        tbl11.SetNetworkOwner:FireServer(arg, cframe)
                    end

                    tbl12.SNO = function(arg, arg2, arg3)
                        local v24, v25, v26 = tbl12.Char()
                        local head = v24 and v24:FindFirstChild("Head")
                        local ragdolled = v26 and v26:FindFirstChild("Ragdolled")
                        if not (head and ragdolled and v25 and v26 and v26.Health > 0) then
                            return false
                        end

                        if not arg or not arg:IsA("BasePart") or not arg.Parent or tbl12.GetMagnitude(arg, workspace.SpawnLocation) > 10000000 then
                            return false
                        end

                        if tbl12.IsPartOwner(arg) then
                            return true
                        end

                        if tbl7.States.Owning or arg3 and not arg3() then
                            return false
                        end
                        local flag12 = false
                        local cframe = CFrame.new()
                        local cframe2 = CFrame.new()
                        local cframe3 = CFrame.new()
                        local connection = nil

                        if (v25.Position - arg.Position).Magnitude >= 31 then
                            flag12 = true
                        end

                        local flag13 = arg.Name == "HumanoidRootPart" or arg.Name == "Torso"
                        local v27 = nil

                        if flag13 then
                            local v28 = Players:FindFirstChild(arg.Parent.Name)
                            v27 = nil

                            if v28 then
                                local v29, v30, v31 = tbl12.Char(v28)
                                if not v31 or v31.Health == 0 then
                                    return false
                                end
                                local inPlot2 = v28:FindFirstChild("InPlot")
                                inPlot2 = inPlot2 and inPlot2.Value == true
                                v27 = nil

                                if inPlot2 then
                                    v27 = tbl12.BreakPlot(v28)
                                    if not v27 then
                                        return false
                                    end
                                end
                            end
                        end

                        tbl7.States.Owning = true

                        local function fn21()
                            cframe2 = v25.CFrame
                            cframe = head.CFrame
                            cframe3 = v25.CFrame

                            RunService:BindToRenderStep("RSCClient", Enum.RenderPriority.Camera.Value - 1, function()
                                v25.CFrame = cframe2
                                head.CFrame = cframe
                            end)

                            connection = RunService.Heartbeat:Connect(function()
                                cframe2 = v25.CFrame
                                cframe = head.CFrame
                                v25.CFrame = cframe3
                                head.CFrame = cframe3
                            end)
                        end

                        local function fn22()
                            RunService:UnbindFromRenderStep("RSCClient")

                            if connection then
                                connection:Disconnect()
                                connection = nil
                            end

                            head.CFrame = cframe
                            v25.CFrame = cframe2
                        end

                        local ok, result = pcall(function()
                            if flag12 then
                                fn21()
                            end

                            arg2 = arg2 or 0.65
                            local now3 = tick()

                            while not flag11 and arg.Parent and not tbl12.IsPartOwner(arg) and v26.Health ~= 0 and v25.Parent and (not arg3 or arg3()) and tick() - now3 < arg2 do
                                if flag12 then
                                    cframe3 = tbl12.PredictCFrame(arg) - Vector3.new(0, 22, 0)
                                end

                                RunService.Heartbeat:Wait()
                                local grab = tbl12.Grab
                                local v28

                                if flag12 then
                                    v28 = cframe3
                                else
                                    v28 = nil
                                end

                                grab(arg, v28)
                            end
                        end)

                        if flag12 then
                            pcall(fn22)
                        end

                        if v27 then
                            task.delay(1, tbl12.DestroyToy, v27)
                        end

                        tbl7.States.Owning = false
                        if not ok then
                            return nil
                        end
                        return tbl12.IsPartOwner(arg)
                    end

                    tbl12.RNO = function(arg)
                        tbl11.DestroyGrabLine:FireServer(arg)
                    end

                    tbl12.DisableEndGrabEarly = function()
                        local grabEvents = ReplicatedStorage:FindFirstChild("GrabEvents")
                        if not grabEvents then
                            return
                        end
                        local endGrabEarly = grabEvents:FindFirstChild("EndGrabEarly")
                        if endGrabEarly == remoteEvent then
                            return endGrabEarly
                        end

                        if endGrabEarly then
                            endGrabEarly:Destroy()
                        end

                        remoteEvent = Instance.new("RemoteEvent")
                        remoteEvent.Name = "EndGrabEarly"
                        remoteEvent.Parent = grabEvents
                        return remoteEvent
                    end

                    do
                        local function fn21(arg)
                            return #tostring(arg) / 1000000
                        end

                        tbl12.FormatPlayer = function(arg, arg2, arg3)
                            local v24

                            if type(arg) ~= "string" then
                                v24 = arg
                            else
                                v24 = Players:FindFirstChild(arg)
                            end

                            if v24 == nil then
                                return "???"
                            end

                            if v24 == localPlayer and arg3 then
                                return "You"
                            end
                            local str6 = "%*%* (@%*)"
                            local format = str6.format
                            local displayName = v24.DisplayName
                            local str7

                            if arg2 then
                                str7 = "\n"
                            else
                                str7 = ""
                            end

                            return (format(str6, displayName, str7, v24.Name))
                        end

                        tbl12.PacketHandler = function(arg, arg2, arg3)
                            if arg == localPlayer or tbl12.IsScriptUser(arg) then
                                return
                            end

                            if typeof(arg2) ~= "string" and typeof(arg2) ~= "number" then
                                return
                            end
                            local str6 = tostring(arg2)
                            if #str6 < 400 then
                                return
                            end
                            local tbl16 = tbl7.PacketData[arg]

                            if not tbl16 then
                                tbl16 = {}
                                tbl7.PacketData[arg] = tbl16
                            end

                            local now3 = tick()
                            local lastSize = #str6
                            local preview = string.sub(str6, 1, 15)
                            local v24 = tbl12.FormatPlayer(arg)
                            local str7 = string.format("%.2f", fn21(str6))
                            local str8

                            if arg3 == "CGL" then
                                str8 = "Silent"
                            else
                                str8 = "Normal"
                            end

                            local method = str8

                            if not tbl16.IsLagging then
                                tbl16.IsLagging = true
                                tbl16.SizeChanged = false
                                fn18("Player: " .. v24 .. "\n" .. "Status: Started packet lagging\n" .. "Method: " .. method .. "\n" .. "Packet Size: " .. str7 .. " MB\n" .. "Preview: " .. preview, "Packet Lag Detected", nil, 7)
                            end

                            if tbl16.LastSize then
                                local n36 = math.abs(lastSize - tbl16.LastSize)

                                if n36 >= 25000 and not tbl16.SizeChanged then
                                    tbl16.SizeChanged = true
                                    fn18("Player: " .. v24 .. "\n" .. "Status: Packet size changed\n" .. "Method: " .. method .. "\n" .. "New Packet Size: " .. str7 .. " MB\n" .. "Difference: " .. math.floor(n36 / 1024) .. " KB\n" .. "Preview: " .. preview, "Packet Size Changed", nil, 6)
                                end
                            end

                            tbl16.LastTime = now3
                            tbl16.LastSize = lastSize

                            if tbl16.LagCheck then
                                task.cancel(tbl16.LagCheck)
                            end

                            tbl16.LagCheck = task.delay(8, function()
                                if not tbl7.PacketData[arg] then
                                    return
                                end
                                local lastTime = tbl16.LastTime

                                if tick() - lastTime >= 8 then
                                    tbl16.IsLagging = false
                                    tbl16.SizeChanged = false
                                    tbl16.LagCheck = nil
                                    tbl16.LastSize = nil
                                    fn18("Player: " .. v24 .. "\n" .. "Status: Stopped packet lagging\n" .. "Method: " .. method, "Packet Lag Ended")
                                end
                            end)
                        end
                    end

                    tbl12.LineLagHandler = function(arg, lastPart, arg2)
                        if typeof(lastPart) ~= "Instance" or typeof(arg2) ~= "CFrame" or arg == localPlayer or tbl12.IsScriptUser(arg) then
                            return
                        end
                        local tbl16 = tbl7.LineData[arg]

                        if not tbl16 then
                            tbl16 = {
                                Count = 0,
                                FirstTime = 0,
                                LastPart = nil,
                                PartSwitches = 0,
                                IsLagging = false,
                                LastTime = 0,
                                Initialized = false,
                                NotificationCooldown = 0,
                            }

                            tbl7.LineData[arg] = tbl16
                        end

                        local n36 = 2
                        local n37 = 3
                        local now3 = tick()
                        local v24 = tbl12.FormatPlayer(arg)

                        if not tbl16.Initialized then
                            tbl16.FirstTime = now3
                            tbl16.Initialized = true
                            return
                        end

                        if now3 - tbl16.FirstTime < 1 then
                            return
                        end
                        local position = arg2.Position
                        local n38 = math.abs(position.X) + math.abs(position.Y) + math.abs(position.Z)
                        local flag12 = lastPart and lastPart:IsA("BasePart") and lastPart.CanQuery == false

                        if tbl16.LastPart and tbl16.LastPart ~= lastPart then
                            tbl16.PartSwitches = tbl16.PartSwitches + 1
                        end

                        tbl16.LastPart = lastPart

                        if now3 - tbl16.FirstTime > 2 then
                            tbl16.FirstTime = now3
                            tbl16.Count = 0
                            tbl16.PartSwitches = 0
                        end

                        tbl16.Count = tbl16.Count + 1
                        tbl16.LastTime = now3

                        if tbl16.Count >= 20 and (n38 > 10000 or tbl16.PartSwitches >= 10 or flag12) and not tbl16.IsLagging and now3 - tbl16.NotificationCooldown >= n37 then
                            tbl16.IsLagging = true
                            tbl16.NotificationCooldown = now3
                            fn18("Player: " .. v24 .. "\nStatus: Line lag started", "Line Lag Detected")
                        end

                        if tbl16.LagCheck then
                            task.cancel(tbl16.LagCheck)
                            tbl16.LagCheck = nil
                        end

                        if tbl16.IsLagging then
                            tbl16.LagCheck = task.delay(2, function()
                                if not tbl7.LineData[arg] then
                                    return
                                end

                                if not tbl16.IsLagging then
                                    return
                                end

                                if tick() - (tbl16.LastTime or 0) >= n36 then
                                    tbl16.IsLagging = false
                                    tbl16.Count = 0
                                    tbl16.PartSwitches = 0
                                    local notificationCooldown = tbl16.NotificationCooldown

                                    if tick() - notificationCooldown >= n37 then
                                        tbl16.NotificationCooldown = tick()
                                        fn18("Player: " .. v24 .. "\nStatus: Line lag stopped", "Line Lag Ended")
                                    end
                                end
                            end)
                        end
                    end

                    tbl12.QueueTeleport = function(antiLag, reload)
                        local queue = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
                        if type(queue) ~= "function" then
                            if reload then fn18("This executor does not support queue_on_teleport") end
                            return false
                        end
                        if reload and not reloadPath then
                            fn18("Local reload is unavailable: file persistence failed")
                            return false
                        end
                        local source = string.format([[
repeat task.wait() until game:IsLoaded()
local player = game:GetService("Players").LocalPlayer
if not player then return end
local scripts = player:WaitForChild("PlayerScripts", 15)
if scripts then
    for _, name in ipairs({"CharacterAndBeamMove", "StickyPartsTouchDetection"}) do
        local item = scripts:WaitForChild(name, 10)
        if item then item.Enabled = not %s end
    end
end
if %s then
    local env = getgenv and getgenv() or _G
    env.EterniumRunning = false
    env.EterniumStarting = false
    local source = assert(readfile, "readfile unavailable")(%q)
    local run, message = loadstring(source, "@Eternium")
    assert(run, message)
    run()
end
]], tostring(antiLag == true), tostring(reload == true), reloadPath or "")
                        local ok, err = pcall(queue, source)
                        if not ok then fn18("Unable to queue teleport: " .. tostring(err)) end
                        return ok
                    end

                    tbl12.Rejoin = function(arg, arg2)
                        if not jobId or jobId == "" then
                            fn18("Job ID not found! This might be because your executor is protecting you from other people joining your server. Couldn't rejoin")
                            return
                        end
                        tbl12.QueueTeleport(arg, arg2)

                        if #tbl7.PlayerList <= 1 then
                            localPlayer:Kick("\nRejoining...")
                            task.wait()
                            TeleportService:Teleport(placeId, localPlayer)
                        else
                            TeleportService:TeleportToPlaceInstance(placeId, jobId, localPlayer)
                        end
                    end

                    tbl10.Compact = function(arg)
                        local items = {}
                        local tail = 0

                        for i = arg.Head, arg.Tail do
                            local v24 = arg.Items[i]

                            if v24 then
                                tail += 1
                                items[tail] = v24
                            end
                        end

                        arg.Items = items
                        arg.Head = 1
                        arg.Tail = tail
                    end

                    tbl10.Enqueue = function(arg, arg2, arg3, arg4)
                        if not (arg and arg2 and arg3) then
                            return
                        end
                        arg4 = arg4 or arg
                        local tbl16 = tbl10.Workers[arg]

                        if not tbl16 then
                            tbl16 = { Items = {}, Pending = {}, Head = 1, Tail = 0, Running = false }
                            tbl10.Workers[arg] = tbl16
                        end

                        local n36 = tbl10.Generations[arg4] or 0
                        local v24 = tbl16.Pending[arg3]
                        if v24 and v24.Owner == arg4 and v24.Epoch == tbl10.Epoch and v24.Generation == n36 then
                            return
                        end
                        local tbl17 = { Callback = arg2, Player = arg3, Owner = arg4, Epoch = tbl10.Epoch, Generation = n36 }
                        tbl16.Tail = tbl16.Tail + 1
                        tbl16.Items[tbl16.Tail] = tbl17
                        tbl16.Pending[arg3] = tbl17
                        if tbl16.Running then
                            return
                        end
                        tbl16.Running = true

                        task.spawn(function()
                            while not flag11 do
                                local v25 = tbl16.Items[tbl16.Head]

                                if v25 then
                                    tbl16.Items[tbl16.Head] = nil
                                    tbl16.Head = tbl16.Head + 1
                                    local flag12 = v25.Epoch == tbl10.Epoch

                                    if flag12 then
                                        flag12 = v25.Generation == (tbl10.Generations[v25.Owner] or 0)
                                    end

                                    if flag12 and v25.Player.Parent then
                                        local ok, result = pcall(v25.Callback, v25.Player)

                                        if not ok then
                                        end

                                        task.wait()
                                    end

                                    if tbl16.Pending[v25.Player] == v25 then
                                        tbl16.Pending[v25.Player] = nil
                                    end

                                    if tbl16.Head > 128 and tbl16.Head > tbl16.Tail / 2 then
                                        tbl10.Compact(tbl16)
                                    end

                                    continue
                                end

                                break
                            end

                            tbl16.Items = {}
                            tbl16.Pending = {}
                            tbl16.Head = 1
                            tbl16.Tail = 0
                            tbl16.Running = false
                        end)
                    end

                    tbl10.Cancel = function(arg)
                        tbl10.Generations[arg] = (tbl10.Generations[arg] or 0) + 1
                    end

                    tbl10.CancelAll = function()
                        tbl10.Epoch = tbl10.Epoch + 1

                        for _, worker in pairs(tbl10.Workers) do
                            worker.Pending = {}
                        end
                    end

                    tbl12.IsTerminalDisconnect = function()
                        local ok, result = pcall(GuiService.GetErrorCode, GuiService)

                        if not ok then
                            ok, result = pcall(GuiService.GetErrorType, GuiService)
                        end

                        if not ok then
                            return false
                        end
                        local value

                        if typeof(result) == "EnumItem" then
                            value = result.Value
                        else
                            value = tonumber(result)
                        end

                        return value ~= nil and value >= Enum.ConnectionError.DisconnectErrors.Value and value < Enum.ConnectionError.PlacelaunchErrors.Value
                    end

                    tbl12.TweenFOV = function(arg, arg2)
                        if tween then
                            tween:Cancel()
                            tween = nil
                        end

                        local n36 = math.clamp(arg, 1, 120)
                        tween = TweenService:Create(currentCamera, TweenInfo.new(arg2 or 0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { FieldOfView = n36 })
                        tween:Play()
                        return tween
                    end
                end

                do
                    tbl12.SetFOV = function(arg, arg2)
                        if arg2 then
                            tbl9.ZoomFOV = math.clamp(arg, tbl9.ZoomMinFOV, tbl9.ZoomMaxFOV)
                            return tbl12.TweenFOV(tbl9.ZoomFOV, 0.2)
                        end
                        fieldOfView = math.clamp(arg, 30, 120)
                        if not tbl8.Zoom then
                            return tbl12.TweenFOV(fieldOfView, 0.25)
                        end
                    end

                    tbl12.UpdateZoomCamera = function(arg)
                        if flag11 then
                            pcall(function()
                                RunService:UnbindFromRenderStep("RSCZoom")
                            end)

                            return
                        end

                        if not tbl8.Zoom or currentCamera.CameraType == Enum.CameraType.Scriptable then
                            cFrame = nil
                            return
                        end
                        local cFrame2 = currentCamera.CFrame
                        if not cFrame then
                            cFrame = cFrame2
                            return
                        end
                        cFrame = cFrame:Lerp(cFrame2, math.clamp(1 - math.exp(-(tbl9.ZoomCameraSmoothness or 14) * (arg or 0.016666666666666666)), 0, 1))
                        currentCamera.CFrame = cFrame
                    end

                    pcall(function()
                        RunService:UnbindFromRenderStep("RSCZoom")
                    end)

                    do
                        local v24 = nil
                        local v25 = nil
                        local v26 = nil
                        local v27 = nil
                        local v28 = nil
                        local v29 = nil

                        local function createPart(name)
                            local part4 = Instance.new("Part")
                            part4.Name = name
                            part4.Anchored = true
                            part4.CanCollide = false
                            part4.CanQuery = false
                            part4.CanTouch = false
                            local smoothPlastic = Enum.Material.SmoothPlastic
                            part4.CastShadow = false
                            part4.Transparency = 0.5
                            part4.Material = smoothPlastic
                            part4.Parent = workspace
                            return part4
                        end

                        local function fn21(arg, arg2, arg3)
                            local v30 = createPart(arg)
                            v30.Size = Vector3.one * 0.05
                            v30.Transparency = 1
                            local tbl16 = {}
                            local tbl17 = {}

                            for i = 1, 3 do
                                local tbl18 = {}

                                for i2 = 1, 24 do
                                    local n36 = (i2 - 1) / 24 * 3.1415926535897931 * 2
                                    local n37 = math.cos(n36) * arg2
                                    local n38 = math.sin(n36) * arg2
                                    local attachment = Instance.new("Attachment", v30)
                                    local vector

                                    if i == 1 then
                                        vector = Vector3.new(n37, n38, 0)
                                    elseif i == 2 then
                                        vector = Vector3.new(n37, 0, n38)
                                    else
                                        vector = Vector3.new(0, n37, n38)
                                    end

                                    attachment.Position = vector
                                    tbl18[i2] = attachment
                                    tbl16[#tbl16 + 1] = { attachment, i, n36 }
                                end

                                for i2 = 1, 24 do
                                    local beam = Instance.new("Beam", v30)
                                    local v31 = tbl18[i2]
                                    local v32 = tbl18[i2 % 24 + 1]
                                    beam.Attachment0 = v31
                                    beam.Attachment1 = v32
                                    local colorSequence = ColorSequence.new(arg3)
                                    local numberSequence = NumberSequence.new(0.5)
                                    beam.Color = colorSequence
                                    beam.Transparency = numberSequence
                                    local wrap = Enum.TextureMode.Wrap
                                    beam.Texture = tbl7.LineTypes.Dots
                                    beam.TextureMode = wrap
                                    beam.TextureLength = 0.75
                                    beam.Width0 = 0.12
                                    beam.Width1 = 0.12
                                    beam.FaceCamera = true
                                    tbl17[#tbl17 + 1] = beam
                                end
                            end

                            return v30, tbl16, tbl17
                        end

                        tbl12.UpdateAuraVisuals = function()
                            local v30
                            v30, v30 = tbl12.Char()
                            if not v30 then
                                return
                            end

                            if v24 then
                                v24.CFrame = CFrame.new(v30.Position)
                            end

                            if v25 then
                                v25.CFrame = CFrame.new(v30.Position)
                            end
                        end

                        tbl12.UpdateAuraVisualSettings = function()
                            local function fn22(arg, arg2, arg3, arg4)
                                local v30 = ipairs
                                arg2 = arg2 or {}

                                for _, v31 in v30(arg2) do
                                    v31.Color = ColorSequence.new(arg4)
                                end

                                local v31 = ipairs
                                arg = arg or {}

                                for _, v32 in v31(arg) do
                                    local n36 = math.cos(v32[3]) * arg3
                                    local n37 = math.sin(v32[3]) * arg3
                                    local v33 = v32[1]
                                    local vector

                                    if v32[2] == 1 then
                                        vector = Vector3.new(n36, n37, 0)
                                    elseif v32[2] == 2 then
                                        vector = Vector3.new(n36, 0, n37)
                                    else
                                        vector = Vector3.new(0, n36, n37)
                                    end

                                    v33.Position = vector
                                end
                            end

                            fn22(v26, v27, tbl9.AuraDistance, tbl7.AuraVisualSettings.AuraColor)
                            fn22(v28, v29, tbl9.ToyAuraDistance, tbl7.AuraVisualSettings.ToyAuraColor)
                        end

                        tbl12.RefreshAuraVisuals = function()
                            if v24 then
                                v24:Destroy()
                                v24 = nil
                            end

                            if v25 then
                                v25:Destroy()
                                v25 = nil
                            end

                            v26 = nil
                            v27 = nil
                            v28 = nil
                            v29 = nil

                            if tbl8.AuraVisualizer and tbl8.Aura then
                                local AuraRadius, v30, v31 = fn21("AuraRadius", tbl9.AuraDistance, tbl7.AuraVisualSettings.AuraColor)
                                v24 = AuraRadius
                                v26 = v30
                                v27 = v31
                            end

                            if tbl8.ToyAuraVisualizer and tbl8.ToyAuras then
                                local ToyAuraRadius, v30, v31 = fn21("ToyAuraRadius", tbl9.ToyAuraDistance, tbl7.AuraVisualSettings.ToyAuraColor)
                                v25 = ToyAuraRadius
                                v28 = v30
                                v29 = v31
                            end

                            tbl12.UpdateAuraVisualSettings()
                            tbl12.UpdateAuraVisuals()
                            local setRuntimeConnection = tbl12.SetRuntimeConnection
                            local renderStepped = RunService.RenderStepped
                            local v30 = v24
                            local v31

                            if v24 then
                                v31 = v30
                            else
                                v31 = v25
                            end

                            setRuntimeConnection("AuraVisuals", renderStepped, v31, tbl12.UpdateAuraVisuals)
                        end
                    end
                end

                tbl12.ClearAuraVisuals = function()
                    local v24 = tbl8
                    tbl8.AuraVisualizer = false
                    v24.ToyAuraVisualizer = false
                    tbl12.RefreshAuraVisuals()
                end

                tbl12.Ragdoll = function(arg)
                    if not arg or not arg.Parent or tbl7.States.Ragdolling then
                        return
                    end
                    local head = arg:FindFirstChild("Head")
                    local torso = head and arg:FindFirstChild("Torso")
                    local humanoid = torso and arg:FindFirstChild("Humanoid")
                    humanoid = humanoid and humanoid:FindFirstChild("Ragdolled")

                    if humanoid and humanoid.Value == false then
                        tbl7.States.Ragdolling = true
                        local ragdollRSC = v17:FindFirstChild("RagdollRSC") or tbl12.SpawnToy("PalletLightBrown")
                        local soundPart = ragdollRSC and ragdollRSC:WaitForChild("SoundPart", 0.5)
                        local main = soundPart and ragdollRSC:WaitForChild("Main", 0.5)
                        if not main or not tbl12.SNO(soundPart) then
                            tbl7.States.Ragdolling = false
                            return tbl12.DestroyToy(ragdollRSC)
                        end
                        ragdollRSC.Name = "RagdollRSC"

                        for _, child in pairs(ragdollRSC:GetChildren()) do
                            if child:IsA("BasePart") then
                                child.CanCollide = false
                            end
                        end

                        if not main:FindFirstChild("RagdollBP") then
                            local bodyPosition = Instance.new("BodyPosition")
                            bodyPosition.Name = "RagdollBP"
                            bodyPosition.D = 1500
                            bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                            bodyPosition.Position = Vector3.new(0, 100000, 0)
                            bodyPosition.Parent = main
                        end

                        local now3 = tick()

                        while true do
                            soundPart.Position = torso.Position
                            soundPart.Velocity = Vector3.new(0, -10, 0)
                            task.wait(0.1)
                            if not (humanoid.Value or not main.Parent or not arg.Parent or not head:FindFirstChild("PartOwner") or tick() - now3 > 0.5) then
                                continue
                            end
                            break
                        end

                        tbl7.States.Ragdolling = false
                        return humanoid.Value
                    end
                end

                tbl12.RemoveSticky = function(arg, arg2)
                    if not arg or not arg.Parent then
                        return
                    end

                    for _, v24 in pairs(arg:QueryDescendants("BasePart")) do
                        if v24.Parent then
                            for _, v25 in pairs(v24:GetConnectedParts()) do
                                if v25.Name == "StickyPart" then
                                    for _, child in pairs(v25:GetChildren()) do
                                        if child:IsA("TouchInterest") then
                                            child:Destroy()
                                        end
                                    end

                                    local parent2 = v25.Parent and tbl12.FindNicePart(v25.Parent)

                                    if parent2 then
                                        if not parent2:IsDescendantOf(workspace.PlotItems) then
                                            tbl12.Grab(parent2)
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if arg2 then
                        return
                    end
                    local playerFromCharacter = getPlayerFromCharacter(arg)
                    if not playerFromCharacter then
                        return
                    end
                    local v24 = tbl12.GetInventory(playerFromCharacter)
                    if not v24 then
                        return
                    end
                    local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart") or arg:FindFirstChild("Torso")
                    if not humanoidRootPart then
                        return
                    end

                    for _, v25 in v24:GetChildren() do
                        if v25:IsA("Model") then
                            local position = humanoidRootPart.Position

                            if (v25:GetPivot().Position - position).Magnitude < 10 then
                                local v26 = tbl12.FindNicePart(v25)

                                if v26 then
                                    tbl12.ToggleCollisions(v25, false)
                                    tbl12.Grab(v26)

                                    if not v25:FindFirstChild("StickyPart") then
                                        if not v26:FindFirstChild("RscBV") then
                                            local bodyVelocity2 = Instance.new("BodyVelocity")
                                            bodyVelocity2.Velocity = Vector3.new(0, -50000, 0)
                                            bodyVelocity2.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                            bodyVelocity2.Name = "RscBV"
                                            bodyVelocity2.Parent = v26
                                        end

                                        tbl12.PivotTo(v25, CFrame.new(0, -50000, 0))
                                        task.delay(1, tbl12.RNO, v26)
                                    end
                                end
                            end
                        end
                    end
                end

                tbl12.BreakLimb = function(arg, arg2)
                    local flag12 = arg == localPlayer
                    if flag12 and tbl8.GucciAntiGrab then
                        return fn18("Can't break limbs while in Gucci!")
                    end
                    local v24, v25, v26 = tbl12.Char(arg)
                    local ragdolled = v26 and v26:FindFirstChild("Ragdolled")
                    if not (v25 and v26 and v26.Health ~= 0 and ragdolled) then
                        return
                    end
                    local children = v24:GetChildren()
                    local flag13 = false

                    for _, child in ipairs(children) do
                        if child:IsA("BasePart") then
                            if child.Name:find("Arm") and (arg2 == "Arms" or arg2 == "All") or child.Name:find("Leg") and (arg2 == "Legs" or arg2 == "All") then
                                flag13 = true
                                break
                            end
                        end
                    end

                    if not flag13 then
                        return
                    end

                    if flag12 then
                        tbl11.RagdollRemote:FireServer(v25, 0.35)
                        local now3 = tick()

                        while true do
                            task.wait()
                            if not (ragdolled.Value or tick() - now3 > 0.5) then
                                continue
                            end
                            break
                        end
                    elseif not (tbl12.SNO(v25) and tbl12.Ragdoll(v24)) then
                        return
                    end

                    if not ragdolled.Value then
                        return
                    end
                    local cFrame2 = v25.CFrame

                    for _, child in ipairs(children) do
                        if child:IsA("BasePart") then
                            if child.Name:find("Arm") and (arg2 == "Arms" or arg2 == "All") then
                                tbl12.Teleport(child, CFrame.new(0, -100000, 0))
                            elseif child.Name:find("Leg") and (arg2 == "Legs" or arg2 == "All") then
                                tbl12.Teleport(child, CFrame.new(0, -100000, 0))
                            end
                        end
                    end

                    task.wait(0.15)
                    if not v25.Parent then
                        return
                    end

                    if flag12 then
                        tbl12.Grab(v25)
                        task.wait()

                        for _, v27 in children, nil, nil do
                            if v27.Parent then
                                tbl12.ResetVelocity(v27)
                            end
                        end

                        tbl11.RagdollRemote:FireServer(v25, 0)
                    else
                        workspace.FallenPartsDestroyHeight = -10000
                        tbl12.Teleport(v25, CFrame.new(0, -11000, 0))
                        task.wait()
                        local v27 = workspace
                        local fallenPartsDestroyHeight2

                        if tbl8.DestroyVoid then
                            fallenPartsDestroyHeight2 = (0 / 0)
                        else
                            fallenPartsDestroyHeight2 = -100
                        end

                        v27.FallenPartsDestroyHeight = fallenPartsDestroyHeight2

                        if v25.Parent then
                            tbl12.Teleport(v25, cFrame2)

                            for _, v28 in children, nil, nil do
                                if v28.Parent then
                                    tbl12.ResetVelocity(v28)
                                end
                            end

                            RunService.Heartbeat:Wait()

                            for _, v28 in children, nil, nil do
                                if v28.Parent then
                                    tbl12.ResetVelocity(v28)
                                end
                            end

                            if v25.Parent then
                                tbl12.RNO(v25)
                            end
                        end
                    end
                end

                tbl12.UpdateWalkSpeed = function(arg)
                    local v24, v25, v26 = tbl12.Char()
                    local humanoidCreature = parent and parent:FindFirstChild("HumanoidCreature")

                    if v26 and v26.Parent and v26.Health > 0 then
                        if humanoidCreature then
                            humanoidCreature.WalkSpeed = tbl9.WalkSpeed
                            return
                        end

                        if v26.MoveDirection.Magnitude > 0 then
                            v24:TranslateBy(v26.MoveDirection * tbl9.WalkSpeed * arg)
                        end
                    end
                end

                tbl12.UpdateFlight = function()
                    local v24, v25, v26 = tbl12.Char()

                    if not (v24 and v25 and v26 and v26.Health > 0) then
                        if bodyVelocity or bodyGyro then
                            tbl12.StopFly()
                        end

                        return
                    end

                    if not bodyVelocity or bodyVelocity.Parent ~= v25 or not bodyGyro or bodyGyro.Parent ~= v25 then
                        tbl12.StopFly()
                        tbl12.StartFly(v25)
                    end

                    if not v26.Sit then
                        v26.PlatformStand = true
                    end

                    local n36 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        n36 = 1
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        n36 -= 1
                    end

                    local n37 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        n37 = -1
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        n37 += 1
                    end

                    local n38 = 0

                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        n38 = 2
                    end

                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                        n38 -= 2
                    end

                    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
                        local v27 = v23
                        local ControlModule

                        if v23 then
                            ControlModule = v27
                        else
                            ControlModule = require(localPlayer.PlayerScripts:WaitForChild("PlayerModule"):WaitForChild("ControlModule"))
                        end

                        v23 = ControlModule
                        local moveVector = v23:GetMoveVector()
                        n37 += moveVector.X
                        n36 -= moveVector.Z

                        if v26.Jump then
                            n38 += 2
                        end
                    end

                    local n39 = currentCamera.CFrame.RightVector * n37 + currentCamera.CFrame.LookVector * n36 + Vector3.new(0, n38, 0)

                    if n39.Magnitude > 1 then
                        n39 = n39.Unit
                    end

                    local v27 = bodyVelocity
                    local velocity = bodyVelocity.Velocity
                    local lerp = velocity.Lerp
                    local n40 = n39 * tbl9.FlightSpeed * 50
                    local n41

                    if n39.Magnitude > 0 then
                        n41 = 0.22
                    else
                        n41 = 0.12
                    end

                    v27.Velocity = lerp(velocity, n40, n41)
                    bodyGyro.CFrame = currentCamera.CFrame
                end

                do
                    local v24 = nil
                    local flag12 = nil
                    local n36 = nil
                    local num = nil
                    local n37 = nil
                    local n38 = 0
                    tbl12.DesyncSupported = type(sethiddenproperty) == "function" and type(setfflag) == "function" and type(getfflag) == "function"

                    local function fn21(arg)
                        for _, v25 in ipairs({ tostring(arg), arg }) do
                            pcall(setfflag, "S2PhysicsSenderRate", v25)
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")
                            if ok and tonumber(result) == arg then
                                return true
                            end
                        end

                        return false
                    end

                    local function fn22()
                        n38 += 1

                        if v24 and v24.Parent then
                            pcall(sethiddenproperty, v24, "PhysicsRepRootPart", nil)
                        end

                        v24 = nil
                        flag12 = false
                        n36 = 0
                    end

                    local function fn23()
                        tbl12.SetDesync(false)
                        local desyncT = toggles.DesyncT

                        if desyncT then
                            desyncT:SetValue(false)
                        end
                    end

                    tbl12.UpdateDesync = function()
                        if flag11 or not tbl8.Desync then
                            return
                        end
                        local now3 = os.clock()

                        if n37 <= now3 then
                            n37 = now3 + 1
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")
                            if (not ok or tonumber(result) ~= 1000) and not fn21(1000) then
                                return fn23()
                            end
                        end

                        local v25, v26, v27 = tbl12.Char()
                        local flag13 = v25 ~= localPlayer.Character
                        local flag14

                        if flag13 then
                            flag14 = flag13
                        else
                            flag14 = not (v25 and v25.Parent and v26 and v27 and v27.Health > 0)
                        end

                        if flag14 then
                            if v24 then
                                fn22()
                            end

                            return
                        end

                        if v26 ~= v24 then
                            fn22()
                            v24 = v26
                            n36 = now3 + 0.14
                        end

                        if flag12 then
                            return
                        end

                        if now3 < n36 then
                            if not pcall(sethiddenproperty, v24, "PhysicsRepRootPart", v24) then
                                return fn23()
                            end
                            return
                        end

                        flag12 = true
                        local v28 = v24
                        local v29 = n38
                        if not pcall(sethiddenproperty, v28, "PhysicsRepRootPart", nil) then
                            return fn23()
                        end
                        task.wait(0.1)
                        if v29 ~= n38 or flag11 or not tbl8.Desync or v28 ~= v24 then
                            return
                        end

                        if not v28.Parent or v25 ~= localPlayer.Character or v27.Health <= 0 then
                            return fn22()
                        end

                        if not pcall(sethiddenproperty, v28, "PhysicsRepRootPart", v28) then
                            return fn23()
                        end
                        flag12 = false
                        n36 = os.clock() + 0.14
                    end

                    tbl12.SetDesync = function(arg)
                        local desync = arg == true and not flag11 and tbl12.DesyncSupported == true
                        if tbl8.Desync == desync then
                            return
                        end
                        tbl12.SetRuntimeConnection("Desync", nil, false)
                        tbl8.Desync = desync

                        if desync then
                            local ok, result = pcall(getfflag, "S2PhysicsSenderRate")

                            if ok and tonumber(result) then
                                num = tonumber(result)
                            end

                            if num == nil then
                                return fn23()
                            end
                            n37 = os.clock() + 1
                            if not fn21(1000) then
                                return fn23()
                            end
                        else
                            fn22()

                            if num ~= nil then
                                fn21(num)
                            end
                        end

                        tbl12.SetRuntimeConnection("Desync", RunService.Heartbeat, desync, tbl12.UpdateDesync)
                    end
                end
            end

            do
                do
                    do
                        local lookFigures = {
                            Enabled = false,
                            Preview = true,
                            Figure = "Sideways",
                            Clock = 0,
                            Cycle = 0,
                        }

                        local look = ReplicatedStorage.CharacterEvents.Look
                        tbl7.LookFigures = lookFigures

                        tbl12.ClearLookFigureCharacter = function()
                            if lookFigures.Root and lookFigures.Root.Parent then
                                lookFigures.Root.C0 = lookFigures.Saved[2]
                            end

                            local v23 = lookFigures
                            local v24 = lookFigures
                            lookFigures.Character = nil
                            v23.Root = nil
                            v24.Saved = nil
                        end

                        tbl12.UpdateLookFigures = function(arg)
                            if flag11 or not lookFigures.Enabled then
                                return
                            end
                            local v23, rootJoint, v24 = tbl12.Char()
                            local torso = v23 and v23:FindFirstChild("Torso")
                            local neck = torso and torso:FindFirstChild("Neck")
                            rootJoint = rootJoint and rootJoint:FindFirstChild("RootJoint")
                            torso = torso and torso:FindFirstChild("Right Shoulder")
                            if not (v24 and v24.Health > 0 and neck and rootJoint and torso) then
                                return tbl12.ClearLookFigureCharacter()
                            end

                            if lookFigures.Character ~= v23 or lookFigures.Root ~= rootJoint then
                                tbl12.ClearLookFigureCharacter()
                                local v25 = lookFigures
                                local v26 = lookFigures
                                local saved = { neck.C0, rootJoint.C0, torso.C0 }
                                lookFigures.Character = v23
                                v25.Root = rootJoint
                                v26.Saved = saved
                            end

                            local cframe = CFrame.Angles
                            local n36

                            if lookFigures.Figure == "Upside Down" then
                                n36 = 3.1415926535897931
                            else
                                n36 = 1.5707963267948966
                            end

                            local v25 = lookFigures.Saved[2]
                            local n37 = cframe(0, 0, n36) * v25
                            local v26

                            if lookFigures.Preview then
                                v26 = n37
                            else
                                v26 = lookFigures.Saved[2]
                            end

                            if rootJoint.C0 ~= v26 then
                                rootJoint.C0 = v26
                            end

                            lookFigures.Clock = lookFigures.Clock + arg
                            if lookFigures.Clock < 0.05 then
                                return
                            end
                            local v27 = lookFigures
                            local cycle = lookFigures.Cycle % 20 + 1
                            lookFigures.Clock = lookFigures.Clock % 0.05
                            v27.Cycle = cycle
                            look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "high")

                            if lookFigures.Cycle % 5 == 0 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "medium")
                            end

                            if lookFigures.Cycle % 10 == 0 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "low")
                            end

                            if lookFigures.Cycle == 20 then
                                look:FireServer(lookFigures.Saved[1], n37, lookFigures.Saved[3], "lowest")
                            end
                        end

                        tbl12.SetLookFigures = function(arg)
                            local enabled = arg and not flag11
                            if lookFigures.Enabled == enabled then
                                return
                            end
                            lookFigures.Enabled = enabled
                            local antiLag = toggles.AntiLag

                            if enabled then
                                lookFigures.AntiLag = antiLag.Value

                                if not antiLag.Value then
                                    antiLag:SetValue(true)
                                end

                                antiLag:SetDisabled(true)
                                tbl12.UpdateLookFigures(0)
                            else
                                local saved = lookFigures.Character == localPlayer.Character and lookFigures.Saved
                                tbl12.ClearLookFigureCharacter()
                                local v23 = lookFigures
                                lookFigures.Clock = 0
                                v23.Cycle = 0

                                if saved then
                                    for _, v24 in ipairs({ "high", "medium", "low", "lowest" }) do
                                        look:FireServer(saved[1], saved[2], saved[3], v24)
                                    end
                                end

                                antiLag:SetDisabled(false)

                                if antiLag.Value ~= lookFigures.AntiLag then
                                    antiLag:SetValue(lookFigures.AntiLag)
                                end

                                lookFigures.AntiLag = nil
                            end

                            tbl12.SetRuntimeConnection("LookFigures", RunService.Heartbeat, enabled, tbl12.UpdateLookFigures)
                        end
                    end

                    tbl12.AntiGrab = function()
                        if flag11 then
                            return
                        end

                        if isHeld.Value and tbl8.AntiGrab and not tbl7.States["Anti Grab"] then
                            tbl11.Struggle:FireServer()
                            local v23, v24, v25 = tbl12.Char()
                            local torso = v23 and v23:FindFirstChild("Torso")
                            local neck = torso and torso:FindFirstChild("Neck")
                            if not (v25 and torso) then
                                return
                            end
                            v25.RequiresNeck = false
                            v25.AutoRotate = false
                            tbl12.ResetVelocity(v24 or torso)
                            local position = torso.Position
                            local lookVector = torso.CFrame.LookVector
                            local unit = Vector3.new(lookVector.X, 0, lookVector.Z).Unit
                            tbl7.States["Anti Grab"] = true
                            local flag12 = tbl9.AGType == "Escapes Anything, but buggy"
                            local sit = tbl9.AGType == "Anti-Kill"
                            local flag13 = tbl9.AGType == "No Ragdoll"

                            if flag12 then
                                task.spawn(tbl12.ExtraEscape)
                            end

                            local now3 = tick()
                            local connection = nil
                            local n36 = tick() + 0.033333333333333333
                            local n37 = 0

                            connection = RunService.RenderStepped:Connect(function(deltaTime)
                                local now4 = tick()

                                if now4 >= n36 then
                                    tbl11.Struggle:FireServer()
                                    n36 = now4 + 0.033333333333333333
                                end

                                if v24 and not flag12 and not flag13 and now4 >= n37 then
                                    local ragdollRemote = tbl11.RagdollRemote
                                    local fireServer = ragdollRemote.FireServer
                                    local n38

                                    if sit then
                                        n38 = 0.11
                                    else
                                        n38 = 0
                                    end

                                    fireServer(ragdollRemote, v24, n38)
                                    n37 = now4 + 0.033333333333333333
                                end

                                if flag12 and tick() - now3 > 2 then
                                    task.spawn(tbl12.ExtraEscape)
                                    now3 = tick()
                                end

                                local moveDirection = v25.MoveDirection
                                local walkSpeed

                                if tbl8.WalkSpeed and tbl9.WalkSpeed > 16 then
                                    walkSpeed = tbl9.WalkSpeed
                                else
                                    walkSpeed = 16
                                end

                                if moveDirection.Magnitude > 0 then
                                    position += moveDirection * walkSpeed * deltaTime
                                end

                                if (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude < 1 then
                                    moveDirection = currentCamera.CFrame.LookVector
                                end
