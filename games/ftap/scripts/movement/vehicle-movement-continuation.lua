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
                                                                            exitTo = 18
                                                                            break
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                else
                                                    v30 = seat2
                                                    flag19 = not tbl8.GucciAntiGrab or tbl9.GucciType ~= gucciType or localPlayer.Character ~= v24

                                                    if flag19 then
                                                        flag20 = flag19
                                                    else
                                                        parent4 = object and object.Parent
                                                        parent5 = parent4 and seat2 and seat2.Parent
                                                        flag20 = not parent5
                                                    end

                                                    if flag20 then
                                                        exitTo = 3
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
                                                                exitTo = 9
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
                                                                    exitTo = 10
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
                                                                        exitTo = 11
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
                                                                                exitTo = 13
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
                                                                            exitTo = 12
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
                                                                exitTo = 4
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
                                                                    exitTo = 5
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
                                                                        exitTo = 6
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
                                                                                exitTo = 8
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
                                                                            exitTo = 7
                                                                            break
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        else
                                            exitTo = 2
                                            break
                                        end
                                    end

                                    break
                                end

                                if exitTo == 1 then
                                    continue
                                else
                                    local flag19, flag20

                                    if exitTo == 2 then
                                        v27 = tbl16
                                        vehicle = v27.Vehicle
                                        seat = v27.Seat
                                        root = v27.Root
                                        flag13 = seat.Occupant and seat.Occupant ~= v26

                                        if flag13 then
                                            fn23()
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
                                                if tbl16 == v27 then
                                                    fn22()
                                                end

                                                fn21(v26)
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
                                                    flag19 = v26.Sit and seat.Occupant == v26
                                                    flag20 = not flag19

                                                    if tbl16 == v27 then
                                                        fn23()
                                                    end

                                                    if flag20 then
                                                        fn21(v26)
                                                    end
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
                                                            if tbl16 == v27 then
                                                                fn23()
                                                            end

                                                            fn21(v26)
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
                                                        end
                                                    else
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
                                                    end
                                                end
                                            end
                                        end

                                        continue
                                    else
                                        local flag21

                                        if exitTo == 3 then
                                            flag21 = object and gucciType ~= "Train"

                                            if flag21 then
                                                tbl7.ToyAuraReserved[object] = nil
                                                tbl12.DestroyToy(object)
                                            end

                                            continue
                                        elseif exitTo == 4 then
                                            fn23()
                                            continue
                                        elseif exitTo == 5 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 6 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 7 then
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
                                            continue
                                        elseif exitTo == 8 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 9 then
                                            fn23()
                                            continue
                                        elseif exitTo == 10 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 11 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 12 then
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
                                            continue
                                        elseif exitTo == 13 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 14 then
                                            flag21 = object and gucciType ~= "Train"

                                            if flag21 then
                                                tbl7.ToyAuraReserved[object] = nil
                                                tbl12.DestroyToy(object)
                                            end

                                            continue
                                        elseif exitTo == 15 then
                                            fn23()
                                            continue
                                        elseif exitTo == 16 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 17 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 18 then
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
                                            continue
                                        elseif exitTo == 19 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 20 then
                                            fn23()
                                            continue
                                        elseif exitTo == 21 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 22 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 23 then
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
                                            continue
                                        elseif exitTo == 24 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 25 then
                                            if v23 ~= gucciType then
                                                local v29 = fn18
                                                local str5

                                                if object then
                                                    str5 = "Train doesn't have seats!"
                                                else
                                                    str5 = "Train doesn't exist!"
                                                end

                                                v29(str5)
                                                v23 = gucciType
                                            end

                                            continue
                                        elseif exitTo == 26 then
                                            flag21 = object and gucciType ~= "Train"

                                            if flag21 then
                                                tbl7.ToyAuraReserved[object] = nil
                                                tbl12.DestroyToy(object)
                                            end

                                            continue
                                        elseif exitTo == 27 then
                                            fn23()
                                            continue
                                        elseif exitTo == 28 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 29 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 30 then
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
