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
