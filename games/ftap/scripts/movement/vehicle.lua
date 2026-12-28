                                local vector = Vector3.new(moveDirection.X, 0, moveDirection.Z)

                                if vector.Magnitude > 0 then
                                    unit = unit:Lerp(vector.Unit, math.min(deltaTime * 12, 1)).Unit
                                end

                                tbl12.ResetVelocity(v24 or torso)

                                if v22 then
                                    local v26 = torso
                                    local v27 = v22
                                    position = v22.Position
                                    v26.CFrame = v27
                                    v22 = nil
                                else
                                    torso.CFrame = CFrame.lookAt(position, position + unit)
                                end

                                v25.Sit = sit

                                if not neck or not neck.Enabled then
                                    tbl12.ToggleCollisions(v23, false)
                                    tbl12.RepositionLimbs(v23, true)
                                end

                                for _, v26 in ipairs(v25:GetPlayingAnimationTracks()) do
                                    if v26.Animation.AnimationId == "rbxassetid://7047322890" then
                                        v26:Stop()
                                    end
                                end

                                if v24 and v24:FindFirstChild("Scream") then
                                    v24.Scream.Playing = false
                                end

                                if not isHeld.Value or not tbl8.AntiGrab then
                                    tbl7.States["Anti Grab"] = false

                                    if sit then
                                        task.delay(0.1, function()
                                            if not v25.SeatPart then
                                                v25.Sit = false
                                                v25:ChangeState(Enum.HumanoidStateType.Running)
                                            end
                                        end)
                                    end

                                    v25.AutoRotate = true
                                    connection:Disconnect()
                                end
                            end)
                        end
                    end

                    do
                        local tbl16 = nil
                        local flag12 = nil

                        local function fn21(arg)
                            if not arg.Parent or arg.Health <= 0 then
                                return
                            end
                            arg.Sit = true
                            task.wait(0.05)

                            if arg.Parent then
                                arg.Sit = false
                            end

                            task.wait(0.05)
                        end

                        local function fn22()
                            if not tbl16 then
                                return
                            end

                            for _, v23 in tbl16.Connections, nil, nil do
                                v23:Disconnect()
                            end

                            table.clear(tbl16.Connections)

                            if tbl16.BP then
                                tbl16.BP:Destroy()
                                tbl16.BP = nil
                            end

                            local hum = tbl16.Hum
                            local hrp = tbl16.HRP

                            if hum and hum.Parent then
                                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, tbl16.Jumping)

                                if hum.SeatPart == tbl16.Seat or not hum.SeatPart then
                                    hum.Sit = false
                                end
                            end

                            if tbl16.Ragdoll and hrp and hrp.Parent then
                                tbl11.RagdollRemote:FireServer(hrp, 0.15)
                            end

                            local v23 = tbl16
                            local v24 = tbl16
                            tbl16.Hum = nil
                            v23.HRP = nil
                            v24.Ragdoll = nil
                        end

                        local function fn23()
                            if not tbl16 then
                                return
                            end
                            fn22()

                            if tbl16.InvConn then
                                tbl16.InvConn:Disconnect()
                            end

                            local vehicle = tbl16.Vehicle
                            local seat = tbl16.Seat

                            if vehicle then
                                tbl7.ToyAuraReserved[vehicle] = tbl16.Reserved

                                if tbl16.Type == "Train" then
                                    if seat and seat.Parent then
                                        seat.Transparency = tbl16.Transparency
                                        seat.CanCollide = tbl16.CanCollide
                                    end
                                else
                                    tbl12.DestroyToy(vehicle)
                                end
                            end

                            tbl16 = nil
                        end

                        local function fn24()
                            local character = localPlayer.Character
                            local n36 = 0
                            local v23 = nil
                            local v24, v25, v26, gucciType, ragdolled, object, v27, seat

                            while tbl8.GucciAntiGrab do
                                local exitTo = nil
                                local vehicle, root, flag13, fn25, flag14, now3, cFrame2, n37, connection, flag15, flag16, now4, flag17, parent2, v28, bodyPosition, random, parent3, seatPart, flag18, occupant, playerFromCharacter

                                while true do
                                    task.wait()
                                    v24, v25, v26 = tbl12.Char()
                                    gucciType = tbl9.GucciType

                                    if v24 ~= character then
                                        character = v24
                                        n36 = os.clock() + 1
                                    end

                                    if tbl16 and (tbl16.Type ~= gucciType or not tbl16.Vehicle.Parent or not tbl16.Seat.Parent or tbl16.Char ~= v24) then
                                        fn23()
                                    end

                                    if tbl8.GucciAntiGrab then
                                        ragdolled = v26 and v26:FindFirstChild("Ragdolled")

                                        if not (v25 and v26 and v26.Health > 0 and ragdolled) or isHeld.Value or ragdolled.Value then
                                            exitTo = 1
                                            break
                                        elseif not tbl16 then
                                            local seat2, v29, v30, flag19, flag20, parent4, parent5, fn26

                                            if gucciType == "Train" then
                                                object = train:FindFirstChild("Object")
                                                object = object and object:FindFirstChild("ObjectModel")
                                                seat2 = object and object:FindFirstChildWhichIsA("Seat")

                                                if not seat2 then
                                                    exitTo = 25
                                                    break
                                                else
                                                    v29 = tbl7.ToyAuraReserved[object]
                                                    v30 = nil
                                                    flag19 = not tbl8.GucciAntiGrab or tbl9.GucciType ~= gucciType or localPlayer.Character ~= v24

                                                    if flag19 then
                                                        flag20 = flag19
                                                    else
                                                        parent4 = object and object.Parent
                                                        parent5 = parent4 and seat2 and seat2.Parent
                                                        flag20 = not parent5
                                                    end

                                                    if flag20 then
                                                        exitTo = 26
                                                        break
                                                    else
                                                        tbl16 = {
                                                            Vehicle = object,
                                                            Seat = seat2,
                                                            Root = v30,
                                                            Char = v24,
                                                            Type = gucciType,
                                                            Reserved = v29,
                                                            Connections = {},
                                                            Transparency = seat2.Transparency,
                                                            CanCollide = seat2.CanCollide,
                                                        }

                                                        tbl7.ToyAuraReserved[object] = true
                                                        v23 = nil

                                                        if gucciType == "Train" then
                                                            v27 = tbl16
                                                            vehicle = v27.Vehicle
                                                            seat = v27.Seat
                                                            root = v27.Root
                                                            flag13 = seat.Occupant and seat.Occupant ~= v26

                                                            if flag13 then
                                                                exitTo = 32
                                                                break
                                                            else
                                                                fn25 = function()
                                                                    local flag21 = tbl16 == v27 and tbl8.GucciAntiGrab and tbl9.GucciType == gucciType and localPlayer.Character == v24 and vehicle.Parent and seat.Parent and v25.Parent and v26.Parent and v26.Health > 0 and not isHeld.Value and not ragdolled.Value

                                                                    if flag21 then
                                                                        flag21 = not (seat.Occupant and seat.Occupant ~= v26)
                                                                    end

                                                                    return flag21
                                                                end

                                                                v27.Hum = v26
                                                                v27.HRP = v25
                                                                v27.Jumping = v26:GetStateEnabled(Enum.HumanoidStateType.Jumping)
                                                                seat.Transparency = 1
                                                                seat.CanCollide = false
                                                                v26.Sit = false
                                                                flag14 = false

                                                                table.insert(v27.Connections, seat.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child.Name == "SeatWeld" then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                        flag14 = true
                                                                    end
                                                                end))

                                                                table.insert(v27.Connections, v24.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child:IsA("LocalScript") and child.Name:lower():find("control") then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                    end
                                                                end))

                                                                now3 = os.clock()
                                                                cFrame2 = v25.CFrame
                                                                n37 = nil
                                                                v27.Ragdoll = true
                                                                connection = nil

                                                                connection = RunService.Heartbeat:Connect(function()
                                                                    if not fn25() then
                                                                        connection:Disconnect()
                                                                    elseif n37 and os.clock() >= n37 then
                                                                        v27.Ragdoll = false
                                                                        tbl11.RagdollRemote:FireServer(v25, 0.15)
                                                                        connection:Disconnect()
                                                                    else
                                                                        tbl11.RagdollRemote:FireServer(v25, 0)
                                                                    end
                                                                end)

                                                                table.insert(v27.Connections, connection)
                                                                tbl11.RagdollRemote:FireServer(v25, 0)
                                                                task.wait()

                                                                if not fn25() then
                                                                    exitTo = 33
                                                                    break
                                                                else
                                                                    seat:Sit(v26)

                                                                    while true do
                                                                        task.wait()

                                                                        if not fn25() then
                                                                            break
                                                                        else
                                                                            flag15 = flag14 or os.clock() - now3 > 0.75
                                                                            if not flag15 then
                                                                                continue
                                                                            end
                                                                            break
                                                                        end
                                                                    end

                                                                    flag16 = not fn25() or not flag14

                                                                    if flag16 then
                                                                        exitTo = 34
                                                                        break
                                                                    else
                                                                        v26.Sit = false
                                                                        now4 = os.clock()
                                                                        n37 = now4 + 0.15

                                                                        if now4 < n36 then
                                                                            tbl12.Teleport(v25, cFrame2)
                                                                        end

                                                                        flag17 = gucciType ~= "Train" and root
                                                                        parent2 = flag17 and root.Parent

                                                                        if parent2 then
                                                                            v28 = root:IsDescendantOf(workspace.PlotItems)
                                                                            parent2 = v28 or tbl12.IsNetworkOwner(root) or tbl12.SNO(root)
                                                                        end

                                                                        if parent2 then
                                                                            if not fn25() then
                                                                                exitTo = 36
                                                                                break
                                                                            else
                                                                                bodyPosition = Instance.new("BodyPosition")
                                                                                bodyPosition.Name = "GucciBP"
                                                                                bodyPosition.D = 200
                                                                                bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                                                                random = math.random
                                                                                bodyPosition.Position = Vector3.new(math.random(-100000, 100000), 100000, random(-100000, 100000))
                                                                                v27.BP = bodyPosition
                                                                                vehicle.Name = "GucciRSC"
                                                                                bodyPosition.Parent = root
                                                                                v26:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)

                                                                                while fn25() do
                                                                                    task.wait()
                                                                                end

                                                                                parent3 = v26.Parent
                                                                                seatPart = parent3 and v26.Health > 0 and v26.SeatPart
                                                                                flag18 = seatPart and v26.SeatPart ~= seat

                                                                                if flag18 then
                                                                                    fn18("You can't sit on other vehicles while in Gucci!", "Invincibility")
                                                                                end

                                                                                if tbl16 == v27 then
                                                                                    occupant = seat.Occupant
                                                                                    playerFromCharacter = occupant and occupant ~= v26 and getPlayerFromCharacter(occupant.Parent)

                                                                                    if playerFromCharacter then
                                                                                        fn18(playerFromCharacter.DisplayName .. " sat on your gucci!")
                                                                                    end

                                                                                    fn22()

                                                                                    if playerFromCharacter then
                                                                                        fn23()
                                                                                    end
                                                                                end

                                                                                fn21(v26)
                                                                                if tbl8.GucciAntiGrab then
                                                                                    continue
                                                                                end
                                                                            end
                                                                        else
                                                                            exitTo = 35
                                                                            break
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        else
                                                            fn26 = function(descendant)
                                                                if descendant:IsA("BasePart") then
                                                                    descendant.Transparency = 1
                                                                    descendant.CanCollide = false
                                                                elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
                                                                    descendant.Transparency = 1
                                                                elseif descendant.Name == "ItemSpawnSound" then
                                                                    descendant:Destroy()
                                                                end
                                                            end

                                                            for _, v31 in object:GetDescendants() do
                                                                fn26(v31)
                                                            end

                                                            tbl16.InvConn = object.DescendantAdded:Connect(fn26)
                                                            v23 = nil
                                                            v27 = tbl16
                                                            vehicle = v27.Vehicle
                                                            seat = v27.Seat
                                                            root = v27.Root
                                                            flag13 = seat.Occupant and seat.Occupant ~= v26

                                                            if flag13 then
                                                                exitTo = 27
                                                                break
                                                            else
                                                                fn25 = function()
                                                                    local flag21 = tbl16 == v27 and tbl8.GucciAntiGrab and tbl9.GucciType == gucciType and localPlayer.Character == v24 and vehicle.Parent and seat.Parent and v25.Parent and v26.Parent and v26.Health > 0 and not isHeld.Value and not ragdolled.Value

                                                                    if flag21 then
                                                                        flag21 = not (seat.Occupant and seat.Occupant ~= v26)
                                                                    end

                                                                    return flag21
                                                                end

                                                                v27.Hum = v26
                                                                v27.HRP = v25
                                                                v27.Jumping = v26:GetStateEnabled(Enum.HumanoidStateType.Jumping)
                                                                seat.Transparency = 1
                                                                seat.CanCollide = false
                                                                v26.Sit = false
                                                                flag14 = false

                                                                table.insert(v27.Connections, seat.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child.Name == "SeatWeld" then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                        flag14 = true
                                                                    end
                                                                end))

                                                                table.insert(v27.Connections, v24.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child:IsA("LocalScript") and child.Name:lower():find("control") then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                    end
                                                                end))

                                                                now3 = os.clock()
                                                                cFrame2 = v25.CFrame
                                                                n37 = nil
                                                                v27.Ragdoll = true
                                                                connection = nil

                                                                connection = RunService.Heartbeat:Connect(function()
                                                                    if not fn25() then
                                                                        connection:Disconnect()
                                                                    elseif n37 and os.clock() >= n37 then
                                                                        v27.Ragdoll = false
                                                                        tbl11.RagdollRemote:FireServer(v25, 0.15)
                                                                        connection:Disconnect()
                                                                    else
                                                                        tbl11.RagdollRemote:FireServer(v25, 0)
                                                                    end
                                                                end)

                                                                table.insert(v27.Connections, connection)
                                                                tbl11.RagdollRemote:FireServer(v25, 0)
                                                                task.wait()

                                                                if not fn25() then
                                                                    exitTo = 28
                                                                    break
                                                                else
                                                                    seat:Sit(v26)

                                                                    while true do
                                                                        task.wait()

                                                                        if not fn25() then
                                                                            break
                                                                        else
                                                                            flag15 = flag14 or os.clock() - now3 > 0.75
                                                                            if not flag15 then
                                                                                continue
                                                                            end
                                                                            break
                                                                        end
                                                                    end

                                                                    flag16 = not fn25() or not flag14

                                                                    if flag16 then
                                                                        exitTo = 29
                                                                        break
                                                                    else
                                                                        v26.Sit = false
                                                                        now4 = os.clock()
                                                                        n37 = now4 + 0.15

                                                                        if now4 < n36 then
                                                                            tbl12.Teleport(v25, cFrame2)
                                                                        end

                                                                        flag17 = gucciType ~= "Train" and root
                                                                        parent2 = flag17 and root.Parent

                                                                        if parent2 then
                                                                            v28 = root:IsDescendantOf(workspace.PlotItems)
                                                                            parent2 = v28 or tbl12.IsNetworkOwner(root) or tbl12.SNO(root)
                                                                        end

                                                                        if parent2 then
                                                                            if not fn25() then
                                                                                exitTo = 31
                                                                                break
                                                                            else
                                                                                bodyPosition = Instance.new("BodyPosition")
                                                                                bodyPosition.Name = "GucciBP"
                                                                                bodyPosition.D = 200
                                                                                bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                                                                random = math.random
                                                                                bodyPosition.Position = Vector3.new(math.random(-100000, 100000), 100000, random(-100000, 100000))
                                                                                v27.BP = bodyPosition
                                                                                vehicle.Name = "GucciRSC"
                                                                                bodyPosition.Parent = root
                                                                                v26:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)

                                                                                while fn25() do
                                                                                    task.wait()
                                                                                end

                                                                                parent3 = v26.Parent
                                                                                seatPart = parent3 and v26.Health > 0 and v26.SeatPart
                                                                                flag18 = seatPart and v26.SeatPart ~= seat

                                                                                if flag18 then
                                                                                    fn18("You can't sit on other vehicles while in Gucci!", "Invincibility")
                                                                                end

                                                                                if tbl16 == v27 then
                                                                                    occupant = seat.Occupant
                                                                                    playerFromCharacter = occupant and occupant ~= v26 and getPlayerFromCharacter(occupant.Parent)

                                                                                    if playerFromCharacter then
                                                                                        fn18(playerFromCharacter.DisplayName .. " sat on your gucci!")
                                                                                    end

                                                                                    fn22()

                                                                                    if playerFromCharacter then
                                                                                        fn23()
                                                                                    end
                                                                                end

                                                                                fn21(v26)
                                                                                if tbl8.GucciAntiGrab then
                                                                                    continue
                                                                                end
                                                                            end
                                                                        else
                                                                            exitTo = 30
                                                                            break
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            else
                                                object = tbl12.SpawnToy(gucciType, CFrame.new(100000, 500000, 0), 2, true)
                                                seat2 = object and object:WaitForChild("VehicleSeat", 1.25)
                                                v29 = nil

                                                if seat2 then
                                                    v30 = tbl12.FindNicePart(object)
                                                    v29 = nil
                                                    flag19 = not tbl8.GucciAntiGrab or tbl9.GucciType ~= gucciType or localPlayer.Character ~= v24

                                                    if flag19 then
                                                        flag20 = flag19
                                                    else
                                                        parent4 = object and object.Parent
                                                        parent5 = parent4 and seat2 and seat2.Parent
                                                        flag20 = not parent5
                                                    end

                                                    if flag20 then
                                                        exitTo = 14
                                                        break
                                                    else
                                                        tbl16 = {
                                                            Vehicle = object,
                                                            Seat = seat2,
                                                            Root = v30,
                                                            Char = v24,
                                                            Type = gucciType,
                                                            Reserved = v29,
                                                            Connections = {},
                                                            Transparency = seat2.Transparency,
                                                            CanCollide = seat2.CanCollide,
                                                        }

                                                        tbl7.ToyAuraReserved[object] = true
                                                        v23 = nil

                                                        if gucciType == "Train" then
                                                            v27 = tbl16
                                                            vehicle = v27.Vehicle
                                                            seat = v27.Seat
                                                            root = v27.Root
                                                            flag13 = seat.Occupant and seat.Occupant ~= v26

                                                            if flag13 then
                                                                exitTo = 20
                                                                break
                                                            else
                                                                fn25 = function()
                                                                    local flag21 = tbl16 == v27 and tbl8.GucciAntiGrab and tbl9.GucciType == gucciType and localPlayer.Character == v24 and vehicle.Parent and seat.Parent and v25.Parent and v26.Parent and v26.Health > 0 and not isHeld.Value and not ragdolled.Value

                                                                    if flag21 then
                                                                        flag21 = not (seat.Occupant and seat.Occupant ~= v26)
                                                                    end

                                                                    return flag21
                                                                end

                                                                v27.Hum = v26
                                                                v27.HRP = v25
                                                                v27.Jumping = v26:GetStateEnabled(Enum.HumanoidStateType.Jumping)
                                                                seat.Transparency = 1
                                                                seat.CanCollide = false
                                                                v26.Sit = false
                                                                flag14 = false

                                                                table.insert(v27.Connections, seat.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child.Name == "SeatWeld" then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                        flag14 = true
                                                                    end
                                                                end))

                                                                table.insert(v27.Connections, v24.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child:IsA("LocalScript") and child.Name:lower():find("control") then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                    end
                                                                end))

                                                                now3 = os.clock()
                                                                cFrame2 = v25.CFrame
                                                                n37 = nil
                                                                v27.Ragdoll = true
                                                                connection = nil

                                                                connection = RunService.Heartbeat:Connect(function()
                                                                    if not fn25() then
                                                                        connection:Disconnect()
                                                                    elseif n37 and os.clock() >= n37 then
                                                                        v27.Ragdoll = false
                                                                        tbl11.RagdollRemote:FireServer(v25, 0.15)
                                                                        connection:Disconnect()
                                                                    else
                                                                        tbl11.RagdollRemote:FireServer(v25, 0)
                                                                    end
                                                                end)

                                                                table.insert(v27.Connections, connection)
                                                                tbl11.RagdollRemote:FireServer(v25, 0)
                                                                task.wait()

                                                                if not fn25() then
                                                                    exitTo = 21
                                                                    break
                                                                else
                                                                    seat:Sit(v26)

                                                                    while true do
                                                                        task.wait()

                                                                        if not fn25() then
                                                                            break
                                                                        else
                                                                            flag15 = flag14 or os.clock() - now3 > 0.75
                                                                            if not flag15 then
                                                                                continue
                                                                            end
                                                                            break
                                                                        end
                                                                    end

                                                                    flag16 = not fn25() or not flag14

                                                                    if flag16 then
                                                                        exitTo = 22
                                                                        break
                                                                    else
                                                                        v26.Sit = false
                                                                        now4 = os.clock()
                                                                        n37 = now4 + 0.15

                                                                        if now4 < n36 then
                                                                            tbl12.Teleport(v25, cFrame2)
                                                                        end

                                                                        flag17 = gucciType ~= "Train" and root
                                                                        parent2 = flag17 and root.Parent

                                                                        if parent2 then
                                                                            v28 = root:IsDescendantOf(workspace.PlotItems)
                                                                            parent2 = v28 or tbl12.IsNetworkOwner(root) or tbl12.SNO(root)
                                                                        end

                                                                        if parent2 then
                                                                            if not fn25() then
                                                                                exitTo = 24
                                                                                break
                                                                            else
                                                                                bodyPosition = Instance.new("BodyPosition")
                                                                                bodyPosition.Name = "GucciBP"
                                                                                bodyPosition.D = 200
                                                                                bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                                                                random = math.random
                                                                                bodyPosition.Position = Vector3.new(math.random(-100000, 100000), 100000, random(-100000, 100000))
                                                                                v27.BP = bodyPosition
                                                                                vehicle.Name = "GucciRSC"
                                                                                bodyPosition.Parent = root
                                                                                v26:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)

                                                                                while fn25() do
                                                                                    task.wait()
                                                                                end

                                                                                parent3 = v26.Parent
                                                                                seatPart = parent3 and v26.Health > 0 and v26.SeatPart
                                                                                flag18 = seatPart and v26.SeatPart ~= seat

                                                                                if flag18 then
                                                                                    fn18("You can't sit on other vehicles while in Gucci!", "Invincibility")
                                                                                end

                                                                                if tbl16 == v27 then
                                                                                    occupant = seat.Occupant
                                                                                    playerFromCharacter = occupant and occupant ~= v26 and getPlayerFromCharacter(occupant.Parent)

                                                                                    if playerFromCharacter then
                                                                                        fn18(playerFromCharacter.DisplayName .. " sat on your gucci!")
                                                                                    end

                                                                                    fn22()

                                                                                    if playerFromCharacter then
                                                                                        fn23()
                                                                                    end
                                                                                end

                                                                                fn21(v26)
                                                                                if tbl8.GucciAntiGrab then
                                                                                    continue
                                                                                end
                                                                            end
                                                                        else
                                                                            exitTo = 23
                                                                            break
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        else
                                                            fn26 = function(arg)
                                                                if arg:IsA("BasePart") then
                                                                    arg.Transparency = 1
                                                                    arg.CanCollide = false
                                                                elseif arg:IsA("Decal") or arg:IsA("Texture") then
                                                                    arg.Transparency = 1
                                                                elseif arg.Name == "ItemSpawnSound" then
                                                                    arg:Destroy()
                                                                end
                                                            end

                                                            for _, v31 in object:GetDescendants() do
                                                                fn26(v31)
                                                            end

                                                            tbl16.InvConn = object.DescendantAdded:Connect(fn26)
                                                            v23 = nil
                                                            v27 = tbl16
                                                            vehicle = v27.Vehicle
                                                            seat = v27.Seat
                                                            root = v27.Root
                                                            flag13 = seat.Occupant and seat.Occupant ~= v26

                                                            if flag13 then
                                                                exitTo = 15
                                                                break
                                                            else
                                                                fn25 = function()
                                                                    local flag21 = tbl16 == v27 and tbl8.GucciAntiGrab and tbl9.GucciType == gucciType and localPlayer.Character == v24 and vehicle.Parent and seat.Parent and v25.Parent and v26.Parent and v26.Health > 0 and not isHeld.Value and not ragdolled.Value

                                                                    if flag21 then
                                                                        flag21 = not (seat.Occupant and seat.Occupant ~= v26)
                                                                    end

                                                                    return flag21
                                                                end

                                                                v27.Hum = v26
                                                                v27.HRP = v25
                                                                v27.Jumping = v26:GetStateEnabled(Enum.HumanoidStateType.Jumping)
                                                                seat.Transparency = 1
                                                                seat.CanCollide = false
                                                                v26.Sit = false
                                                                flag14 = false

                                                                table.insert(v27.Connections, seat.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child.Name == "SeatWeld" then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                        flag14 = true
                                                                    end
                                                                end))

                                                                table.insert(v27.Connections, v24.ChildAdded:Connect(function(child)
                                                                    if tbl16 == v27 and child:IsA("LocalScript") and child.Name:lower():find("control") then
                                                                        child.Enabled = false
                                                                        child:Destroy()
                                                                    end
                                                                end))

                                                                now3 = os.clock()
                                                                cFrame2 = v25.CFrame
                                                                n37 = nil
                                                                v27.Ragdoll = true
                                                                connection = nil

                                                                connection = RunService.Heartbeat:Connect(function()
                                                                    if not fn25() then
                                                                        connection:Disconnect()
                                                                    elseif n37 and os.clock() >= n37 then
                                                                        v27.Ragdoll = false
                                                                        tbl11.RagdollRemote:FireServer(v25, 0.15)
                                                                        connection:Disconnect()
                                                                    else
                                                                        tbl11.RagdollRemote:FireServer(v25, 0)
                                                                    end
                                                                end)

                                                                table.insert(v27.Connections, connection)
                                                                tbl11.RagdollRemote:FireServer(v25, 0)
                                                                task.wait()

                                                                if not fn25() then
                                                                    exitTo = 16
                                                                    break
                                                                else
                                                                    seat:Sit(v26)

                                                                    while true do
                                                                        task.wait()

                                                                        if not fn25() then
                                                                            break
                                                                        else
                                                                            flag15 = flag14 or os.clock() - now3 > 0.75
                                                                            if not flag15 then
                                                                                continue
                                                                            end
                                                                            break
                                                                        end
                                                                    end

                                                                    flag16 = not fn25() or not flag14

                                                                    if flag16 then
                                                                        exitTo = 17
                                                                        break
                                                                    else
                                                                        v26.Sit = false
                                                                        now4 = os.clock()
                                                                        n37 = now4 + 0.15

                                                                        if now4 < n36 then
                                                                            tbl12.Teleport(v25, cFrame2)
                                                                        end

                                                                        flag17 = gucciType ~= "Train" and root
                                                                        parent2 = flag17 and root.Parent

                                                                        if parent2 then
                                                                            v28 = root:IsDescendantOf(workspace.PlotItems)
                                                                            parent2 = v28 or tbl12.IsNetworkOwner(root) or tbl12.SNO(root)
                                                                        end

                                                                        if parent2 then
                                                                            if not fn25() then
                                                                                exitTo = 19
                                                                                break
                                                                            else
                                                                                bodyPosition = Instance.new("BodyPosition")
                                                                                bodyPosition.Name = "GucciBP"
                                                                                bodyPosition.D = 200
                                                                                bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
