                                                for _, child in ipairs(v18:GetChildren()) do
                                                    if child:IsA("BasePart") then
                                                        if tbl12.ApplyCharacterHighlightPart then
                                                            tbl12.ApplyCharacterHighlightPart(child, "Anti Kick")
                                                        end

                                                        isMeshPart = child.Transparency ~= transparency and (child:IsA("MeshPart") or child.Name == "Part")

                                                        if isMeshPart then
                                                            child.Transparency = transparency
                                                        end

                                                        if child.CanCollide then
                                                            child.CanCollide = false
                                                        end

                                                        if child.CanQuery then
                                                            child.CanQuery = false
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                else
                                    stickyPart = v18:WaitForChild("StickyPart", 1.5)
                                    stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 1.5)

                                    if not (stickyPart and stickyWeld) or not tbl12.SNO(stickyPart) then
                                        tbl12.DestroyToy(v18)
                                        v18 = nil
                                    elseif v18 then
                                        v18.Name = "ShurikenRSC"

                                        task.spawn(function()
                                            local touchInterest = stickyPart:WaitForChild("TouchInterest", 2.5)

                                            if touchInterest then
                                                touchInterest:Destroy()
                                            end
                                        end)

                                        tbl11.StickyPartEvent:FireServer(stickyPart, ragdollTouchedHitbox, CFrame.new(0, -0.3, 0) * CFrame.Angles(1.5707963267948966, 0, 0))
                                        now3 = tick()

                                        while true do
                                            fn20()
                                            flag12 = stickyWeld.Part1 == ragdollTouchedHitbox or not stickyWeld.Parent or not ragdollTouchedHitbox.Parent or not v24.Parent
                                            flag13 = flag12 or v24.Health == 0 or tick() - now3 > 0.5
                                            if not flag13 then
                                                continue
                                            end
                                            break
                                        end

                                        parent2 = v18 and v18.Parent

                                        if parent2 then
                                            if not tbl8.AntiKick then
                                                tbl12.DestroyToy(v18)
                                                v18 = nil
                                            else
                                                shurHighlight = v18:FindFirstChild("ShurHighlight")

                                                if not shurHighlight then
                                                    shurHighlight = Instance.new("Highlight")
                                                    shurHighlight.Name = "ShurHighlight"
                                                    shurHighlight.Adornee = v18
                                                    shurHighlight.Parent = v18
                                                end

                                                if shurHighlight.Enabled ~= antiKickSettings.Highlight then
                                                    shurHighlight.Enabled = antiKickSettings.Highlight
                                                end

                                                if shurHighlight.FillColor ~= antiKickSettings.HighlightFill then
                                                    shurHighlight.FillColor = antiKickSettings.HighlightFill
                                                end

                                                if shurHighlight.OutlineColor ~= antiKickSettings.HighlightOutl then
                                                    shurHighlight.OutlineColor = antiKickSettings.HighlightOutl
                                                end

                                                if shurHighlight.FillTransparency ~= antiKickSettings.HighlightFT then
                                                    shurHighlight.FillTransparency = antiKickSettings.HighlightFT
                                                end

                                                if shurHighlight.OutlineTransparency ~= antiKickSettings.HighlightOT then
                                                    shurHighlight.OutlineTransparency = antiKickSettings.HighlightOT
                                                end

                                                highlight2 = antiKickSettings.Highlight

                                                if highlight2 then
                                                    antiKick = highlight2
                                                else
                                                    forcefieldChar = tbl8.ForcefieldChar
                                                    antiKick = forcefieldChar and tbl7.CharacterHighlightAffects["Anti Kick"]
                                                end

                                                if antiKick then
                                                    transparency = 0
                                                else
                                                    transparency = antiKickSettings.Transparency
                                                end

                                                for _, child in ipairs(v18:GetChildren()) do
                                                    if child:IsA("BasePart") then
                                                        if tbl12.ApplyCharacterHighlightPart then
                                                            tbl12.ApplyCharacterHighlightPart(child, "Anti Kick")
                                                        end

                                                        isMeshPart = child.Transparency ~= transparency and (child:IsA("MeshPart") or child.Name == "Part")

                                                        if isMeshPart then
                                                            child.Transparency = transparency
                                                        end

                                                        if child.CanCollide then
                                                            child.CanCollide = false
                                                        end

                                                        if child.CanQuery then
                                                            child.CanQuery = false
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            else
                                parent2 = v18 and v18.Parent

                                if parent2 then
                                    if not tbl8.AntiKick then
                                        tbl12.DestroyToy(v18)
                                        v18 = nil
                                    else
                                        shurHighlight = v18:FindFirstChild("ShurHighlight")

                                        if not shurHighlight then
                                            shurHighlight = Instance.new("Highlight")
                                            shurHighlight.Name = "ShurHighlight"
                                            shurHighlight.Adornee = v18
                                            shurHighlight.Parent = v18
                                        end

                                        if shurHighlight.Enabled ~= antiKickSettings.Highlight then
                                            shurHighlight.Enabled = antiKickSettings.Highlight
                                        end

                                        if shurHighlight.FillColor ~= antiKickSettings.HighlightFill then
                                            shurHighlight.FillColor = antiKickSettings.HighlightFill
                                        end

                                        if shurHighlight.OutlineColor ~= antiKickSettings.HighlightOutl then
                                            shurHighlight.OutlineColor = antiKickSettings.HighlightOutl
                                        end

                                        if shurHighlight.FillTransparency ~= antiKickSettings.HighlightFT then
                                            shurHighlight.FillTransparency = antiKickSettings.HighlightFT
                                        end

                                        if shurHighlight.OutlineTransparency ~= antiKickSettings.HighlightOT then
                                            shurHighlight.OutlineTransparency = antiKickSettings.HighlightOT
                                        end

                                        highlight2 = antiKickSettings.Highlight

                                        if highlight2 then
                                            antiKick = highlight2
                                        else
                                            forcefieldChar = tbl8.ForcefieldChar
                                            antiKick = forcefieldChar and tbl7.CharacterHighlightAffects["Anti Kick"]
                                        end

                                        if antiKick then
                                            transparency = 0
                                        else
                                            transparency = antiKickSettings.Transparency
                                        end

                                        for _, child in ipairs(v18:GetChildren()) do
                                            if child:IsA("BasePart") then
                                                if tbl12.ApplyCharacterHighlightPart then
                                                    tbl12.ApplyCharacterHighlightPart(child, "Anti Kick")
                                                end

                                                isMeshPart = child.Transparency ~= transparency and (child:IsA("MeshPart") or child.Name == "Part")

                                                if isMeshPart then
                                                    child.Transparency = transparency
                                                end

                                                if child.CanCollide then
                                                    child.CanCollide = false
                                                end

                                                if child.CanQuery then
                                                    child.CanQuery = false
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end)
        end

        task.spawn(function()
            while task.wait(0.2) do
                if flag11 then
                    return
                end

                if not tbl8.AntiKick2 and not tbl12.WaitForRuntimeToggle("AntiKick2") then
                    return
                end
                local v22, v23, v24 = tbl12.Char()

                if v24 then
                    if not v24:GetAttribute("BrokenPCLD") or v24.Health <= 0 then
                        local result = nil

                        if v24.Health > 0 then
                            fn18("Starting PCLD Break...", "PCLD Breaker")

                            task.spawn(function()
                                repeat
                                    v24.Health = 0
                                    v24:ChangeState(Enum.HumanoidStateType.Dead)
                                    fn20()
                                until result
                            end)
                        else
                            fn18("Detected death, breaking PCLD again...", "PCLD Breaker")
                        end

                        result = localPlayer.CharacterAdded:Wait()
                        local humanoid = result:WaitForChild("Humanoid", 5)

                        if humanoid then
                            local result2 = nil

                            task.spawn(function()
                                repeat
                                    humanoid.Health = 0
                                    humanoid:ChangeState(Enum.HumanoidStateType.Dead)
                                    fn20()
                                until result2
                            end)

                            result2 = localPlayer.CharacterAdded:Wait()
                            local humanoid2 = result2:WaitForChild("Humanoid", 5)

                            if humanoid2 then
                                humanoid2:SetAttribute("BrokenPCLD", true)
                                fn18("Done!", "PCLD Breaker")
                            end
                        end
                    end
                end
            end
        end)

        do
            local flag12 = false

            task.delay(2.5, function()
                flag12 = true
            end)

            RunService.Heartbeat:Connect(function(deltaTime)
                if flag11 or not flag12 or not tbl8.AutoAntiLag then
                    return
                end
                local antiLagSens = tbl9.AntiLagSens

                if math.floor(1 / deltaTime) < antiLagSens and toggles.AntiLag and not toggles.AntiLag.Value then
                    fn18("Anti Lag Enabled || Too Low FPS", "Auto Anti Lag")
                    toggles.AntiLag:SetValue(true)
                end
            end)
        end

        task.spawn(function()
            task.wait(0.5)

            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.AntiSnowball and not tbl12.WaitForRuntimeToggle("AntiSnowball") then
                    return
                end

                if tbl8.GucciAntiGrab then
                    repeat
                        task.wait()
                    until not tbl8.GucciAntiGrab

                    task.wait(1)
                end

                if tbl8.AntiBanana then
                    local v22 = tbl12.Char()

                    if v22 and v22:FindFirstChild("Right Leg") then
                        while true do
                            task.wait()
                            local v23 = tbl12.Char()
                            if v23 and v23:FindFirstChild("Right Leg") then
                                continue
                            end
                            break
                        end
                    end
                end

                local v22, v23, v24 = tbl12.Char()
                local weldHRP = v23 and v23:FindFirstChild("WeldHRP")

                if not (not weldHRP or not v24 or v24.Health == 0 or not v23) then
                    tbl11.RagdollRemote:FireServer(v23, 0.5)

                    if not v24.SeatPart then
                        v24.Sit = false
                    end

                    v24.AutoRotate = true

                    if weldHRP.Enabled then
                        ContextActionService:UnbindAction("JumpRemover")
                        v24:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
                        tbl12.RepositionLimbs(v22)
                        tbl12.ToggleCollisions(v22, false, false, true)
                    end
                end
            end
        end)

        task.spawn(function()
            task.wait(2)

            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.AntiBanana and not tbl12.WaitForRuntimeToggle("AntiBanana") then
                    return
                end
                local rightLeg, v22, v23 = tbl12.Char()
                rightLeg = rightLeg and rightLeg:FindFirstChild("Right Leg")
                local gucciAntiGrab = tbl8.GucciAntiGrab

                if rightLeg and v22 and v23 and v23.Health ~= 0 and tbl12.IsNetworkOwner(v22) then
                    if gucciAntiGrab then
                        toggles.GucciAntiGrab:SetValue(false)
                        task.wait(0.25)
                    end

                    v23.Sit = false
                    v23.HipHeight = 2
                    tbl12.BreakLimb(localPlayer, "Legs")
                    local connection = nil

                    connection = v23:GetPropertyChangedSignal("HipHeight"):Connect(function()
                        if not tbl8.AntiBanana then
                            return connection:Disconnect()
                        end
                        v23.HipHeight = 2
                    end)

                    local now3 = tick()

                    while true do
                        task.wait()
                        if not (not rightLeg.Parent or v23.Health == 0 or tick() - now3 > 0.75) then
                            continue
                        end
                        break
                    end

                    if gucciAntiGrab then
                        toggles.GucciAntiGrab:SetValue(true)
                    end
                elseif v23 and v23.Health == 0 then
                    localPlayer.CharacterAdded:Wait()
                    task.wait(0.5)
                end
            end
        end)

        do
            local gameCorrectionsNotify = ReplicatedStorage.GameCorrectionEvents.GameCorrectionsNotify

            if gameCorrectionsNotify then
                local n36 = 0

                gameCorrectionsNotify.OnClientEvent:Connect(function(arg)
                    if flag11 then
                        return
                    end

                    if arg == "Flying" then
                        local now3 = tick()

                        if now3 - n36 > 1 then
                            n36 = now3
                            tbl9.KickFlags = 1
                        else
                            tbl9.KickFlags = tbl9.KickFlags + 1
                        end

                        if tbl8.AutoReset then
                            if tbl9.KickFlags >= 4 and tbl8.AutoLeave then
                                return localPlayer:Kick("Eternium (Auto Reset)\nAvoided Kick")
                            end
                            local v22, v23, v24 = tbl12.Char()

                            if v24 then
                                v24:ChangeState(Enum.HumanoidStateType.Running)
                                v24:ChangeState(Enum.HumanoidStateType.Dead)

                                if tbl9.KickFlags == 1 then
                                    fn18("Reset due to kick flag", "Auto Reset")
                                end
                            end
                        end
                    end
                end)
            end
        end

        do
            local connection = nil

            local function fn21()
                local v22, head = tbl12.Char()
                head = head and v22:FindFirstChild("Head")
                if not head then
                    return
                end

                connection = head.ChildAdded:Connect(function(child)
                    if flag11 then
                        return
                    end

                    if not child:IsA("StringValue") then
                        return
                    end
                    local v23 = Players:FindFirstChild(child.Value)

                    if child.Name == "PartOwner" and v23 then
                        tbl9.WhoGrabbed = tbl12.FormatPlayer(v23)

                        if tbl12.UpdateLastGrabbedLabel then
                            tbl12.UpdateLastGrabbedLabel()
                        end

                        if tbl8.CounterAttack and not tbl12.IsProtectedPlayer(v23, true) then
                            local v24, v25 = tbl12.Char(v23)

                            if tbl9.CounterMethod == "Kill" then
                                tbl12.Kill(v23)
                            elseif tbl9.CounterMethod == "Void" then
                                tbl12.Void(v23)
                            elseif tbl9.CounterMethod == "Grab" and v25 then
                                tbl12.Grab(v25)
                            elseif tbl9.CounterMethod == "Delete Limbs" then
                                tbl12.BreakLimb(v23, tbl9.TargetedLimbCA)
                            elseif tbl9.CounterMethod == "Fling" and v25 and tbl12.SNO(v25) then
                                local _, ownRoot = tbl12.Char()
                                if ownRoot then v25.AssemblyLinearVelocity = ownRoot.CFrame.LookVector * 100 + Vector3.new(0, 25, 0) end
                            elseif tbl9.CounterMethod == "Teleport to Spawn" and tbl12.SNO(v25) then
                                tbl12.Teleport(v25, CFrame.new(0, 10, 0))
                            elseif tbl9.CounterMethod == "Anchor" then
                                task.spawn(tbl12.SetAnchored, v23, true)
                            end
                        end
                    end
                end)
            end

            localPlayer.CharacterAdded:Connect(function(character)
                if connection then
                    connection:Disconnect()
                end

                while true do
                    task.wait()
                    local head = flag11

                    if not flag11 then
                        head = character:FindFirstChild("Humanoid") and character:FindFirstChild("HumanoidRootPart") and character:FindFirstChild("Head")
                    end

                    if not head then
                        continue
                    end
                    break
                end

                if flag11 then
                    return
                end
                fn21()
            end)

            fn21()
        end

        tbl12.SetRuntimeConnection("ESPPlayerAdded", Players.PlayerAdded, true, function(arg)
            if not flag11 and tbl8.PlayerESP and arg ~= localPlayer then
                tbl12.CreatePlayerESP(arg)
            end
        end)

        tbl12.SetRuntimeConnection("ESPPlayerRemoving", Players.PlayerRemoving, true, function(arg)
            if tbl12.RemovePlayerESP then
                tbl12.RemovePlayerESP(arg)
            end
        end)

        tbl12.SetRuntimeConnection("ESPDescendantAdded", workspace.DescendantAdded, true, function(arg)
            if flag11 then
                return
            end

            if arg:IsA("BasePart") and arg.Name == "StickyPart" then
                if tbl8.StickyESP then
                    tbl12.CreateStickyESP(arg.Parent)
                end
            end

            if arg:IsA("BasePart") and arg.Name == "PlayerCharacterLocationDetector" and arg.Parent == workspace then
                tbl7.PCLDParts[arg] = true

                if tbl8.PCLDESP and not tbl12.IsWaitingPCLD(arg) then
                    tbl12.CreatePCLDESP(arg)
                end
            end
        end)

        for _, child in pairs(workspace:GetChildren()) do
            if child:IsA("BasePart") and child.Name == "PlayerCharacterLocationDetector" then
                tbl7.PCLDParts[child] = true

                if tbl8.PCLDESP and not tbl12.IsWaitingPCLD(child) then
                    tbl12.CreatePCLDESP(child)
                end
            end
        end

        workspace.ChildAdded:Connect(function(child)
            if flag11 then
                return
            end

            if child.Name == "BlackHoleKick" then
                tbl9.BlackHoles = tbl9.BlackHoles + 1
                local v22 = nil

                for _, v23 in pairs(tbl7.PlayerList) do
                    if v23 == localPlayer or tbl7.KickLogs[localPlayer] then
                        v22 = nil
                    else
                        local character = v23.Character
                        character = character and character:FindFirstChild("HumanoidRootPart")

                        if character and character.Anchored and not tbl7.KickLogs[v23] then
                            tbl12.NotifyEvent("Kicked Player", { kickedPlayer = tbl12.FormatPlayer(v23) }, "Player Kicked")
                            tbl7.KickLogs[v23] = true
                            v22 = v23
                            break
                        else
                            v22 = nil
                        end
                    end
                end

                local hole = child:WaitForChild("Hole", 1.5)
                if not hole then
                    return
                end
                local billboardGui = hole:WaitForChild("BillboardGui", 1.5)
                if not billboardGui then
                    return
                end
                local large = billboardGui:WaitForChild("Large", 1.5)
                local small = large and billboardGui:WaitForChild("Small", 1.5)
                if not small then
                    return
                end

                if tbl8.CustomBlackholeSound and tbl9.CustomBlackholeSound then
                    local drone = hole:WaitForChild("Drone", 1.5)
                    if not drone then
                        return
                    end
                    drone.SoundId = tbl9.CustomBlackholeSound
                end

                if tbl8.CustomBlackHole and tbl9.CustomBlackhole then
                    large.Image = tbl9.CustomBlackhole
                    hole.Transparency = 1
                    small.Visible = false
                end

                if tbl9.CustomBHColor then
                    large.ImageColor3 = tbl9.CustomBHColor
                    small.ImageColor3 = tbl9.CustomBHColor
                end

                tbl12.CreateBlackHoleESP(child, v22)

                if tbl8.BlackholeStaying then
                    task.wait(4.75)
                    if not tbl8.BlackholeStaying then
                        return
                    end
                    child.Archivable = true
                    local clone = child:Clone()
                    clone.Name = "StayedBH"
                    child:Destroy()
                    clone.Parent = workspace
                    local hole2 = clone:FindFirstChild("Hole")

                    if v22 then
                        hole2 = hole2 and hole2:FindFirstChild("Blackhole")

                        if hole2 then
                            hole2:Destroy()
                        end

                        tbl12.CreateBlackHoleESP(clone, v22)
                    end

                    repeat
                        task.wait(0.1)
                    until not tbl8.BlackholeStaying

                    if clone.Parent then
                        clone:Destroy()
                    end
                end
            end
        end)

        task.spawn(function()
            local tbl16 = {}
            local handle = workspace.Slots:GetChildren()[1].SlotHandle.Handle
            local handle2 = workspace.Slots:GetChildren()[2].SlotHandle.Handle
            local handle3 = workspace.Slots:GetChildren()[3].SlotHandle.Handle
            local handle4 = workspace.Slots:GetChildren()[4].SlotHandle.Handle
            local handle5 = workspace.Slots:GetChildren()[5].SlotHandle.Handle
            tbl16[1] = handle
            tbl16[2] = handle2
            tbl16[3] = handle3
            tbl16[4] = handle4
            tbl16[5] = handle5
            local timeText = workspace.Slots:GetChildren()[5].Screen.SlotGui.TimeLeftFrame.TimeText
            local coinAmount = workspace.Slots:GetChildren()[5].Screen.SlotGui.CoinsFrame.CoinAmount

            while task.wait(0.5) do
                if flag11 then
                    return
                end

                if not tbl8.AutoSlot and not tbl12.WaitForRuntimeToggle("AutoSlot") then
                    return
                end
                local v22, v23, v24 = tbl12.Char()

                if timeText.Text == "0:00" and v23 and v24 and v24.Health > 0 then
                    for i = 1, #tbl16 do
                        if tbl8.AutoSlot then
                            if tbl12.SNO(tbl16[i]) then
                                task.wait(1)

                                if timeText.Text ~= "0:00" then
                                    fn18("Rolled the casino and got: " .. string.sub(tbl16[i].Parent.Parent.Screen.SlotGui.CoinsFrame.CoinAmount.Text, -3) .. " Coins", "Auto Slots")
                                    break
                                else
                                    continue
                                end
                            else
                                continue
                            end
                        end

                        break
                    end

                    task.wait(1)

                    if timeText.Text == "0:00" then
                        fn18("No available lottery found, to farm coins switch server or retoggle", "Auto Slots")

                        repeat
                            task.wait()
                        until not tbl8.AutoSlot
                    end
                end
            end
        end)

        task.spawn(function()
            while task.wait() do
                if flag11 then
                    return
                end

                if not (tbl8.AutoExplodeTarget or tbl8.AutoExplodeServer) and not tbl12.WaitForRuntimeCondition("AutoExplodeLoop", function()
                        return tbl8.AutoExplodeTarget or tbl8.AutoExplodeServer
                    end) then
                    return
                end

                if tbl9.ExplosionMethod then
                    if not (inPlot.Value and not inOwnedPlot.Value) then
                        local serverMode = tbl8.AutoExplodeServer == true

                        for _, v22 in ipairs(tbl12.GetTargets(serverMode, tbl7.SelectedPlayersExp)) do
                            if not (flag11 or not (tbl8.AutoExplodeTarget or tbl8.AutoExplodeServer) or not tbl9.ExplosionMethod) then
                                if not (not (serverMode or tbl7.SelectedPlayersExp[v22]) or v22.Parent ~= Players) then
                                    local value = v22.InPlot.Value

                                    if value then
                                        value = not (localPlayer.InOwnedPlot.Value or tbl9.ExplosionMethod == "BallSnowball")
                                    end

                                    if not value then
                                        local v23, v24, v25 = tbl12.Char(v22)

                                        if v24 and v25 and v25.Health ~= 0 and not tbl7.States.Owning then
                                            tbl12.ExplodeMissile(v24, tbl9.ExplosionMethod, tbl9.MissilesToFire, true)
                                        end
                                    end
                                end

                                continue
                            end

                            break
                        end
                    end
                end
            end
        end)

        TextChatService.OnIncomingMessage = function(arg)
            if flag11 then
                return
            end

            if arg.Text == "You are not able to chat with this person." then
                return false
            end
        end

        task.spawn(function()
            while true do
                if flag11 then
                    return
                else
                    if not tbl8.SoundSpam and not tbl12.WaitForRuntimeToggle("SoundSpam") then
                        break
                    end

                    for k in pairs(tbl7.Sounds) do
                        if tbl8.SoundSpam then
                            task.spawn(function()
                                if rbxGeneral then pcall(function() rbxGeneral:SendAsync("/w . " .. tostring(k)) end) end
                            end)

                            continue
                        end

                        break
                    end

                    task.wait(tbl9.SoundsExternalDelay)
                end
            end
        end)

        if tbl11.Packet then
            tbl11.Packet.OnClientEvent:Connect(function(arg, arg2)
                if typeof(arg2) == "string" and arg2:sub(1, #tbl12.EterniumTag) == tbl12.EterniumTag then
                    tbl12.RegisterScriptUser(arg)
                    return
                end

                tbl12.PacketHandler(arg, arg2, "EGL")
            end)

            local function sendBeacon()
                local packet = tbl11.Packet

                if packet and not flag11 then
                    pcall(packet.FireServer, packet, tbl12.EterniumTag)
                end
            end

            task.spawn(function()
                task.wait(2)

                while not flag11 do
                    sendBeacon()
                    task.wait(25)
                end
            end)

            Players.PlayerAdded:Connect(function()
                task.wait(3)
                sendBeacon()
            end)
        end

        if tbl11.CreateGrabLine then
            tbl11.CreateGrabLine.OnClientEvent:Connect(function(arg, arg2, arg3)
                tbl12.PacketHandler(arg, arg2, "CGL")
                tbl12.PacketHandler(arg, arg3, "CGL")
                tbl12.LineLagHandler(arg, arg2, arg3)
            end)
        end

        isHeld:GetPropertyChangedSignal("Value"):Connect(function()
            if flag11 then
                return
            end

            if isHeld.Value and tbl8.FasterEscape then
                tbl12.Char()
                local heldTimer = localPlayer:FindFirstChild("HeldTimer")
                local struggle = tbl11.Struggle
                local playerGui2 = localPlayer:FindFirstChild("PlayerGui")
                playerGui2 = playerGui2 and playerGui2:FindFirstChild("ControlsGui")
                local escape = playerGui2 and playerGui2:FindFirstChild("PCFrame") and playerGui2.PCFrame:FindFirstChild("Escape")
                local fasterEscape = tbl9.FasterEscape
                local n36 = tick() + fasterEscape + 1

                while isHeld.Value and not flag11 and task.wait() do
                    local value = math.floor(n36 - tick())

                    if value <= 0 then
                        heldTimer.Value = 0
                        escape.Visible = true
                    else
                        heldTimer.Value = value
                    end

                    if value <= 0 and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        struggle:FireServer(localPlayer)
                        ContextActionService:UnbindAction("Escape")
                        ContextActionService:UnbindAction("JumpRemover")
                    end
                end

                escape.Visible = false
            end
        end)

        task.spawn(function()
            local tbl16 = {}
            local obj = setmetatable({}, { __mode = "k" })
            local tbl17 = { "Torso", "Right Leg", "Left Leg", "Right Arm", "Left Arm", "Head" }

            local tbl18 = {
                ["Right Leg"] = Vector3.new(0, 1, 0),
                ["Left Leg"] = Vector3.new(0, 1, 0),
                ["Right Arm"] = Vector3.new(1, 0.5, 0),
                ["Left Arm"] = Vector3.new(-1, 0.5, 0),
                Head = Vector3.new(0, 1, 0),
            }

            local function fn21(arg)
                local autoClickerTransparency = tbl9.AutoClickerTransparency

                for _, v22 in ipairs(arg.Character:QueryDescendants("BasePart")) do
                    if arg.Transparency[v22] == nil then
                        arg.Transparency[v22] = v22.LocalTransparencyModifier
                    end

                    v22.LocalTransparencyModifier = autoClickerTransparency
                end

                arg.TransparencyValue = autoClickerTransparency
            end

            local function fn22(arg)
                local v22 = obj[arg]
                obj[arg] = nil

                if v22 then
                    if v22.TransparencyConnection then
                        v22.TransparencyConnection:Disconnect()
                    end

                    for k, v23 in v22.Transparency, nil, nil do
                        if k.Parent then
                            k.LocalTransparencyModifier = v23
                        end
                    end
                end

                local character = v22 and v22.Character or tbl12.Char(arg)
                local torso = character and character:FindFirstChild("Torso")
                local autoClickerBP = torso and torso:FindFirstChild("AutoClickerBP")
                torso = torso and torso:FindFirstChild("AutoClickerBG")

                if autoClickerBP then
                    autoClickerBP:Destroy()
                end

                if torso then
                    torso:Destroy()
                end

                if character then
                    for _, v23 in ipairs(tbl17) do
                        local v24 = character:FindFirstChild(v23)

                        if v24 then
                            if v23 == "Torso" or v23 == "Head" then
                                v24.CanCollide = true
                            end

                            local ballSocketConstraint = v24:FindFirstChild("BallSocketConstraint")

                            if ballSocketConstraint then
                                ballSocketConstraint.LimitsEnabled = true
                                ballSocketConstraint.TwistLimitsEnabled = true
                                local v25 = tbl18[v23]

                                if v25 then
                                    ballSocketConstraint.Attachment1.Position = v25
                                end
                            end

                            local autoClickerBG = v24:FindFirstChild("AutoClickerBG")

                            if autoClickerBG then
                                autoClickerBG:Destroy()
                            end
                        end
                    end
                end
            end

            tbl12.CleanupAutoClicker = function()
                for k in obj, nil, nil do
                    fn22(k)
                end
            end

            while task.wait() do
                local selectedPlayersAC = tbl7.SelectedPlayersAC

                if flag11 then
                    for k in selectedPlayersAC, nil, nil do
                        fn22(k)
                    end

                    return
                end

                for k in tbl16, nil, nil do
                    if not selectedPlayersAC[k] then
                        fn22(k)
                        tbl16[k] = nil
                    end
                end

                if not tbl8.AutoClicker then
                    for k in selectedPlayersAC, nil, nil do
                        fn22(k)
                    end

                    if not tbl12.WaitForRuntimeToggle("AutoClicker") then
                        return
                    end
                end

                local v22, v23, v24 = tbl12.Char()
                local torso = v22 and v22:FindFirstChild("Torso")
                local selectedACPoseCenter

                if tbl8.CustomACPoseCenter then
                    selectedACPoseCenter = tbl9.SelectedACPoseCenter
                else
                    selectedACPoseCenter = localPlayer
                end

                local torso2, v25, v26

                if selectedACPoseCenter == localPlayer then
                    torso2 = v22
                    v25 = v23
                    v26 = v24
                else
                    torso2, v25, v26 = tbl12.Char(selectedACPoseCenter)
                end

                torso2 = torso2 and torso2:FindFirstChild("Torso")

                if tbl8.AutoClicker then
                    local head = v22 and v22:FindFirstChild("Head")

                    if head and head.CanCollide then
                        head.CanCollide = false
                    end

                    if torso and torso.CanCollide then
                        torso.CanCollide = false
                    end
                end

                for k in selectedPlayersAC, nil, nil do
                    if v23 and v24 and v24.Health > 0 and torso then
                        if v25 and v26 and v26.Health > 0 and torso2 then
                            if k == selectedACPoseCenter then
                                if tbl16[k] then
                                    fn22(k)
                                    tbl16[k] = nil
                                end
                            else
                                tbl16[k] = true
                                local v27, v28, v29 = tbl12.Char(k)
                                local tbl19 = obj[k]

                                if tbl19 and tbl19.Character ~= v27 then
                                    fn22(k)
                                    tbl19 = nil
                                end

                                local torso3 = tbl19 and tbl19.Character == v27 and tbl19.Parts.Torso or v27 and v27:FindFirstChild("Torso")

                                if v29 and torso3 then
                                    local v30, v31, v32 = tbl12.GetACPose(k)

                                    if not tbl19 or tbl19.Character ~= v27 then
                                        tbl19 = {
                                            Character = v27,
                                            Gyros = {},
                                            GyroTargets = {},
                                            Parts = {},
                                            RagdollParts = {},
                                            Sockets = {},
                                            SocketAttachments = {},
                                            LimbOffsets = {},
                                            RotationValues = {},
                                            RotationFrames = {},
                                            Transparency = {},
                                        }

                                        obj[k] = tbl19
                                        local v33 = tbl19
                                        local v34 = k

                                        v33.TransparencyConnection = v27.DescendantAdded:Connect(function(descendant)
                                            if obj[v34] ~= v33 or not descendant:IsA("BasePart") then
                                                return
                                            end
                                            v33.Transparency[descendant] = descendant.LocalTransparencyModifier
                                            descendant.LocalTransparencyModifier = tbl9.AutoClickerTransparency
                                        end)

                                        local head = v22:FindFirstChild("Head")

                                        if head and head.CanCollide then
                                            head.CanCollide = false
                                        end

                                        if torso.CanCollide then
                                            torso.CanCollide = false
                                        end

                                        for _, v35 in v27:GetChildren() do
                                            if v35:IsA("BasePart") then
                                                if v35.CanCollide then
                                                    v35.CanCollide = false
                                                end

                                                local ragdollLimbPart = v35:FindFirstChild("RagdollLimbPart")

                                                if ragdollLimbPart and ragdollLimbPart.CanCollide then
                                                    ragdollLimbPart.CanCollide = false
                                                end
                                            end
                                        end

                                        for _, v35 in ipairs(tbl17) do
                                            local v36 = v27:FindFirstChild(v35)

                                            if v36 then
                                                tbl19.Parts[v35] = v36
                                                tbl19.RagdollParts[v35] = v36:FindFirstChild("RagdollLimbPart")
                                                local ballSocketConstraint = v36:FindFirstChild("BallSocketConstraint")
                                                tbl19.Sockets[v35] = ballSocketConstraint
                                                tbl19.SocketAttachments[v35] = ballSocketConstraint and ballSocketConstraint.Attachment1
                                            end
                                        end
                                    end

                                    if tbl19.TransparencyValue ~= tbl9.AutoClickerTransparency then
                                        fn21(tbl19)
                                    end

                                    local bodyPosition = tbl19.BodyPosition

                                    if not bodyPosition or bodyPosition.Parent ~= torso3 then
                                        bodyPosition = torso3:FindFirstChild("AutoClickerBP") or Instance.new("BodyPosition")
                                        bodyPosition.Name = "AutoClickerBP"
                                        bodyPosition.D = 450
                                        bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                        bodyPosition.Parent = torso3
                                        tbl19.BodyPosition = bodyPosition
                                        tbl19.BodyTarget = nil
                                    end

                                    local position = (v25.CFrame * v30).Position

                                    if tbl19.BodyTarget ~= position then
                                        bodyPosition.Position = position
                                        tbl19.BodyTarget = position
                                    end

                                    local cframe = CFrame.lookAt(torso3.Position, Vector3.new(torso2.Position.X, torso3.Position.Y, torso2.Position.Z))

                                    for _, v33 in ipairs(tbl17) do
                                        local v34 = tbl19.Parts[v33]

                                        if not v34 or v34.Parent ~= v27 then
                                            v34 = v27:FindFirstChild(v33)
                                            tbl19.Parts[v33] = v34
                                            tbl19.RagdollParts[v33] = v34 and v34:FindFirstChild("RagdollLimbPart")
                                            tbl19.Sockets[v33] = v34 and v34:FindFirstChild("BallSocketConstraint")
                                            tbl19.SocketAttachments[v33] = tbl19.Sockets[v33] and tbl19.Sockets[v33].Attachment1
                                            tbl19.Gyros[v33] = nil
                                            tbl19.GyroTargets[v33] = nil
                                            tbl19.LimbOffsets[v33] = nil
                                        end

                                        if v34 then
                                            if v34.CanCollide then
                                                v34.CanCollide = false
                                            end

                                            local ragdollLimbPart = tbl19.RagdollParts[v33]

                                            if not ragdollLimbPart or not ragdollLimbPart.Parent then
                                                ragdollLimbPart = v34:FindFirstChild("RagdollLimbPart")
                                                tbl19.RagdollParts[v33] = ragdollLimbPart
                                            end

                                            if ragdollLimbPart and ragdollLimbPart.CanCollide then
                                                ragdollLimbPart.CanCollide = false
                                            end

                                            local ballSocketConstraint = tbl19.Sockets[v33]

                                            if not ballSocketConstraint or not ballSocketConstraint.Parent then
                                                ballSocketConstraint = v34:FindFirstChild("BallSocketConstraint")
                                                tbl19.Sockets[v33] = ballSocketConstraint
                                                tbl19.SocketAttachments[v33] = ballSocketConstraint and ballSocketConstraint.Attachment1
                                                tbl19.LimbOffsets[v33] = nil
                                            end

                                            if ballSocketConstraint then
                                                if ballSocketConstraint.LimitsEnabled then
                                                    ballSocketConstraint.LimitsEnabled = false
                                                end

                                                if ballSocketConstraint.TwistLimitsEnabled then
                                                    ballSocketConstraint.TwistLimitsEnabled = false
                                                end

                                                local v35 = v32[v33]
                                                local v36 = tbl19.SocketAttachments[v33]

                                                if v35 and v36 and tbl19.LimbOffsets[v33] ~= v35 then
                                                    v36.Position = v35
                                                    tbl19.LimbOffsets[v33] = v35
                                                end
                                            end

                                            local autoClickerBG = tbl19.Gyros[v33]

                                            if not autoClickerBG or autoClickerBG.Parent ~= v34 then
                                                autoClickerBG = v34:FindFirstChild("AutoClickerBG") or Instance.new("BodyGyro")
                                                autoClickerBG.Name = "AutoClickerBG"
                                                autoClickerBG.D = 500
                                                autoClickerBG.P = 7500
                                                autoClickerBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                                                autoClickerBG.Parent = v34
                                                tbl19.Gyros[v33] = autoClickerBG
                                                tbl19.GyroTargets[v33] = nil
                                            end

                                            local v35 = v31[v33]

                                            if tbl19.RotationValues[v33] ~= v35 then
                                                tbl19.RotationValues[v33] = v35
                                                tbl19.RotationFrames[v33] = CFrame.Angles(math.rad(v35.X), math.rad(v35.Y), math.rad(v35.Z))
                                            end

                                            local v36 = tbl19.RotationFrames[v33]
                                            local cFrame2

                                            if v33 == "Torso" then
                                                cFrame2 = cframe * v36
                                            else
                                                cFrame2 = torso3.CFrame * v36
                                            end

                                            if tbl19.GyroTargets[v33] ~= cFrame2 then
                                                autoClickerBG.CFrame = cFrame2
                                                tbl19.GyroTargets[v33] = cFrame2
                                            end
                                        end
                                    end

                                    local n36 = v23.Position - torso3.Position

                                    if n36:Dot(n36) < 900 or tbl12.SNO(torso3) then
                                        tbl12.Grab(torso3)
                                        local ragdolled = v29:FindFirstChild("Ragdolled")

                                        if tbl8.RagdollInAC and ragdolled and not ragdolled.Value then
                                            task.spawn(tbl12.Ragdoll, v27)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)

        do
            local obj = setmetatable({}, { __mode = "k" })

            local function fn21()
                return tbl8.ImmunityAntiGrab or tbl8.ImmunityAntiExplosion
            end

            local function fn22(arg, arg2)
                local tbl16 = obj[arg]

                if not tbl16 or tbl16.Root ~= arg2 then
                    tbl16 = { Root = arg2, CFrame = arg2.CFrame }
                    obj[arg] = tbl16
                end

                return tbl16
            end

            local function fn23(arg)
                local root = arg.Root
                local cFrame2 = arg.CFrame
                local restoring = arg.Restoring

                if not restoring then
                    restoring = not (root and root.Parent and cFrame2)
                end

                if restoring then
                    return
                end
                arg.Restoring = true
                arg.OwnGrab = true

                task.spawn(function()
                    pcall(function()
                        if tbl12.SNO(root, 0.4) then
                            for i = 1, 3 do
                                if root.Parent then
                                    root.CFrame = cFrame2
                                    tbl12.ResetVelocity(root)
                                    RunService.Heartbeat:Wait()
                                    continue
                                end

                                break
                            end

                            tbl12.RNO(root)
                        end
                    end)

                    arg.Restoring = false
                end)
            end

            task.spawn(function()
                while task.wait() do
                    if flag11 then
                        return
                    end

                    if not fn21() then
                        table.clear(obj)
                        if not tbl12.WaitForRuntimeCondition("ImmunityPosition", fn21) then
                            return
                        end
                    end

                    for k in tbl7.ImmunePlayers, nil, nil do
                        local head, v22, v23 = tbl12.Char(k)
                        head = head and head:FindFirstChild("Head")
                        head = head and head:FindFirstChild("PartOwner")
                        local value = head and head:IsA("StringValue") and head.Value
                        local inPlot2 = k:FindFirstChild("InPlot")

                        if v22 and v23 and v23.Health > 0 and inPlot2 and not inPlot2.Value then
                            local v24 = fn22(k, v22)

                            if value and value ~= "" then
                                if value ~= localPlayer.Name and not v24.OwnGrab and not v24.Held and tbl8.ImmunityAntiGrab then
                                    v24.Held = true
                                    fn23(v24)
                                end
                            elseif v24.Held then
                                local lockUntil = os.clock() + 0.35
                                v24.Held = false
                                v24.LockUntil = lockUntil
                                fn23(v24)
                            elseif v24.OwnGrab then
                                if not v24.Restoring then
                                    v24.OwnGrab = nil
                                end
                            elseif os.clock() >= (v24.LockUntil or 0) and not v24.Restoring then
                                v24.CFrame = v22.CFrame
                            end
                        end
                    end

                    for k in obj, nil, nil do
                        if not (k.Parent and tbl7.ImmunePlayers[k]) then
                            obj[k] = nil
                        end
                    end
                end
            end)

            lib:GiveSignal(workspace.ChildAdded:Connect(function(child)
                if flag11 or not tbl8.ImmunityAntiExplosion or not child:IsA("BasePart") or child.Name ~= "Part" then
                    return
                end

                for k in tbl7.ImmunePlayers, nil, nil do
                    local v22, v23, v24 = tbl12.Char(k)
                    local inPlot2 = k:FindFirstChild("InPlot")

                    if v23 and v24 and v24.Health > 0 and inPlot2 and not inPlot2.Value and (child.Position - v23.Position).Magnitude <= 20 then
                        local v25 = fn22(k, v23)
                        v25.LockUntil = os.clock() + 0.5
                        fn23(v25)
                    end
                end
            end))
        end

        task.spawn(function()
            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.ImmunityAntiKick then
                    for k, v22 in tbl7.ImmuneShurikens, nil, nil do
                        tbl12.DestroyToy(v22)
                        tbl7.ImmuneShurikens[k] = nil
                    end

                    if not tbl12.WaitForRuntimeToggle("ImmunityAntiKick") then
                        return
                    end
                end

                for k in tbl7.ImmunePlayers, nil, nil do
                    local v22, v23, v24 = tbl12.Char()
                    local v25, ragdollTouchedHitbox, v26 = tbl12.Char(k)
                    ragdollTouchedHitbox = ragdollTouchedHitbox and ragdollTouchedHitbox:FindFirstChild("RagdollTouchedHitbox")
                    local inPlot2 = k:FindFirstChild("InPlot")

                    if not (not v25 or not v23 or not v24 or v24.Health == 0 or not ragdollTouchedHitbox or inPlot2 and inPlot2.Value) then
                        local v27 = tbl7.ImmuneShurikens[k]
                        local stickyWeld = v27 and v27:FindFirstChild("StickyPart") and v27.StickyPart:FindFirstChild("StickyWeld")

                        if not (stickyWeld and stickyWeld.Part1 == ragdollTouchedHitbox) then
                            tbl12.DestroyToy(tbl7.ImmuneShurikens[k])
                            local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
                            local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 1.5)
                            local stickyWeld2 = stickyPart and stickyPart:WaitForChild("StickyWeld", 1.5)

                            if not (stickyPart and stickyWeld2) or not tbl12.SNO(stickyPart) then
                                tbl12.DestroyToy(NinjaShuriken)
                            else
                                task.spawn(function()
                                    local touchInterest = stickyPart:WaitForChild("TouchInterest", 2.5)

                                    if touchInterest then
                                        touchInterest:Destroy()
                                    end
                                end)

                                tbl11.StickyPartEvent:FireServer(stickyPart, ragdollTouchedHitbox, CFrame.new(0, -0.3, 0) * CFrame.Angles(1.5707963267948966, 0, 0))
                                local now3 = tick()

                                while true do
                                    fn20()
                                    if not (stickyWeld2.Part1 == ragdollTouchedHitbox or not stickyWeld2.Parent or not ragdollTouchedHitbox.Parent or not v26.Parent or v26.Health == 0 or tick() - now3 > 0.5) then
                                        continue
                                    end
                                    break
                                end

                                tbl7.ImmuneShurikens[k] = NinjaShuriken
                            end
                        end
                    end
                end
            end
        end)

        task.spawn(function()
            local tbl16 = {}

            local function fn21(arg, arg2)
                if not arg or not tbl8.EKI then
                    return
                end

                return sethiddenproperty and pcall(function()
                    sethiddenproperty(arg, "PhysicsRepRootPart", arg2)
                end)
            end

            local function fn22(arg)
                if not arg then
                    return
                end
                local v22, v23, v24 = tbl12.Char(arg)

                if v23 then
                    local kickAP = v23:FindFirstChild("KickAP")
                    local kickAO = v23:FindFirstChild("KickAO")
                    local weldHRP = v23:FindFirstChild("WeldHRP")

                    if kickAP then
                        kickAP:Destroy()
                    end

