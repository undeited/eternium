                        tbl16.Event.Name = "LimitedTimeToyEvent"
                        event.Parent = toys
                    end

                    if tbl16.Notifier and tbl16.Notifier.Parent and tbl16.Events.Parent then
                        tbl16.Notifier.Parent = tbl16.Events
                    end

                    local v20 = tbl16
                    local v21 = tbl16
                    local v22 = tbl16
                    local v23 = tbl16
                    tbl16.Connection = nil
                    v20.Script = nil
                    v21.Line = nil
                    v22.Event = nil
                    v23.Notifier = nil
                    local grabbingScript = localPlayer.Character and localPlayer.Character:FindFirstChild("GrabbingScript")

                    if grabbingScript and grabbingScript:IsA("LocalScript") then
                        grabbingScript.Enabled = false
                        grabbingScript.Enabled = true
                    end
                end

                local grabParts = workspace:FindFirstChild("GrabParts")

                if grabParts then
                    grabParts:Destroy()
                end
            end,
        })

        Gamepasses2:AddToggle("GradientLineT", {
            Text = "Gradient Line",
            Default = false,
            Tooltip = "Changes the color of your line to the selected gradient in Config",
            Callback = function(gradientLine)
                tbl8.GradientLine = gradientLine

                task.spawn(function()
                    local gradients = tbl7.Gradients

                    while task.wait(0.5) and tbl8.GradientLine and not flag11 do
                        local updateLineColorsEvent = ReplicatedStorage.DataEvents.UpdateLineColorsEvent
                        local fireServer = updateLineColorsEvent.FireServer
                        local colorSequence = ColorSequence.new
                        local tbl17 = {}
                        local v20 = ColorSequenceKeypoint.new(0, gradients.Color1)
                        local v21 = ColorSequenceKeypoint.new(0.125, gradients.Color2)
                        local v22 = ColorSequenceKeypoint.new(0.25, gradients.Color3)
                        local v23 = ColorSequenceKeypoint.new(0.375, gradients.Color4)
                        local v24 = ColorSequenceKeypoint.new(0.5, gradients.Color5)
                        local v25 = ColorSequenceKeypoint.new(0.625, gradients.Color6)
                        local v26 = ColorSequenceKeypoint.new(0.75, gradients.Color7)
                        local v27 = ColorSequenceKeypoint.new(0.875, gradients.Color8)
                        local new = ColorSequenceKeypoint.new
                        local dotColor = gradients.DotColor
                        tbl17[1] = v20
                        tbl17[2] = v21
                        tbl17[3] = v22
                        tbl17[4] = v23
                        tbl17[5] = v24
                        tbl17[6] = v25
                        tbl17[7] = v26
                        tbl17[8] = v27

                        do
                            local values = table.pack(new(1, dotColor))
                            table.move(values, 1, values.n, 9, tbl17)
                        end

                        local color1 = gradients.Color1
                        local color2 = gradients.Color2
                        local color3 = gradients.Color3
                        local color4 = gradients.Color4
                        local color5 = gradients.Color5
                        local color6 = gradients.Color6
                        local color7 = gradients.Color7
                        local color8 = gradients.Color8
                        local dotColor2 = gradients.DotColor
                        fireServer(updateLineColorsEvent, colorSequence(tbl17), color1, color2, color3, color4, color5, color6, color7, color8, dotColor2)
                    end
                end)
            end,
        })

        Gamepasses2:AddToggle("FasterEscapeT", {
            Text = "Faster Escape",
            Default = false,
            Tooltip = "Allows you to escape in 3 seconds instead of 12",
            Callback = function(fasterEscape)
                tbl8.FasterEscape = fasterEscape
            end,
        })

        local Config = Gamepasses:AddTab("Config", "settings")

        Config:AddSlider("FastEscapeSlider", {
            Text = "Faster Escape",
            Default = 3,
            Min = 0,
            Max = 12,
            Rounding = 0,
            Compact = true,
            Callback = function(fasterEscape)
                tbl9.FasterEscape = fasterEscape
            end,
        })

        Config:AddDivider()

        Config:AddLabel("Line Color 1"):AddColorPicker("LineC1", {
            Default = tbl7.Gradients.Color1,
            Title = "Line Color 1",
            Callback = function(color1)
                tbl7.Gradients.Color1 = color1
            end,
        })

        Config:AddLabel("Line Color 2"):AddColorPicker("LineC2", {
            Default = tbl7.Gradients.Color2,
            Title = "Line Color 2",
            Callback = function(color2)
                tbl7.Gradients.Color2 = color2
            end,
        })

        Config:AddLabel("Line Color 3"):AddColorPicker("LineC3", {
            Default = tbl7.Gradients.Color3,
            Title = "Line Color 3",
            Callback = function(color3)
                tbl7.Gradients.Color3 = color3
            end,
        })

        Config:AddLabel("Line Color 4"):AddColorPicker("LineC4", {
            Default = tbl7.Gradients.Color4,
            Title = "Line Color 4",
            Callback = function(color4)
                tbl7.Gradients.Color4 = color4
            end,
        })

        Config:AddLabel("Line Color 5"):AddColorPicker("LineC5", {
            Default = tbl7.Gradients.Color5,
            Title = "Line Color 5",
            Callback = function(color5)
                tbl7.Gradients.Color5 = color5
            end,
        })

        Config:AddLabel("Line Color 6"):AddColorPicker("LineC6", {
            Default = tbl7.Gradients.Color6,
            Title = "Line Color 6",
            Callback = function(color6)
                tbl7.Gradients.Color6 = color6
            end,
        })

        Config:AddLabel("Line Color 7"):AddColorPicker("LineC7", {
            Default = tbl7.Gradients.Color7,
            Title = "Line Color 7",
            Callback = function(color7)
                tbl7.Gradients.Color7 = color7
            end,
        })

        Config:AddLabel("Line Color 8"):AddColorPicker("LineC8", {
            Default = tbl7.Gradients.Color8,
            Title = "Line Color 8",
            Callback = function(color8)
                tbl7.Gradients.Color8 = color8
            end,
        })

        Config:AddLabel("Dot Color"):AddColorPicker("Dot Color", {
            Default = tbl7.Gradients.DotColor,
            Title = "Dot Color",
            Callback = function(dotColor)
                tbl7.Gradients.DotColor = dotColor
            end,
        })
    end

    do
        local v20 = tbl15.Misc:AddRightGroupbox("Sound Spam", "volume-2")

        v20:AddDropdown("SoundsToSpam", {
            Values = {
                "Hello",
                "Hi",
                "Hey",
                "Oi",
                "Yo",
                "Heyo",
                "Ayo",
                "UwU",
                "OwO",
                "🙂",
                "😄",
                "Hooray",
                "Yay",
                "Weee",
                ":]",
                "<:",
                ":>",
                "Fun",
                "Mountain",
                "Yodel",
                "Yodeling",
                "Sing",
                "Oof",
                "Ouch",
                "Dead",
                "Ded",
                "Kill",
                "D:",
                "Ow",
                "D,:",
                "Oops",
                "Oop",
                "😦",
                "Cry",
                "Crying",
                "Weep",
                "Weeping",
                ":[",
                ";-;",
                "😢",
                "Hmm",
                "What?",
                "?",
                "Uhh",
                "Huh",
                "Ree",
                "Lol",
                "XD",
                "Haha",
                "imao",
                "Ha",
                ">:)",
                ">:D",
                "Tehe",
                "Hehe",
                "Fling",
                "Flung",
                "Kick",
                "Punch",
                "Fight",
                "Karate",
                "Hit",
                "Aaa",
                "Ahh",
                "Monke",
                "Banana",
                "Monkey",
                "Ooo",
                "Ooh",
                "Spooky",
                "Ghost",
                "Spooked",
                "Spook",
                "Spooks",
                "Grr",
                "Growl",
                "Growling",
                "Growled",
                "Mad",
                "Annoy",
                "Annoying",
                "Annoyed",
                "Ew",
                "Poo",
                "Stinky",
                "Gross",
                "Disgusting",
                "Stench",
                "Om",
                "Nom",
                "Eat",
                "Eating",
                "Ate",
                "Yum",
                "Yummy",
                "1",
                "One",
                "2",
                "Two",
                "3",
                "Three",
                "4",
                "Four",
                "5",
                "Five",
                "Shh",
                "Shush",
                "Hush",
                "Quiet",
                "Silence",
                "Dad",
                "Daddy",
                "Dada",
                "Papa",
                "Father",
                "Mama",
                "Mom",
                "Mum",
                "Mommy",
                "Mother",
                "Gun",
                "Pistol",
                "Shoot",
                "Pew",
                "Shot",
                "Bullet",
                "Grab",
                "Grabbed",
                "Grabbing",
                "Hold",
                "Drink",
                "Drinks",
                "Drinking",
                "Drank",
                "Slurp",
                "Lick",
                "Soda",
                "Burp",
                "Belch",
                "Yeehaw",
                "Bird",
                "Birdy",
                "Birdie",
                "Birds",
                "Birb",
                "Chicken",
                "Fly",
                "Flying",
                "Flew",
                "Cough",
                "Sneeze",
                "Ahem",
            },
            Default = nil,
            ExcludeLocalPlayer = true,
            Multi = true,
            AllowNull = true,
            Searchable = true,
            Text = "Sounds to spam",
            Callback = function(sounds)
                tbl7.Sounds = sounds
            end,
        })

        v20:AddDivider()

        v20:AddSlider("SoundSpamS", {
            Text = "Delay",
            Default = 0.1,
            Min = 0,
            Max = 2,
            Rounding = 2,
            Compact = true,
            Callback = function(soundsExternalDelay)
                tbl9.SoundsExternalDelay = soundsExternalDelay
            end,
        })

        v20:AddToggle("SoundSpamT", {
            Text = "Sound Spam",
            Default = false,
            Callback = function(arg)
                tbl12.SetRuntimeToggle("SoundSpam", arg)
            end,
        })
    end

    do
        local Auto = tbl15.Misc:AddLeftGroupbox("Auto", "bot")

        Auto:AddToggle("autohouse", {
            Text = "Auto-House Teleport",
            Default = false,
            Tooltip = "Teleports you to the house you own at a small amount of time left",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoHouse", arg)
            end,
        })

        Auto:AddToggle("AutoSlotsT", {
            Text = "Auto-Slots",
            Default = false,
            Tooltip = "Makes you claim the casino automatically",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("AutoSlot", arg)
            end,
        })
    end

    do
        local Plots = tbl15.Misc:AddLeftGroupbox("Plots", "table")

        Plots:AddDropdown("SelectedPlotDropdown", {
            Values = { "Green House", "Yellow House", "Purple House", "Blue House", "Chinese House" },
            Text = "Select Plot",
            Default = nil,
            AllowNull = true,
            Callback = function(arg)
                tbl9.SelectedPlot = ({
                    ["Green House"] = "Plot1",
                    ["Yellow House"] = "Plot2",
                    ["Purple House"] = "Plot3",
                    ["Blue House"] = "Plot4",
                    ["Chinese House"] = "Plot5",
                })[arg]
            end,
        })

        Plots:AddToggle("AutoClaimPlot", {
            Text = "Auto-Claim Plot",
            Default = false,
            Tooltip = "Automatically claims the plot you select if possible",
            Callback = function(autoClaimPlot)
                tbl8.AutoClaimPlot = autoClaimPlot

                task.spawn(function()
                    while tbl8.AutoClaimPlot and task.wait(0.1) do
                        if tbl9.SelectedPlot then
                            tbl12.ClaimPlot(tbl9.SelectedPlot)
                        end
                    end
                end)
            end,
        })

        Plots:AddButton({
            Text = "Break Plot Area",
            Tooltip = "Breaks the plot's area, making the game think that the players inside the plot are outside",
            Callback = function()
                tbl12.BreakPlot(workspace.Plots:FindFirstChild(tbl9.SelectedPlot))
            end,
        })

        Plots:AddButton({
            Text = "Fix Plot Area",
            Tooltip = "Fixes the plot area that was broken by using the button above",
            Callback = function()
                local v20 = tbl7.BrokenPlots[tbl9.SelectedPlot]

                if v20 then
                    tbl12.DestroyToy(v20)
                end
            end,
        })

        Plots:AddButton({
            Text = "Fling All Toys in Plot",
            Tooltip = "Flings all toys in the selected plot if possible",
            Callback = function()
                tbl12.DestroyPlot(tbl9.SelectedPlot)
            end,
        })
    end

    tbl15.Misc:AddLeftGroupbox("Cheaters", "drama"):AddButton({
        Text = "Find Cheaters",
        Func = function()
            local tbl16 = {}

            for _, v20 in tbl7.PlayerList, nil, nil do
                if v20 ~= localPlayer and not tbl12.IsScriptUser(v20) and not tbl7.ImmunePlayers[v20] then
                    local v21, v22, v23 = tbl12.Char(v20)
                    local fn21, ragdollTouchedHitbox, firePlayerPart, v24, v25

                    if v23 then
                        local seatPart = v23.SeatPart

                        if seatPart then
                            local seatWeld = seatPart:FindFirstChild("SeatWeld")

                            if not seatWeld or not seatWeld.Enabled then
                                tbl16[v20] = "Has Gucci"
                            elseif v22 then
                                fn21 = function(arg)
                                    if not arg or not arg.Parent then
                                        return
                                    end

                                    for _, v26 in arg:GetConnectedParts() do
                                        if v26.Name == "StickyPart" then
                                            return true
                                        end
                                    end
                                end

                                ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                                firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                                v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                                v25 = v24 or fn21(firePlayerPart)

                                if v25 then
                                    tbl16[v20] = "Shuriken in HRP"
                                end
                            end
                        elseif v22 then
                            fn21 = function(arg)
                                if not arg or not arg.Parent then
                                    return
                                end

                                for _, v26 in arg:GetConnectedParts() do
                                    if v26.Name == "StickyPart" then
                                        return true
                                    end
                                end
                            end

                            ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                            firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                            v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                            v25 = v24 or fn21(firePlayerPart)

                            if v25 then
                                tbl16[v20] = "Shuriken in HRP"
                            end
                        end
                    elseif v22 then
                        fn21 = function(arg)
                            if not arg or not arg.Parent then
                                return
                            end

                            for _, v26 in arg:GetConnectedParts() do
                                if v26.Name == "StickyPart" then
                                    return true
                                end
                            end
                        end

                        ragdollTouchedHitbox = v22:FindFirstChild("RagdollTouchedHitbox")
                        firePlayerPart = v22:FindFirstChild("FirePlayerPart")
                        v24 = fn21(v22) or fn21(ragdollTouchedHitbox)
                        v25 = v24 or fn21(firePlayerPart)

                        if v25 then
                            tbl16[v20] = "Shuriken in HRP"
                        end
                    end
                end
            end

            if not next(tbl16) then
                return fn18("Cheaters not found!")
            end
            local str5 = "Cheaters Found\n\n"

            for k, v20 in pairs(tbl16) do
                str5 ..= ("[%*]\n%*\n\n"):format(tbl12.FormatPlayer(k), v20)
            end

            fn18(str5:sub(1, -3))
        end,
    })

    do
        local RunService = game:GetService("RunService")
        local PlayersService = game:GetService("Players")

        local Crash = tbl15.Misc:AddLeftGroupbox("Crash", "zap")

        local DataEvents = ReplicatedStorage:FindFirstChild("DataEvents")
        local UpdateTexturesChoice = DataEvents and DataEvents:FindFirstChild("UpdateTexturesChoice")
        local DataRemoteEvent = DataEvents and DataEvents:FindFirstChild("DataRemoteEvent")

        local BigPayload = string.rep("A", 5_000_000)

        local function FlingEverything()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("BasePart") and not obj.Anchored then
                    pcall(function()
                        obj:SetNetworkOwner(localPlayer)
                        obj.AssemblyLinearVelocity = Vector3.new(
                            math.random(-1e6, 1e6),
                            math.random(-1e6, 1e6),
                            math.random(-1e6, 1e6)
                        )
                        obj.AssemblyAngularVelocity = Vector3.new(
                            math.random(-1e5, 1e5),
                            math.random(-1e5, 1e5),
                            math.random(-1e5, 1e5)
                        )
                    end)
                end
            end

            for _, plr in ipairs(PlayersService:GetPlayers()) do
                local char = plr.Character
                if char then
                    local hrp = char:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        pcall(function()
                            hrp:SetNetworkOwner(localPlayer)
                            hrp.AssemblyLinearVelocity = Vector3.new(
                                math.random(-2e6, 2e6),
                                math.random(-2e6, 2e6),
                                math.random(-2e6, 2e6)
                            )
                            hrp.AssemblyAngularVelocity = Vector3.new(
                                math.random(-5e5, 5e5),
                                math.random(-5e5, 5e5),
                                math.random(-5e5, 5e5)
                            )
                        end)
                    end
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then
                        pcall(function()
                            hum:ChangeState(Enum.HumanoidStateType.Freefall)
                            hum.PlatformStand = true
                        end)
                    end
                end
            end
        end

        local function RemoteSpam()
            if UpdateTexturesChoice then
                for _ = 1, 3 do
                    pcall(function()
                        UpdateTexturesChoice:FireServer(BigPayload)
                    end)
                end
            end
            if DataRemoteEvent then
                for _ = 1, 1_000_000 do
                    pcall(function()
                        DataRemoteEvent:FireServer()
                    end)
                end
            end
        end

        local Crashing = false
        local function CrashServer()
            if Crashing then
                return
            end
            Crashing = true

            local FlingConn
            FlingConn = RunService.Heartbeat:Connect(FlingEverything)

            task.spawn(RemoteSpam)

            task.delay(30, function()
                if FlingConn then
                    FlingConn:Disconnect()
                end
                Crashing = false
            end)
        end

        Crash:AddButton({
            Text = "Crash",
            Tooltip = "Flings every unanchored part and player while spamming remotes for 30 seconds",
            Callback = function()
                CrashServer()
            end,
        })
    end

    do
        local Whitelist = tbl15.Lists:AddLeftGroupbox("Whitelist", "shield-check")
        local v20 = tbl12.CreatePlayerDropdown(Whitelist, "Whitelist", tbl7.Whitelisted)

        local tbl16 = {}
        local friendStatusChanged = nil

        pcall(function()
            friendStatusChanged = localPlayer.FriendStatusChanged
        end)

        local function fn21(arg, arg2)
            if flag11 or not tbl8.AutoWhitelistFriends or arg == localPlayer or arg.Parent ~= Players or tbl12.IsProtectedPlayer(arg) then
                return
            end
            local flag12 = v20.Value[arg] == true

            if arg2 then
                if flag12 then
                    return
                end
                tbl16[arg.UserId] = true
            else
                if not tbl16[arg.UserId] then
                    return
                end
                tbl16[arg.UserId] = nil
                if not flag12 then
                    return
                end
            end

            local tbl17 = {}

            for k, v21 in v20.Value, nil, nil do
                if k ~= arg then
                    tbl17[k] = v21
                end
            end

            if arg2 then
                tbl17[arg] = true
            end

            v20:SetValue(tbl17)
        end

        local function fn22(arg)
            if arg == localPlayer or arg.Parent ~= Players or not tbl8.AutoWhitelistFriends then
                return
            end
            local ok, result = pcall(localPlayer.IsFriendsWith, localPlayer, arg.UserId)

            if ok then
                fn21(arg, result)
            end
        end

        Whitelist:AddDivider("Settings")

        Whitelist:AddToggle("AutoWhitelistFriends", {
            Text = "Auto Whitelist Friends",
            Default = false,
            Tooltip = "Adds your friends to the whitelist",
            Callback = function(autoWhitelistFriends)
                if tbl8.AutoWhitelistFriends == autoWhitelistFriends then
                    return
                end
                tbl8.AutoWhitelistFriends = autoWhitelistFriends
                tbl12.SetRuntimeConnection("AutoWhitelistFriends", Players.PlayerAdded, autoWhitelistFriends, fn22)

                if friendStatusChanged then
                    pcall(tbl12.SetRuntimeConnection, "AutoWhitelistStatus", friendStatusChanged, autoWhitelistFriends, function(arg, arg2)
                        if arg2 == Enum.FriendStatus.Friend or arg2 == Enum.FriendStatus.NotFriend then
                            fn21(arg, arg2 == Enum.FriendStatus.Friend)
                        end
                    end)
                end

                if not autoWhitelistFriends then
                    return
                end

                task.spawn(function()
                    for _, v21 in Players:GetPlayers() do
                        if flag11 or not tbl8.AutoWhitelistFriends then
                            return
                        end
                        fn22(v21)
                    end
                end)
            end,
        })

        Whitelist:AddToggle("WhitelistToggle", {
            Text = "Toggle Whitelist",
            Default = false,
            Tooltip = "Prevents server-wide features from affecting people in the list above",
            Callback = function(whitelistedBypass)
                tbl8.WhitelistedBypass = whitelistedBypass
            end,
        })
    end

    toggles.WhitelistToggle:SetValue(true)
    toggles.AutoWhitelistFriends:SetValue(true)

    do
        local Immunity = tbl15.Lists:AddRightGroupbox("Immunity", "shield-user")
        local immunityDropdown = tbl12.CreatePlayerDropdown(Immunity, "Immunity", tbl7.ImmunePlayers)

        Immunity:AddDivider("Modes")

        Immunity:AddToggle("ImmunityAGToggle", {
            Text = "Give Anti-Grab",
            Default = false,
            Tooltip = "Makes sure that selected players will not get grabbed",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiGrab", arg)
                tbl12.WakeRuntimeGate("ImmunityPosition")
            end,
        })

        Immunity:AddToggle("ImmunityAKToggle", {
            Text = "Give Anti-Kick",
            Default = false,
            Tooltip = "Makes sure that selected players will not get kicked",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiKick", arg)
            end,
        })

        Immunity:AddToggle("ImmunityAEToggle", {
            Text = "Give Anti-Explosion",
            Default = false,
            Tooltip = "Restores selected players if an explosion moves them",
            Callback = function(arg)
                tbl12.SetRuntimeToggle("ImmunityAntiExplosion", arg)
                tbl12.WakeRuntimeGate("ImmunityPosition")
            end,
        })
    end

    do
        local Menu = tbl15.Settings:AddLeftGroupbox("Menu", "wrench")
        Menu:AddDivider("Mouse")

        Menu:AddToggle("UnlockMouse", {
            Text = "Unlock Mouse",
            Default = false,
            Callback = function(modal)
                textButton.Modal = modal
                UserInputService.MouseIconEnabled = modal
            end,
        })

        Menu:AddToggle("MouseLockT", {
            Default = false,
            Text = "Mouse-Lock",
            Callback = function(arg)
                local shiftLockKey = tbl9.ShiftLockKey
                local playerModule = localPlayer.PlayerScripts:FindFirstChild("PlayerModule")
                if not playerModule then
                    return
                end
                local cameraModule = playerModule:FindFirstChild("CameraModule")
                if not cameraModule then
                    return
                end
                local mouseLockController = cameraModule:FindFirstChild("MouseLockController")
                if not mouseLockController then
                    return
                end
                local boundKeys = mouseLockController:FindFirstChild("BoundKeys")

                if not boundKeys then
                    boundKeys = Instance.new("StringValue")
                    boundKeys.Name = "BoundKeys"
                    boundKeys.Parent = mouseLockController
                end

                local value

                if arg then
                    value = shiftLockKey
                else
                    value = ""
                end

                boundKeys.Value = value
            end,
        })
    end

    do
        local Network = tbl15.Settings:AddRightGroupbox("Network", "radio-tower")

        Network:AddToggle("PositionPrediction", {
            Text = "Position Prediction",
            Default = false,
            Tooltip = "Predicts the next server position of the target before teleporting to them and trying to grab them. This can cause issues if target's movement sequence isn't linear",
            Callback = function(positionPrediction)
                tbl8.PositionPrediction = positionPrediction
            end,
        })

        Network:AddToggle("DirectGrab", {
            Text = "Direct Grab CFrame",
            Default = false,
            Tooltip = "Changes the position of the second argument to use direct part position instead of your head's LookAt CFrame. This can either help or just reduce your grab distance",
            Callback = function(directGrab)
                tbl8.DirectGrab = directGrab
            end,
        })
    end

    do
        local Display = tbl15.Settings:AddLeftGroupbox("Display", "monitor")
        Display:AddDivider("Cursor")

        Display:AddToggle("ShowCustomCursor", {
            Text = "Custom Cursor",
            Default = true,
            Callback = function(showCustomCursor)
                lib:SetCustomCursorEnabled(showCustomCursor)
            end,
        }):AddColorPicker("CursorIconColor", {
            Default = tbl9.CursorIconColor,
            Title = "Cursor Color",
            Callback = tbl12.SetCursorIconColor,
        })

        Display:AddInput("CursorImage", {
            Text = "Image Link/ID",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl12.ResolveAssetInput(arg, "CursorIcon", "image", function(cursorIcon)
                    tbl9.CursorIcon = cursorIcon

                    if cursorIcon then
                        lib:ChangeCursorIcon(cursorIcon)
                        lib:ChangeCursorIconSize(UDim2.fromOffset(tbl9.CursorIconSize, tbl9.CursorIconSize))
                    else
                        lib:ResetCursorIcon()
                    end
                end)
            end,
        })

        Display:AddSlider("CursorIconSize", {
            Text = "Custom Cursor Size",
            Default = tbl9.CursorIconSize,
            Min = 8,
            Max = 64,
            Rounding = 0,
            Suffix = " px",
            Compact = true,
            Callback = function(cursorIconSize)
                tbl9.CursorIconSize = cursorIconSize
                lib:ChangeCursorIconSize(UDim2.fromOffset(cursorIconSize, cursorIconSize))
            end,
        })

        Display:AddButton({
            Text = "Reset to Default",
            Func = function()
                options.CursorImage:SetValue("")
                options.CursorIconSize:SetValue(20)
                options.CursorIconColor:SetValue(Color3.new(1, 1, 1))
                lib:ResetCursorIcon()
            end,
        })

        Display:AddDivider("Scale")

        Display:AddDropdown("DPIDropdown", {
            Values = { "80%", "90%", "100%", "110%", "120%" },
            Default = "100%",
            Text = "UI Scale",
            Callback = function(arg)
                local str5 = tostring(arg or ""):gsub("%%", "")
                local num = tonumber(str5)
                if not num then return end
                local normalized = math.clamp(num, 80, 120)
                lib:SetDPIScale(normalized)
                if normalized ~= num then
                    task.defer(function()
                        local control = options.DPIDropdown
                        if control and control.SetValue then
                            control:SetValue(tostring(normalized) .. "%", true)
                        end
                    end)
                end
            end,
        })

        Display:AddSlider("UICornerSlider", {
            Text = "Corner Radius",
            Default = lib.CornerRadius,
            Min = 0,
            Max = 20,
            Rounding = 0,
            Callback = function(arg)
                v19:SetCornerRadius(arg)
            end,
        })
    end

    do
        local Notifications = tbl15.Settings:AddRightGroupbox("Notifications", "bell-ring")

        local tbl16 = {
            Default = 97643101798871,
            Pop = 124815381429574,
            ["Bubble Pop"] = 106994752352532,
            Steam = 18317665126,
            Loaded = 71450094482101,
        }

        Notifications:AddToggle("NotificationMaster", {
            Text = "Master Switch",
            Default = true,
            Tooltip = "Enables or disables every Eternium notification",
            Callback = function(enabled)
                tbl7.NotificationSettings.Enabled = enabled
            end,
        })

        Notifications:AddDropdown("NotificationReceivers", {
            Text = "Event Notifications",
            Values = { "Kicked Player", "Player Left", "Player Rejoined" },
            Default = { "Kicked Player", "Player Left", "Player Rejoined" },
            Multi = true,
            AllowNull = true,
            Callback = function(arg)
                for k in pairs(tbl7.NotificationSettings.Events) do
                    tbl7.NotificationSettings.Events[k] = arg[k] == true
                end
            end,
        })

        Notifications:AddDivider("Appearance")

        Notifications:AddDropdown("NotifDropdown", {
            Text = "Presets",
            Values = { "Default", "Pop", "Steam", "Bubble Pop", "Loaded" },
            Default = "Default",
            Multi = false,
            Callback = function(arg)
                if tbl16[arg] then
                    options.CustomNotificationSound:SetValue(tbl16[arg])
                    fn18("Successfully set sound!")
                end
            end,
        })

        Notifications:AddInput("CustomNotificationSound", {
            Text = "Sound ID/MP3 Link",
            Placeholder = "Roblox sound ID or direct .mp3 link",
            Default = "97643101798871",
            ClearTextOnFocus = false,
            Callback = function(arg)
                tbl9.CustomNotificationSound = tostring(arg or "")

                tbl12.ResolveAssetInput(tbl9.CustomNotificationSound, "NotificationSound", "sound", function(arg2, arg3)
                    n34 = arg2 or 97643101798871

                    if arg3 then
                        fn18("Successfully loaded notification MP3!")
                    end
                end, 97643101798871, true)
            end,
        })

        Notifications:AddDropdown("NotificationSide", {
            Values = { "Left", "Right" },
            Default = "Right",
            Text = "Notification Side",
            Callback = function(arg)
                lib:SetNotifySide(arg)
            end,
        })

        Notifications:AddSlider("NotifVolumeSlider", {
            Text = "Volume",
            Default = n35,
            Min = 0,
            Max = 10,
            Rounding = 1,
            Callback = function(arg)
                n35 = arg
            end,
        })

        Notifications:AddButton({
            Text = "Test Notification",
            Func = function()
                fn18("This is how your notifications currently look.", "Notification Test", nil, nil, true)
            end,
        })

        Notifications:AddDivider("Event Messages")

        Notifications:AddLabel({
            Text = [[Variables are replaced automatically:
Kicked: %kickedPlayer%
Left: %leftPlayer%, %listCount%
Rejoined: %rejoinedPlayer%, %listCount%]],
            DoesWrap = true,
        })

        Notifications:AddInput("KickedPlayerNotification", {
            Text = "Kicked Player Message",
            Default = tbl7.NotificationSettings.Templates["Kicked Player"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%kickedPlayer% has been kicked.",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Kicked Player"] = tostring(arg)
            end,
        })

        Notifications:AddInput("LeftPlayerNotification", {
            Text = "Player Left Message",
            Default = tbl7.NotificationSettings.Templates["Player Left"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%leftPlayer% left and was removed from %listCount% list(s).",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Player Left"] = tostring(arg)
            end,
        })

        Notifications:AddInput("RejoinedPlayerNotification", {
            Text = "Player Rejoined Message",
            Default = tbl7.NotificationSettings.Templates["Player Rejoined"],
            ClearTextOnFocus = false,
            AllowEmpty = false,
            EmptyReset = "%rejoinedPlayer% rejoined and was restored to %listCount% list(s).",
            Callback = function(arg)
                tbl7.NotificationSettings.Templates["Player Rejoined"] = tostring(arg)
            end,
        })
    end

    do
        local function fn21(arg)
            if typeof(arg) ~= "UDim2" then
                return
            end
            return { arg.X.Scale, arg.X.Offset, arg.Y.Scale, arg.Y.Offset }
        end

        local function fn22(arg)
            if typeof(arg) ~= "table" then
                return
            end

            for i = 1, 4 do
                if typeof(arg[i]) ~= "number" then
                    return
                end
            end

            return UDim2.new(arg[1], arg[2], arg[3], arg[4])
        end

        local function fn23(arg)
            local viewportSize = currentCamera.ViewportSize
            local n36 = arg.AbsolutePosition + arg.AbsoluteSize / 2
            local tbl16 = {}
            local n37 = n36.X / math.max(viewportSize.X, 1)
            local n38 = n36.Y / math.max(viewportSize.Y, 1)
            tbl16[1] = n37
            tbl16[2] = n38
            return tbl16
        end

        local function fn24(arg, arg2, position)
            if not arg or not arg.Parent then
                return
            end

            if position then
                arg.Position = position
            end

            local viewportSize = currentCamera.ViewportSize
            local absoluteSize = arg.AbsoluteSize
            local x = arg.AbsolutePosition.X
            local y = arg.AbsolutePosition.Y

            if typeof(arg2) == "table" and typeof(arg2[1]) == "number" and typeof(arg2[2]) == "number" then
                x = arg2[1] * viewportSize.X - absoluteSize.X / 2
                y = arg2[2] * viewportSize.Y - absoluteSize.Y / 2
            end

            local n36 = math.clamp(x, 6, math.max(6, viewportSize.X - absoluteSize.X - 6))
            local n37 = math.clamp(y, 6, math.max(6, viewportSize.Y - absoluteSize.Y - 6))
            local absolutePosition

            if arg.Parent:IsA("GuiObject") then
                absolutePosition = arg.Parent.AbsolutePosition
            else
                absolutePosition = Vector2.zero
            end

            arg.Position = UDim2.fromOffset(math.round(n36 - absolutePosition.X + arg.AnchorPoint.X * absoluteSize.X), math.round(n37 - absolutePosition.Y + arg.AnchorPoint.Y * absoluteSize.Y))
        end

        local function fn25(arg, arg2)
            if not arg or not arg.Parent or not arg2 then
                return
            end
            local viewportSize = currentCamera.ViewportSize
            local absoluteSize

            if arg.Parent:IsA("GuiObject") then
                absoluteSize = arg.Parent.AbsoluteSize
            else
                absoluteSize = viewportSize
            end

            local uiScale = arg:FindFirstChildOfClass("UIScale")
            uiScale = uiScale and uiScale.Scale or 1
            local n36 = (absoluteSize.Y * arg2.Y.Scale + arg2.Y.Offset) * uiScale
            local n37 = math.min(1, (viewportSize.X - 12) / math.max((absoluteSize.X * arg2.X.Scale + arg2.X.Offset) * uiScale, 1), (viewportSize.Y - 12) / math.max(n36, 1))
            local n38 = arg2.Y.Scale * n37
            local round = math.round
            local n39 = arg2.Y.Offset * n37
            arg.Size = UDim2.new(arg2.X.Scale * n37, math.round(arg2.X.Offset * n37), n38, round(n39))
        end

        local function fn26()
            local mainFrame = v19.MainFrame
            local sidebarWidth = v19:GetSidebarWidth()

            local tbl16 = {
                Position = mainFrame and fn21(mainFrame.Position),
                ScreenPosition = mainFrame and fn23(mainFrame),
                Size = mainFrame and fn21(mainFrame.Size),
                SidebarWidth = sidebarWidth,
                SidebarScale = sidebarWidth / math.max(mainFrame.Size.X.Offset, 1),
                MobileButtons = {},
            }

            for k, v20 in tbl7.ActiveDraggableButtons, nil, nil do
                if v20 and v20.Button and v20.Button.Parent then
                    tbl16.MobileButtons[k] = { Position = fn21(v20.Button.Position), ScreenPosition = fn23(v20.Button) }
                end
            end

            return tbl16
        end

        local function fn27(arg, mode)
            if typeof(arg) ~= "table" then
                return
            end

            if mode ~= "buttons" then
                local mainFrame = v19.MainFrame
                local v20 = fn22(arg.Size)
                local v21 = fn22(arg.Position)
                fn25(mainFrame, v20)
                fn24(mainFrame, arg.ScreenPosition, v21)
                local n36

                if typeof(arg.SidebarScale) == "number" then
                    n36 = mainFrame.Size.X.Offset * arg.SidebarScale
                else
                    n36 = arg.SidebarWidth
                end

                if typeof(n36) == "number" then
                    v19:SetSidebarWidth(n36)
                end
            end

            if mode == "window" then
                if typeof(arg.MobileButtons) == "table" then
                    for k, v23 in arg.MobileButtons do
                        local active = tbl7.ActiveDraggableButtons[k]

                        if typeof(v23) == "table" and active and active.Button then
                            fn24(active.Button, v23.ScreenPosition, fn22(v23.Position))
                        end
                    end
                end

                return
            end

            local tbl16 = {}

            for k in tbl7.ActiveDraggableButtons, nil, nil do
                table.insert(tbl16, k)
            end

            for _, v23 in tbl16, nil, nil do
                tbl12.RemoveMobileButton(v23)
            end

            if typeof(arg.MobileButtons) ~= "table" then
                return
            end

            for k, v23 in arg.MobileButtons, nil, nil do
                if typeof(v23) == "table" then
                    local v24 = tbl12.AddMobileButton(k, fn22(v23.Position or v23))

                    if v24 then
                        fn24(v24.Button, v23.ScreenPosition)
                    end
                end
            end
        end

        local autoLayout = type(writefile) == "function"
            and type(readfile) == "function"
            and type(isfile) == "function"
            and type(isfolder) == "function"
            and type(makefolder) == "function"

        lib2:SetLibrary(lib)
        lib3:SetLibrary(lib)
        lib3.AutoLayout = autoLayout
        local saveJSON = lib3.SaveJSON
        local loadJSON = lib3.LoadJSON

        lib3.SaveJSON = function(arg, arg2)
            local v20, v21, v22 = saveJSON(arg, arg2)
            if not v21 then
                return v20, v21, v22
            end
            local ok, result = pcall(HttpService.JSONDecode, HttpService, v20)
            if not ok or typeof(result) ~= "table" then
                return v20, v21, v22
            end
            result.EterniumUI = fn26()
            local ok2, result2 = pcall(HttpService.JSONEncode, HttpService, result)
            if ok2 then
                return result2, true
            end
            return v20, v21, v22
        end

        lib3.LoadJSON = function(arg, arg2)
            local ok, result = pcall(HttpService.JSONDecode, HttpService, arg2)
            local v20, v21 = loadJSON(arg, arg2)

            if v20 and ok and typeof(result) == "table" and typeof(result.EterniumUI) == "table" then
                task.defer(fn27, result.EterniumUI, autoLayout and "buttons" or nil)
            end

            return v20, v21
        end

        if autoLayout and compat.IsSupported("Layout Persistence") then
            local layoutFolder = "eternium/ftap"
            local layoutPath = layoutFolder .. "/layout.json"
            local running = true

            local function captureLayout()
                local data = fn26()
                local keybindFrame = lib.KeybindFrame

                if keybindFrame and keybindFrame.Parent then
                    data.KeybindPosition = fn21(keybindFrame.Position)
                    data.KeybindScreenPosition = fn23(keybindFrame)
                end

                return data
            end

            local function applyLayout(data)
                fn27(data, "window")

                local keybindFrame = lib.KeybindFrame

                if keybindFrame and keybindFrame.Parent and typeof(data.KeybindScreenPosition) == "table" then
                    fn24(keybindFrame, data.KeybindScreenPosition, fn22(data.KeybindPosition))
                end
            end

            local function readLayout()
                local exists, found = pcall(isfile, layoutPath)

                if not (exists and found) then
                    return nil
                end

                local readOk, content = pcall(readfile, layoutPath)

                if not (readOk and typeof(content) == "string") then
                    return nil
                end

                local decodeOk, data = pcall(HttpService.JSONDecode, HttpService, content)

                if decodeOk and typeof(data) == "table" then
                    return data
                end

                return nil
            end

            local function stable(value)
                if type(value) == "table" then
                    local keys = {}

                    for key in value do
                        keys[#keys + 1] = key
                    end

                    table.sort(keys, function(a, b)
                        return tostring(a) < tostring(b)
                    end)

                    local parts = {}

                    for _, key in keys do
                        parts[#parts + 1] = tostring(key) .. "=" .. stable(value[key])
                    end

                    return "{" .. table.concat(parts, ",") .. "}"
                end

                if type(value) == "number" then
                    return string.format("%.3f", value)
                end

                return tostring(value)
            end

            local function ensureFolders()
                if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
                    return
                end

                for _, path in { "Eternium", layoutFolder } do
                    local ok, exists = pcall(isfolder, path)

                    if ok and not exists then
                        pcall(makefolder, path)
                    end
                end
            end

            lib:OnUnload(function()
                running = false
            end)

            task.spawn(function()
                task.wait(2)

                local saved = readLayout()

                if saved then
                    pcall(applyLayout, saved)
                    task.wait(0.5)
                end

                local startOk, startData = pcall(captureLayout)
                local lastSignature = startOk and stable(startData) or ""
                local pendingSignature

                while running do
                    task.wait(0.5)

                    local ok, data = pcall(captureLayout)

                    if ok and typeof(data) == "table" then
                        local signature = stable(data)

                        if signature == lastSignature then
                            pendingSignature = nil
                        elseif signature ~= pendingSignature then
                            pendingSignature = signature
                        else
                            pendingSignature = nil

                            local encodeOk, encoded = pcall(HttpService.JSONEncode, HttpService, data)

                            if encodeOk then
                                ensureFolders()

                                if pcall(writefile, layoutPath, encoded) then
                                    lastSignature = signature
                                end
                            end
                        end
                    end
                end
            end)
        end
    end

    do
        local Support = tbl15.Settings:AddRightGroupbox("Executor Support", "cpu")

        Support:AddLabel("Executor: " .. compat.Executor, true)

        for _, feature in ipairs(compat.Features) do
            Support:AddLabel(compat.Describe(feature), true)
        end

        Support:AddButton({
            Text = "Copy Report",
            Tooltip = "Copies the executor support report to your clipboard",
            Disabled = not compat.IsSupported("Clipboard"),
            DisabledTooltip = "Your executor does not support setclipboard or toclipboard",
            Func = function()
                local copy = type(setclipboard) == "function" and setclipboard
                    or type(toclipboard) == "function" and toclipboard
                if type(copy) == "function" and pcall(copy, compat.Report()) then
                    fn18("Executor report copied to your clipboard")
                end
            end,
        })

        local warning = compat.Warning()

        if warning then
            task.delay(2, function()
                fn18(warning, "Executor Support", nil, 12, true)
            end)
        end
    end

    lib3:IgnoreThemeSettings()

    lib3:SetIgnoreIndexes({
        "WhitelistDropdown",
        "ObjectGroup",
        "GroupNoclip",
        "GroupHighlight",
        "GroupFill",
        "GroupOutline",
    })

    lib3:SetFolder("eternium/ftap")

    task.spawn(function()
        lib2:Start()
    end)

    task.defer(function()
        local function fn21(arg)
            if not arg.Value or arg.Value == "None" then
                return nil
            end
            local v20 = table.clone(arg.Modifiers or {})
            table.sort(v20)
            local str5 = ":" .. arg.Value
            return table.concat(v20, "+") .. str5
        end

        for _, v20 in options, nil, nil do
            if v20.Type == "KeyPicker" and v20.OnChanged then
                local changed = v20.Changed
                local v21 = fn21(v20)
                local tbl16 = {}
                local value = v20.Value
                local mode = v20.Mode
                local clone = table.clone
                local modifiers = v20.Modifiers or {}
                local v22 = table.pack(clone(modifiers))
                tbl16[1] = value
                tbl16[2] = mode

                do
                    local values = table.pack(table.unpack(v22, 1, v22.n))
                    table.move(values, 1, values.n, 3, tbl16)
                end

                local flag12 = false

                v20:OnChanged(function(...)
                    if changed then
                        changed(...)
                    end

                    tbl12.UpdateKeybindMenu()
                    local v23 = fn21(v20)
                    local v24 = tbl16
                    local tbl17 = {}
                    local value2 = v20.Value
                    local mode2 = v20.Mode
                    local clone2 = table.clone
                    local modifiers2 = v20.Modifiers or {}
                    local v25 = table.pack(clone2(modifiers2))
                    tbl17[1] = value2
                    tbl17[2] = mode2

                    do
                        local values = table.pack(table.unpack(v25, 1, v25.n))
                        table.move(values, 1, values.n, 3, tbl17)
                    end

                    tbl16 = tbl17
                    if v23 == v21 then
                        return
                    end
                    v21 = v23
                    if flag12 or not v23 or flag11 then
                        return
                    end
                    local tbl18 = {}

                    for k, v26 in options, nil, nil do
                        if v26 ~= v20 and v26.Type == "KeyPicker" and fn21(v26) == v23 then
                            table.insert(tbl18, v26.Text or k)
                        end
                    end

                    if #tbl18 > 0 then
                        table.sort(tbl18)

                        v19:AddDialog("KeybindConflict", {
                            Title = "Keybind already assigned",
                            Description = "This binding is also assigned to: " .. table.concat(tbl18, ", ") .. ". What would you like to do?",
                            OutsideClickDismiss = false,
                            FooterButtons = {
                                {
                                    Title = "Cancel",
                                    Order = 1,
                                    Variant = "Secondary",
                                    Callback = function()
                                        if flag11 or fn21(v20) ~= v23 then
                                            return
                                        end
                                        flag12 = true
                                        v20:SetValue(v24)
                                        flag12 = false
                                    end,
                                },
                                {
                                    Title = "Replace",
                                    Order = 2,
                                    Callback = function()
                                        if flag11 or fn21(v20) ~= v23 then
                                            return
                                        end

                                        for _, v26 in options, nil, nil do
                                            if v26 ~= v20 and v26.Type == "KeyPicker" and fn21(v26) == v23 then
                                                v26:SetValue({ "None", v26.Mode, {} })
                                            end
                                        end
                                    end,
                                },
                                { Title = "Keep Both", Order = 3, Variant = "Secondary" },
                            },
                        })
                    end
                end)
            end
        end

        for _, v20 in toggles, nil, nil do
            if v20 and v20.OnChanged then
                v20:OnChanged(tbl12.UpdateEnabledToggleCount)
            end
        end

        tbl12.UpdateKeybindMenu()
        tbl12.UpdateEnabledToggleCount()
    end)

    lib:OnUnload(function()
        local now2 = os.clock()
        flag11 = true
        pcall(tbl12.SetGucciAntiGrab, false)
        pcall(tbl12.CancelServerHop)
        pcall(tbl12.SetDesync, false)
        pcall(tbl12.SetLookFigures, false)
        pcall(tbl12.SetAntiShurikenLag, false)
        pcall(tbl12.SetBrokenPartHighlights, false)
        pcall(tbl12.ClearFling)
        pcall(tbl14.ClearGrabServer)
        pcall(tbl14.StopHold)

        pcall(function()
            tbl12.DestroyToy(v17:FindFirstChild("RSCMicrowave"))
        end)

        pcall(tbl12.CleanupAutoClicker)
        pcall(tbl12.SetCharacterHighlight, false)
        pcall(tbl12.SetBoostFPS, false)
        pcall(tbl12.SetChinaHat, false)
        pcall(tbl12.SetCustomCrosshair, false)
        pcall(tbl12.SetCameraNoclip, false)
        pcall(tbl12.ClearDestroyObjects)
        pcall(tbl12.ClearObjectGroups)
        pcall(tbl12.ClearAnchors)
        pcall(tbl12.ClearAuraVisuals)
        pcall(tbl12.ClearCoconutForms)
        pcall(tbl12.CleanupESP)
        pcall(tbl12.ClearMutedSounds)
        pcall(tbl12.WakeRuntimeGates)
        pcall(tbl12.DisconnectRuntimeConnections)
        pcall(tbl12.StopControlCharacter)
        pcall(tbl12.StopFly)
        pcall(tbl10.CancelAll)
        pcall(tbl13.ClearModels, true)
        pcall(tbl13.CleanupCandidates)

        if v18 then
            pcall(tbl12.DestroyToy, v18)
            v18 = nil
        end

        tbl12.ClearCustomAssets()

        pcall(function()
            RunService:UnbindFromRenderStep("RSCZoom")
        end)

        pcall(function()
            RunService:UnbindFromRenderStep("RSC-AR")
        end)

        for _, toggle in pairs(toggles) do
            if toggle and toggle.SetValue then
                pcall(function()
                    toggle:SetValue(toggle.Default or false)
                end)
            end
        end

        table.clear(tbl7.AutoClicker)
        table.clear(tbl7.AutoClickerTargetPoses)

        for k in pairs(tbl8) do
            tbl8[k] = false
        end

        for _, option in pairs(options) do
            if option.SetValue and option.Default ~= nil then
                pcall(function()
                    option:SetValue(option.Default)
                end)
            end
        end

        pcall(tbl12.RestoreWaterSettings)
        pcall(tbl12.RestoreSkySettings)

        if typeof(screenGui) == "Instance" then
            screenGui:Destroy()
        end

        if typeof(part2) == "Instance" then
            part2:Destroy()
        end

        if typeof(part3) == "Instance" then
            part3:Destroy()
        end

        getgenv().EterniumRunning = false
        pcall(function() workspace.FallenPartsDestroyHeight = getgenv().EterniumOriginalFallenHeight end)
    end)

    task.spawn(function()
        for _, v20 in lib.Tabs, nil, nil do
            for _, v21 in v20.Groupboxes, nil, nil do
                v21:Resize()
            end
        end
    end)

    do
        local tbl16 = {}

        table.insert(lib.Signals, Players.PlayerRemoving:Connect(function(player)
            if flag11 then
                return
            end

            if tbl9.SelectedACPoseCenter == player then
                tbl9.SelectedACPoseCenter = nil
            end

            local tbl17 = {}
            local flag12 = tbl7.SelectedPlayersAC[player] == true

            for _, playerDropdown in ipairs(tbl7.PlayerDropdowns) do
                if playerDropdown.Selected[player] then
                    playerDropdown.Selected[player] = nil
                    playerDropdown.Values[player] = nil
                    table.insert(tbl17, playerDropdown)
                end
            end

            if flag12 and tbl12.SyncACPoseTargets then
                task.defer(tbl12.SyncACPoseTargets)
            end

            if #tbl17 == 0 then
                return
            end
            tbl12.NotifyEvent("Player Left", { leftPlayer = tbl12.FormatPlayer(player), listCount = #tbl17 }, "Player Left")
            tbl16[player.UserId] = tbl17
        end))

        table.insert(lib.Signals, Players.PlayerAdded:Connect(function(player)
            local v20 = tbl16[player.UserId]
            if not v20 or flag11 or not getgenv().EterniumRunning then
                return
            end
            tbl16[player.UserId] = nil

            for _, v21 in ipairs(v20) do
                if not table.find(v21.Dropdown.Values, player) then
                    v21.Dropdown:AddValues({ player })
                end

                if v21.Multi == false then
                    v21.Dropdown:SetValue(player)
                    table.clear(v21.Values)
                    v21.Values[player] = true
                    table.clear(v21.Selected)
                    v21.Selected[player] = true
                else
                    local tbl17 = {}

                    for k, v22 in pairs(v21.Selected) do
                        tbl17[k] = v22
                    end

                    tbl17[player] = true
                    v21.Dropdown:SetValue(tbl17)
                    table.clear(v21.Values)

                    for k, v22 in pairs(tbl17) do
                        v21.Values[k] = v22
                    end

                    v21.Selected[player] = true
                end
            end

            tbl12.NotifyEvent("Player Rejoined", { rejoinedPlayer = tbl12.FormatPlayer(player), listCount = #v20 }, "Player Rejoined")
        end))
    end

    fn18("Script loaded in " .. math.round((tick() - getgenv().LoadTime) * 100) / 100 .. " seconds", "Eternium", 71450094482101)
    getgenv().LoadTime = nil

    return {}
end
