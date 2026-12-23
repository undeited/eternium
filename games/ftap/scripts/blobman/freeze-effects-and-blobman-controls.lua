                            Vector3.new(0.2, 0, 0.25),
                            Vector3.new(-1, 0, 0.25),
                        }, true)

                        tbl13.AddShape("Crown", function(arg, arg2)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            local vector3 = Vector3.new
                            local n38 = 0.15 + (0.5 + 0.5 * math.cos(n37 * 5)) ^ 1.5 * 0.75
                            local sin = math.sin
                            return vector3(math.cos(n37), n38, sin(n37))
                        end, true)

                        tbl13.AddShape("Sphere", function(arg, arg2)
                            local n37 = 1 - 2 * (arg - 0.5) / arg2
                            local v22 = math.sqrt(math.max(0, 1 - n37 * n37))
                            local n38 = 2.3999632297286531 * arg
                            return Vector3.new(math.cos(n38) * v22, n37, math.sin(n38) * v22)
                        end)

                        tbl13.AddShape("Dome", function(arg, arg2)
                            local n37 = (arg - 0.5) / arg2
                            local v22 = math.sqrt(1 - n37 * n37)
                            local n38 = 2.3999632297286531 * arg
                            return Vector3.new(math.cos(n38) * v22, n37, math.sin(n38) * v22)
                        end)

                        tbl13.AddShape("Box", {
                            Vector3.new(-1, -1, -1),
                            Vector3.new(1, -1, -1),
                            Vector3.new(1, -1, 1),
                            Vector3.new(-1, -1, 1),
                            Vector3.new(-1, -1, -1),
                            Vector3.new(-1, 1, -1),
                            Vector3.new(1, 1, -1),
                            Vector3.new(1, -1, -1),
                            Vector3.new(1, 1, -1),
                            Vector3.one,
                            Vector3.new(1, -1, 1),
                            Vector3.one,
                            Vector3.new(-1, 1, 1),
                            Vector3.new(-1, -1, 1),
                            Vector3.new(-1, 1, 1),
                            Vector3.new(-1, 1, -1),
                        }, false)

                        tbl13.AddShape("Pyramid", {
                            Vector3.new(-1, -1, -1),
                            Vector3.new(1, -1, -1),
                            Vector3.new(1, -1, 1),
                            Vector3.new(-1, -1, 1),
                            Vector3.new(-1, -1, -1),
                            Vector3.new(0, 1, 0),
                            Vector3.new(1, -1, -1),
                            Vector3.new(0, 1, 0),
                            Vector3.new(1, -1, 1),
                            Vector3.new(0, 1, 0),
                            Vector3.new(-1, -1, 1),
                        }, false)

                        tbl13.AddShape("Cone", function(arg, arg2, arg3, arg4)
                            local n37 = (arg - 1) / math.max(arg2 - 1, 1)
                            local n38 = n37 * 3.1415926535897931 * 2 * arg4
                            local n39 = 1 - n37
                            return Vector3.new(math.cos(n38) * n39, -1 + 2 * n37, math.sin(n38) * n39)
                        end, false)

                        tbl13.AddShape("Cylinder", function(arg, arg2, arg3)
                            local n37 = math.min(arg3, math.max(1, math.floor(arg2 / 3)))
                            local v22, v23, v24 = tbl13.GetRow(arg, arg2, n37)
                            local n38

                            if n37 == 1 then
                                n38 = 0
                            else
                                n38 = -1 + 2 * v22 / (n37 - 1)
                            end

                            local n39 = v23 / v24 * 3.1415926535897931 * 2
                            local sin = math.sin
                            return Vector3.new(math.cos(n39), n38, sin(n39))
                        end)

                        tbl13.AddShape("Helix", function(arg, arg2, arg3, arg4)
                            local n37 = (arg - 1) / math.max(arg2 - 1, 1)
                            local n38 = n37 * 3.1415926535897931 * 2 * arg4
                            local n39 = -1 + 2 * n37
                            local sin = math.sin
                            return Vector3.new(math.cos(n38), n39, sin(n38))
                        end)

                        tbl13.AddShape("Double Helix", function(arg, arg2, arg3, arg4)
                            local n37 = math.ceil(arg2 / 2)
                            local flag12 = arg > n37

                            if flag12 then
                                arg -= n37
                            end

                            if flag12 then
                                n37 = arg2 - n37
                            end

                            local n38 = (arg - 1) / math.max(n37 - 1, 1)
                            local n39 = n38 * 3.1415926535897931 * 2 * arg4
                            local n40

                            if flag12 then
                                n40 = 3.1415926535897931
                            else
                                n40 = 0
                            end

                            local n41 = n39 + n40
                            local n42 = -1 + 2 * n38
                            local sin = math.sin
                            return Vector3.new(math.cos(n41), n42, sin(n41))
                        end)

                        tbl13.AddShape("Torus", function(arg, arg2, arg3, arg4)
                            local n37 = (arg - 1) / arg2 * 3.1415926535897931 * 2
                            local n38 = n37 * math.max(1, math.floor(arg4))
                            local n39 = 0.72 + 0.28 * math.cos(n38)
                            return Vector3.new(n39 * math.cos(n37), 0.28 * math.sin(n38), n39 * math.sin(n37))
                        end, true)

                        tbl13.AddShape("Galaxy", function(arg, arg2, arg3, arg4)
                            local n37 = math.min(arg2, math.clamp(arg3, 2, 8))
                            local n38 = (arg - 1) % n37
                            local v22 = math.sqrt((math.floor((arg - 1) / n37) + 0.5) / (math.floor((arg2 - n38 - 1) / n37) + 1))
                            local n39 = v22 * 3.1415926535897931 * 2 * arg4 + n38 / n37 * 3.1415926535897931 * 2
                            return Vector3.new(math.cos(n39) * v22, math.sin(v22 * 3.1415926535897931 * 4 + n38) * 0.12, math.sin(n39) * v22)
                        end)

                        tbl13.AddShape("Grid", function(arg, arg2, arg3)
                            local v22, v23, v24 = tbl13.GetRow(arg, arg2, arg3)
                            local n37

                            if v24 == 1 then
                                n37 = 0
                            else
                                n37 = -1 + 2 * v23 / (v24 - 1)
                            end

                            local n38

                            if arg3 == 1 then
                                n38 = 0
                            else
                                n38 = -1 + 2 * v22 / (arg3 - 1)
                            end

                            return Vector3.new(n37, 0, n38)
                        end)

                        tbl13.AddShape("Wall", function(arg, arg2, arg3)
                            local v22 = tbl13.Shapes.Grid.Generate(arg, arg2, arg3)
                            return Vector3.new(v22.X, v22.Z, 0)
                        end)

                        tbl13.AddShape("Ring Stack", function(arg, arg2, arg3)
                            local n37 = math.min(arg3, math.max(1, math.floor(arg2 / 3)))
                            local v22, v23, v24 = tbl13.GetRow(arg, arg2, n37)
                            local n38

                            if n37 == 1 then
                                n38 = 0
                            else
                                n38 = -1 + 2 * v22 / (n37 - 1)
                            end

                            local n39 = v23 / v24 * 3.1415926535897931 * 2
                            local n40 = 1 - math.abs(n38) * 0.18
                            return Vector3.new(math.cos(n39) * n40, n38, math.sin(n39) * n40)
                        end)

                        do
                            local tbl17 = { ShapePhase = 0, MovePhase = 0, BobPhase = 0, Valid = {}, Roots = {} }

                            tbl12.UpdateToysAura = function(arg)
                                local v22, v23, v24 = tbl12.Char()
                                local flag12 = not toysAuraSettings.Enabled or #toysAuraSettings.Models == 0
                                local flag13

                                if flag12 then
                                    flag13 = flag12
                                else
                                    flag13 = not (v23 and v24 and v24.Health > 0)
                                end

                                if flag13 then
                                    tbl13.ClearMovers()
                                    tbl17.MovePhase = 0
                                    return
                                end

                                local valid = tbl17.Valid
                                local roots = tbl17.Roots
                                table.clear(valid)
                                table.clear(roots)
                                tbl13.UpdateCharacterRoots()
                                local n37 = 1

                                while n37 <= #toysAuraSettings.Models do
                                    local v25 = toysAuraSettings.Models[n37]
                                    local parent2 = v25.Parent and tbl13.GetRoot(v25)

                                    if tbl7.ObjectStates[v25] then
                                        tbl13.ClearMovers(v25)
                                        n37 += 1
                                        continue
                                    end

                                    local flag14 = parent2 and tbl12.IsPartOwner(parent2)

                                    if parent2 and not flag14 and tbl12.SNO(parent2, 0.18) then
                                        tbl13.UpdateCharacterRoots()
                                        flag14 = tbl13.GetRoot(v25) == parent2
                                    end

                                    local v26 = flag11
                                    local flag15

                                    if flag11 then
                                        flag15 = v26
                                    else
                                        flag15 = not toysAuraSettings.Enabled
                                    end

                                    if flag15 then
                                        tbl13.ClearMovers()
                                        return
                                    end

                                    if toysAuraSettings.Models[n37] == v25 then
                                        if tbl7.ObjectStates[v25] then
                                            tbl13.ClearMovers(v25)
                                            n37 += 1
                                        elseif flag14 then
                                            valid[#valid + 1] = v25
                                            roots[#roots + 1] = parent2
                                            n37 += 1
                                        else
                                            tbl13.RemoveModel(v25, false, n37)
                                        end
                                    end
                                end

                                local n38 = #valid
                                if n38 == 0 then
                                    return
                                end

                                if toysAuraSettings.AutoRotate then
                                    tbl17.ShapePhase = tbl17.ShapePhase + (toysAuraSettings.RotationSpeed or 0) * arg
                                    tbl17.ShapePhase = tbl17.ShapePhase % 6.2831853071795862
                                end

                                if toysAuraSettings.AutoMove then
                                    tbl17.MovePhase = tbl17.MovePhase + (toysAuraSettings.MoveSpeed or 1) * arg
                                    tbl17.MovePhase = tbl17.MovePhase % n38
                                else
                                    tbl17.MovePhase = 0
                                end

                                if toysAuraSettings.Bob then
                                    tbl17.BobPhase = (tbl17.BobPhase + (toysAuraSettings.BobSpeed or 0) * arg) % 6.2831853071795862
                                else
                                    tbl17.BobPhase = 0
                                end

                                local v25 = tbl13.GetCenter(v23)

                                if toysAuraSettings.Bob then
                                    v25 *= CFrame.new(0, math.sin(tbl17.BobPhase) * (toysAuraSettings.BobHeight or 0), 0)
                                end

                                local v26 = tbl13.GetShape(n38)
                                local n39 = #v26
                                if n39 == 0 then
                                    return
                                end
                                local cframe = CFrame.identity

                                if toysAuraSettings.AutoRotate then
                                    cframe = CFrame.Angles(0, tbl17.ShapePhase, 0)
                                end

                                for i = 1, n38 do
                                    local n40

                                    if toysAuraSettings.AutoMove and n39 > 1 then
                                        local n41 = i + tbl17.MovePhase
                                        local n42 = math.floor(n41)
                                        n40 = v26[(n42 - 1) % n39 + 1]:Lerp(v26[(n42 + 1 - 1) % n39 + 1], n41 - n42)
                                    else
                                        n40 = v26[(i - 1) % n39 + 1]
                                    end

                                    if toysAuraSettings.AutoRotate then
                                        n40 = cframe * n40
                                    end

                                    local faceCenter = toysAuraSettings.FaceCenter
                                    local position = v25.Position
                                    tbl13.UpdatePhysics(valid[i], roots[i], v25 * CFrame.new(tbl13.GetOffset(n40)), faceCenter, position)
                                end
                            end

                            tbl12.StepToysAura = function(arg)
                                if tbl17.Updating then
                                    return
                                end
                                tbl17.Updating = true
                                local ok, result = pcall(tbl12.UpdateToysAura, arg)
                                tbl17.Updating = false

                                if not ok then
                                end
                            end

                            tbl12.SetToysAuraConnection = function(arg)
                                tbl12.SetRuntimeConnection("ToysAura", RunService.Heartbeat, arg, tbl12.StepToysAura)
                                if arg then
                                    return
                                end

                                if not tbl12.IsToyAuraEffectsEnabled() then
                                    tbl13.ClearCharacterRoots()
                                end

                                tbl13.ClearMovers()
                                tbl17.MovePhase = 0
                            end
                        end
                    end
                end
            end

            do
                tbl12.CaptureACPose = function(arg)
                    local tbl16 = { BodyOffset = tbl9.AutoClickerOffset, Rotation = {}, LimbOffsets = {} }

                    for k, v22 in tbl7.ACRotation, nil, nil do
                        tbl16.Rotation[k] = v22
                    end

                    for k, v22 in tbl7.ACOffset, nil, nil do
                        tbl16.LimbOffsets[k] = v22
                    end

                    if arg then
                        tbl7.AutoClickerTargetPoses[arg.UserId] = tbl16
                    end

                    return tbl16
                end

                tbl12.GetACPose = function(arg)
                    if not tbl8.IndependentACPoses or arg == tbl9.SelectedACPoseTarget then
                        return tbl9.AutoClickerOffset, tbl7.ACRotation, tbl7.ACOffset
                    end
                    local v22 = tbl7.AutoClickerTargetPoses[arg.UserId] or tbl12.CaptureACPose(arg)
                    return v22.BodyOffset, v22.Rotation, v22.LimbOffsets
                end

                tbl12.LoadACEditorPose = function(arg)
                    if not arg then
                        return
                    end

                    if not options.ACCSecXO or not options.ACRSecXOTorso then
                        return
                    end
                    local bodyOffset = arg.BodyOffset

                    if not bodyOffset and arg.BodyPos then
                        bodyOffset = CFrame.new(tonumber(arg.BodyPos[1]) or 0, tonumber(arg.BodyPos[2]) or 0, tonumber(arg.BodyPos[3]) or -5)
                    end

                    if bodyOffset then
                        local accSecXO = options.ACCSecXO
                        local setValue = accSecXO.SetValue
                        local v22 = table.pack(tonumber(string.format("%.1f", bodyOffset.X)))
                        setValue(accSecXO, table.unpack(v22, 1, v22.n))
                        local accSecYO = options.ACCSecYO
                        local setValue2 = accSecYO.SetValue
                        local v23 = table.pack(tonumber(string.format("%.1f", bodyOffset.Y)))
                        setValue2(accSecYO, table.unpack(v23, 1, v23.n))
                        local accSecZO = options.ACCSecZO
                        local setValue3 = accSecZO.SetValue
                        local v24 = table.pack(tonumber(string.format("%.1f", bodyOffset.Z)))
                        setValue3(accSecZO, table.unpack(v24, 1, v24.n))
                    end

                    local rotation = arg.Rotation or arg

                    for k in tbl7.ACRotation, nil, nil do
                        local v22 = rotation[k]

                        if v22 then
                            local x

                            if typeof(v22) == "Vector3" then
                                x = v22.X
                            else
                                x = v22[1]
                            end

                            local y

                            if typeof(v22) == "Vector3" then
                                y = v22.Y
                            else
                                y = v22[2]
                            end

                            local z

                            if typeof(v22) == "Vector3" then
                                z = v22.Z
                            else
                                z = v22[3]
                            end

                            local v23 = options["ACRSecXO" .. k]
                            local setValue = v23.SetValue
                            local v24 = table.pack(tonumber(string.format("%.1f", tonumber(x) or 0)))
                            setValue(v23, table.unpack(v24, 1, v24.n))
                            local v25 = options["ACRSecYO" .. k]
                            local setValue2 = v25.SetValue
                            local v26 = table.pack(tonumber(string.format("%.1f", tonumber(y) or 0)))
                            setValue2(v25, table.unpack(v26, 1, v26.n))
                            local v27 = options["ACRSecZO" .. k]
                            local setValue3 = v27.SetValue
                            local v28 = table.pack(tonumber(string.format("%.1f", tonumber(z) or 0)))
                            setValue3(v27, table.unpack(v28, 1, v28.n))
                        end
                    end

                    if arg.LimbOffsets then
                        for k in tbl7.ACOffset, nil, nil do
                            local v22 = arg.LimbOffsets[k]

                            if v22 then
                                local x

                                if typeof(v22) == "Vector3" then
                                    x = v22.X
                                else
                                    x = v22[1]
                                end

                                local y

                                if typeof(v22) == "Vector3" then
                                    y = v22.Y
                                else
                                    y = v22[2]
                                end

                                local z

                                if typeof(v22) == "Vector3" then
                                    z = v22.Z
                                else
                                    z = v22[3]
                                end

                                local v23 = options["ACOSecXO" .. k]
                                local setValue = v23.SetValue
                                local v24 = table.pack(tonumber(string.format("%.1f", tonumber(x) or 0)))
                                setValue(v23, table.unpack(v24, 1, v24.n))
                                local v25 = options["ACOSecYO" .. k]
                                local setValue2 = v25.SetValue
                                local v26 = table.pack(tonumber(string.format("%.1f", tonumber(y) or 0)))
                                setValue2(v25, table.unpack(v26, 1, v26.n))
                                local v27 = options["ACOSecZO" .. k]
                                local setValue3 = v27.SetValue
                                local v28 = table.pack(tonumber(string.format("%.1f", tonumber(z) or 0)))
                                setValue3(v27, table.unpack(v28, 1, v28.n))
                            end
                        end
                    else
                        for k in tbl7.ACOffset, nil, nil do
                            options["ACOSecXO" .. k]:SetValue(options["ACOSecXO" .. k].Default)
                            options["ACOSecYO" .. k]:SetValue(options["ACOSecYO" .. k].Default)
                            options["ACOSecZO" .. k]:SetValue(options["ACOSecZO" .. k].Default)
                        end
                    end

                    return true
                end

                tbl12.BringPlayer = function(arg)
                    local v22, v23, v24 = tbl12.Char(arg)
                    local v25, v26, v27 = tbl12.Char()
                    local flag12 = arg == localPlayer or tbl12.IsProtectedPlayer(arg)

                    if not flag12 then
                        flag12 = not (v23 and v24 and v24.Health > 0 and v26 and v27 and v27.Health > 0)
                    end

                    if flag12 then
                        return
                    end

                    if not tbl12.IsNetworkOwner(v23) and not tbl12.SNO(v23) then
                        return
                    end
                    local n36 = v26.CFrame * CFrame.new(0, 0, -5)
                    local BasePart = v22:QueryDescendants("BasePart")
                    local tbl16 = {}

                    for i = 1, 3 do
                        local flag13 = flag11

                        if not flag11 then
                            flag13 = not (v23.Parent and v22.Parent)
                        end

                        if not (flag13 or v24.Health <= 0) then
                            tbl12.PivotTo(v22, n36 * v23.CFrame:Inverse() * v22:GetPivot(), BasePart, tbl16)

                            for _, v28 in BasePart, nil, nil do
                                tbl12.ResetVelocity(v28)
                            end

                            RunService.Heartbeat:Wait()
                            continue
                        end

                        break
                    end

                    for _, v28 in BasePart, nil, nil do
                        if v28.Parent then
                            tbl12.ResetVelocity(v28)
                        end
                    end

                    if v23.Parent then
                        tbl12.RNO(v23)
                    end

                    return v23.Parent ~= nil and v24.Health > 0
                end

                do
                    local tbl16 = {}

                    tbl12.Kill = function(arg)
                        local v22, v23, v24 = tbl12.Char(arg)

                        if v24 and v24.Health ~= 0 and v23 and tbl12.GetMagnitude(workspace.SpawnLocation, v23) < 15000 and not tbl16[v22] then
                            v24.BreakJointsOnDeath = false
                            v24:ChangeState(Enum.HumanoidStateType.Dead)
                            tbl12.DestroyObject(v22, v23)
                            tbl16[v22] = true

                            task.delay(1, function()
                                tbl16[v22] = nil
                            end)
                        end
                    end
                end
            end

            tbl12.Void = function(arg)
                local v22, v23, v24 = tbl12.Char(arg)

                if v24 and v24.Health ~= 0 and v23 and tbl12.GetMagnitude(workspace.SpawnLocation, v23) < 15000 and tbl12.SNO(v23) then
                    local cframe = CFrame.new(0, 9e9, 0)
                    tbl12.PivotTo(v22, cframe * v23.CFrame:Inverse() * v22:GetPivot())
                    tbl12.Teleport(v23, cframe)
                    v23.Velocity = Vector3.new(0, 9e9, 0)
                    task.delay(0.35, tbl12.RNO, v23)
                end
            end

            tbl12.EatAntiInput = function(arg)
                local v22 = tbl12.Char(arg)

                if v22 and v22:FindFirstChild("Left Arm") then
                    local leftArm = v22:FindFirstChild("Left Arm")
                    local v23, v24, v25 = tbl12.Char()

                    if leftArm and v25 and v25.Health ~= 0 then
                        for _, v26 in pairs(leftArm:GetConnectedParts()) do
                            if v26.Name == "HoldPart" and not v26:IsDescendantOf(v17) then
                                tbl12.BreakHoldable(v26.Parent, 1, true)
                            end
                        end
                    end
                end
            end

            do
                local obj = setmetatable({}, { __mode = "k" })
                local obj2 = setmetatable({}, { __mode = "k" })

                tbl12.ResetGucciSeat = function(arg)
                    obj[arg] = nil
                end

                tbl12.RemoveGucci = function(arg)
                    local v22, v23, v24 = tbl12.Char()
                    local v25, v26, v27 = tbl12.Char(arg)
                    local v28, v29 = tbl12.GetInventory(arg)
                    local gucciAntiGrab = tbl8.GucciAntiGrab

                    if not gucciAntiGrab then
                        gucciAntiGrab = not (v24 and v24.Health > 0 and v23 and v28)
                    end

                    if gucciAntiGrab then
                        return false
                    end

                    local function fn21(arg2)
                        if not (arg2 and arg2.Parent) or obj2[arg2] then
                            return
                        end

                        if obj[arg2] then
                            return
                        end

                        if (arg2:IsA("VehicleSeat") or arg2:IsA("Seat")) and not arg2.Occupant then
                            obj2[arg2] = true

                            if tbl8.RagdollInRG and v26 then
                                tbl12.SNO(v26, 1.5)
                            end

                            if v24.Sit then
                                v24.Sit = false
                                task.wait(0.1)
                            end

                            local now3 = tick()
                            local flag12 = false
                            local flag13 = false

                            tbl12.SetRuntimeConnection(arg2, v22.ChildAdded, true, function(arg3)
                                if arg3:IsA("LocalScript") and arg3.Name:lower():find("control") then
                                    arg3.Enabled = false
                                    arg3:Destroy()
                                    flag13 = true
                                end
                            end)

                            local connection = arg2.ChildAdded:Connect(function(child)
                                if child.Name == "SeatWeld" then
                                    child.Enabled = false
                                    child:Destroy()
                                    flag12 = true
                                end
                            end)

                            while true do
                                arg2:Sit(v24)
                                fn20()
                                if not (flag12 or tick() - now3 > 0.5 or not arg2.Parent or v24.Health <= 0 or flag11) then
                                    continue
                                end
                                break
                            end

                            v24.Sit = false

                            if flag12 then
                                local now4 = tick()

                                while not flag13 and not flag11 and v22.Parent and v24.Health > 0 and tick() - now4 < 0.5 do
                                    task.wait()
                                end
                            end

                            tbl12.SetRuntimeConnection(arg2, nil, false)
                            obj2[arg2] = nil

                            if not flag12 then
                                v24.Sit = true
                                task.wait(0.05)
                                v24.Sit = false
                                return connection:Disconnect()
                            end

                            obj[arg2] = true
                            connection:Disconnect()

                            connection = arg2.ChildAdded:Connect(function(child)
                                local v30
                                v30, v30 = tbl12.Char()

                                if child.Name == "SeatWeld" and child.Part1 ~= v30 then
                                    obj[arg2] = nil
                                    connection:Disconnect()
                                end
                            end)
                        end
                    end

                    local seatPart = v27 and v27.SeatPart
                    if seatPart and not v27.Sit then
                        obj[seatPart] = nil
                        return fn21(seatPart)
                    end

                    for _, v30 in v28:GetChildren() do
                        if v30:IsA("Model") then
                            local vehicleSeat = v30:FindFirstChildWhichIsA("VehicleSeat") or v30:FindFirstChildWhichIsA("Seat")

                            if vehicleSeat then
                                fn21(vehicleSeat)
                            end
                        end
                    end

                    if v29 then
                        for _, v30 in v29:GetChildren() do
                            if v30:IsA("Model") then
                                local vehicleSeat = v30:FindFirstChildWhichIsA("VehicleSeat") or v30:FindFirstChildWhichIsA("Seat")

                                if vehicleSeat then
                                    fn21(vehicleSeat)
                                end
                            end
                        end
                    end
                end
            end
        end

        tbl12.DeleteSeatables = function(arg)
            local v22, v23, v24 = tbl12.Char()
            local v25 = tbl12.GetInventory(arg)
            if not (v24 and v24.Health > 0 and v23 and v25) then
                return false
            end

            local function fn21(arg2)
                if arg2:IsA("Model") then
                    local primaryPart = arg2.PrimaryPart or tbl12.FindNicePart(arg2)
                    if not primaryPart or not primaryPart:IsA("BasePart") or primaryPart.Velocity.Magnitude > 100 then
                        return
                    end
                    local vehicleSeat = arg2:FindFirstChild("VehicleSeat")
                    if not vehicleSeat or vehicleSeat.Occupant then
                        return
                    end
                    tbl12.DestroyObject(arg2)
                end
            end

            for _, v26 in v25:GetChildren() do
                fn21(v26)
            end
        end

        tbl12.StopControlCharacter = function(arg)
            local controlCharacter = arg or tbl7.States.ControlCharacter
            if not controlCharacter then
                tbl8.ControllingSomeone = false
                return
            end

            if controlCharacter.Cleaned then
                return
            end
            controlCharacter.Active = false
            controlCharacter.Cleaned = true

            if controlCharacter.JumpConnection then
                controlCharacter.JumpConnection:Disconnect()
            end

            for k, v22 in controlCharacter.Parts, nil, nil do
                if k.Parent then
                    k.CanCollide = v22.CanCollide
                    k.CanQuery = v22.CanQuery
                end
            end

            if controlCharacter.Humanoid.Parent then
                controlCharacter.Humanoid:Move(Vector3.zero, false)
                controlCharacter.Humanoid.Jump = false
                controlCharacter.Humanoid.AutoRotate = controlCharacter.AutoRotate
            end

            if controlCharacter.Root.Parent then
                tbl12.RNO(controlCharacter.Root)
            end

            local v22, v23, v24 = tbl12.Char()

            if v24 then
                currentCamera.CameraSubject = v24
            elseif controlCharacter.CameraSubject and controlCharacter.CameraSubject.Parent then
                currentCamera.CameraSubject = controlCharacter.CameraSubject
            end

            if controlCharacter.LocalRoot.Parent and controlCharacter.LocalHumanoid.Parent and controlCharacter.LocalHumanoid.Health > 0 then
                tbl12.Teleport(controlCharacter.LocalRoot, controlCharacter.ReturnCFrame)
            end

            if tbl7.States.ControlCharacter == controlCharacter then
                tbl7.States.ControlCharacter = nil
                tbl8.ControllingSomeone = false
            end
        end

        tbl12.ControlCharacter = function(arg)
            if tbl7.States.ControlCharacter then
                tbl12.StopControlCharacter()
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v22 and v23 and v24 and v24.Health > 0) then
                return
            end

            if arg and not arg:FindFirstChildWhichIsA("Humanoid") then
                arg = arg:FindFirstAncestorOfClass("Model")
            end

            if not arg or arg == v22 then
                return
            end
            local humanoidRootPart = arg and arg:FindFirstChild("HumanoidRootPart")
            local humanoid = arg and arg:FindFirstChildWhichIsA("Humanoid")
            if not (humanoidRootPart and humanoid and humanoid.Health > 0) then
                return
            end

            local controlCharacter = {
                Active = true,
                Cleaned = false,
                Character = arg,
                Root = humanoidRootPart,
                Humanoid = humanoid,
                LocalRoot = v23,
                LocalHumanoid = v24,
                ReturnCFrame = v23.CFrame,
                CameraSubject = currentCamera.CameraSubject,
                AutoRotate = humanoid.AutoRotate,
                Parts = {},
            }

            tbl7.States.ControlCharacter = controlCharacter
            tbl8.ControllingSomeone = true
            if not tbl12.SNO(humanoidRootPart) or not controlCharacter.Active or tbl7.States.ControlCharacter ~= controlCharacter then
                tbl12.StopControlCharacter(controlCharacter)
                return
            end

            local function fn21(arg2, arg3)
                for _, v25 in arg2:QueryDescendants("BasePart") do
                    controlCharacter.Parts[v25] = { CanCollide = v25.CanCollide, CanQuery = v25.CanQuery }
                    v25.CanCollide = false

                    if arg3 then
                        v25.CanQuery = false
                    end
                end
            end

            fn21(v22, false)
            fn21(arg, true)
            humanoid.AutoRotate = false
            currentCamera.CameraSubject = humanoid

            controlCharacter.JumpConnection = UserInputService.JumpRequest:Connect(function()
                if controlCharacter.Active and humanoid.Parent then
                    humanoid.Jump = true
                end
            end)

            local ok, result = pcall(function()
                while true do
                    if controlCharacter.Active and not flag11 and tbl7.States.ControlCharacter == controlCharacter and arg.Parent and humanoidRootPart.Parent and humanoid.Health > 0 and v22.Parent and v23.Parent and v24.Health > 0 then
                        if not (not tbl12.IsPartOwner(humanoidRootPart) and not tbl12.SNO(humanoidRootPart, 0.2)) then
                            currentCamera.CameraSubject = humanoid
                            humanoid.Sit = false
                            local lookVector = currentCamera.CFrame.LookVector
                            local vector = Vector3.new(lookVector.X, 0, lookVector.Z)

                            if vector.Magnitude > 0.001 then
                                humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position + vector.Unit)
                            end

                            v23.CFrame = humanoidRootPart.CFrame * CFrame.new(0, -10, 0)
                            local moveDirection = v24.MoveDirection
                            local v25 = humanoid
                            local move = v25.Move

                            if moveDirection.Magnitude > 1 then
                                moveDirection = moveDirection.Unit
                            end

                            move(v25, moveDirection, false)
                            RunService.Heartbeat:Wait()
                            continue
                        end
                    end

                    break
                end
            end)

            tbl12.StopControlCharacter(controlCharacter)

            if not ok then
            end
        end

        do
            local v22 = nil
            local bodyPosition = nil
            local bodyGyro = nil

            local function fn21()
                if bodyPosition then
                    bodyPosition:Destroy()
                    bodyPosition = nil
                end

                if bodyGyro then
                    bodyGyro:Destroy()
                    bodyGyro = nil
                end

                v22 = nil
            end

            tbl14 = {
                GetBlobmanComponents = function()
                    if not parent or not parent.Parent then
                        return
                    end
                    local blobmanSeatAndOwnerScript = parent:FindFirstChild("BlobmanSeatAndOwnerScript")
                    local rightDetector = parent:FindFirstChild("RightDetector")
                    local leftDetector = parent:FindFirstChild("LeftDetector")

                    return {
                        Blobman = parent,
                        BSAOS = blobmanSeatAndOwnerScript,
                        CreatureGrab = blobmanSeatAndOwnerScript and blobmanSeatAndOwnerScript:FindFirstChild("CreatureGrab"),
                        CreatureDrop = blobmanSeatAndOwnerScript and blobmanSeatAndOwnerScript:FindFirstChild("CreatureDrop"),
                        CreatureRelease = blobmanSeatAndOwnerScript and blobmanSeatAndOwnerScript:FindFirstChild("CreatureRelease"),
                        RightDetector = rightDetector,
                        RightWeld = rightDetector and rightDetector:FindFirstChild("RightWeld"),
                        RightOri = rightDetector and rightDetector:FindFirstChild("RightAlignOrientation"),
                        LeftDetector = leftDetector,
                        LeftWeld = leftDetector and leftDetector:FindFirstChild("LeftWeld"),
                        LeftOri = leftDetector and leftDetector:FindFirstChild("LeftAlignOrientation"),
                    }
                end,
                UpdateFreeze = function()
                    local humanoidRootPart = parent and parent:FindFirstChild("HumanoidRootPart")

                    if humanoidRootPart ~= v22 then
                        fn21()
                        if not humanoidRootPart then
                            return
                        end
                        v22 = humanoidRootPart
                        bodyPosition = Instance.new("BodyPosition", humanoidRootPart)
                        local v23 = bodyPosition
                        local v24 = bodyPosition
                        local v25 = bodyPosition
                        local position = humanoidRootPart.Position
                        bodyPosition.Name = "FreezeBP"
                        v23.Position = position
                        v24.MaxForce = Vector3.one * math.huge
                        v25.D = 500
                        bodyGyro = Instance.new("BodyGyro", humanoidRootPart)
                        local v26 = bodyGyro
                        local v27 = bodyGyro
                        local v28 = bodyGyro
                        local cFrame2 = humanoidRootPart.CFrame
                        bodyGyro.Name = "FreezeBG"
                        v26.CFrame = cFrame2
                        v27.MaxTorque = Vector3.one * math.huge
                        v28.D = 500
                    end

                    tbl12.ResetVelocity(humanoidRootPart)
                end,
                SetFrozen = function(freezeBlobman)
                    tbl8.FreezeBlobman = freezeBlobman
                    tbl12.SetRuntimeConnection("FreezeBlobman", RunService.Heartbeat, freezeBlobman, tbl14.UpdateFreeze)

                    if not freezeBlobman then
                        fn21()
                    end
                end,
            }
        end

        tbl14.Sit = function()
            local v22, v23, v24 = tbl12.Char()
            local flag12 = v24 and v24.Health > 0 and v23

            if flag12 then
                flag12 = not (parent or v24.Sit and v24.SeatPart or tbl8.GucciAntiGrab)
            end

            if not flag12 then
                return
            end
            local creatureBlobman = v17:FindFirstChild("CreatureBlobman")
            local vehicleSeat = creatureBlobman and creatureBlobman:FindFirstChild("VehicleSeat")
            local flag13 = vehicleSeat and (vehicleSeat.Occupant == nil or vehicleSeat.Occupant == v24)

            if vehicleSeat and not flag13 then
                tbl12.DestroyToy(creatureBlobman)
            end

            if not (flag13 and creatureBlobman) then
                creatureBlobman = tbl12.SpawnToy("CreatureBlobman")
            end

            if not (flag13 and vehicleSeat) then
                vehicleSeat = creatureBlobman and creatureBlobman:WaitForChild("VehicleSeat", 0.5)
            end

            if not vehicleSeat then
                tbl12.DestroyToy(creatureBlobman)
                return
            end
            local cFrame2 = v23.CFrame
            local now3 = tick()

            while true do
                vehicleSeat:Sit(v24)
                task.wait()
                if not (parent or tick() - now3 > 1) then
                    continue
                end
                break
            end

            if parent then
                tbl12.Teleport(v23, cFrame2)
            end
        end

        tbl14.Grab = function(arg, arg2)
            if not parent then
                return
            end
            local v22 = tbl14.GetBlobmanComponents()
            if not (v22 and v22.CreatureGrab and v22.RightWeld and v22.RightDetector) then
                return
            end
            local v23, v24, v25 = tbl12.Char()
            if not (v24 and v25 and v25.Health > 0) or not parent then
                return
            end
            local v26, v27, v28 = tbl12.Char(arg)
            local rootAttachment = v27 and v27:FindFirstChild("RootAttachment")
            if not (rootAttachment and v28 and v28.Health > 0) or not parent then
                return
            end
            local rightWeld = v22.RightWeld
            local rightOri = v22.RightOri
            local timeout = arg2 or 0.7

            local function isHeld()
                return rightWeld.Attachment0 == rootAttachment
            end

            local function canContinue()
                return parent and parent.Parent and v27.Parent and rootAttachment.Parent and v25.Health > 0 and v28.Health > 0
            end

            local function secure()
                rightWeld.Enabled = true

                if rightOri then
                    rightOri.Enabled = true

                    if rightOri.Attachment0 ~= rootAttachment then
                        rightOri.Attachment0 = rootAttachment
                    end
                end
            end

            rightWeld.Enabled = true

            if rightOri then
                rightOri.Enabled = true
            end

            if isHeld() then
                secure()
                return true
            end

            if rightWeld.Attachment0 ~= nil and v22.CreatureDrop then
                v22.CreatureDrop:FireServer(rightWeld)
                task.wait()
            end

            local now3 = tick()

            if tbl12.GetMagnitude(v24, v27) > 40 then
                local cFrame2 = v24.CFrame
                local oldCameraType = currentCamera.CameraType
                currentCamera.CameraType = Enum.CameraType.Scriptable

                pcall(function()
                    while canContinue() and not isHeld() and tick() - now3 < timeout do
                        tbl12.Teleport(v24, tbl12.PredictCFrame(v27) - Vector3.new(0, 15, 0))
                        task.wait()
                        if not canContinue() then
                            break
                        end
                        v22.CreatureGrab:FireServer(nil, v27, rightWeld)
                    end

                    if isHeld() then
                        secure()
                        task.wait(0.1)
                        secure()
                    end
                end)

                tbl12.Teleport(v24, cFrame2, CFrame.new(0, 5, 0))
                currentCamera.CameraType = oldCameraType == Enum.CameraType.Scriptable and Enum.CameraType.Custom or oldCameraType
            else
                while canContinue() and not isHeld() and tick() - now3 < timeout do
                    v22.CreatureGrab:FireServer(nil, v27, rightWeld)
                    task.wait(0.05)
                end

                if isHeld() then
                    secure()
                end
            end

            if isHeld() then
                secure()
                return true
            end
        end

        tbl14.Release = function(arg, arg2)
            if not parent then
                return
            end

            tbl14.StopHold()
            local v22 = tbl14.GetBlobmanComponents()
            if not (v22 and v22.CreatureGrab and v22.CreatureRelease and v22.RightWeld and v22.RightDetector) then
                return
            end
            local v23, v24, v25 = tbl12.Char()
            if not (v24 and v25 and v25.Health > 0) or not parent then
                return
            end
            local v26, v27, v28 = tbl12.Char(arg)
            if not (v27 and v28 and v28.Health > 0) or not parent then
                return
            end

            if tbl12.IsNetworkOwner(v27) then
                return true
            end
            local now3 = tick()
            local flag12 = tbl12.GetMagnitude(v24, v27) >= 40
            if flag12 and tbl7.States.Owning then
                return
            end
            v22.RightWeld.Enabled = false
            local cframe = CFrame.new()
            local cframe2 = CFrame.new()
            local connection = nil
            tbl7.States.Owning = true

            local function fn21()
                cframe = v24.CFrame
                cframe2 = v24.CFrame

                RunService:BindToRenderStep("ClientVision", Enum.RenderPriority.Camera.Value - 1, function()
                    v24.CFrame = cframe
                end)

                connection = RunService.Heartbeat:Connect(function()
                    cframe = v24.CFrame
                    v24.CFrame = cframe2
                end)
            end

            local function fn22()
                RunService:UnbindFromRenderStep("ClientVision")

                if connection then
                    connection:Disconnect()
                    connection = nil
                end

                if v24 then
                    v24.CFrame = cframe
                end
            end

            if tbl12.GetMagnitude(workspace.SpawnLocation, v27) < 15000 then
                pcall(function()
                    if flag12 then
                        fn21()
                    end

                    while true do
                        local flag13 = parent and v27 and v27.Parent and v25.Health > 0 and v28.Health > 0 and not tbl12.IsNetworkOwner(v27)

                        if flag13 then
                            flag13 = tick() - now3 < (arg2 or 0.7)
                        end

                        if flag13 then
                            local v29 = tbl12.PredictCFrame(v27)
                            v22.RightWeld.Enabled = false

                            if flag12 then
                                cframe2 = v29 - Vector3.new(0, 15, 0)
                            end

                            task.wait(0.011111111111111112)
                            v22.CreatureGrab:FireServer(nil, v27, v22.RightWeld)
                            task.wait(0.011111111111111112)
                            v22.CreatureRelease:FireServer(v22.RightWeld)
                            continue
                        end

                        break
                    end
                end)

                if flag12 then
                    pcall(fn22)
                end
            end

            task.delay(0.1, function()
                v22.RightWeld.Attachment0 = nil
                v22.RightWeld.Enabled = true
            end)

            tbl7.States.Owning = false
            task.wait()
            if v27 and tbl12.IsNetworkOwner(v27) then
                return true
            end
        end

        tbl14.KickServerCooldowns = setmetatable({}, { __mode = "k" })

        tbl14.KickTargets = function(arg, arg2)
            local v22 = tbl14.GetBlobmanComponents()
            local v23, v24, v25 = tbl12.Char()
            if not (v22 and v22.CreatureGrab and v22.CreatureDrop and v22.RightWeld and v22.RightDetector and v24 and v25 and v25.Health > 0) then
                return
            end
            local candidates = {}

            for _, v26 in ipairs(arg) do
                local v27, v28, v29 = tbl12.Char(v26)
                local flag12 = v26 ~= localPlayer and v27 and v28 and v29 and v29.Health > 0 and not v29.SeatPart and not (v28.AssemblyRootPart or v28).Massless and not tbl12.IsProtectedPlayer(v26, arg2)

                if flag12 and arg2 then
                    local cooldown = tbl14.KickServerCooldowns[v26]
                    flag12 = not (cooldown and cooldown.Character == v27 and os.clock() - cooldown.Time < 7)
                end

                if flag12 then
                    candidates[#candidates + 1] = v26
                end
            end

            if #candidates == 0 then
                return false
            end
            local tbl16 = {}
            local tbl17 = {}
            local welded = false

            local function fn21()
                if welded and v22.RightWeld.Parent then
                    local rightWeld = v22.RightWeld
                    v22.RightWeld.Attachment0 = nil
                    rightWeld.Enabled = true
                end

                for _, v26 in ipairs(tbl17) do
                    if v26.Parent then
                        v26:Destroy()
                    end
                end
            end

            local ok, result = pcall(function()
                v22.CreatureDrop:FireServer(v22.RightWeld)

                for _, v26 in ipairs(candidates) do
                    local v27, v28, v29 = tbl12.Char(v26)

                    if v27 and v28 and v29 and v29.Health > 0 and not v29.SeatPart then
                        if tbl14.Release(v26) then
                            tbl16[#tbl16 + 1] = { Character = v27, Root = v28 }

                            if arg2 then
                                tbl14.KickServerCooldowns[v26] = { Character = v27, Time = os.clock() }
                            end
                        elseif arg2 then
                            tbl14.KickServerCooldowns[v26] = { Character = v27, Time = os.clock() - 5 }
                        end
                    end
                end

                if #tbl16 == 0 then
                    return false
                end
                welded = true
                v22.RightWeld.Enabled = false

                for i, v26 in ipairs(tbl16) do
                    local cFrame2 = v24.CFrame * CFrame.Angles(0, i / #tbl16 * 3.1415926535897931 * 2, 0) * CFrame.new(0, 5, -20)
                    v26.CFrame = cFrame2
                    tbl12.Teleport(v26.Root, cFrame2)
                    local v27, v28 = tbl12.CreateAlign(v26.Root, true)
                    local position = cFrame2.Position
                    local cFrame3 = cFrame2 - cFrame2.Position
                    v27.Position = position
                    v28.CFrame = cFrame3
                    local n36 = #tbl17 + 1
                    local n37 = #tbl17 + 2
                    tbl17[n36] = v27
                    tbl17[n37] = v28
                end

                task.wait(0.35)

                for _, v26 in ipairs(tbl16) do
                    if v26.Root.Parent then
                        tbl12.Grab(v26.Root)
                        tbl12.RNO(v26.Root)
                        v22.CreatureGrab:FireServer(nil, v26.Root, v22.RightWeld)

                        if tbl8.DeleteShurInBlobK then
                            task.spawn(tbl12.RemoveSticky, v26.Character)
                        end

                        task.wait()
                    end
                end

                v22.CreatureGrab:FireServer(nil, v24, v22.RightWeld)

                local n36 = os.clock() + 2

                repeat
                    for _, v26 in ipairs(tbl16) do
                        if v26.Root.Parent then
                            v26.Root.CFrame = v26.CFrame
                            tbl12.ResetVelocity(v26.Root)
                        end
                    end

                    RunService.Heartbeat:Wait()
                until n36 <= os.clock()

                return true
            end)

            fn21()

            if ok then
                return result
            end

            return false
        end

        tbl14.Kick = function(arg)
            return tbl14.KickTargets({ arg })
        end

        tbl14.KickServer = function()
            return tbl14.KickTargets(tbl12.GetTargets(true, tbl7.SelectedPlayersBlob), true)
        end

        tbl12.KickServer = function(arg)
            local kickServerState = tbl7.KickServerState
            local tbl16 = {}
            if kickServerState.Running then
                return false
            end
            local now3 = os.clock()

            for _, v22 in ipairs(tbl12.GetTargets(true, tbl7.SelectedPlayers)) do
                local v23, v24, v25 = tbl12.Char(v22)
                local flag12 = v24 and v25 and v25.Health > 0

                if flag12 then
                    flag12 = not arg

                    if not flag12 then
                        local cooldown = tbl7.KickServerCooldowns[v22]
                        flag12 = not cooldown or cooldown.Character ~= v23 or now3 - cooldown.Time >= 15
                    end
                end

                if flag12 then
                    tbl16[#tbl16 + 1] = v22
                end
            end

            if #tbl16 == 0 then
                return false
            end
            kickServerState.Running = true
            local tbl17 = {}
            local tbl18 = {}
            local connection = nil

            local ok, result = pcall(function()
                options.LineLagSSlider:SetValue(11)

                if not toggles.LineLagToggle.Value then
                    toggles.LineLagToggle:SetValue(true)
                end

                toggles.LineLagToggle:SetDisabled(true)
                local v22, v23, v24 = tbl12.Char()
                if not (v23 and v24 and v24.Health > 0) then
                    return
                end
                local position = v23.Position

                connection = RunService.Heartbeat:Connect(function()
                    for k, v25 in tbl18, nil, nil do
                        if k.Parent then
                            k.CFrame = v25
                            tbl12.ResetVelocity(k)
                        else
                            tbl18[k] = nil
                        end
                    end
                end)

                for i, v25 in ipairs(tbl16) do
                    if not flag11 then
                        local v26, v27, v28 = tbl12.Char(v25)

                        if v27 and v28 and v28.Health > 0 then
                            if tbl12.SNO(v27) then
                                if arg then
                                    tbl7.KickServerCooldowns[v25] = { Character = v26, Time = os.clock() }
                                end

                                local n36 = i / #tbl16 * 3.1415926535897931 * 2
                                local v29 = tbl17
                                local n37 = #tbl17 + 1
                                local v30 = tbl18
                                local cframe = CFrame.new(position + Vector3.new(math.cos(n36) * 15, 15, math.sin(n36) * 15))
                                v29[n37] = v27
                                v30[v27] = cframe
                                tbl12.Teleport(v27, tbl18[v27])
                            elseif arg then
                                tbl7.KickServerCooldowns[v25] = { Character = v26, Time = os.clock() - 12 }
                            end
                        end

                        continue
                    end

                    break
                end

                for i, v25 in ipairs(tbl17) do
                    local n36 = i / #tbl17 * 3.1415926535897931 * 2
                    tbl18[v25] = CFrame.new(position + Vector3.new(math.cos(n36) * 15, 15, math.sin(n36) * 15))
                end

                RunService.Heartbeat:Wait()
            end)

            task.spawn(function()
                local n36 = os.clock() + 3

                while not flag11 and os.clock() < n36 do
                    RunService.Heartbeat:Wait()
                end

                if connection then
                    connection:Disconnect()
                    connection = nil
                end
            end)

            task.wait(0.15)

            for _, v22 in ipairs(tbl17) do
                if v22.Parent then
                    tbl12.RNO(v22)
                end
            end

            for _, v22 in ipairs(tbl17) do
                if not flag11 and v22.Parent then
                    task.spawn(tbl12.RemoveSticky, v22.Parent)
                end
            end

            task.wait(6)

            if not flag11 then
                toggles.LineLagToggle:SetDisabled(false)
                toggles.LineLagToggle:SetValue(false)
            end

            kickServerState.Running = false

            if not ok then
            end

            return ok and #tbl17 > 0
        end

        tbl14.GrabServerHeld = {}
        tbl14.GrabServerConnection = nil
        tbl14.GrabServerCounter = 0

        tbl14.DropGrabServerEntry = function(player)
            local entry = tbl14.GrabServerHeld[player]

            if not entry then
                return
            end

            tbl14.GrabServerHeld[player] = nil

            for _, object in ipairs(entry.Objects) do
                if object.Parent then
                    object:Destroy()
                end
            end
        end

        tbl14.ClearGrabServer = function()
            if tbl14.GrabServerConnection then
                tbl14.GrabServerConnection:Disconnect()
                tbl14.GrabServerConnection = nil
            end

            for player in pairs(tbl14.GrabServerHeld) do
                tbl14.DropGrabServerEntry(player)
            end
        end

        tbl14.StartGrabServerUpdater = function()
            if tbl14.GrabServerConnection then
                return
            end

            tbl14.GrabServerConnection = RunService.Heartbeat:Connect(function()
                local _, myRoot, myHumanoid = tbl12.Char()

                if flag11 or not (myRoot and myHumanoid and myHumanoid.Health > 0) then
                    return
                end

                local entries = {}

                for player, entry in pairs(tbl14.GrabServerHeld) do
                    if entry.Root.Parent and entry.Position.Parent then
                        entries[#entries + 1] = entry
                    else
                        tbl14.DropGrabServerEntry(player)
                    end
                end

                table.sort(entries, function(a, b)
                    return a.Id < b.Id
                end)

                local count = #entries

                for index, entry in ipairs(entries) do
                    local angle = index / count * math.pi * 2
                    local cframe = myRoot.CFrame * CFrame.Angles(0, angle, 0) * CFrame.new(0, 4, -12)
                    entry.Position.Position = cframe.Position
                    entry.Orientation.CFrame = CFrame.Angles(0, angle, 0)
                end
            end)
        end

        tbl14.GrabServer = function(isActive)
