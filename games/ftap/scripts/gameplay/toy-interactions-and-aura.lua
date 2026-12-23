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

