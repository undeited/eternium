                            while true do
                                task.wait()
                                tbl12.Teleport(v23, v20.Parent.Parent.Parent.House:FindFirstChildWhichIsA("BasePart"))
                                if not (not timeRemainingNum.Parent or timeRemainingNum.Value == 90 or timeRemainingNum.Value == 91 or not v23.Parent) then
                                    continue
                                end
                                break
                            end

                            tbl12.Teleport(v23, cFrame2)
                        end
                    end
                end
            end
        end)

        do
            local function fn21(arg)
                local v22 = workspace:FindFirstChild(arg)

                if v22 and not v22.Name:find(localPlayer.Name) then
                    table.insert(tbl7.Inventories, v22)
                    local connection = nil

                    connection = v22:GetPropertyChangedSignal("Parent"):Connect(function()
                        if not v22.Parent then
                            local v23 = table.find(tbl7.Inventories, v22)

                            if v23 then
                                table.remove(tbl7.Inventories, v23)
                            end

                            connection:Disconnect()
                        end
                    end)
                end
            end

            for _, v22 in pairs(tbl7.PlayerList) do
                fn21(v22.Name .. "SpawnedInToys")
            end

            for _, v22 in {
                "Balloons",
                "Cave",
                "Cubes",
                "Drawers",
                "Farm",
                "Food",
                "Furniture",
                "Glass Boxes",
                "Ladders",
                "Large Animals",
                "Lincoln Planks",
                "Music",
                "NOT New",
                "Other",
                "Pallets",
                "Robloxians",
                "Rollers",
            }, nil, nil do
                fn21(v22)
            end

            workspace.ChildAdded:Connect(function(child)
                if child:IsA("Folder") then
                    fn21(child.Name)
                end
            end)
        end

        do
            local function fn21()
                return tbl8.PCLDESP or tbl8.AntiKick
            end

            task.spawn(function()
                while task.wait(0.1) do
                    if flag11 then
                        return
                    end

                    if not fn21() and not tbl12.WaitForRuntimeCondition("PCLDTracking", fn21) then
                        return
                    end
                    tbl12.UpdatePCLDAssignments()
                end
            end)
        end

        task.spawn(function()
            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.Aura and not tbl12.WaitForRuntimeToggle("Aura") then
                    return
                end
                local v22, v23 = tbl12.Char()
                local position = v23 and v23.Position
                local n36 = tbl9.AuraDistance * tbl9.AuraDistance

                for _, v24 in pairs(tbl7.PlayerList) do
                    if not (tbl8.ExcludeTarget and (tbl7.SelectedPlayers[v24] or tbl7.SelectedPlayersAC[v24] or tbl7.SelectedPlayersBlob[v24])) then
                        if v24 ~= localPlayer and not tbl12.IsProtectedPlayer(v24, true) and v24.Character then
                            local v25, v26, v27 = tbl12.Char(v24)

                            if position and v26 and v27 and v27.Health ~= 0 then
                                local n37 = position - v26.Position

                                if n37:Dot(n37) <= n36 then
                                    if tbl7.Auras["Kick [Slow]"] then
                                        if not v26:FindFirstChild("KickBP") then
                                            local bodyPosition = Instance.new("BodyPosition")
                                            bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                            bodyPosition.Position = v26.Position + Vector3.new(0, 7, 0)
                                            bodyPosition.Name = "KickBP"
                                            bodyPosition.Parent = v26

                                            task.spawn(function()
                                                while fn20() and not flag11 and v26.Parent and v24.Parent and tbl12.GetMagnitude(v23, v26) <= 33 and tbl7.Auras["Kick [Slow]"] do
                                                    tbl12.Grab(v26)
                                                    task.spawn(tbl12.Ragdoll, v25)
                                                    fn20()
                                                    tbl12.RNO(v26)
                                                    task.wait()
                                                end

                                                bodyPosition:Destroy()
                                            end)
                                        end
                                    end

                                    if tbl7.Auras.Grab then
                                        tbl12.Grab(v26)
                                    end

                                    if tbl7.Auras.Anchor and not tbl7.Anchored[v24] then
                                        task.spawn(tbl12.SetAnchored, v24, true)
                                    end

                                    if tbl7.Auras.Kill then
                                        tbl12.Kill(v24)
                                    end

                                    if tbl7.Auras.Void then
                                        tbl12.Void(v24)
                                    end

                                    if tbl7.Auras["Blob-Kick"] and parent then
                                        local creatureGrab = parent and parent:FindFirstChild("BlobmanSeatAndOwnerScript") and parent.BlobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab")
                                        local rightWeld = parent and parent:FindFirstChild("RightDetector") and parent.RightDetector:FindFirstChild("RightWeld")

                                        if creatureGrab and rightWeld then
                                            tbl12.Grab(v26)
                                            task.wait()

                                            if tbl12.IsPartOwner(v26) then
                                                v26.CFrame = v26.CFrame + Vector3.new(0, 15, 0)
                                                tbl12.RNO(v26)
                                                task.wait()
                                                creatureGrab:FireServer(nil, v26, rightWeld)
                                                task.wait()
                                                creatureGrab:FireServer(nil, v23, rightWeld)
                                            end
                                        end
                                    end

                                    if tbl7.Auras["Blob-Kill"] and parent then
                                        local creatureGrab = parent and parent:FindFirstChild("BlobmanSeatAndOwnerScript") and parent.BlobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab")
                                        local creatureRelease = creatureGrab and creatureGrab.Parent:FindFirstChild("CreatureRelease")
                                        local rightWeld = parent and parent:FindFirstChild("RightDetector") and parent.RightDetector:FindFirstChild("RightWeld")

                                        if creatureGrab and creatureRelease and rightWeld then
                                            creatureGrab:FireServer(nil, v26, rightWeld)
                                            task.wait()
                                            creatureRelease:FireServer(rightWeld)
                                            task.wait()

                                            if tbl12.IsNetworkOwner(v26) then
                                                v27:ChangeState(Enum.HumanoidStateType.Dead)
                                            end
                                        end
                                    end

                                    if tbl7.Auras["Blob-Grab"] and parent then
                                        local creatureGrab = parent and parent:FindFirstChild("BlobmanSeatAndOwnerScript") and parent.BlobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab")
                                        local creatureDrop = creatureGrab and creatureGrab.Parent:FindFirstChild("CreatureDrop")
                                        local rightWeld = parent and parent:FindFirstChild("RightDetector") and parent.RightDetector:FindFirstChild("RightWeld")

                                        if creatureGrab and creatureDrop and rightWeld then
                                            creatureGrab:FireServer(nil, v26, rightWeld)
                                            task.wait()
                                            creatureDrop:FireServer(rightWeld)
                                        end
                                    end

                                    if tbl7.Auras.Unstick then
                                        tbl12.RemoveSticky(v25)
                                    end

                                    if tbl7.Auras.Fling and tbl12.SNO(v26) then
                                        v26.Velocity = v23.CFrame.LookVector * 100 + Vector3.new(0, 25, 0)
                                    end

                                    if tbl7.Auras.Ragdoll and tbl12.SNO(v26) then
                                        tbl12.Ragdoll(v25)
                                    end

                                    if tbl7.Auras.Sky and not v26:FindFirstChild("SkyBV") and tbl12.SNO(v26) then
                                        local bodyVelocity = Instance.new("BodyVelocity")
                                        bodyVelocity.Velocity = Vector3.new(0, 50, 0)
                                        bodyVelocity.Name = "SkyBV"
                                        bodyVelocity.Parent = v26

                                        task.spawn(function()
                                            local now3 = tick()

                                            while true do
                                                task.wait()
                                                if not (not tbl12.IsPartOwner(v26) or tick() - now3 > 2.5) then
                                                    continue
                                                end
                                                break
                                            end

                                            bodyVelocity:Destroy()
                                            tbl12.RNO(v26)
                                        end)
                                    end

                                    if tbl7.Auras["Teleport to Spawn"] and tbl12.SNO(v26) then
                                        tbl12.Teleport(v26, CFrame.new(0, 100, 0))
                                    end

                                    if tbl7.Auras["Banana Ragdoll"] then
                                        tbl12.BananaRagdoll(v24)
                                    end

                                    if tbl7.Auras["Delete Limbs"] then
                                        tbl12.BreakLimb(v24, tbl9.TargetedLimbAura)
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)

        task.spawn(function()
            local toysAuraSettings = tbl7.ToysAuraSettings

            while task.wait(0.03) do
                if flag11 then
                    return
                end
                local flag12 = toysAuraSettings.Enabled and toysAuraSettings.OwnType == "Aura"
                local flag13 = tbl8.ToyAuras and next(tbl7.ToyAuras) ~= nil

                if not flag12 and not flag13 then
                    tbl13.CleanupCandidates()
                    if not tbl12.WaitForRuntimeCondition("ToyAuraEffects", tbl12.IsToyAuraEffectsEnabled) then
                        return
                    end
                    continue
                end

                local v22, v23, v24 = tbl12.Char()

                if not (not v23 or not v24 or v24.Health == 0) then
                    local ownInventoryOnly = flag12 and toysAuraSettings.OwnInventoryOnly
                    local refreshInventories = tbl13.RefreshInventories
                    local v25

                    if flag12 then
                        v25 = v17
                    else
                        v25 = nil
                    end

                    refreshInventories(v25)
                    tbl13.UpdateCharacterRoots()
                    local toyAuraDistance = tbl9.ToyAuraDistance
                    local n36 = toyAuraDistance * toyAuraDistance

                    for k, candidate in pairs(tbl13.Candidates) do
                        if not (k.Parent and candidate.Parent) then
                            tbl13.Candidates[k] = nil
                            tbl7.ToyAuraRoots[k] = nil
                        else
                            local v26 = tbl13.GetRoot(k)
                            local n37 = v26 and v26.Position - v23.Position

                            if not (not n37 or n37:Dot(n37) > n36) then
                                if flag12 and (not ownInventoryOnly or candidate == v17) then
                                    tbl13.AddModel(k, true, 0.25, v26)
                                end

                                if flag13 and candidate ~= v17 then
                                    local v27 = tbl7.Anchored[k] or tbl12.SNO(v26)

                                    if tbl7.ToyAuras.Destroy and v27 then
                                        tbl12.DestroyObject(k)
                                    else
                                        if tbl7.ToyAuras.Anchor and v27 and not tbl7.Anchored[k] then
                                            task.spawn(tbl12.SetAnchored, k, true)
                                        end

                                        if tbl7.ToyAuras.Fling and v27 then
                                            v26.Velocity = v23.CFrame.LookVector * 50 + Vector3.new(0, 25, 0)
                                        end

                                        if tbl7.ToyAuras["Teleport to Spawn"] and v27 then
                                            tbl12.Teleport(v26, workspace.SpawnLocation.Position + Vector3.new(0, 25, 0))
                                        end

                                        if tbl7.ToyAuras.Bounce and not v26:FindFirstChild("SmashBV") then
                                            local bodyVelocity = Instance.new("BodyVelocity")
                                            bodyVelocity.Name = "SmashBV"
                                            bodyVelocity.Velocity = Vector3.new(0, 100, 0)
                                            bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
                                            bodyVelocity.Parent = v26

                                            task.delay(0.75, function()
                                                if not v26.Parent or not bodyVelocity.Parent then
                                                    return
                                                end
                                                bodyVelocity.Velocity = Vector3.zero
                                                bodyVelocity.MaxForce = Vector3.zero
                                                v26.Velocity = Vector3.new(0, -120, 0)
                                                task.wait(0.4)

                                                if bodyVelocity.Parent then
                                                    bodyVelocity:Destroy()
                                                end
                                            end)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if flag11 then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                if tbl8.Zoom then
                    if input.Position.Z > 0 then
                        tbl12.SetFOV(tbl9.ZoomFOV - tbl9.ZoomStep, true)
                    elseif input.Position.Z < 0 then
                        tbl12.SetFOV(tbl9.ZoomFOV + tbl9.ZoomStep, true)
                    end

                    return
                end

                if tbl9.LineDistance < 11 then
                    tbl9.LineDistance = 11
                end

                if input.Position.Z > 0 then
                    tbl9.LineDistance = tbl9.LineDistance + tbl9.IncreaseLineDistance
                elseif input.Position.Z < 0 then
                    tbl9.LineDistance = tbl9.LineDistance - tbl9.IncreaseLineDistance
                end
            end
        end)

        workspace.ChildAdded:Connect(function(child)
            if flag11 then
                return
            end

            if child.Name == "GrabParts" then

                local beamPart = child:WaitForChild("BeamPart", 0.1)
                beamPart = beamPart and beamPart:WaitForChild("GrabBeam", 0.1)

                if tbl8.CustomLine and beamPart then
                    beamPart.Texture = tbl7.LineTypes[tbl9.CustomLine]
                end

                local dragPart = child:WaitForChild("DragPart", 0.1)
                local grabPart = child:WaitForChild("GrabPart", 0.1)
                local weldConstraint = grabPart and grabPart:WaitForChild("WeldConstraint", 0.1)
                local part1 = weldConstraint and weldConstraint.Part1

                if toggles.RealisticFirstPersonT.Value then
                    local v22 = tbl12.Char()

                    if v22 and v22:FindFirstChild("Right Arm") and v22["Right Arm"]:FindFirstChild("RightGripAttachment") and beamPart then
                        beamPart.Attachment0 = v22["Right Arm"].RightGripAttachment
                    end
                end

                if tbl8.MoreLineExtend then
                    local clone = dragPart:Clone()
                    clone.Name = "DragPart1"
                    clone.AlignPosition.Attachment1 = clone.DragAttach
                    clone.Parent = child
                    tbl9.LineDistance = (clone.Position - currentCamera.CFrame.Position).Magnitude
                    local button = lib.IsMobile and ContextActionService:GetButton("ZoomIn")
                    local button2 = lib.IsMobile and ContextActionService:GetButton("ZoomOut")
                    clone.AlignOrientation.Enabled = false
                    dragPart.AlignPosition.Enabled = false

                    task.spawn(function()
                        while child.Parent and not flag11 do
                            if button2 and button2.GuiState == Enum.GuiState.Press then
                                tbl9.LineDistance = tbl9.LineDistance + tbl9.IncreaseLineDistance
                            elseif button and button.GuiState == Enum.GuiState.Press then
                                tbl9.LineDistance = math.max(3, tbl9.LineDistance - tbl9.IncreaseLineDistance)
                            end

                            clone.Position = currentCamera.CFrame.Position + currentCamera.CFrame.LookVector * tbl9.LineDistance
                            task.wait()
                        end

                        tbl9.LineDistance = 0
                    end)
                end

                if part1 and part1:IsA("BasePart") then
                    tbl12.HandleAnchorGrab(part1, child)

                    local function fn21()
                        local bodyVelocity = Instance.new("BodyVelocity", part1)
                        bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                        bodyVelocity.Velocity = currentCamera.CFrame.lookVector * tbl9.SuperStrength
                        Debris:AddItem(bodyVelocity, 1)
                    end

                    local button = lib.IsMobile and ContextActionService:GetButton("Throw")

                    tbl12.SetRuntimeConnection("MobileSuperStrength", button and button.InputBegan, not not button, function(arg)
                        if arg.UserInputType == Enum.UserInputType.Touch and tbl8.SuperStrength then
                            fn21()
                        end
                    end)

                    child:GetPropertyChangedSignal("Parent"):Connect(function()
                        if flag11 then
                            return
                        end

                        if not child.Parent then
                            tbl12.SetRuntimeConnection("MobileSuperStrength", nil, false)
                            if not tbl8.SuperStrength or lib.IsMobile then
                                return
                            end

                            local connection = UserInputService.InputBegan:Connect(function(input)
                                if flag11 then
                                    return
                                end

                                if input.UserInputType == Enum.UserInputType.MouseButton2 then
                                    fn21()
                                end
                            end)

                            task.delay(0.15, function()
                                connection:Disconnect()
                            end)
                        end
                    end)

                    if tbl8.GOI then
                        local parent2 = part1.Parent
                        if not parent2 or not parent2:IsA("Model") then
                            return
                        end
                        local name = parent2.Name
                        local parent3 = parent2.Parent

                        if parent3 then
                        end

                        local playerFromCharacter = getPlayerFromCharacter(parent2)
                        local str5 = ""
                        local maxHeldTimer = nil
                        local str6

                        if playerFromCharacter then
                            local str7

                            if playerFromCharacter == localPlayer then
                                str7 = "You (wtf, how?)"
                            else
                                str7 = tbl12.FormatPlayer(playerFromCharacter)
                            end

                            name = str7
                            local v22 = tbl12.GetInventory(playerFromCharacter)
                            local n36

                            if v22 then
                                n36 = #v22:GetChildren()
                            else
                                n36 = 0
                            end

                            local tbl16 = {}

                            if playerFromCharacter:FindFirstChild("FartherReach") then
                                table.insert(tbl16, "Farther Reach")
                            end

                            if playerFromCharacter:FindFirstChild("LineColors") then
                                table.insert(tbl16, "Line Colors")
                            end

                            maxHeldTimer = playerFromCharacter:FindFirstChild("MaxHeldTimer")

                            if maxHeldTimer and maxHeldTimer.Value <= 4 then
                                table.insert(tbl16, "Escape Faster")
                            end

                            str5 = table.concat(tbl16, ", ")

                            if str5 == "" then
                                str5 = "None"
                            end

                            local str8 = [[Type: Player
Name: %*
Spawned Toys: %*
Gamepasses: %*
Escape Timer: %*]]

                            local format = str8.format
                            local value

                            if maxHeldTimer then
                                value = maxHeldTimer.Value
                            else
                                value = "N/A"
                            end

                            str6 = format(str8, name, n36, str5, value)
                        else
                            local str7 = Players:FindFirstChild(string.sub(parent3.Name, 1, -14)) or "World"

                            if str7 ~= "World" then
                                if str7 == localPlayer then
                                    str7 = "You"
                                else
                                    str7 = tbl12.FormatPlayer(str7)
                                end
                            end

							str6 = ([[Type: Toy/World Part
Name: %*
Who spawned: %*
Part you are touching: %*]]):format(parent2.Name, str7, part1.Name)
                        end

                        if str6 then
                            v21:SetVisible(true)
                            v21:SetText(str6)

                            task.spawn(function()
                                while true do
                                    if playerFromCharacter then
                                        local v22 = tbl12.GetInventory(playerFromCharacter)
                                        local n36

                                        if v22 then
                                            n36 = #v22:GetChildren()
                                        else
                                            n36 = 0
                                        end

                                        local setText = v21.SetText
                                        local v23 = v21

                                        local str7 = [[Type: Player
Name: %*
Spawned Toys: %*
Gamepasses: %*
Escape Timer: %*]]

                                        local format = str7.format
                                        local v24 = name
                                        local v25 = str5
                                        local value

                                        if maxHeldTimer then
                                            value = maxHeldTimer.Value
                                        else
                                            value = "N/A"
                                        end

                                        local v26 = format(str7, v24, n36, v25, value)
                                        setText(v23, v26)
                                    end

                                    task.wait()
                                    if not (not child.Parent or not tbl8.GOI) then
                                        continue
                                    end
                                    break
                                end

                                v21:SetVisible(false)
                            end)
                        else
                            v21:SetVisible(false)
                        end
                    end

                    if part1.Anchored then
                        return
                    end
                    local toysAuraSettings = tbl7.ToysAuraSettings

                    if toysAuraSettings.Enabled and toysAuraSettings.OwnType == "Grab" and part1.Parent and part1.Parent:IsA("Model") and not part1:IsDescendantOf(map) and not tbl13.Models[part1.Parent] then
                        if tbl13.AddModel(part1.Parent, false) then
                            tbl12.RNO(part1)
                        end
                    elseif tbl13.Models[part1.Parent] then
                        tbl13.RemoveModel(part1.Parent, false)
                    end

                    local playerFromCharacter = part1.Name == "HumanoidRootPart" and getPlayerFromCharacter(part1.Parent)

                    if tbl8.Grab then
                        local parent2 = part1.Parent and Players:FindFirstChild(part1.Parent.Name)

                        task.spawn(function()
                            if tbl7.Grabs.Kill and parent2 then
                                task.wait()
                                child:Destroy()
                                tbl12.Kill(parent2)
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Void and parent2 then
                                task.wait()
                                child:Destroy()
                                tbl12.Void(parent2)
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Invisible then
                                tbl11.CreateGrabLine:FireServer()
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs["Teleport to Spawn"] then
                                task.wait()
                                child:Destroy()
                                tbl12.Teleport(part1, CFrame.new(0, 100, 0))
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Noclip then
                                if part1:IsDescendantOf(map) or part1.Parent == workspace then
                                    return
                                end
                                local parent3 = part1.Parent
                                local tbl16 = {}

                                for _, child2 in pairs(parent3:GetChildren()) do
                                    if child2:IsA("BasePart") and child2.CanCollide then
                                        table.insert(tbl16, child2)
                                    end
                                end

                                while task.wait(0.25) and child and child.Parent and not flag11 do
                                    local v22 = pairs
                                    local v23 = table.pack(parent3:QueryDescendants("BasePart"))
                                    v23.n = 1 + v23.n - 1
                                    table.move(v23, 1, v23.n, 1, v23)

                                    for _, v24 in v22(table.unpack(v23, 1, v23.n)) do
                                        v24.CanCollide = false
                                    end
                                end

                                for _, v22 in pairs(tbl16) do
                                    if v22.Parent then
                                        v22.CanCollide = true
                                    end
                                end
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Infinite then
                                if part1:IsDescendantOf(map) then
                                    return
                                end
                                tbl12.DisableEndGrabEarly()

                                while part1 and child and child.Parent and not flag11 do
                                    tbl12.Grab(part1)
                                    RunService.Heartbeat:Wait()
                                end

                                tbl12.RNO(part1)
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Kick and parent2 then
                                tbl12.DisableEndGrabEarly()

                                while part1 and part1.Parent and child and child.Parent and not flag11 do
                                    tbl12.Grab(part1)
                                    task.wait()
                                    tbl12.RNO(part1)

                                    for i = 1, 2 do
                                        task.wait()
                                    end
                                end

                                tbl12.RNO(part1)
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Massless then
                                local dragPart2 = child:FindFirstChild("DragPart")
                                local dragPart1 = child:FindFirstChild("DragPart1")

                                if dragPart2 then
                                    dragPart2.AlignOrientation.MaxTorque = "inf"
                                    dragPart2.AlignOrientation.Responsiveness = 200
                                    dragPart2.AlignPosition.MaxForce = "inf"
                                    dragPart2.AlignPosition.Responsiveness = 200

                                    if dragPart1 then
                                        dragPart1.AlignOrientation.MaxTorque = "inf"
                                        dragPart1.AlignOrientation.Responsiveness = 200
                                        dragPart1.AlignPosition.MaxForce = "inf"
                                        dragPart1.AlignPosition.Responsiveness = 200
                                    end
                                end
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Ragdoll and part1.Parent:FindFirstChild("Humanoid") and part1.Parent.Humanoid:FindFirstChild("Ragdolled") then
                                while part1 and part1.Parent and child.Parent and not flag11 and task.wait() do
                                    tbl12.Ragdoll(part1.Parent)
                                end
                            end
                        end)

                        task.spawn(function()
                            if tbl7.Grabs.Unstick and part1.Parent:FindFirstChild("Humanoid") then
                                while part1 and part1.Parent and child.Parent and not flag11 and task.wait() do
                                    tbl12.RemoveSticky(part1.Parent, tbl9.UnstickGrab == "Only Sticked")
                                end
                            end
                        end)

                        task.spawn(function()
                            if grabPart and grabPart:FindFirstChild("GrabAttach") and tbl7.Grabs.Spin and part1.Parent ~= workspace and part1:IsDescendantOf(map) ~= true then
                                while part1 and part1.Parent and child.Parent and not flag11 and task.wait() do
                                    grabPart.RotVelocity = Vector3.new(50, 50, 50)
                                end
                            end
                        end)

                        task.spawn(function()
                            if grabPart and grabPart:FindFirstChild("GrabAttach") and tbl7.Grabs.Fling and part1.Parent ~= workspace and part1:IsDescendantOf(map) ~= true then
                                while part1 and part1.Parent and child.Parent and not flag11 and task.wait() do
                                    grabPart.RotVelocity = Vector3.new(1500, 1500, 1500)
                                end
                            end
                        end)

                        task.spawn(function()
                        end)
                    end
                end
            end

            if child:FindFirstChild("HoldPart") and toggles.RealisticFirstPersonT.Value then
                local leftArm = tbl12.Char()
                leftArm = leftArm and leftArm:FindFirstChild("Left Arm")

                if leftArm then
                    for _, v22 in leftArm:GetConnectedParts() do
                        if v22.Name == "HoldPart" then
                            local parent2 = v22.Parent

                            if parent2 then
                                local tbl16 = {}

                                for _, v23 in parent2:QueryDescendants("BasePart, Decal"), nil, nil do
                                    local transparency = v23.Transparency

                                    if transparency ~= 1 then
                                        tbl16[v23] = transparency
                                    end
                                end

                                task.wait()

                                for k, v23 in tbl16, nil, nil do
                                    k.Transparency = v23
                                end

                                for _, v23 in child:QueryDescendants("BasePart, Decal") do
                                    v23.Transparency = 1
                                end
                            end
                        end
                    end
                end
            end
        end)

        task.spawn(function()
            local spawnLocation = workspace.SpawnLocation

            while task.wait() do
                if flag11 then
                    return
                end

                if not tbl8.LagServer and not tbl12.WaitForRuntimeToggle("LagServer") then
                    return
                end
                local n36 = -2 ^ (20 + tbl9.LagLines)
                local cframe = CFrame.new(n36, 0, n36)
                tbl11.CreateGrabLine:FireServer(spawnLocation, cframe)
            end
        end)

        task.spawn(function()
            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.JumpPower and not tbl8.Noclip then
                    if not tbl12.WaitForRuntimeCondition("MovementPhysics", tbl12.IsMovementPhysicsEnabled) then
                        return
                    end
                    continue
                end

                local v22, v23, v24 = tbl12.Char()

                if tbl8.JumpPower and v24 and v24.JumpPower ~= tbl9.JumpPower then
                    v24.JumpPower = tbl9.JumpPower
                end

                if tbl8.Noclip and v22 then
                    tbl12.ToggleCollisions(v22, false, true)
                end
            end
        end)

        UserInputService.JumpRequest:Connect(function()
            if flag11 then
                return
            end

            if tbl8.InfJump then
                local v22, v23, v24 = tbl12.Char()

                if v24 then
                    v24:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)

        GuiService.ErrorMessageChanged:Connect(function(arg)
            if flag11 then
                return
            end
            local str5 = tostring(arg):lower()
            if (str5:find("server is full", 1, true) or str5:find("game is full", 1, true)) and tbl12.RetryFullServerHop() then
                return
            end

            if not tbl8.AutoRejoin or tbl7.AutoRejoinBusy or not tbl12.IsTerminalDisconnect() then
                return
            end
            tbl7.AutoRejoinBusy = true
            tbl12.Rejoin(tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript)
        end)

        isHeld:GetPropertyChangedSignal("Value"):Connect(tbl12.AntiGrab)

        task.spawn(function()
            local v22 = nil
            local boolValue = nil

            local function fn21()
                local v23
                v23, v23 = tbl12.Char()

                if v22 then
                    if v22.Parent and v23 then
                        v22.Parent = v23
                    end

                    v22 = nil
                end

                if boolValue then
                    if boolValue.Parent then
                        boolValue:Destroy()
                    end

                    boolValue = nil
                end
            end

            while task.wait() do
                if flag11 then
                    fn21()
                    return
                end

                if not tbl8.AntiBlobman then
                    if v22 or boolValue then
                        fn21()
                    end

                    if not tbl12.WaitForRuntimeToggle("AntiBlobman") then
                        return
                    end
                end

                local v23, v24, v25 = tbl12.Char()

                if not v24 or not v25 then
                    if v22 then
                        v22:Destroy()
                        v22 = nil
                    end

                    if boolValue then
                        if boolValue.Parent then
                            boolValue:Destroy()
                        end

                        boolValue = nil
                    end
                else
                    local rootAttachment = not (v22 and v22.Parent) and v24:FindFirstChild("RootAttachment")

                    if rootAttachment then
                        task.wait(0.5)
                        v22 = rootAttachment
                        v22.Parent = ReplicatedStorage
                        boolValue = Instance.new("BoolValue", v24)
                        boolValue.Name = "RootAttachment"
                    end

                    if v24.Massless then
                        v24.Massless = false
                    end
                end
            end
        end)

        task.spawn(function()
            local v22 = nil
            local v23 = nil

            while true do
                task.wait(tbl9.InputLgDelay)

                if flag11 then
                    if v22 then
                        tbl12.DestroyToy(v22)
                    end

                    return
                else
                    if not tbl8.AntiInputLag then
                        if v22 then
                            tbl12.DestroyToy(v22)
                            v22 = nil
                        end

                        if not tbl12.WaitForRuntimeToggle("AntiInputLag") then
                            break
                        end
                    end

                    if not v23 or not v23.Parent then
                        v23 = tbl12.DisableEndGrabEarly()
                    end

                    local v24, v25, v26 = tbl12.Char()

                    if not v22 or not v22.Parent then
                        v22 = tbl12.SpawnToy(tbl9.AntiInputType, CFrame.new(0, 1e20, 0), nil, true)
                        if not v22 then
                            continue
                        end
                    end

                    local holdPart = v22 and v22:WaitForChild("HoldPart", 2)
                    local holdItemRemoteFunction = holdPart and holdPart:WaitForChild("HoldItemRemoteFunction", 2)
                    local dropItemRemoteFunction = holdItemRemoteFunction and holdPart:WaitForChild("DropItemRemoteFunction", 2)

                    if v22.Name ~= tbl9.AntiInputType then
                        tbl12.DestroyToy(v22)
                    end

                    pcall(function()
                        if holdPart.RigidConstraint.Attachment1 ~= v24["Left Arm"].LeftGripAttachment and holdPart.RigidConstraint.Attachment1 ~= nil and holdPart.RigidConstraint.Attachment1 ~= v24["Right Arm"].RightGripAttachment then
                            tbl12.DestroyToy(v22)
                        end
                    end)

                    task.spawn(function()
                        for _, v27 in pairs(v22:QueryDescendants("BasePart")) do
                            v27.CanCollide = false

                            if v27:IsA("MeshPart") or v27.Name == "Part" then
                                v27.Transparency = tbl9.AILTransparency
                            end
                        end
                    end)

                    if v24 and v26 and v26.Health ~= 0 and holdItemRemoteFunction and dropItemRemoteFunction then
                        task.spawn(function()
                            local vector = Vector3.new
                            dropItemRemoteFunction:InvokeServer(v22, CFrame.new(0, 1e20, 0), vector())
                        end)

                        task.spawn(function()
                            holdItemRemoteFunction:InvokeServer(v22, v24)
                        end)
                    elseif not holdItemRemoteFunction or not dropItemRemoteFunction then
                        tbl12.DestroyToy(v22)
                        v22 = nil
                    end
                end
            end
        end)

        if not tbl11.Explode then
            return
        end

        workspace.ChildAdded:Connect(function(child)
            local v22, v23, v24 = tbl12.Char()

            if child.Name == "Part" and tbl8.AntiExplosion and v23 and v24 then
                if (child.Position - v23.Position).Magnitude <= 20 then
                    v23.Anchored = true
                    task.wait(0.02)

                    if not v24.SeatPart then
                        v24.Sit = false
                    end

                    for _, v25 in pairs(v22:QueryDescendants("#RagdollLimbPart")) do
                        v25.CanCollide = false
                    end

                    tbl12.ResetVelocity(v23)
                    v23.Anchored = false
                end
            end
        end)

        task.spawn(function()
            local extinguishPart = map.Hole.PoisonSmallHole:FindFirstChild("ExtinguishPart")
            if not extinguishPart then
                return
            end

            if extinguishPart:FindFirstChild("Tex") then
                extinguishPart.Tex:Destroy()
            end

            extinguishPart.Transparency = 1

            local function fn21(character)
                if flag11 then
                    return
                end
                local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 2)
                if not humanoidRootPart then
                    return
                end

                humanoidRootPart.ChildAdded:Connect(function(child)
                    if flag11 then
                        return
                    end

                    if child.Name == "FireParticleEmitter" and tbl8.AntiBurn then
                        local cFrame2 = extinguishPart.CFrame
                        local fireLight = humanoidRootPart:FindFirstChild("FireLight")

                        if fireLight then
                            fireLight:Destroy()
                        end

                        child.Enabled = false
                        local screenOverlayGui = playerGui:FindFirstChild("ScreenOverlayGui")
                        screenOverlayGui = screenOverlayGui and screenOverlayGui:FindFirstChild("FireFade")

                        if screenOverlayGui then
                            screenOverlayGui.Visible = false
                        end

                        while true do
                            extinguishPart.CFrame = humanoidRootPart.CFrame
                            task.wait()
                            if not (not child.Parent or not humanoidRootPart.Parent) then
                                continue
                            end
                            break
                        end

                        extinguishPart.CFrame = cFrame2
                    end
                end)
            end

            localPlayer.CharacterAdded:Connect(fn21)
            local v22 = tbl12.Char()

            if v22 then
                fn21(v22)
            end
        end)

        task.spawn(function()
            while task.wait(0.03) do
                if flag11 then
                    return
                end

                if not tbl8.AntiVoid and not tbl12.WaitForRuntimeToggle("AntiVoid") then
                    return
                end
                local v22, v23 = tbl12.Char()
                local flag12

                if v23 then
                    flag12 = v23.Position.Y >= 10000 or v23.Position.Y <= -500
                else
                    flag12 = v23
                end

                flag12 = flag12 and not ((v23.Position - part3.Position).Magnitude < 150)

                if flag12 then
                    tbl12.Teleport(v23, CFrame.new(0, 15, 0))
                end
            end
        end)

        do
            local function fn21()
                local n36 = os.clock() + 0.35

                repeat
                    local v22 = tbl12.DetectPCLD(localPlayer)
                    if v22 and v22.Parent and not tbl12.IsWaitingPCLD(v22) then
                        return v22
                    end
                    task.wait(0.05)
                until flag11 or not tbl8.AntiKick or os.clock() >= n36
            end

            local function fn22(arg)
                local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken", arg.CFrame + Vector3.new(0, 15, 0), 3, true)
                local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 1.5)
                local stickyWeld = stickyPart and stickyPart:WaitForChild("StickyWeld", 1.5)
                if stickyPart and stickyWeld and tbl12.SNO(stickyPart) then
                    return NinjaShuriken, stickyPart, stickyWeld
                end
                tbl12.DestroyToy(NinjaShuriken)
            end

            task.spawn(function()
                while task.wait(0.03) do
                    if flag11 then
                        return
                    end

                    if not tbl8.AntiKick then
                        if v18 then
                            tbl12.DestroyToy(v18)
                            v18 = nil
                        end

                        if not tbl12.WaitForRuntimeToggle("AntiKick") then
                            return
                        end
                    end

                    local antiKickSettings = tbl7.AntiKickSettings
                    local v22, v23, v24 = tbl12.Char()
                    local ragdollTouchedHitbox = v23 and v23:FindFirstChild("RagdollTouchedHitbox")

                    if v23 and v24 and ragdollTouchedHitbox and v24.Health > 0 then
                        if localPlayer.InPlot.Value then
                            while true do
                                task.wait()
                                if not (not localPlayer.InPlot.Value or localPlayer.InOwnedPlot.Value) then
                                    continue
                                end
                                break
                            end
                        end

                        if tbl9.AKType == "Shuriken" then
                            local parent2, shurHighlight, highlight2, antiKick, forcefieldChar, transparency, isMeshPart

                            if not (v18 and v18.Name == "ShurikenRSC" and v18:FindFirstChild("StickyPart") and v18.StickyPart:FindFirstChild("StickyWeld") and v18.StickyPart.StickyWeld.Part1 == ragdollTouchedHitbox) then
                                local stickyPart = nil
                                local stickyWeld, now3, flag12, flag13

                                if not v18 or not v18.Parent then
                                    tbl12.DestroyToy(v18)
                                    v18 = nil
                                    local v25 = fn21()
                                    stickyWeld = nil

                                    if v25 then
                                        local v26
                                        v26, stickyPart, stickyWeld = fn22(v25)
                                        v18 = v26
                                    end

                                    if not v18 then
                                        local v26
                                        v26, stickyPart, stickyWeld = fn22(v23)
                                        v18 = v26

                                        if v18 then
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

                    if kickAO then
                        kickAO:Destroy()
                    end

                    if weldHRP and v24:FindFirstChild("Ragdolled") and v24.Ragdolled.Value then
                        weldHRP.Enabled = true
                    end

                    if tbl12.IsNetworkOwner(v23) then
                        fn21(v23, nil)
                    end
                end

                if v22 then
                    task.spawn(tbl12.ToggleMotor6D, v22, true, true)
                    task.spawn(tbl12.ToggleCollisions, v22, true)
                end
            end

            local function fn23(arg, arg2, arg3)
                local n36 = 6.2831853071795862 / arg3 * (arg2 - 1)
                local nkOffset = tbl9.NKOffset
                return arg.Position + Vector3.new(math.cos(n36) * 10, nkOffset, math.sin(n36) * 10)
            end

            while task.wait() do
                if flag11 then
                    for k in tbl16, nil, nil do
                        fn22(k)
                    end

                    return
                end

                if not tbl8.LoopApplyMethodT then
                    for k in tbl16, nil, nil do
                        fn22(k)
                        tbl16[k] = nil
                    end

                    if not tbl12.WaitForRuntimeToggle("LoopApplyMethodT") then
                        return
                    end
                end

                local loopApplyMethodT = tbl8.LoopApplyMethodT
                local selectedPlayers = tbl7.SelectedPlayers
                local targetMethods = tbl7.TargetMethods

                for k in tbl16, nil, nil do
                    if k and (not k.Parent or not targetMethods.Kick or inPlot.Value or not loopApplyMethodT or not selectedPlayers[k]) then
                        fn22(k)
                        tbl16[k] = nil
                    end
                end

                if not (not loopApplyMethodT or not targetMethods.Kick or inPlot.Value) then
                    local v22, v23, v24 = tbl12.Char()

                    if v23 and v24 and v24.Health > 0 then
                        local tbl17 = {}

                        for k in selectedPlayers, nil, nil do
                            if k and k.Parent and k:IsA("Player") then
                                table.insert(tbl17, k)
                                tbl16[k] = true
                            end
                        end

                        if #tbl17 ~= 0 then
                            for i, v25 in ipairs(tbl17) do
                                if v23 and v24 and v24.Health > 0 and not inPlot.Value then
                                    local v26, v27, v28 = tbl12.Char(v25)
                                    local torso = v26 and v26:FindFirstChild("Torso")

                                    if not (v27 and v28 and torso and v28.Health > 0) then
                                        fn22(v25)
                                    else
                                        local v29 = fn23(v23, i, #tbl17)
                                        local kickAP = v27:FindFirstChild("KickAP")
                                        local kickAO = v27:FindFirstChild("KickAO")
                                        local weldHRP = v27:FindFirstChild("WeldHRP")

                                        if not kickAP or not kickAO then
                                            if kickAP then
                                                kickAP:Destroy()
                                            end

                                            if kickAO then
                                                kickAO:Destroy()
                                            end

                                            kickAP = Instance.new("BodyPosition")
                                            local bodyGyro = Instance.new("BodyGyro")
                                            kickAP.D = 200
                                            kickAP.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                            kickAP.Position = v29
                                            kickAP.Parent = v27
                                            bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
                                            bodyGyro.D = 200
                                            bodyGyro.CFrame = CFrame.new()
                                            bodyGyro.Parent = v27
                                            kickAP.Name = "KickAP"
                                            bodyGyro.Name = "KickAO"
                                        end

                                        if weldHRP then
                                            weldHRP.Enabled = false
                                        end

                                        kickAP.Position = v29
                                        local flag12

                                        if not (tbl12.GetMagnitude(v23, v27) > 33) then
                                            tbl12.Grab(v27)
                                            flag12 = tbl9.NKDelayMode == "Faster but worse" or not tbl9.NKDelayMode

                                            if flag12 then
                                                task.delay(0.2, tbl12.RNO, v27)
                                            elseif tbl9.NKDelayMode == "Normal" then
                                                task.spawn(function()
                                                    task.wait()
                                                    tbl12.RNO(v27)
                                                end)
                                            end

                                            if tbl8.RagdollInNK then
                                                task.spawn(tbl12.Ragdoll, v26)
                                            end

                                            if tbl8.DeleteShurInNK then
                                                task.spawn(tbl12.RemoveSticky, v26)
                                            end

                                            tbl12.ToggleCollisions(v26, false)
                                            tbl12.RepositionLimbs(v26, true)

                                            task.delay(0.6, function()
                                                if tbl8.LoopApplyMethodT and tbl7.TargetMethods.Kick and tbl7.SelectedPlayers[v25] and tbl12.IsNetworkOwner(v27) then
                                                    fn21(v27, v27)
                                                end
                                            end)
                                        elseif tbl12.SNO(v27) then
                                            tbl12.Teleport(v27, v29)
                                            tbl12.Grab(v27)
                                            flag12 = tbl9.NKDelayMode == "Faster but worse" or not tbl9.NKDelayMode

                                            if flag12 then
                                                task.delay(0.2, tbl12.RNO, v27)
                                            elseif tbl9.NKDelayMode == "Normal" then
                                                task.spawn(function()
                                                    task.wait()
                                                    tbl12.RNO(v27)
                                                end)
                                            end

                                            if tbl8.RagdollInNK then
                                                task.spawn(tbl12.Ragdoll, v26)
                                            end

                                            if tbl8.DeleteShurInNK then
                                                task.spawn(tbl12.RemoveSticky, v26)
                                            end

                                            tbl12.ToggleCollisions(v26, false)
                                            tbl12.RepositionLimbs(v26, true)

                                            task.delay(0.6, function()
                                                if tbl8.LoopApplyMethodT and tbl7.TargetMethods.Kick and tbl7.SelectedPlayers[v25] and tbl12.IsNetworkOwner(v27) then
                                                    fn21(v27, v27)
                                                end
                                            end)
                                        else
                                            fn21(v27, nil)
                                        end
                                    end
                                end
                            end

                            if tbl9.NKDelayMode == "Normal" then
                                task.wait()
                            end
                        end
                    end
                end
            end
        end)

        lib.ForceCheckbox = true

        v19 = lib:CreateWindow({
            Title = "<b>Eternium</b>",
            Footer = "<b>Eternium | FTAP</b>",
            ToggleKeybind = Enum.KeyCode.Q,
            Center = true,
            AutoShow = true,
            EnableSidebarResize = true,
            Icon = 79685990879972,
            IconSize = UDim2.fromOffset(32, 32),
            CornerRadius = 6,
            Compact = true,
            Animations = {
                ToggleWindow = false,
                TabSwitch = true,
                Dropdown = true,
                Groupbox = true,
                KeyPicker = true,
            },
            TabSwipeFrom = "Auto",
            TabButtonsStyle = {
                Gap = 3,
                Padding = 8,
                CornerRadius = 6,
                Indicator = true,
                IndicatorWidth = 2,
                IndicatorHeight = 20,
            },
        })

        do
            local v22 = nil
            local v23 = nil

            for _, v24 in v19.MainFrame:GetChildren() do
                if v24:IsA("Frame") and v24.AnchorPoint == Vector2.new(0, 1) and v24.Position == UDim2.fromScale(0, 1) then
                    if v24:FindFirstChildOfClass("UICorner") then
                        v22 = v24
                    elseif v24:FindFirstChildOfClass("TextLabel") then
                        v23 = v24
                    end
                end
            end

            if v22 and v23 then
                local uiCorner = v22:FindFirstChildOfClass("UICorner")
                local frame2 = Instance.new("Frame")
                frame2.Name = "FooterClip"
                frame2.BackgroundTransparency = 1
                frame2.BorderSizePixel = 0
                frame2.AnchorPoint = v23.AnchorPoint
                frame2.Position = v23.Position
                frame2.Size = v23.Size
                frame2.ZIndex = v22.ZIndex
                frame2.ClipsDescendants = true
                frame2.Parent = v19.MainFrame
                v22.Parent = frame2

                local function fn21()
                    frame2.Size = v23.Size
                    local offset = uiCorner.CornerRadius.Offset
                    local udim2 = UDim2.new(1, 0, 0, math.max(v23.Size.Y.Offset + offset, offset * 2))

                    if v22.Size ~= udim2 then
                        v22.Size = udim2
                    end
                end

                lib:GiveSignal(v22:GetPropertyChangedSignal("Size"):Connect(fn21))
                lib:GiveSignal(v23:GetPropertyChangedSignal("Size"):Connect(fn21))
                lib:GiveSignal(uiCorner:GetPropertyChangedSignal("CornerRadius"):Connect(fn21))
                fn21()
            end
        end

        v21 = lib:AddDraggableLabel("Object Info")
        v21:SetVisible(false)

        do
            local viewportSize = currentCamera.ViewportSize
            local label = v21.Label
            label.AnchorPoint = Vector2.new(0.5, 1)
            label.Position = UDim2.fromOffset(viewportSize.X * 0.5, viewportSize.Y * 0.8)
        end

        tbl15 = {
            Home = v19:AddTab("<b>Home</b>", "house"),
            Player = v19:AddTab("<b>Player</b>", "person-standing"),
            Visual = v19:AddTab("<b>Visual</b>", "eye"),
            Combat = v19:AddTab("<b>Combat</b>", "hand"),
            Invincibility = v19:AddTab("<b>Invincibility</b>", "shield"),
            Target = v19:AddTab("<b>Target</b>", "crosshair"),
            Blobman = v19:AddTab("<b>Blobman</b>", "venetian-mask"),
            Toys = v19:AddTab("<b>Toys</b>", "shapes"),
            Misc = v19:AddTab("<b>Misc</b>", "sliders-horizontal"),
            Lists = v19:AddTab("<b>Lists</b>", "scroll-text"),
            Settings = v19:AddTab("<b>Settings</b>", "settings"),
        }

        do
            local Statistics = tbl15.Home:AddRightGroupbox("Statistics", "chart-no-axes-combined")
            Statistics:AddLabel("CurrentTime", { Text = "Current time: 00:00", DoesWrap = true })
            Statistics:AddLabel("TogglesCurrentlyOn", { Text = "Toggles currently enabled: 0", DoesWrap = true })
            Statistics:AddDivider("Server Statistics")
            Statistics:AddLabel("Game name: <b>FTAP</b>")
            Statistics:AddLabel("SpentTime", { Text = "Elapsed time: 0 seconds", DoesWrap = true })
            Statistics:AddLabel("LabelHi", { Text = "Kicked players: 0", DoesWrap = true })
        end

        tbl12.UpdateEnabledToggleCount = function()
            local n36 = 0

            for _, v22 in toggles, nil, nil do
                if v22 and v22.Value then
                    n36 += 1
                end
            end

            if lib.Labels.TogglesCurrentlyOn then
                local togglesCurrentlyOn = lib.Labels.TogglesCurrentlyOn
                local setText = togglesCurrentlyOn.SetText
                local str5 = ("Toggles currently on: <b>%*</b>"):format(n36)
                setText(togglesCurrentlyOn, str5)
            end
        end

        task.spawn(function()
            local v22 = nil
            local v23 = nil
            local v24 = nil

            while task.wait(0.1) do
                if flag11 then
                    return
                end
                local v25 = os.date("%H:%M")
                local blackHoles = tbl9.BlackHoles
                local n36 = math.floor(tick() - now2)

                if v25 ~= v22 then
                    local currentTime = lib.Labels.CurrentTime
                    local setText = currentTime.SetText
                    local str5 = ("Current time: <b>%*</b>"):format(v25)
                    setText(currentTime, str5)
                    v22 = v25
                end

                if blackHoles ~= v23 then
                    local labelHi = lib.Labels.LabelHi
                    local setText = labelHi.SetText
                    local str5 = ("Kicked players: <b>%*</b>"):format(blackHoles)
                    setText(labelHi, str5)
                    v23 = blackHoles
                end

                if n36 ~= v24 then
                    local spentTime = lib.Labels.SpentTime
                    local setText = spentTime.SetText
                    local str5 = ("Elapsed time: <b>%* seconds</b>"):format(n36)
                    setText(spentTime, str5)
                    v24 = n36
                end
            end
        end)

        do
            local Script = tbl15.Home:AddRightGroupbox("Script", "scroll")

            Script:AddButton({
                Text = "Unload Script",
                Func = function()
                    lib:Unload()
                end,
                DoubleClick = true,
            })

            Script:AddButton({
                Text = "Rejoin",
                Func = function()
                    tbl12.Rejoin(tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript)
                end,
                DoubleClick = true,
            })

            tbl7.ServerHop.Button = Script:AddButton({
                Text = "Server-Hop",
                Func = function()
                    if tbl7.ServerHop.Busy or tbl7.ServerHop.Pending or tbl7.ServerHop.Retrying then
                        tbl12.CancelServerHop()
                    else
                        task.defer(tbl12.ServerHop, tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript)
                    end
                end,
                DoubleClick = true,
            })

            Script:AddDivider("Options")

            Script:AddToggle("AutoRj", {
                Text = "Auto Rejoin",
                Tooltip = "Rejoins immediately as soon as you get kicked",
                Callback = function(autoRejoin)
                    tbl8.AutoRejoin = autoRejoin
                end,
            })

            Script:AddToggle("RejoinWithAntiLag", {
                Text = "Join with Anti-Lag",
                Tooltip = "Queues anti-lag on next teleport (server-hop or rejoin)",
                Default = true,
                Disabled = not compat.IsSupported("Queue On Teleport"),
                DisabledTooltip = "Your executor does not support queue_on_teleport",
                Callback = function(rejoinWithAntiLag)
                    tbl8.RejoinWithAntiLag = rejoinWithAntiLag and compat.IsSupported("Queue On Teleport")
                end,
            })

            Script:AddToggle("RejoinWithScript", {
                Text = "Join with script",
                Tooltip = "Executes the script for you after teleporting (server-hop or rejoin)",
                Disabled = not compat.IsSupported("Script Reload After Teleport"),
                DisabledTooltip = "Missing requirements: " .. compat.MissingText("Script Reload After Teleport"),
                Callback = function(rejoinWithScript)
                    if rejoinWithScript and not compat.IsSupported("Script Reload After Teleport") then
                        tbl8.RejoinWithScript = false
                        task.defer(function()
                            toggles.RejoinWithScript:SetValue(false)
                        end)
                        fn18("Script reload is unavailable: " .. compat.MissingText("Script Reload After Teleport"))
                        return
                    end
                    tbl8.RejoinWithScript = rejoinWithScript
                end,
            })

            Script:AddDivider("Server-Hop Settings")

            Script:AddDropdown("ServerHopRegion", {
                Values = tbl7.ServerHop.RegionNames,
                Default = 1,
                Multi = false,
                Searchable = true,
                Text = "Preferred Region",
                Tooltip = "Chooses the closest datacenter inside the selected continent; Automatic chooses the closest continent first",
                Callback = function(serverHopRegion)
                    tbl9.ServerHopRegion = serverHopRegion
                end,
            })

            Script:AddDropdown("ServerHopSort", {
                Values = {
                    "Closest Datacenter",
                    "Lowest Players",
                    "Highest Players",
                    "Highest FPS",
                    "Random",
                },
                Default = 1,
                Multi = false,
                Text = "Selection",
                Callback = function(serverHopSort)
                    tbl9.ServerHopSort = serverHopSort
                end,
            })

            Script:AddSlider("ServerHopMinPlayers", {
                Text = "Minimum Players",
                Default = 0,
                Min = 0,
                Max = Players.MaxPlayers,
                Rounding = 0,
                Compact = true,
                Callback = function(serverHopMinPlayers)
                    tbl9.ServerHopMinPlayers = serverHopMinPlayers
                end,
            })

            Script:AddSlider("ServerHopMaxPlayers", {
                Text = "Maximum Players",
                Default = Players.MaxPlayers,
                Min = 0,
                Max = Players.MaxPlayers,
                Rounding = 0,
                Compact = true,
                Callback = function(serverHopMaxPlayers)
                    tbl9.ServerHopMaxPlayers = serverHopMaxPlayers
                end,
            })

            Script:AddDivider("Server-Hop Timer")

            Script:AddSlider("AutoServerHopTime", {
                Text = "Server-Hop After",
                Default = 30,
                Min = 1,
                Max = 360,
                Rounding = 0,
                Suffix = " seconds",
                Compact = true,
                Callback = function(autoServerHopTime)
                    tbl9.AutoServerHopTime = autoServerHopTime

                    if tbl8.AutoServerHop then
                        tbl12.ScheduleAutoServerHop()
                    end
                end,
            })

            Script:AddToggle("AutoServerHop", {
                Text = "Auto Server-Hop",
                Tooltip = "Automatically server-hops after the selected time",
                Callback = function(autoServerHop)
                    tbl8.AutoServerHop = autoServerHop
                    tbl12.ScheduleAutoServerHop()
                end,
            })
        end

        do
            local Values = tbl15.Player:AddLeftGroupbox("Values", "user")

            Values:AddSlider("WalkspeedS", {
                Text = "Walk Speed",
                Default = 16,
                Min = 5,
                Max = 1000,
                Callback = function(walkSpeed)
                    tbl9.WalkSpeed = walkSpeed
                end,
            })

            Values:AddSlider("JumpPowerS", {
                Text = "Jump Power",
                Default = 24,
                Min = 24,
                Max = 1000,
                Callback = function(jumpPower)
                    tbl9.JumpPower = jumpPower
                end,
            })

            Values:AddSlider("FlightSpeedS", {
                Text = "Flight Speed",
                Default = 1,
                Min = 1,
                Max = 20,
                Callback = function(flightSpeed)
                    tbl9.FlightSpeed = flightSpeed
                end,
            })

            Values:AddSlider("SpinS", {
                Text = "Spin Speed",
                Default = 15,
                Min = 5,
                Max = 1000,
                Callback = function(spinSpeed)
                    tbl9.SpinSpeed = spinSpeed
                end,
            })
        end

        do
            local Character = tbl15.Player:AddLeftGroupbox("Character", "badge")

            Character:AddToggle("FlyT", {
                Text = "Flight",
                Default = false,
                Callback = function(flight)
                    tbl8.Flight = flight
                    tbl12.SetRuntimeConnection("Flight", RunService.RenderStepped, flight, tbl12.UpdateFlight)

                    if not flight then
                        tbl12.StopFly()
                    end
                end,
            })

            Character:AddToggle("WalkspeedT", {
                Text = "Walk Speed",
                Default = false,
                Callback = function(walkSpeed)
                    tbl8.WalkSpeed = walkSpeed
                    tbl12.SetRuntimeConnection("WalkSpeed", RunService.Heartbeat, walkSpeed, tbl12.UpdateWalkSpeed)

                    if not walkSpeed and parent then
                        local humanoidCreature = parent and parent:FindFirstChild("HumanoidCreature")

                        if humanoidCreature then
                            humanoidCreature.WalkSpeed = 20
                        end
                    end
                end,
            })

            Character:AddToggle("JumpPowerT", {
                Text = "Jump Power",
                Default = false,
                Callback = function(jumpPower)
                    tbl8.JumpPower = jumpPower
                    tbl12.WakeRuntimeGate("MovementPhysics")
                end,
            })

            Character:AddToggle("SpinT", {
                Text = "Character Spin",
                Default = false,
                Callback = function()
                    local bodyAngularVelocity = Instance.new("BodyAngularVelocity")
                    bodyAngularVelocity.MaxTorque = Vector3.new(0, math.huge, 0)

                    task.spawn(function()
                        while toggles.SpinT.Value do
                            local v22, v23, v24 = tbl12.Char()

                            if v23 then
                                bodyAngularVelocity.Parent = v23
                                bodyAngularVelocity.AngularVelocity = Vector3.new(0, options.SpinS.Value, 0)
                            end

                            if v24 then
                                v24.AutoRotate = false
                            end

                            task.wait()
                        end

                        bodyAngularVelocity:Destroy()
                        local v22, v23, v24 = tbl12.Char()

                        if v24 then
                            v24.AutoRotate = true
                        end
                    end)
                end,
            })

            Character:AddDivider()

            Character:AddToggle("NoclipT", {
                Text = "Noclip",
                Default = false,
                Callback = function(noclip)
                    tbl8.Noclip = noclip
                    tbl12.WakeRuntimeGate("MovementPhysics")

                    if not noclip then
                        local v22 = tbl12.Char()

                        if v22 then
                            tbl12.ToggleCollisions(v22, true)
                        end
                    end
                end,
            })

            Character:AddToggle("InfJumpT", {
                Text = "Inf Jump",
                Default = false,
                Callback = function(infJump)
                    tbl8.InfJump = infJump
                end,
            })

            Character:AddToggle("JerkOffT", {
                Text = "Jerk Off",
                Default = false,
                Callback = function(jerkOff)
                    tbl8.JerkOff = jerkOff
                    local v22, v23, v24 = tbl12.Char()
                    local v25 = v24
                    local animation = Instance.new("Animation")
                    animation.Name = "JerkOff"
                    local animator = v25:WaitForChild("Animator", 2)
                    animation.AnimationId = "rbxassetid://168268306"
                    local v26 = animator:LoadAnimation(animation)
                    v26:Play()

                    while task.wait(0.1) and tbl8.JerkOff and not flag11 do
                        if v25.Health == 0 then
                            v26:Stop()
                            local result = localPlayer.CharacterAdded:Wait()

                            while true do
                                task.wait()
                                if not (result:FindFirstChild("Humanoid") and result:FindFirstChild("HumanoidRootPart")) then
                                    continue
                                end
                                break
                            end

                            local v27, v28, v29 = tbl12.Char()
                            v25 = v29
                            v26 = v25:WaitForChild("Animator", 2):LoadAnimation(animation)
                            v26:Play()
                        end

                        v26.TimePosition = 0.3
                    end

                    v26:Stop()
                end,
            })

            Character:AddDivider()

            Character:AddToggle("DesyncT", {
                Text = "Position Desync",
                Default = false,
                Tooltip = "Basically invisibility (makes your character stay still for other players, but not for the server)",
                Disabled = not tbl12.DesyncSupported,
                Risky = true,
                DisabledTooltip = "Your executor does not support this feature (missing: "
                    .. compat.MissingText("Position Desync")
                    .. ")",
                Callback = tbl12.SetDesync,
            })

            Character:AddLabel("Only use this if you have >= 100 FPS!", true)
        end

        do
            local Teleporting = tbl15.Player:AddRightGroupbox("Teleporting", "house")

            Teleporting:AddDropdown("TeleportToDropdown", {
                Values = tbl7.TeleportLocations,
                Default = 1,
                Multi = false,
                Text = "Location",
                Callback = function(teleportLocation)
                    tbl9.TeleportLocation = teleportLocation
                end,
            })

            Teleporting:AddToggle("MakeSpawnLoc", {
                Text = "Make Spawn Location",
                Default = false,
                Callback = function(arg)
                    if not arg then
                        return
                    end

                    local connection = localPlayer.CharacterAdded:Connect(function(character)
                        local teleportLocation = tbl9.TeleportLocation
                        if not teleportLocation then
                            return
                        end
                        local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 0.5)

                        if humanoidRootPart then
                            tbl12.Teleport(humanoidRootPart, teleportLocation)
                        end
                    end)

                    repeat
                        task.wait()
                    until not toggles.MakeSpawnLoc.Value

                    connection:Disconnect()
                end,
            })

            Teleporting:AddToggle("LoopTPToLoc", {
                Text = "Loop TP to Location",
                Default = false,
                Callback = function(loopTpLocation)
                    tbl8.LoopTpLocation = loopTpLocation

                    task.spawn(function()
                        while tbl8.LoopTpLocation and task.wait() do
                            local v22, v23 = tbl12.Char()

                            if v22 and v23 then
                                tbl12.Teleport(v23, tbl9.TeleportLocation.CFrame + Vector3.new(0, 10, 0))
                            end
                        end
                    end)
                end,
            })
        end

        do
            local Players2 = tbl15.Player:AddRightGroupbox("Players", "users")
            tbl12.CreatePlayerDropdown(Players2, "TeleportTargets", tbl7.SelectedTeleportPlayers, false, false)

            Players2:AddButton({
