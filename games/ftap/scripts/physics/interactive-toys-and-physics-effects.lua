                                    for _, v29 in rscOven:GetChildren() do
                                        if v29:IsA("BasePart") or v29:IsA("MeshPart") then
                                            v29.CanCollide = false
                                            v29.CanTouch = true
                                            v29.CanQuery = true
                                            v29.Transparency = 1
                                        end
                                    end

                                    rscOven.Name = "RSCOven"
                                end

                                local now3 = tick()

                                while tick() - now3 <= 0.1 do
                                    tbl12.Teleport(main, v26)
                                    RunService.Heartbeat:Wait()
                                end
                            end
                        end

                        tbl12.Microwave = function(arg)
                            local v22, v23, v24 = tbl12.Char()
                            local v25, v26, v27 = tbl12.Char(arg)

                            if v24 and v24.Health > 0 and v23 and v26 and v27 and v27.Health > 0 and tbl12.GetMagnitude(v26, workspace.SpawnLocation) < 3000 and (not localPlayer.InPlot.Value or tbl9.IsBarrierBroken) then
                                local rscMicrowave = v17:FindFirstChild("RSCMicrowave") or tbl12.SpawnToy("OvenMicrowaveWhite")
                                if not rscMicrowave then
                                    return
                                end
                                local button = rscMicrowave:WaitForChild("Button", 0.25)
                                local primaryPart = rscMicrowave.PrimaryPart
                                if not (button and primaryPart) then
                                    return tbl12.DestroyToy(rscMicrowave)
                                end
                                local v28 = tbl12.FindNicePart(rscMicrowave)
                                if not tbl12.SNO(v28) then
                                    return tbl12.DestroyToy(rscMicrowave)
                                end

                                if button.Transparency ~= 1 then
                                    primaryPart.CFrame = v23.CFrame * CFrame.new(0, 5, 0)
                                    task.wait(0.15)
                                    tbl12.Grab(button)
                                    task.wait(0.15)
                                end

                                if rscMicrowave.Name ~= "RSCMicrowave" then
                                    for _, v29 in rscMicrowave:GetChildren() do
                                        if v29:IsA("BasePart") then
                                            v29.CanCollide = false
                                            v29.CanTouch = true
                                            v29.CanQuery = true
                                            v29.Transparency = 1
                                        end
                                    end

                                    rscMicrowave.Name = "RSCMicrowave"
                                end

                                local now3 = tick()

                                while tick() - now3 <= 0.1 do
                                    tbl12.Teleport(primaryPart, v26)
                                    RunService.Heartbeat:Wait()
                                end
                            end
                        end

                        tbl12.Campfire = function(arg)
                            local v22, v23, v24 = tbl12.Char()
                            local v25, v26, v27 = tbl12.Char(arg)

                            if v26 and v27 and v27.Health > 0 and v23 and v24.Health > 0 and tbl12.GetMagnitude(v26, workspace.SpawnLocation) < 3000 then
                                local rscCampfire = v17:FindFirstChild("RSCCampfire") or tbl12.SpawnToy("Campfire")
                                local soundPart = rscCampfire and rscCampfire:WaitForChild("SoundPart", 0.25)
                                local main = soundPart and rscCampfire:WaitForChild("Main", 0.25)
                                if not main or not v26 or not tbl12.SNO(soundPart) then
                                    return tbl12.DestroyToy(rscCampfire)
                                end

                                if rscCampfire.Name ~= "RSCCampfire" then
                                    for _, child in pairs(rscCampfire:GetChildren()) do
                                        if child:IsA("BasePart") then
                                            child.CanCollide = false
                                            child.CanTouch = true
                                            child.Transparency = 1
                                        end
                                    end

                                    rscCampfire.Name = "RSCCampfire"
                                end

                                local now3 = tick()

                                while tick() - now3 <= 0.1 do
                                    tbl12.Teleport(main, v26.CFrame - Vector3.new(0, 2, 0))
                                    RunService.Heartbeat:Wait()
                                end
                            end
                        end

                        do
                            local flingState = tbl7.FlingState

                            tbl12.ClearFling = function()
                                local toy = flingState.Toy
                                local part4 = flingState.Part
                                local v22 = flingState
                                local v23 = flingState
                                flingState.Toy = nil
                                v22.Part = nil
                                v23.ActiveMethod = nil

                                if part4 and part4.Parent then
                                    tbl12.ResetVelocity(part4)
                                end

                                if toy and toy.Parent then
                                    tbl12.DestroyToy(toy)
                                end
                            end

                            tbl12.Fling = function(arg)
                                if flingState.Busy then
                                    return
                                end
                                flingState.Busy = true

                                local ok, result = pcall(function()
                                    local v22, v23, v24 = tbl12.Char()
                                    local v25, v26, v27 = tbl12.Char(arg)
                                    if not (v23 and v24 and v24.Health > 0 and v26 and v27 and v27.Health > 0 and tbl12.GetMagnitude(v26, workspace.SpawnLocation) < 3000) then
                                        return
                                    end
                                    local method = flingState.Method
                                    local toy = flingState.Toy
                                    local part4 = flingState.Part

                                    if not (toy and toy.Parent and part4 and part4.Parent and flingState.ActiveMethod == method) then
                                        tbl12.ClearFling()
                                        toy = tbl12.SpawnToy(method, nil, 1)
                                        local v28

                                        if toy then
                                            local v29 = toy
                                            local waitForChild = v29.WaitForChild
                                            local str5

                                            if method == "YouDecoy" then
                                                str5 = "HumanoidRootPart"
                                            else
                                                str5 = "Main"
                                            end

                                            v28 = waitForChild(v29, str5, 0.5)
                                        else
                                            v28 = toy
                                        end

                                        if toy then
                                            local v29 = toy
                                            local waitForChild = v29.WaitForChild
                                            local str5

                                            if method == "YouDecoy" then
                                                str5 = "HumanoidRootPart"
                                            else
                                                str5 = "SoundPart"
                                            end

                                            part4 = waitForChild(v29, str5, 0.5)
                                        else
                                            part4 = toy
                                        end

                                        if not (v28 and part4 and tbl12.SNO(part4)) or flingState.Method ~= method or flag11 then
                                            tbl12.DestroyToy(toy)
                                            return
                                        end
                                        local v29 = flingState
                                        local v30 = flingState
                                        flingState.Toy = toy
                                        v29.Part = part4
                                        v30.ActiveMethod = method
                                    elseif not tbl12.IsPartOwner(part4) and not tbl12.SNO(part4, 0.35) then
                                        tbl12.ClearFling()
                                        return
                                    end

                                    local now3 = os.clock()
                                    local BasePart = toy:QueryDescendants("BasePart")
                                    local tbl17 = {}
                                    local n37 = 1

                                    while true do
                                        local flag12 = flag11 or flingState.Toy ~= toy or flingState.Method ~= method

                                        if not flag12 then
                                            flag12 = not (toy.Parent and v26.Parent and v27.Health > 0)
                                        end

                                        if not flag12 then
                                            n37 = -n37
                                            tbl12.PivotTo(toy, tbl12.PredictCFrame(v26) * CFrame.new(n37 * 0.75, 0, 0), BasePart, tbl17)
                                            part4.AssemblyLinearVelocity = Vector3.new(n37 * 250, 120, -n37 * 250)
                                            part4.AssemblyAngularVelocity = Vector3.new(n37 * 1500, 1500, -n37 * 1500)
                                            RunService.Heartbeat:Wait()
                                            if not (os.clock() - now3 >= 0.2) then
                                                continue
                                            end
                                        end

                                        break
                                    end

                                    if flingState.Toy == toy and toy.Parent and part4.Parent then
                                        tbl12.ResetVelocity(part4)
                                        tbl12.PivotTo(toy, CFrame.new(0, 100000, 0), BasePart, tbl17)
                                    end

                                    return true
                                end)

                                flingState.Busy = false

                                if not ok then
                                    error(result, 0)
                                end

                                return result
                            end
                        end
                    end

                    do
                        local toysAuraSettings

                        do
                            tbl13 = {
                                Shapes = {},
                                ShapeNames = {},
                                ShapeCache = {},
                                Models = {},
                                Movers = {},
                                Candidates = {},
                                Inventories = {},
                                ActiveInventories = {},
                                CharacterParts = {},
                                CharacterRoots = {},
                            }

                            toysAuraSettings = tbl7.ToysAuraSettings

                            tbl13.ClearCharacterRoots = function()
                                tbl12.SetRuntimeConnection("ToyAuraCharacterAdded", nil, false)
                                tbl12.SetRuntimeConnection("ToyAuraCharacterRemoved", nil, false)
                                tbl13.Character = nil
                                table.clear(tbl13.CharacterParts)
                                table.clear(tbl13.CharacterRoots)
                            end

                            tbl13.UpdateCharacterRoots = function()
                                local character = localPlayer.Character

                                if character ~= tbl13.Character then
                                    tbl13.ClearCharacterRoots()
                                    tbl13.Character = character

                                    if character then
                                        tbl12.SetRuntimeConnection("ToyAuraCharacterAdded", character.DescendantAdded, true, function(arg)
                                            if arg:IsA("BasePart") then
                                                tbl13.CharacterParts[arg] = true
                                            end
                                        end)

                                        tbl12.SetRuntimeConnection("ToyAuraCharacterRemoved", character.DescendantRemoving, true, function(arg)
                                            tbl13.CharacterParts[arg] = nil
                                        end)

                                        for _, v22 in character:QueryDescendants("BasePart") do
                                            tbl13.CharacterParts[v22] = true
                                        end
                                    end
                                end

                                local characterRoots = tbl13.CharacterRoots
                                table.clear(characterRoots)

                                for k in pairs(tbl13.CharacterParts) do
                                    characterRoots[k.AssemblyRootPart or k] = true
                                end
                            end

                            tbl13.AddCandidate = function(arg, arg2)
                                if not arg:IsA("Model") then
                                    arg = arg:FindFirstAncestorOfClass("Model")
                                end

                                while arg and arg.Parent and arg.Parent:IsA("Model") do
                                    arg = arg.Parent
                                end

                                if arg and (arg == arg2 or arg:IsDescendantOf(arg2)) then
                                    tbl13.Candidates[arg] = arg2
                                end
                            end

                            tbl13.UntrackInventory = function(arg)
                                local v22 = tbl13.Inventories[arg]
                                if not v22 then
                                    return
                                end
                                tbl13.Inventories[arg] = nil

                                for _, v23 in ipairs(v22) do
                                    v23:Disconnect()
                                end

                                for k, candidate in pairs(tbl13.Candidates) do
                                    if candidate == arg then
                                        tbl13.Candidates[k] = nil
                                        tbl7.ToyAuraRoots[k] = nil
                                    end
                                end
                            end

                            tbl13.TrackInventory = function(arg)
                                if not (arg and arg.Parent) or tbl13.Inventories[arg] then
                                    return
                                end

                                local tbl17 = {
                                    arg.DescendantAdded:Connect(function(descendant)
                                        tbl13.AddCandidate(descendant, arg)
                                    end),
                                    arg.DescendantRemoving:Connect(function(descendant)
                                        if tbl13.Candidates[descendant] == arg then
                                            tbl13.Candidates[descendant] = nil
                                            tbl7.ToyAuraRoots[descendant] = nil
                                        end
                                    end),
                                }

                                tbl13.Inventories[arg] = tbl17

                                task.spawn(function()
                                    for i, descendant in ipairs(arg:GetDescendants()) do
                                        if tbl13.Inventories[arg] ~= tbl17 then
                                            return
                                        end
                                        tbl13.AddCandidate(descendant, arg)

                                        if i % 100 == 0 then
                                            task.wait()
                                        end
                                    end
                                end)
                            end

                            tbl13.RefreshInventories = function(arg)
                                local activeInventories = tbl13.ActiveInventories
                                table.clear(activeInventories)

                                for _, inventory in ipairs(tbl7.Inventories) do
                                    if inventory and inventory.Parent then
                                        activeInventories[inventory] = true
                                        tbl13.TrackInventory(inventory)
                                    end
                                end

                                if arg and arg.Parent then
                                    activeInventories[arg] = true
                                    tbl13.TrackInventory(arg)
                                end

                                for k in pairs(tbl13.Inventories) do
                                    if not activeInventories[k] then
                                        tbl13.UntrackInventory(k)
                                    end
                                end
                            end

                            tbl13.CleanupCandidates = function()
                                for k in pairs(tbl13.Inventories) do
                                    tbl13.UntrackInventory(k)
                                end

                                table.clear(tbl13.Candidates)
                                table.clear(tbl13.ActiveInventories)

                                if flag11 or not toysAuraSettings.Enabled then
                                    tbl13.ClearCharacterRoots()
                                end
                            end

                            tbl13.GetRoot = function(arg)
                                if not arg or not arg.Parent or tbl7.ToyAuraReserved[arg] or arg.Name:find("RSC", 1, true) then
                                    return
                                end
                                local v22 = tbl7.ToyAuraRoots[arg]
                                local parent2 = v22 and v22.Parent
                                local flag12

                                if parent2 then
                                    flag12 = v22 == arg or v22:IsDescendantOf(arg)
                                else
                                    flag12 = parent2
                                end

                                local primaryPart

                                if flag12 then
                                    primaryPart = v22
                                else
                                    primaryPart = nil
                                end

                                if not primaryPart then
                                    if arg:FindFirstChildOfClass("Humanoid") then
                                        return
                                    end

                                    if arg:IsA("BasePart") then
                                        primaryPart = arg
                                    elseif arg:IsA("Model") then
                                        primaryPart = tbl12.FindNicePart(arg) or arg.PrimaryPart or arg:FindFirstChildWhichIsA("BasePart")
                                    end
                                end

                                if not primaryPart or not primaryPart.Parent then
                                    return
                                end
                                local assemblyRootPart = primaryPart.AssemblyRootPart or primaryPart
                                if tbl13.CharacterRoots[assemblyRootPart] or assemblyRootPart ~= arg and not assemblyRootPart:IsDescendantOf(arg) then
                                    return
                                end

                                if v22 and v22 ~= assemblyRootPart then
                                    tbl13.ClearMovers(arg)
                                end

                                tbl7.ToyAuraRoots[arg] = assemblyRootPart
                                return assemblyRootPart
                            end

                            tbl13.SetCollisions = function(arg, canCollide)
                                local v22 = tbl13.Movers[arg]
                                if not v22 then
                                    return
                                end

                                if canCollide == nil then
                                    for k, v23 in v22.Parts, nil, nil do
                                        if k.Parent then
                                            k.CanCollide = v23
                                        end
                                    end

                                    table.clear(v22.Parts)
                                    return
                                end

                                for _, v23 in arg:QueryDescendants("BasePart") do
                                    if v22.Parts[v23] == nil then
                                        v22.Parts[v23] = v23.CanCollide
                                    end

                                    v23.CanCollide = canCollide
                                end

                                if arg:IsA("BasePart") then
                                    if v22.Parts[arg] == nil then
                                        v22.Parts[arg] = arg.CanCollide
                                    end

                                    arg.CanCollide = canCollide
                                end
                            end

                            tbl13.ClearMovers = function(arg)
                                if not arg then
                                    for k in tbl13.Movers, nil, nil do
                                        tbl13.ClearMovers(k)
                                    end

                                    return
                                end

                                local v22 = tbl13.Movers[arg]
                                if not v22 then
                                    return
                                end
                                tbl13.SetCollisions(arg, nil)
                                v22.Position:Destroy()
                                v22.Orientation:Destroy()
                                v22.Attachment:Destroy()
                                tbl13.Movers[arg] = nil
                            end

                            tbl12.ClearObjectAura = function(arg)
                                if arg then
                                    tbl13.ClearMovers(arg)
                                end
                            end

                            tbl13.EnsureMovers = function(arg, arg2)
                                if tbl7.ObjectStates[arg] then
                                    return
                                end
                                local v22 = arg2 or tbl13.GetRoot(arg)
                                if not v22 or v22.Anchored then
                                    return
                                end
                                local tbl17 = tbl13.Movers[arg]
                                local flag12

                                if tbl17 then
                                    flag12 = tbl17.Root ~= v22 or tbl17.Attachment.Parent ~= v22 or tbl17.Position.Parent ~= v22 or tbl17.Orientation.Parent ~= v22
                                else
                                    flag12 = tbl17
                                end

                                if flag12 then
                                    tbl13.ClearMovers(arg)
                                    tbl17 = nil
                                end

                                if not tbl17 then
                                    local auraAttachment = v22:FindFirstChild("AuraAttachment") or Instance.new("Attachment")
                                    auraAttachment.Name = "AuraAttachment"
                                    auraAttachment.Parent = v22
                                    local auraAlignPos = v22:FindFirstChild("AuraAlignPos") or Instance.new("AlignPosition")
                                    auraAlignPos.Name = "AuraAlignPos"
                                    auraAlignPos.Attachment0 = auraAttachment
                                    auraAlignPos.Mode = Enum.PositionAlignmentMode.OneAttachment
                                    auraAlignPos.ApplyAtCenterOfMass = true
                                    auraAlignPos.MaxForce = math.huge
                                    auraAlignPos.MaxVelocity = math.huge
                                    auraAlignPos.RigidityEnabled = false
                                    auraAlignPos.Parent = v22
                                    local auraAlignOri = v22:FindFirstChild("AuraAlignOri") or Instance.new("AlignOrientation")
                                    auraAlignOri.Name = "AuraAlignOri"
                                    auraAlignOri.Attachment0 = auraAttachment
                                    auraAlignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
                                    auraAlignOri.MaxTorque = math.huge
                                    auraAlignOri.MaxAngularVelocity = math.huge
                                    auraAlignOri.RigidityEnabled = false
                                    auraAlignOri.Parent = v22
                                    tbl17 = { Root = v22, Attachment = auraAttachment, Position = auraAlignPos, Orientation = auraAlignOri, Parts = {} }
                                    tbl13.Movers[arg] = tbl17
                                end

                                local responsiveness = toysAuraSettings.Responsiveness or 55

                                if tbl17.Responsiveness ~= responsiveness then
                                    tbl17.Position.Responsiveness = responsiveness
                                    tbl17.Orientation.Responsiveness = math.max(responsiveness - 10, 10)
                                    tbl17.Responsiveness = responsiveness
                                end

                                if tbl17.Collisions ~= toysAuraSettings.Collisions then
                                    tbl13.SetCollisions(arg, toysAuraSettings.Collisions)
                                    tbl17.Collisions = toysAuraSettings.Collisions
                                end

                                return tbl17.Position, tbl17.Orientation, v22, tbl17
                            end

                            tbl13.UpdatePhysics = function(arg, arg2, arg3, arg4, arg5)
                                local v22, v23, v24, v25 = tbl13.EnsureMovers(arg, arg2)
                                if not v22 then
                                    return
                                end
                                local position = arg3.Position

                                if v25.TargetPosition ~= position then
                                    v22.Position = position
                                    v25.TargetPosition = position
                                end

                                arg5 = arg5 and arg5 - position
                                local cframe

                                if arg4 and arg5 and arg5:Dot(arg5) > 0.0025 then
                                    cframe = CFrame.lookAt(Vector3.zero, arg5)
                                else
                                    cframe = arg3.Rotation
                                end

                                if v25.TargetOrientation ~= cframe then
                                    v23.CFrame = cframe
                                    v25.TargetOrientation = cframe
                                end
                            end

                            tbl13.GetPath = function(arg, arg2, arg3)
                                local tbl17 = {}
                                local tbl18 = {}
                                local n37

                                if arg3 then
                                    n37 = #arg
                                else
                                    n37 = #arg - 1
                                end

                                local n38 = 0

                                for i = 1, n37 do
                                    local magnitude = (arg[i % #arg + 1] - arg[i]).Magnitude
                                    tbl18[i] = magnitude
                                    n38 += magnitude
                                end

                                if n38 == 0 then
                                    return table.create(arg2, arg[1] or Vector3.zero)
                                end

                                for i = 1, arg2 do
                                    local n39 = i - 1
                                    local n40

                                    if arg3 then
                                        n40 = arg2
                                    else
                                        n40 = math.max(arg2 - 1, 1)
                                    end

                                    local n41 = n39 / n40 * n38
                                    local n42 = 1

                                    while n42 < n37 and n41 > tbl18[n42] do
                                        n41 -= tbl18[n42]
                                        n42 += 1
                                    end

                                    local n43

                                    if tbl18[n42] > 0 then
                                        n43 = math.clamp(n41 / tbl18[n42], 0, 1)
                                    else
                                        n43 = 0
                                    end

                                    tbl17[i] = arg[n42]:Lerp(arg[n42 % #arg + 1], n43)
                                end

                                return tbl17
                            end

                            tbl13.AddShape = function(arg, arg2, arg3)
                                if not tbl13.Shapes[arg] then
                                    table.insert(tbl13.ShapeNames, arg)
                                end

                                tbl13.Shapes[arg] = { Generate = arg2, Closed = arg3 }
                                table.clear(tbl13.ShapeCache)
                            end

                            tbl13.GetShape = function(count)
                                local circle = tbl13.Shapes[toysAuraSettings.Shape] or tbl13.Shapes.Circle
                                local rows = math.clamp(math.floor(toysAuraSettings.Rows or 1), 1, math.max(count, 1))
                                local rotations = math.max(toysAuraSettings.Rotations or 1, 0)
                                local shapeCache = tbl13.ShapeCache
                                if shapeCache.Shape == circle and shapeCache.Count == count and shapeCache.Rows == rows and shapeCache.Rotations == rotations then
                                    return shapeCache.Points
                                end
                                local v22

                                if type(circle.Generate) == "table" then
                                    v22 = tbl13.GetPath(circle.Generate, count, circle.Closed)
                                else
                                    local n37

                                    if circle.Closed ~= nil then
                                        n37 = math.max(192, count * 4)
                                    else
                                        n37 = count
                                    end

                                    local v23 = table.create(n37)

                                    for i = 1, n37 do
                                        v23[i] = circle.Generate(i, n37, rows, rotations)
                                    end

                                    if circle.Closed == nil then
                                        v22 = v23
                                    else
                                        v22 = tbl13.GetPath(v23, count, circle.Closed)
                                    end
                                end

                                shapeCache.Shape = circle
                                shapeCache.Count = count
                                shapeCache.Rows = rows
                                shapeCache.Rotations = rotations
                                shapeCache.Points = v22
                                return v22
                            end

                            tbl13.GetRow = function(arg, arg2, arg3)
                                local n37 = math.floor(arg2 / arg3)
                                local n38 = arg2 % arg3
                                local n39 = (n37 + 1) * n38
                                if arg <= n39 then
                                    return math.floor((arg - 1) / (n37 + 1)), (arg - 1) % (n37 + 1), n37 + 1
                                end
                                local n40 = arg - n39 - 1
                                return n38 + math.floor(n40 / n37), n40 % n37, n37
                            end

                            tbl13.GetOffset = function(arg)
                                local n37 = (toysAuraSettings.Radius or 20) * (toysAuraSettings.Spacing or 1)
                                return Vector3.new(arg.X * n37, arg.Y * (toysAuraSettings.Height or toysAuraSettings.Radius or 20), arg.Z * n37)
                            end

                            tbl13.GetCenter = function(arg)
                                local center = toysAuraSettings.Center or CFrame.new(0, 50, 0)

                                if toysAuraSettings.PosType == "You" and arg then
                                    center = arg.CFrame * toysAuraSettings.Offset
                                elseif toysAuraSettings.PosType == "Players" and tbl9.SelectedTAPlayer then
                                    local v22, v23 = tbl12.Char(tbl9.SelectedTAPlayer)

                                    if v23 then
                                        center = v23.CFrame * toysAuraSettings.Offset
                                    end
                                elseif toysAuraSettings.PosType == "Custom Pos" and toysAuraSettings.CustomPos then
                                    center = toysAuraSettings.CustomPos * toysAuraSettings.Offset
                                end

                                local rad = math.rad
                                local z = toysAuraSettings.Rotation.Z
                                return center * CFrame.Angles(math.rad(toysAuraSettings.Rotation.X), math.rad(toysAuraSettings.Rotation.Y), rad(z))
                            end

                            tbl13.AddModel = function(arg, arg2, arg3, arg4)
                                if flag11 or not arg or not arg.Parent or not arg:IsA("Model") or tbl13.Models[arg] then
                                    return
                                end

                                if tbl7.ObjectStates[arg] then
                                    return
                                end

                                if toysAuraSettings.OwnInventoryOnly and not arg:IsDescendantOf(v17) then
                                    return
                                end

                                if toysAuraSettings.LimitEnabled and #toysAuraSettings.Models >= toysAuraSettings.Limit then
                                    return
                                end

                                if not arg4 then
                                    tbl13.UpdateCharacterRoots()
                                    arg4 = tbl13.GetRoot(arg)
                                end

                                if not arg4 then
                                    return
                                end

                                if arg2 and not tbl12.IsPartOwner(arg4) then
                                    if not tbl12.SNO(arg4, arg3 or 0.35) then
                                        return
                                    end
                                    tbl13.UpdateCharacterRoots()
                                    if tbl13.GetRoot(arg) ~= arg4 then
                                        return
                                    end
                                end

                                if flag11 or not arg.Parent or tbl13.Models[arg] or tbl7.ObjectStates[arg] then
                                    return
                                end

                                if toysAuraSettings.LimitEnabled and #toysAuraSettings.Models >= toysAuraSettings.Limit then
                                    return
                                end
                                table.insert(toysAuraSettings.Models, arg)
                                tbl13.Models[arg] = true
                                return true
                            end

                            tbl13.RemoveModel = function(arg, arg2, arg3)
                                local v22 = arg3 or table.find(toysAuraSettings.Models, arg)

                                if v22 then
                                    table.remove(toysAuraSettings.Models, v22)
                                end

                                tbl13.Models[arg] = nil
                                tbl13.ClearMovers(arg)

                                if arg2 then
                                    local v23 = tbl13.GetRoot(arg)

                                    if v23 then
                                        task.delay(0.1, function()
                                            if v23.Parent and not tbl13.Models[arg] and not tbl7.ObjectStates[arg] then
                                                tbl12.RNO(v23)
                                            end
                                        end)
                                    end
                                end

                                tbl7.ToyAuraRoots[arg] = nil
                            end

                            tbl13.TrimModels = function()
                                while toysAuraSettings.LimitEnabled and #toysAuraSettings.Models > toysAuraSettings.Limit do
                                    tbl13.RemoveModel(toysAuraSettings.Models[#toysAuraSettings.Models], true)
                                end
                            end

                            tbl13.ClearModels = function(arg)
                                for i = #toysAuraSettings.Models, 1, -1 do
                                    tbl13.RemoveModel(toysAuraSettings.Models[i], arg, i)
                                end

                                tbl13.ClearMovers()
                            end

                            tbl13.AddShape("Line", function(arg, arg2)
                                local n37

                                if arg2 == 1 then
                                    n37 = 0.5
                                else
                                    n37 = (arg - 1) / (arg2 - 1)
                                end

                                return Vector3.new(-1 + 2 * n37, 0, 0)
                            end)

                            tbl13.AddShape("Circle", function(arg, arg2)
                                local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                                local sin = math.sin
                                return Vector3.new(math.cos(n37), 0, sin(n37))
                            end)

                            for _, v22 in {
                                { "Triangle", 3 },
                                { "Square", 4 },
                                { "Pentagon", 5 },
                                { "Hexagon", 6 },
                                { "Octagon", 8 },
                            }, nil, nil do
                                local tbl17 = {}

                                for i = 1, v22[2] do
                                    local n37 = (i - 1) / v22[2] * 3.1415926535897931 * 2 - 1.5707963267948966
                                    local sin = math.sin
                                    tbl17[i] = Vector3.new(math.cos(n37), 0, sin(n37))
                                end

                                tbl13.AddShape(v22[1], tbl17, true)
                            end

                            tbl13.AddShape("Diamond", {
                                Vector3.new(0, 0, -1),
                                Vector3.new(1, 0, 0),
                                Vector3.new(0, 0, 1),
                                Vector3.new(-1, 0, 0),
                            }, true)

                            do
                                local tbl17 = {}

                                for i = 1, 10 do
                                    local n37

                                    if i % 2 == 1 then
                                        n37 = 1
                                    else
                                        n37 = 0.42
                                    end

                                    local n38 = (i - 1) / 10 * 3.1415926535897931 * 2 - 1.5707963267948966
                                    tbl17[i] = Vector3.new(math.cos(n38) * n37, 0, math.sin(n38) * n37)
                                end

                                tbl13.AddShape("Star", tbl17, true)
                            end
                        end

                        tbl13.AddShape("Heart", function(arg, arg2)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            return Vector3.new(16 * math.sin(n37) ^ 3 / 17, 0, -(13 * math.cos(n37) - 5 * math.cos(2 * n37) - 2 * math.cos(3 * n37) - math.cos(4 * n37)) / 17)
                        end, true)

                        tbl13.AddShape("Penis", function(arg, arg2)
                            local n37 = (arg - 1) / math.max(arg2 - 1, 1)
                            if n37 < 0.22 then
                                local n38 = n37 / 0.22 * 3.1415926535897931 * 2
                                return Vector3.new(-0.38 + math.cos(n38) * 0.34, -0.86 + math.sin(n38) * 0.18, math.sin(n38) * 0.28)
                            end

                            if n37 < 0.44 then
                                local n38 = (n37 - 0.22) / 0.22 * 3.1415926535897931 * 2
                                return Vector3.new(0.38 + math.cos(n38) * 0.34, -0.86 + math.sin(n38) * 0.18, math.sin(n38) * 0.28)
                            end

                            if n37 < 0.8 then
                                local n38 = (n37 - 0.44) / 0.36
                                local n39 = n38 * 3.1415926535897931 * 2 * 3
                                local n40 = 0.34 - n38 * 0.07 + math.sin(n38 * 3.1415926535897931) * 0.04
                                return Vector3.new(math.cos(n39) * n40, -0.48 + n38 * 1.28, math.sin(n39) * n40)
                            end

                            local n38 = (n37 - 0.8) / 0.2
                            local n39 = n38 * 3.1415926535897931 * 2
                            local n40 = 0.26 + math.sin(n38 * 3.1415926535897931) * 0.16
                            return Vector3.new(math.cos(n39) * n40, 0.78 + n38 * 0.34, math.sin(n39) * n40)
                        end)

                        tbl13.AddShape("Flower", function(arg, arg2)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            local n38 = 0.62 + math.cos(n37 * 6) * 0.32
                            return Vector3.new(math.cos(n37) * n38, 0, math.sin(n37) * n38)
                        end, true)

                        tbl13.AddShape("Clover", function(arg, arg2)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            local n38 = 0.35 + math.abs(math.sin(n37 * 2)) * 0.65
                            return Vector3.new(math.cos(n37) * n38, 0, math.sin(n37) * n38)
                        end, true)

                        tbl13.AddShape("Infinity", function(arg, arg2)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            return Vector3.new(math.sin(n37), 0, math.sin(n37) * math.cos(n37))
                        end, true)

                        tbl13.AddShape("Spiral", function(arg, arg2, arg3, arg4)
                            local n37 = (arg - 1) / math.max(arg2 - 1, 1)
                            local n38 = n37 * 3.1415926535897931 * 2 * arg4
                            return Vector3.new(math.cos(n38) * n37, 0, math.sin(n38) * n37)
                        end, false)

                        tbl13.AddShape("Wave", function(arg, arg2, arg3, arg4)
                            local n37 = (arg - 1) / math.max(arg2 - 1, 1)
                            return Vector3.new(-1 + 2 * n37, math.sin(n37 * 3.1415926535897931 * 2 * arg4) * 0.5, 0)
                        end, false)

                        tbl13.AddShape("Cross", {
                            Vector3.new(0.24, 0, -1),
                            Vector3.new(0.24, 0, -0.24),
                            Vector3.new(1, 0, -0.24),
                            Vector3.new(1, 0, 0.24),
                            Vector3.new(0.24, 0, 0.24),
                            Vector3.new(0.24, 0, 1),
                            Vector3.new(-0.24, 0, 1),
                            Vector3.new(-0.24, 0, 0.24),
                            Vector3.new(-1, 0, 0.24),
                            Vector3.new(-1, 0, -0.24),
                            Vector3.new(-0.24, 0, -0.24),
                            Vector3.new(-0.24, 0, -1),
                        }, true)

                        tbl13.AddShape("Arrow", {
                            Vector3.new(-1, 0, -0.25),
                            Vector3.new(0.2, 0, -0.25),
                            Vector3.new(0.2, 0, -0.65),
                            Vector3.new(1, 0, 0),
                            Vector3.new(0.2, 0, 0.65),
