                            end

                            fn30 = function(arg, arg2)
                                local v22 = tbl7.ShurikenLagWelds[arg]
                                if not v22 then
                                    return
                                end

                                for _, v23 in v22.Connections, nil, nil do
                                    v23:Disconnect()
                                end

                                tbl7.ShurikenLagWelds[arg] = nil

                                if arg2 and not arg.Parent and v22.Parent and v22.Parent.Parent then
                                    arg.Parent = v22.Parent
                                end
                            end

                            do
                                local function fn32(arg)
                                    if not tbl8.AntiShurikenLag or not arg:IsA("WeldConstraint") or arg.Name ~= "StickyWeld" or tbl7.BreakPartWelds[arg] or tbl7.ShurikenLagWelds[arg] then
                                        return
                                    end
                                    local tbl17 = { Parent = arg.Parent, Connections = {} }
                                    tbl7.ShurikenLagWelds[arg] = tbl17

                                    local function fn33()
                                        if tbl7.BreakPartWelds[arg] then
                                            if not arg.Parent and tbl17.Parent and tbl17.Parent.Parent then
                                                arg.Parent = tbl17.Parent
                                            end

                                            return
                                        end

                                        if arg.Part0 and arg.Part1 and not fn31(arg) then
                                            if arg.Parent then
                                                local v22 = arg
                                                tbl17.Parent = arg.Parent
                                                v22.Parent = nil
                                            end
                                        elseif not arg.Parent and tbl17.Parent and tbl17.Parent.Parent then
                                            arg.Parent = tbl17.Parent
                                        end
                                    end

                                    local connections = {}
                                    local connection = arg:GetPropertyChangedSignal("Enabled"):Connect(fn33)
                                    local connection2 = arg:GetPropertyChangedSignal("Part0"):Connect(fn33)
                                    local connection3 = arg:GetPropertyChangedSignal("Part1"):Connect(fn33)
                                    local destroying = arg.Destroying
                                    local connect = destroying.Connect

                                    local function fn34()
                                        fn30(arg, false)
                                    end

                                    connections[1] = connection
                                    connections[2] = connection2
                                    connections[3] = connection3

                                    do
                                        local values = table.pack(connect(destroying, fn34))
                                        table.move(values, 1, values.n, 4, connections)
                                    end

                                    tbl17.Connections = connections
                                    fn33()
                                end

                                tbl12.SetAntiShurikenLag = function(antiShurikenLag)
                                    tbl8.AntiShurikenLag = antiShurikenLag
                                    tbl12.SetRuntimeConnection("AntiShurikenLag", workspace.DescendantAdded, antiShurikenLag, fn32)

                                    if antiShurikenLag then
                                        for _, v22 in workspace:QueryDescendants("WeldConstraint#StickyWeld") do
                                            fn32(v22)
                                        end
                                    else
                                        for k in table.clone(tbl7.ShurikenLagWelds), nil, nil do
                                            fn30(k, true)
                                        end
                                    end
                                end
                            end
                        end

                        do
                            do
                                local function fn31(adornee, arg)
                                    if not tbl8.HighlightBrokenParts or not adornee.Parent then
                                        if arg.Highlight then
                                            arg.Highlight:Destroy()
                                            arg.Highlight = nil
                                        end

                                        return
                                    end

                                    if not (arg.Highlight and arg.Highlight.Parent) then
                                        arg.Highlight = highlight:Clone()
                                        arg.Highlight.Name = "BreakPartHighlight"
                                        arg.Highlight.Adornee = adornee
                                        arg.Highlight.Enabled = true
                                        arg.Highlight.Parent = adornee
                                    end

                                    local brokenPartHighlight = tbl7.BrokenPartHighlight
                                    arg.Highlight.FillColor = brokenPartHighlight.FillColor
                                    arg.Highlight.OutlineColor = brokenPartHighlight.OutlineColor
                                    arg.Highlight.FillTransparency = brokenPartHighlight.FillTransparency
                                    arg.Highlight.OutlineTransparency = brokenPartHighlight.OutlineTransparency
                                end

                                tbl12.SetBrokenPartHighlights = function(highlightBrokenParts)
                                    tbl8.HighlightBrokenParts = highlightBrokenParts

                                    for k, v22 in tbl7.BrokenParts, nil, nil do
                                        fn31(k, v22)
                                    end
                                end

                                tbl12.TrackBrokenPart = function(arg, arg2)
                                    local tbl17 = tbl7.BrokenParts[arg]

                                    if not tbl17 then
                                        tbl17 = { Welds = {} }
                                        tbl7.BrokenParts[arg] = tbl17
                                    end

                                    tbl17.Welds[arg2] = true
                                    tbl7.BreakPartWelds[arg2] = true
                                    fn30(arg2, true)
                                    fn31(arg, tbl17)
                                end
                            end
                        end
                    end

                    tbl12.UntrackBrokenPart = function(arg, arg2)
                        tbl7.BreakPartWelds[arg2] = nil
                        local v22 = tbl7.BrokenParts[arg]
                        if not v22 then
                            return
                        end
                        v22.Welds[arg2] = nil
                        if next(v22.Welds) then
                            return
                        end

                        if v22.Highlight then
                            v22.Highlight:Destroy()
                        end

                        tbl7.BrokenParts[arg] = nil
                    end

                    tbl12.SpawnToy = function(arg, arg2, arg3, arg4)
                        if type(arg) ~= "string" or arg == "" then
                            return
                        end

                        if tbl7.FailedToys[arg] then
                            return
                        end
                        local n37 = tonumber(arg3) or 0

                        if tbl7.States.Spawning or #tbl7.SpawnQueue > 0 then
                            if n37 <= 0 then
                                return
                            end
                            tbl7.SpawnOrder = tbl7.SpawnOrder + 1
                            local tbl17 = { Priority = n37, Order = tbl7.SpawnOrder }
                            table.insert(tbl7.SpawnQueue, tbl17)

                            table.sort(tbl7.SpawnQueue, function(arg5, arg6)
                                local flag12

                                if arg5.Priority == arg6.Priority then
                                    flag12 = arg5.Order < arg6.Order
                                else
                                    flag12 = arg5.Priority > arg6.Priority
                                end

                                return flag12
                            end)

                            while true do
                                task.wait()
                                if not (flag11 or not tbl7.States.Spawning and tbl7.SpawnQueue[1] == tbl17) then
                                    continue
                                end
                                break
                            end

                            table.remove(tbl7.SpawnQueue, table.find(tbl7.SpawnQueue, tbl17))
                            if flag11 then
                                return
                            end
                        end

                        local v22, v23 = tbl12.Char()
                        if not v23 then
                            return
                        end
                        local flag12 = inPlot.Value and not inOwnedPlot.Value
                        if flag12 and tbl7.States.Owning then
                            return
                        end
                        tbl7.States.Spawning = true

                        if flag12 then
                            tbl7.States.Owning = true
                        end

                        if localPlayer.CanSpawnToy.Value == false then
                            repeat
                                task.wait()
                            until localPlayer.CanSpawnToy.Value
                        end

                        local cframe

                        if flag12 then
                            cframe = CFrame.new(0, 25, 0)
                        else
                            cframe = v23.CFrame + Vector3.new(0, 15, 0)
                        end

                        local n38 = CFrame.new((arg2 or cframe).Position) + Vector3.new(0, 0, 20)
                        local rotation

                        if workspace:FindFirstChild("RotateOrientPart") then
                            rotation = workspace.RotateOrientPart.Rotation
                        else
                            rotation = Vector3.zero
                        end

                        local v24 = rotation
                        local v25 = nil
                        local connection = nil

                        connection = v17.ChildAdded:Connect(function(child)
                            if child.Name == arg then
                                v25 = child

                                if arg4 then
                                    tbl7.ToyAuraReserved[child] = true
                                end

                                if connection then
                                    connection:Disconnect()
                                end
                            end
                        end)

                        local cFrame2 = v23.CFrame
                        local cframe2 = CFrame.new(0, 10, 0)
                        local connection2 = nil

                        if flag12 then
                            RunService:BindToRenderStep("STClient", Enum.RenderPriority.Camera.Value - 1, function()
                                v23.CFrame = cFrame2
                            end)

                            connection2 = RunService.Heartbeat:Connect(function()
                                cFrame2 = v23.CFrame
                                v23.CFrame = cframe2
                            end)
                        end

                        local now3 = tick()

                        task.spawn(function()
                            tbl11.SpawnToy:InvokeServer(arg, n38, v24)
                        end)

                        while true do
                            RunService.Heartbeat:Wait()

                            if flag12 then
                                task.spawn(function()
                                    tbl11.SpawnToy:InvokeServer(arg, n38, v24)
                                end)
                            end

                            if not (v25 or tick() - now3 > 1.3) then
                                continue
                            end
                            break
                        end

                        if flag12 then
                            RunService:UnbindFromRenderStep("STClient")

                            if connection2 then
                                connection2:Disconnect()
                            end

                            if v23 then
                                v23.CFrame = cFrame2
                            end
                        end

                        if connection then
                            connection:Disconnect()
                        end

                        if not v25 then
                            tbl7.FailedToys[arg] = true

                            task.delay(2, function()
                                tbl7.FailedToys[arg] = nil
                            end)
                        end

                        tbl7.States.Spawning = false

                        if flag12 then
                            tbl7.States.Owning = false
                        end

                        return v25
                    end

                    tbl12.DestroyToy = function(arg)
                        if arg and arg:IsA("Model") then
                            tbl11.DestroyToy:FireServer(arg)
                        end
                    end

                    tbl12.GetInventory = function(arg)
                        local v22 = workspace:FindFirstChild(arg.Name .. "SpawnedInToys")
                        local v23 = nil

                        for _, child in pairs(workspace.Plots:GetChildren()) do
                            for _, child2 in pairs(child.PlotSign.ThisPlotsOwners:GetChildren()) do
                                if child2:IsA("StringValue") and child2.Value == arg.Name then
                                    v23 = workspace.PlotItems:FindFirstChild(child.Name)
                                end
                            end
                        end

                        return v22, v23
                    end

                    tbl12.BreakHoldable = function(arg, arg2, arg3)
                        local v22, v23, v24 = tbl12.Char()
                        local leftGripAttachment = v22 and v22:FindFirstChild("Left Arm") and v22["Left Arm"]:FindFirstChild("LeftGripAttachment")
                        local holdPart = arg and arg:FindFirstChild("HoldPart")
                        local holdItemRemoteFunction = holdPart and holdPart:WaitForChild("HoldItemRemoteFunction", 0.45)
                        local dropItemRemoteFunction = holdItemRemoteFunction and holdPart:WaitForChild("DropItemRemoteFunction", 0.45)
                        local rigidConstraint = dropItemRemoteFunction and holdPart:WaitForChild("RigidConstraint", 0.45)
                        if not (v22 and v24 and leftGripAttachment and holdItemRemoteFunction and dropItemRemoteFunction and rigidConstraint) then
                            return false
                        end

                        if arg3 then
                            rigidConstraint.Enabled = false
                        end

                        local now3 = tick()

                        while true do
                            local flag12 = v22.Parent and arg.Parent and leftGripAttachment.Parent and rigidConstraint.Parent and rigidConstraint.Attachment1 ~= leftGripAttachment

                            if flag12 then
                                flag12 = tick() - now3 < (arg2 or 0.6)
                            end

                            if flag12 then
                                task.spawn(function()
                                    pcall(holdItemRemoteFunction.InvokeServer, holdItemRemoteFunction, arg, v22)
                                end)

                                task.wait()
                                continue
                            end

                            break
                        end

                        if rigidConstraint.Attachment1 ~= leftGripAttachment then
                            return false
                        end

                        task.spawn(function()
                            pcall(dropItemRemoteFunction.InvokeServer, dropItemRemoteFunction, arg)
                        end)

                        dropItemRemoteFunction:Destroy()
                        local now4 = tick()

                        while true do
                            RunService.Heartbeat:Wait()
                            if not (not rigidConstraint.Parent or rigidConstraint.Attachment1 ~= leftGripAttachment or tick() - now4 > 0.45) then
                                continue
                            end
                            break
                        end

                        for _, v25 in v24:GetPlayingAnimationTracks() do
                            local match = v25.Animation and v25.Animation.AnimationId:match("%d+")

                            if not (match and tbl7.AnimationWhitelist[match]) then
                                v25:Stop()
                            end
                        end

                        return rigidConstraint.Parent and rigidConstraint.Attachment1 ~= leftGripAttachment
                    end

                    tbl12.SpawnCoconutForms = function()
                        local coconutForms = tbl7.CoconutForms
                        if coconutForms.Spawning or not tbl8.CoconutForms or #coconutForms.Models >= #coconutForms.Offsets then
                            return
                        end
                        coconutForms.Spawning = true
                        local generation = coconutForms.Generation

                        task.spawn(function()
                            while true do
                                if not flag11 and tbl8.CoconutForms and generation == coconutForms.Generation and #coconutForms.Models < #coconutForms.Offsets then
                                    local FoodCoconut = tbl12.SpawnToy("FoodCoconut", nil, 1, true)
                                    local soundPart = FoodCoconut and FoodCoconut:WaitForChild("SoundPart", 0.5)
                                    local holdPart = FoodCoconut and FoodCoconut:WaitForChild("HoldPart", 0.5)
                                    holdPart = holdPart and holdPart:WaitForChild("RigidConstraint", 0.5)

                                    if not (soundPart and holdPart and tbl12.BreakHoldable(FoodCoconut) and tbl12.SNO(soundPart, 0.4)) then
                                        tbl12.DestroyToy(FoodCoconut)
                                        break
                                    else
                                        for _, v22 in FoodCoconut:QueryDescendants("BasePart") do
                                            v22.CanCollide = false
                                            v22.CanQuery = false
                                            v22.CanTouch = false
                                            v22.LocalTransparencyModifier = coconutForms.Transparency

                                            if tbl12.ApplyCharacterHighlightPart then
                                                tbl12.ApplyCharacterHighlightPart(v22, "Coconut Forms")
                                            end
                                        end

                                        if tbl8.CoconutForms and generation == coconutForms.Generation and #coconutForms.Models < #coconutForms.Offsets then
                                            coconutForms.Parts[FoodCoconut] = { Root = soundPart, Rigid = holdPart }
                                            coconutForms.Models[#coconutForms.Models + 1] = FoodCoconut
                                        else
                                            tbl12.DestroyToy(FoodCoconut)
                                        end

                                        continue
                                    end
                                end

                                break
                            end

                            coconutForms.Spawning = false

                            if tbl8.CoconutForms and #coconutForms.Models < #coconutForms.Offsets then
                                task.delay(0.5, tbl12.SpawnCoconutForms)
                            end
                        end)
                    end

                    tbl12.UpdateCoconutForms = function()
                        local coconutForms = tbl7.CoconutForms
                        local v22, v23, v24 = tbl12.Char()
                        if not (v23 and v24 and v24.Health > 0) then
                            return
                        end
                        local flight = tbl8.Flight
                        local now3 = os.clock()
                        local n37 = math.min(now3 - (coconutForms.WingClock or now3), 0.1)
                        coconutForms.WingClock = now3
                        local wingSpeed = coconutForms.WingSpeed
                        local n38

                        if flight then
                            n38 = 7.5
                        else
                            n38 = 1.4
                        end

                        coconutForms.WingSpeed = wingSpeed + (n38 - coconutForms.WingSpeed) * math.min(n37 * 5, 1)
                        coconutForms.WingPhase = coconutForms.WingPhase + n37 * coconutForms.WingSpeed
                        local wingPhase = coconutForms.WingStart and coconutForms.WingPhase
                        local n39

                        if not wingPhase then
                            n39 = nil
                        elseif flight then
                            n39 = -0.08 + math.sin(wingPhase) * 0.52 + math.sin(wingPhase * 2 - 0.6) * 0.07
                        else
                            n39 = -0.3 + math.sin(wingPhase) * 0.06
                        end

                        local cFrame2 = (v22:FindFirstChild("Torso") or v23).CFrame
                        local n40 = nil
                        local n41 = nil

                        if wingPhase then
                            local n42 = cFrame2 * CFrame.new(0, 0.5, 0.55)
                            local cframe = CFrame.Angles
                            local n43

                            if flight then
                                n43 = -0.12
                            else
                                n43 = 0
                            end

                            n40 = n42 * cframe(n43, 0, -n39)
                            local cframe2 = CFrame.Angles
                            local n44

                            if flight then
                                n44 = -0.12
                            else
                                n44 = 0
                            end

                            n41 = n42 * cframe2(n44, 0, n39)

                            for i = 1, 6 do
                                local wingRipple = coconutForms.WingRipple
                                local sin = math.sin
                                local n45 = i - 1
                                local n46

                                if flight then
                                    n46 = 0.22
                                else
                                    n46 = 0.35
                                end

                                local v25 = sin(wingPhase - n45 * n46)
                                local n47

                                if flight then
                                    n47 = 0.18
                                else
                                    n47 = 0.035
                                end

                                wingRipple[i] = v25 * n47
                            end
                        end

                        local n42 = 0
                        local vector3 = Vector3.zero

                        if coconutForms.CapeStart then
                            local v25 = tbl12.GetCustomVelocity(v23)

                            if not flight and v24.MoveDirection.Magnitude > 0.01 then
                                local n43 = v24.MoveDirection * v24.WalkSpeed
                                v25 = v25:Lerp(Vector3.new(n43.X, v25.Y, n43.Z), 0.45)
                            end

                            local v26 = cFrame2:VectorToObjectSpace(v25)
                            local magnitude = Vector3.new(v26.X, 0, v26.Z).Magnitude
                            local n43 = math.sin(now3 * 0.72) + math.sin(now3 * 1.31 + 0.8) * 0.45
                            n42 = v26.Magnitude
                            local vector4 = Vector3.new(n43 * 0.18, 0.08 + math.sin(now3 * 0.58 + 1.4) * 0.06, 0.38 + n43 * 0.14)
                            local vector5 = Vector3.new
                            local n44 = math.clamp(-v26.X * 0.05, -2.25, 2.25)
                            local clamp = math.clamp
                            local n45

                            if flight then
                                n45 = 0.045
                            else
                                n45 = 0.018
                            end

                            local n46 = magnitude * n45 - v26.Y * 0.025
                            local n47

                            if flight then
                                n47 = 0.55
                            else
                                n47 = 0
                            end

                            local n48 = n46 + n47
                            local n49

                            if flight then
                                n49 = 2.8
                            else
                                n49 = 1.3
                            end

                            local v27 = clamp(n48, -0.9, n49)
                            local clamp2 = math.clamp
                            local n50 = -v26.Z * 0.06 + magnitude * 0.015
                            local n51

                            if flight then
                                n51 = 0.8
                            else
                                n51 = 0
                            end

                            local n52 = n50 + n51
                            local n53

                            if flight then
                                n53 = 5
                            else
                                n53 = 3.5
                            end

                            vector3 = vector4 + vector5(n44, v27, clamp2(n52, -0.15, n53))
                        end

                        coconutForms.CapeSpeed = coconutForms.CapeSpeed + (n42 - coconutForms.CapeSpeed) * math.min(n37 * 8, 1)

                        if coconutForms.CapeStart then
                            coconutForms.CapePhase = coconutForms.CapePhase + n37 * (2.2 + math.min(coconutForms.CapeSpeed * 0.055, 5))
                        end

                        local capeWind = coconutForms.CapeWind
                        local lerp = capeWind.Lerp
                        local min = math.min
                        local n43

                        if flight then
                            n43 = 12
                        else
                            n43 = 10
                        end

                        coconutForms.CapeWind = lerp(capeWind, vector3, min(n37 * n43, 1))
                        local n44 = coconutForms.Counts.Cape / 3
                        local n45 = 0.09 + math.min(coconutForms.CapeSpeed * 0.004, 0.28)
                        local n46

                        if flight then
                            n46 = 0.1
                        else
                            n46 = 0
                        end

                        local n47 = n45 + n46
                        local n48 = now3 * 1.17

                        for i = #coconutForms.Models, 1, -1 do
                            local v25 = coconutForms.Models[i]
                            local rigid = coconutForms.Parts[v25]
                            local root = rigid and rigid.Root
                            rigid = rigid and rigid.Rigid

                            if not (v25.Parent and root and root.Parent and rigid and rigid.Parent) or rigid.Attachment1 then
                                if v25 and v25.Parent then
                                    tbl12.DestroyToy(v25)
                                end

                                coconutForms.Parts[v25] = nil
                                table.remove(coconutForms.Models, i)
                            elseif tbl12.IsPartOwner(root) then
                                local n49 = coconutForms.Offsets[i]
                                local v26

                                if wingPhase and i >= coconutForms.WingStart and i < coconutForms.WingStart + 12 then
                                    local n50 = i - coconutForms.WingStart
                                    local n51

                                    if n50 < 6 then
                                        n51 = -1
                                    else
                                        n51 = 1
                                    end

                                    local n52 = n50 % 6 + 1
                                    local n53 = (n52 - 1) * coconutForms.WingSpacing
                                    local v27 = coconutForms.WingRipple[n52]

                                    if n51 ~= -1 then
                                        v26 = n41
                                    else
                                        v26 = n40
                                    end

                                    local cframe = CFrame.new
                                    local n54 = n51 * (0.55 + n53)
                                    local n55 = n53 / 1.1
                                    local n56

                                    if flight then
                                        n56 = 0.1
                                    else
                                        n56 = 0.16
                                    end

                                    local v28 = cframe(n54, 0.05 - n55 * n56 + v27, n53 / 1.1 * 0.06 + v27 * 0.35)
                                    local cframe2 = CFrame.Angles
                                    local n57 = v27 * 0.6
                                    local n58

                                    if flight then
                                        n58 = -0.1
                                    else
                                        n58 = -0.18
                                    end

                                    n49 = v28 * cframe2(n57, n51 * n58, n51 * (v27 * 0.8 - 0.1))
                                elseif coconutForms.CapeStart and i >= coconutForms.CapeStart + n44 and i < coconutForms.CapeStart + coconutForms.Counts.Cape then
                                    local n50 = i - coconutForms.CapeStart
                                    local n51 = n50 % n44 - (n44 - 1) / 2
                                    local n52 = math.floor(n50 / n44)
                                    local n53 = n52 / 2
                                    local n54 = coconutForms.CapeWind * n53
                                    local n55 = (math.sin(coconutForms.CapePhase - n52 * 0.9 + n51 * 0.48) + math.sin(n48 + n52 * 0.55 - n51 * 0.75) * 0.45) * n47 * n53
                                    local clamp = math.clamp
                                    local n56 = -n54.X * 0.14 + n51 * n55 * 0.06
                                    n49 = CFrame.new(n51 * (1.3 + n52 * 0.12) + n54.X, 0.55 - n52 * 1.65 + n54.Y + n55 * 0.28, 0.55 + n53 * 0.65 + n54.Z + n55 + math.abs(n51) * 0.08 * n53) * CFrame.Angles(0.1 + n53 * 0.18 + math.clamp(-n54.Y * 0.16 + n55 * 0.3, -0.65, 0.65), math.clamp(n51 * n55 * 0.08, -0.18, 0.18), clamp(n56, -0.5, 0.5))
                                    v26 = cFrame2
                                else
                                    v26 = cFrame2
                                end

                                local cFrame3 = v26 * n49

                                if root.CFrame ~= cFrame3 then
                                    root.CFrame = cFrame3
                                end

                                tbl12.ResetVelocity(root)
                            elseif not coconutForms.Acquiring[root] then
                                coconutForms.Acquiring[root] = true

                                task.spawn(function()
                                    tbl12.SNO(root, 0.25)
                                    coconutForms.Acquiring[root] = nil
                                end)
                            end
                        end

                        if #coconutForms.Models < #coconutForms.Offsets then
                            tbl12.SpawnCoconutForms()
                        end
                    end

                    tbl12.RefreshCoconutForms = function()
                        local coconutForms = tbl7.CoconutForms
                        local selected = tbl7.CoconutForms.Selected
                        local offsets = {}
                        local counts = coconutForms.Counts
                        local cape

                        if coconutForms.CapeMode == "2x3" then
                            cape = 6
                        else
                            cape = 12
                        end

                        counts.Cape = cape
                        coconutForms.WingStart = nil
                        coconutForms.CapeStart = nil

                        for _, v22 in coconutForms.Order, nil, nil do
                            if selected[v22] and #offsets + coconutForms.Counts[v22] <= coconutForms.Limit then
                                if v22 == "Boobs" then
                                    local n37 = #offsets + 1
                                    local n38 = #offsets + 2
                                    local cframe = CFrame.new(-0.6, 0.5, -0.9)
                                    local cframe2 = CFrame.new(0.6, 0.5, -0.9)
                                    offsets[n37] = cframe
                                    offsets[n38] = cframe2
                                elseif v22 == "Ass" then
                                    local n37 = #offsets + 1
                                    local n38 = #offsets + 2
                                    local cframe = CFrame.new(-0.55, -1, 0.75)
                                    local cframe2 = CFrame.new(0.55, -1, 0.75)
                                    offsets[n37] = cframe
                                    offsets[n38] = cframe2
                                elseif v22 == "Penis" then
                                    local n37 = #offsets + 1
                                    local n38 = #offsets + 2
                                    local cframe = CFrame.new(-0.55, -1.2, -0.8)
                                    local cframe2 = CFrame.new(0.55, -1.2, -0.8)
                                    offsets[n37] = cframe
                                    offsets[n38] = cframe2

                                    for i = 1, coconutForms.ShaftLength do
                                        offsets[#offsets + 1] = CFrame.new(0, -1.2, -0.8 - i * coconutForms.ShaftSpacing)
                                    end
                                elseif v22 == "Wings" then
                                    coconutForms.WingStart = #offsets + 1

                                    for i = 1, 12 do
                                        offsets[#offsets + 1] = CFrame.identity
                                    end
                                elseif v22 == "Cape" then
                                    coconutForms.CapeStart = #offsets + 1
                                    local n37 = coconutForms.Counts.Cape / 3

                                    for i = 0, coconutForms.Counts.Cape - 1 do
                                        local n38 = i % n37 - (n37 - 1) / 2
                                        local n39 = #offsets + 1
                                        local n40

                                        if i < n37 then
                                            n40 = CFrame.new(n38 * 1.3, 0.55, 0.55) * CFrame.Angles(0.1, 0, 0)
                                        else
                                            n40 = CFrame.identity
                                        end

                                        offsets[n39] = n40
                                    end
                                elseif v22 == "67" then
                                    local n37

                                    if coconutForms.Display67 == "Show to Front" then
                                        n37 = -1
                                    else
                                        n37 = 1
                                    end

                                    for k, v23 in coconutForms.Points67, nil, nil do
                                        local n38

                                        if k <= 7 then
                                            n38 = -1
                                        else
                                            n38 = 1
                                        end

                                        offsets[#offsets + 1] = CFrame.new((v23.X + n38 * coconutForms.Spacing67 * 0.5) * n37, v23.Y, 0.75)
                                    end
                                end
                            end
                        end

                        if not coconutForms.CapeStart then
                            coconutForms.CapeSpeed = 0
                            coconutForms.CapeWind = Vector3.zero
                        end

                        local generation = coconutForms.Generation + 1
                        coconutForms.Offsets = offsets
                        coconutForms.Generation = generation
                        local tbl17 = {}

                        for _, v22 in coconutForms.Names, nil, nil do
                            if not selected[v22] and #offsets + coconutForms.Counts[v22] > coconutForms.Limit then
                                tbl17[#tbl17 + 1] = v22
                            end
                        end

                        if options.CoconutFormsDropdown then
                            options.CoconutFormsDropdown:SetDisabledValues(tbl17)
                        end

                        if lib.Labels.CoconutFormsLimit then
                            local coconutFormsLimit = lib.Labels.CoconutFormsLimit
                            local setText = coconutFormsLimit.SetText
                            local str5 = ("%*/%* coconuts used"):format(#offsets, coconutForms.Limit)
                            setText(coconutFormsLimit, str5)
                        end

                        for i = #coconutForms.Models, #offsets + 1, -1 do
                            local v22 = table.remove(coconutForms.Models, i)
                            coconutForms.Parts[v22] = nil
                            tbl12.DestroyToy(v22)
                        end

                        tbl12.SetRuntimeConnection("CoconutForms", RunService.Heartbeat, tbl8.CoconutForms and #offsets > 0, tbl12.UpdateCoconutForms)
                        tbl12.SpawnCoconutForms()
                    end

                    tbl12.SetCoconutTransparency = function(transparency)
                        local coconutForms = tbl7.CoconutForms
                        coconutForms.Transparency = transparency

                        for _, v22 in coconutForms.Models, nil, nil do
                            for _, v23 in v22:QueryDescendants("BasePart") do
                                v23.LocalTransparencyModifier = transparency
                            end
                        end
                    end

                    tbl12.SetCoconutShaftLength = function(arg)
                        local coconutForms = tbl7.CoconutForms
                        local n37 = 11

                        if coconutForms.Selected.Penis then
                            local n38 = 0

                            for k, v22 in coconutForms.Selected, nil, nil do
                                v22 = v22 and k ~= "Penis"

                                if v22 then
                                    n38 += coconutForms.Counts[k]
                                end
                            end

                            n37 = math.max(1, coconutForms.Limit - n38 - 2)
                        end

                        local shaftLength = math.min(arg, n37)
                        local counts = coconutForms.Counts
                        coconutForms.ShaftLength = shaftLength
                        counts.Penis = shaftLength + 2

                        if shaftLength ~= arg and options.CoconutShaftLength then
                            task.defer(function()
                                options.CoconutShaftLength:SetValue(shaftLength)
                            end)
                        end

                        tbl12.RefreshCoconutForms()
                    end

                    tbl12.ClearCoconutForms = function()
                        local coconutForms = tbl7.CoconutForms
                        tbl8.CoconutForms = false
                        coconutForms.Generation = coconutForms.Generation + 1
                        tbl12.SetRuntimeConnection("CoconutForms", RunService.Heartbeat, false)

                        for _, v22 in coconutForms.Models, nil, nil do
                            tbl12.DestroyToy(v22)
                        end

                        table.clear(coconutForms.Models)
                        table.clear(coconutForms.Parts)
                        table.clear(coconutForms.WingRipple)
                        table.clear(coconutForms.Acquiring)
                    end

                    tbl12.SetCoconutForms = function(coconutForms)
                        if tbl8.CoconutForms == coconutForms then
                            return
                        end
                        tbl8.CoconutForms = coconutForms

                        if coconutForms then
                            tbl12.RefreshCoconutForms()
                        else
                            tbl12.ClearCoconutForms()
                        end
                    end

                    tbl12.BlackHole = function(arg, arg2)
                        local v22, v23, v24 = tbl12.Char()

                        if v23 and v24.Health ~= 0 and arg then
                            local tbl17 = {}

                            for i = 1, 12 do
                                local NinjaShuriken = tbl12.SpawnToy("NinjaShuriken")
                                local stickyPart = NinjaShuriken and NinjaShuriken:WaitForChild("StickyPart", 0.25)
                                local soundPart = NinjaShuriken and NinjaShuriken:WaitForChild("SoundPart", 0.25)

                                if stickyPart and soundPart and tbl12.SNO(soundPart) then
                                    soundPart.CFrame = CFrame.new(0, 1e10, 0)
                                    table.insert(tbl17, NinjaShuriken)
                                end
                            end

                            for _, v25 in pairs(tbl17) do
                                if v25.Parent and v25:FindFirstChild("StickyPart") and v25:FindFirstChild("SoundPart") then
                                    tbl11.StickyPartEvent:FireServer(v25.StickyPart, arg, arg2 or CFrame.new(0, 0, 0))
                                end
                            end
                        end
                    end

                    tbl12.FindNicePart = function(arg)
                        if not arg or not arg:IsA("Model") then
                            return
                        end
                        local v22 = tbl7.GrabbableParts[arg]
                        if v22 and v22:IsDescendantOf(arg) and v22.CanQuery and not v22.Anchored then
                            return v22
                        end
                        tbl7.GrabbableParts[arg] = nil
                        local v23 = nil

                        for _, v24 in ipairs(arg:QueryDescendants("BasePart")) do
                            if v24.CanQuery and not v24.Anchored and v24.Name ~= "Button" then
                                v23 = v23 or v24
                                if (v24.AssemblyRootPart or v24) == v24 then
                                    tbl7.GrabbableParts[arg] = v24
                                    return v24
                                end
                            end
                        end

                        tbl7.GrabbableParts[arg] = v23
                        return v23
                    end

                    tbl12.MakeFoodEaten = function(arg, arg2)
                        local v22, v23, v24 = tbl12.Char()
                        local holdPart = arg and arg:WaitForChild("HoldPart", 0.15)
                        local ediblePart = arg and arg:WaitForChild("EdiblePart", 0.15)

                        if holdPart and v23 and v24 and v24.Health > 0 then
                            if not ediblePart then
                                return arg
                            end
                            local holdItemRemoteFunction = holdPart:WaitForChild("HoldItemRemoteFunction", 0.15)
                            local dropItemRemoteFunction = holdPart:WaitForChild("DropItemRemoteFunction", 0.15)
                            if not (holdItemRemoteFunction and dropItemRemoteFunction) then
                                return
                            end

                            task.spawn(function()
                                holdItemRemoteFunction:InvokeServer(arg, v22)
                            end)

                            local now3 = tick()

                            while true do
                                task.wait()
                                if not (holdPart.AssemblyRootPart == v23 or not holdPart.Parent or v24.Health == 0 or tick() - now3 > 0.7) then
                                    continue
                                end
                                break
                            end

                            if not (holdPart.AssemblyRootPart == v23) then
                                return
                            end
                            tbl11.UseFood:FireServer(arg, v22)
                            local now4 = tick()

                            while true do
                                task.wait()
                                if not (not ediblePart.Parent or not holdPart.Parent or not (holdPart.AssemblyRootPart == v23) or v24.Health == 0 or tick() - now4 > 4) then
                                    continue
                                end
                                break
                            end

                            if not holdPart.Parent or not (holdPart.AssemblyRootPart == v23) or tick() - now4 > 4 then
                                task.spawn(function()
                                    dropItemRemoteFunction:InvokeServer(arg)
                                end)

                                return
                            end

                            task.spawn(function()
                                if arg2 then
                                    dropItemRemoteFunction:InvokeServer(arg)
                                else
                                    dropItemRemoteFunction:InvokeServer(arg, holdPart.CFrame, Vector3.new())
                                end
                            end)

                            local now5 = tick()

                            while true do
                                task.wait()
                                if not (not (holdPart.AssemblyRootPart == v23) or tick() - now5 > 0.7) then
                                    continue
                                end
                                break
                            end

                            for _, v25 in v24:GetPlayingAnimationTracks() do
                                local match = v25.Animation and v25.Animation.AnimationId:match("%d+")

                                if not (match and tbl7.AnimationWhitelist[match]) then
                                    v25:Stop()
                                end
                            end

                            if not (holdPart.AssemblyRootPart == v23) then
                                return arg
                            end
                        end
                    end

                    tbl12.ExplodeMissile = function(arg, arg2, arg3, arg4)
                        local v22
                        v22, v22 = tbl12.Char()
                        if not v22 or not arg then
                            return false
                        end
                        local tbl17 = {}
                        local toyTypes = {}
                        arg3 = arg3 or 1

                        for i = 1, arg3 do
                            if arg4 then
                                if flag11 or not (tbl8.AutoExplodeTarget or tbl8.AutoExplodeServer) then
                                    break
                                end

                                arg2 = tbl9.ExplosionMethod

                                if not arg2 then
                                    break
                                end
                            end

                            local v23 = tbl12.SpawnToy(arg2)

                            if v23 then
                                toyTypes[v23] = arg2
                                local partHitDetector, wedge

                                if arg2 == "BombMissile" or arg2 == "FireworkMissile" then
                                    partHitDetector = v23:WaitForChild("PartHitDetector", 0.15)
                                    wedge = partHitDetector and v23:WaitForChild("Wedge", 0.15)
                                elseif arg2 == "BombDarkMatter" then
                                    partHitDetector = v23:WaitForChild("PartHitDetector", 0.15)
                                    wedge = partHitDetector and v23:WaitForChild("Spinner", 0.15)
                                elseif arg2 == "BombBalloon" then
                                    partHitDetector = v23:WaitForChild("Balloon", 0.15)
                                    wedge = partHitDetector
                                else
                                    partHitDetector = nil
                                    wedge = nil

                                    if arg2 == "BallSnowball" then
                                        partHitDetector = v23:WaitForChild("SnowRagdollPart", 0.15)
                                        wedge = partHitDetector and v23:WaitForChild("SoundPart", 0.15)
                                    end
                                end

                                if partHitDetector and wedge and tbl12.SNO(wedge) then
                                    local bodyPosition = Instance.new("BodyPosition")
                                    bodyPosition.Parent = wedge
                                    bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                                    local random = math.random
                                    bodyPosition.Position = Vector3.new(math.random(-1000, 1000), 1000000, random(-1000, 1000))
                                    table.insert(tbl17, v23)
                                else
                                    tbl12.DestroyToy(v23)
                                end
                            end
                        end

                        local lastMethod = arg2

                        for _, v23 in pairs(tbl17) do
                            local partHitDetector, wedge
                            arg2 = toyTypes[v23] or lastMethod

                            if arg4 and (flag11 or not (tbl8.AutoExplodeTarget or tbl8.AutoExplodeServer)) then
                                tbl12.DestroyToy(v23)
                                continue
                            end

                            if arg2 == "BombMissile" or arg2 == "FireworkMissile" then
                                partHitDetector = v23:WaitForChild("PartHitDetector", 0.15)
                                wedge = partHitDetector and v23:WaitForChild("Wedge", 0.15)
                            elseif arg2 == "BombDarkMatter" then
                                partHitDetector = v23:WaitForChild("PartHitDetector", 0.15)
                                wedge = partHitDetector and v23:WaitForChild("Spinner", 0.15)
                            elseif arg2 == "BombBalloon" then
                                partHitDetector = v23:WaitForChild("Balloon", 0.15)
                                wedge = partHitDetector
                            else
                                partHitDetector = nil
                                wedge = nil

                                if arg2 == "BallSnowball" then
                                    partHitDetector = v23:WaitForChild("SnowRagdollPart", 0.15)
                                    wedge = partHitDetector and v23:WaitForChild("SoundPart", 0.15)
                                end
                            end

                            wedge = partHitDetector and wedge

                            if wedge then
                                if arg2 ~= "BallSnowball" then
                                    if typeof(arg) == "Instance" then
                                        tbl11.Explode:FireServer({ Hitbox = partHitDetector, PositionPart = arg }, arg.Position)
                                    elseif typeof(arg) == "Vector3" then
                                        tbl11.Explode:FireServer({
                                            Hitbox = partHitDetector,
                                            PositionPart = { Position = arg, AssemblyLinearVelocity = Vector3.zero },
                                        }, arg)
                                    end
                                else
                                    local position = partHitDetector.Position
                                    tick()

                                    for i = 1, 2 do
                                        for _, v24 in v23:GetChildren() do
                                            if v24:IsA("BasePart") then
                                                v24.CanCollide = false
                                                v24.CanTouch = true
                                                v24.Position = arg.Position
                                            end
                                        end

                                        partHitDetector.Velocity = Vector3.new(0, 5, 0)
                                        RunService.Heartbeat:Wait()
                                    end

                                    partHitDetector.Position = position
                                end
                            end

                            task.delay(0.25, tbl12.DestroyToy, v23)
                        end
                    end

                    tbl12.IsBarrierBroken = function()
                        if tbl9.IsBarrierBroken then
                            return true
                        end
                        local Boombox = tbl12.SpawnToy("Boombox", workspace.Waypoints.BlueHouse.CFrame, 4)
                        task.wait(2)

                        if Boombox and Boombox.Parent then
                            tbl12.DestroyToy(Boombox)
                            tbl9.IsBarrierBroken = true

                            task.spawn(function()
                                while true do
                                    task.wait()
                                    if not (lib.Labels and lib.Labels.BarrierStatus) then
                                        continue
                                    end
                                    break
                                end

                                lib.Labels.BarrierStatus:SetText("Current barrier status: Inactive")
                            end)

                            return true
                        end

                        tbl12.DestroyToy(Boombox)
                    end

                    task.spawn(tbl12.IsBarrierBroken)

                    tbl12.ExtraEscape = function()
                        local v22, v23, v24 = tbl12.Char()
                        if not v23 or not v24 or v24.Health == 0 or tbl7.States.Escaping or localPlayer.InPlot.Value then
                            return
                        end
                        tbl7.States.Escaping = true
                        local TractorGreen = tbl12.SpawnToy("TractorGreen", workspace.Waypoints.TudorHouse.CFrame)
                        if not TractorGreen then
                            tbl7.States.Escaping = false
                            return
                        end
                        local vehicleSeat = TractorGreen:WaitForChild("VehicleSeat", 1)
                        if not vehicleSeat then
                            tbl7.States.Escaping = false
                            return tbl12.DestroyToy(TractorGreen)
                        end
                        local now3 = tick()
                        local flag12 = false
                        v24.Sit = false
                        vehicleSeat:Sit(v24)

                        local connection = vehicleSeat.ChildAdded:Connect(function(child)
                            if child.Name == "SeatWeld" then
                                child.Enabled = false
                                flag12 = true
                                child:Destroy()
                            end
                        end)

                        while true do
                            fn20()
                            if not (flag12 or tick() - now3 > 0.7) then
                                continue
                            end
                            break
                        end

                        connection:Disconnect()
                        v24.Sit = false
                        tbl7.States.Escaping = false
                        return tbl12.DestroyToy(TractorGreen)
                    end

                    tbl12.DestroyTrain = function()
                        if tbl8.GucciAntiGrab then
                            return
                        end
                        local v22, v23, v24 = tbl12.Char()
                        if not v23 or not v24 then
                            return
                        end
                        local leftGripAttachment = v22 and v22:FindFirstChild("Left Arm") and v22["Left Arm"]:FindFirstChild("LeftGripAttachment")
                        if not leftGripAttachment then
                            return
                        end
                        local objectModel = alwaysHereTweenedObjects.Train.Object:FindFirstChild("ObjectModel")
                        if not objectModel then
                            return fn18("Train doesn't exist!")
                        end
                        local seat = objectModel:FindFirstChild("Seat")
                        if not seat then
                            return fn18("Train seat doesn't exist!")
                        end

                        if v24.Sit then
                            v24.Sit = false
                        end

                        local cFrame2 = v23.CFrame
                        seat:Sit(v24)
                        local now3 = tick()

                        while true do
                            task.wait()
                            if not (seat.Occupant == v24 or tick() - now3 > 1.5) then
                                continue
                            end
                            break
                        end

                        if tick() - now3 > 1.5 then
                            return
                        end
                        local FoodHamburger = tbl12.SpawnToy("FoodHamburger")
                        local holdPart = FoodHamburger and FoodHamburger:WaitForChild("HoldPart", 0.25)
                        if not holdPart then
                            return tbl12.DestroyToy(FoodHamburger)
                        end
                        local holdItemRemoteFunction = holdPart:WaitForChild("HoldItemRemoteFunction", 0.45)
                        local dropItemRemoteFunction = holdItemRemoteFunction and holdPart:WaitForChild("DropItemRemoteFunction", 0.45)
                        local rigidConstraint = dropItemRemoteFunction and holdPart:WaitForChild("RigidConstraint", 0.45)
                        if not rigidConstraint then
                            return tbl12.DestroyToy(FoodHamburger)
                        end
                        local now4 = tick()

                        while v22.Parent and leftGripAttachment.Parent and rigidConstraint.Parent and rigidConstraint.Attachment1 ~= leftGripAttachment and v24.Health ~= 0 and tick() - now4 < 1 do
                            task.spawn(function()
                                holdItemRemoteFunction:InvokeServer(FoodHamburger, v22)
                            end)

                            fn20()
                        end

                        task.spawn(function()
                            local vector3 = Vector3.new
                            dropItemRemoteFunction:InvokeServer(FoodHamburger, CFrame.new(0, -150, 0), vector3())
                        end)

                        if tick() - now4 > 1 then
                            return
                        end
                        task.wait(0.5)
                        workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight
                        tbl12.Teleport(v23, CFrame.new(0, -250, 0))
                        task.wait(0.5)
                        v24.Sit = false
                        task.wait(0.25)
                        tbl12.Teleport(v23, cFrame2)
                        local v25 = workspace
                        local fallenPartsDestroyHeight2

                        if tbl8.DestroyVoid then
                            fallenPartsDestroyHeight2 = (0 / 0)
                        else
                            fallenPartsDestroyHeight2 = -100
                        end

                        v25.FallenPartsDestroyHeight = fallenPartsDestroyHeight2
                        tbl12.DestroyToy(FoodHamburger)
                    end

                    tbl12.DestroyObject = function(arg, arg2)
                        if not arg or not arg:IsA("Model") then
                            return
                        end
                        arg2 = arg2 or tbl12.FindNicePart(arg)
                        if not arg2 or arg2.Anchored or not tbl12.SNO(arg2) then
                            return
                        end
                        tbl12.ReleaseObject(arg)
                        tbl12.ClearObjectAura(arg)

                        if toggles.DisblVoid then
                            toggles.DisblVoid:SetDisabled(true)
                        end

                        workspace.FallenPartsDestroyHeight = fallenPartsDestroyHeight
                        tbl12.PivotTo(arg, CFrame.new(0, -11111, 0))

                        if tbl9.DestroyThread then
                            task.cancel(tbl9.DestroyThread)
                        end

                        tbl9.DestroyThread = task.delay(math.clamp(localPlayer:GetNetworkPing() + 0.05, 0.08, 0.25), function()
                            workspace.FallenPartsDestroyHeight = -10000
                            task.wait()
                            local v22 = workspace
                            local fallenPartsDestroyHeight2

                            if tbl8.DestroyVoid then
                                fallenPartsDestroyHeight2 = (0 / 0)
                            else
                                fallenPartsDestroyHeight2 = -100
                            end

                            v22.FallenPartsDestroyHeight = fallenPartsDestroyHeight2

                            if toggles.DisblVoid then
                                toggles.DisblVoid:SetDisabled(false)
                            end

                            tbl9.DestroyThread = nil
                        end)

                        task.delay(0.5, tbl12.RNO, arg2)
                        return true
                    end

                    tbl12.ClearDestroyObjects = function()
                        if tbl9.DestroyThread then
                            task.cancel(tbl9.DestroyThread)
                            tbl9.DestroyThread = nil
                        end

                        local v22 = workspace
                        local fallenPartsDestroyHeight2

                        if tbl8.DestroyVoid then
                            fallenPartsDestroyHeight2 = (0 / 0)
                        else
                            fallenPartsDestroyHeight2 = -100
                        end

                        v22.FallenPartsDestroyHeight = fallenPartsDestroyHeight2
                    end

                    anchorSettings = tbl7.AnchorSettings
                    objectStates = tbl7.ObjectStates
                    objectGroups = tbl7.ObjectGroups
                    tbl16 = {}
                    n36 = 0
                    vector = Vector3.new(0, 0.002, 0)
                    vector2 = Vector3.new(0, 0.05, 0)

                    fn21 = function(arg)
                        return tbl12.IsPartOwner(arg) or tbl12.IsNetworkOwner(arg)
                    end

                    fn22 = function(arg)
                        if not (arg and arg.Parent) then
                            return
                        end

                        if arg:IsA("Player") then
                            return arg
                        end
                        local model

                        if arg:IsA("Model") then
                            model = arg
                        else
                            model = arg:FindFirstAncestorOfClass("Model")
                        end

                        local v22 = objectStates[arg]
                        local parent2

                        if v22 then
                            parent2 = model
                            v22 = arg
                        else
                            parent2 = model
                        end

                        while parent2 and parent2 ~= workspace do
                            if parent2:IsA("Model") then
                                local playerFromCharacter = getPlayerFromCharacter(parent2)
                                if playerFromCharacter then
                                    return playerFromCharacter
                                end

                                if objectStates[parent2] then
                                    v22 = parent2
                                end
                            end

                            parent2 = parent2.Parent
                        end

                        if arg == map or arg:IsDescendantOf(map) then
                            return
                        end
                        v22 = v22 or model

                        if v22 then
                            arg = v22
                        elseif not arg:IsA("BasePart") then
                            arg = nil
                        end

                        return arg
                    end

                    fn23 = function(arg)
                        if not (arg and arg.Parent) then
                            return
                        end

                        if arg:IsA("Player") then
                            local v22, v23 = tbl12.Char(arg)
                            if v22 == arg.Character then
                                return v22, v23
                            end
                            return
                        end

                        if arg:IsA("BasePart") then
                            return arg, arg
                        end
                        local primaryPart = arg.PrimaryPart

                        if not (primaryPart and primaryPart:IsDescendantOf(arg) and primaryPart.CanQuery and not primaryPart.Anchored) then
                            primaryPart = tbl12.FindNicePart(arg)
                        end

                        if not (primaryPart and primaryPart:IsDescendantOf(arg)) then
                            tbl7.GrabbableParts[arg] = nil
                            primaryPart = arg:FindFirstChildWhichIsA("BasePart", true)
                        end

                        return arg, primaryPart
                    end

                    do
                        local function fn30(arg)
                            local v22 = pairs
                            local collisions = arg.Collisions or {}

                            for k, collision in v22(collisions) do
                                collision.Connection:Disconnect()

                                if k.Parent then
                                    k.CanCollide = collision.Value
                                end
                            end

                            arg.Collisions = nil
                        end

                        fn24 = function(arg)
                            local group = arg.Group

                            if group and group.Noclip then
                                arg.Collisions = arg.Collisions or {}
                                local v22 = ipairs
                                local parts = arg.Parts or {}

                                for _, part4 in v22(parts) do
                                    if not (not part4.Parent or arg.Collisions[part4]) then
                                        arg.Collisions[part4] = {
                                            Value = part4.CanCollide,
                                            Connection = part4:GetPropertyChangedSignal("CanCollide"):Connect(function()
                                                if part4.CanCollide then
                                                    part4.CanCollide = false
                                                end
                                            end),
                                        }

                                        part4.CanCollide = false
                                    end
                                end
                            else
                                fn30(arg)
                            end

                            if not (group and group.Highlight) then
                                if arg.Anchored then
                                    group = anchorSettings
                                else
                                    group = nil
                                end
                            end

                            if group and arg.Model and arg.Model.Parent then
                                if not (arg.Highlight and arg.Highlight.Parent) then
                                    arg.Highlight = Instance.new("Highlight", arg.Model)
                                    arg.Highlight.Name = "AnchorHighlight"
                                    arg.Highlight.Adornee = arg.Model
                                end

                                arg.Highlight.FillColor = group.FillColor
                                arg.Highlight.OutlineColor = group.OutlineColor
                            elseif arg.Highlight then
                                arg.Highlight:Destroy()
                                arg.Highlight = nil
                            end
                        end

                        local function fn31(arg)
                            arg.Position:Destroy()
                            arg.Orientation:Destroy()
                            arg.Attachment:Destroy()

                            if arg.Target then
                                arg.Target:Destroy()
                            end

                            if arg.Part.Parent then
                                arg.Part.CustomPhysicalProperties = arg.Physics
                                arg.Part.Massless = arg.Massless
                                tbl12.ResetVelocity(arg.Part)
                            end
                        end

                        fn25 = function(arg, parent2, cFrame2)
                            if parent2 then
                                local target = arg.Target

                                if not target then
                                    target = Instance.new("Attachment")
                                    target.Name = "GroupAttachment"
                                    arg.Target = target
                                end

                                target.Parent = parent2
                                target.CFrame = cFrame2
                                arg.Position.Attachment1 = target
                                arg.Position.Mode = Enum.PositionAlignmentMode.TwoAttachment
                                arg.Orientation.Attachment1 = target
                                arg.Orientation.Mode = Enum.OrientationAlignmentMode.TwoAttachment
                            elseif arg.Target then
                                arg.Position.Attachment1 = nil
                                arg.Position.Mode = Enum.PositionAlignmentMode.OneAttachment
                                arg.Orientation.Attachment1 = nil
                                arg.Orientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
                                arg.Target:Destroy()
                                arg.Target = nil
                            end
                        end

                        local function fn32(arg)
                            local assemblyRootPart = arg.Root.AssemblyRootPart or arg.Root
                            local v22 = ipairs
                            local parts = arg.Parts or {}
                            local n37 = nil

                            for _, part4 in v22(parts) do
                                local canCollide = part4.Parent and part4.CanCollide

                                if canCollide then
                                    canCollide = (part4.AssemblyRootPart or part4) == assemblyRootPart
                                end

                                if canCollide then
                                    local n38 = part4.Size * 0.5
                                    local cFrame2 = part4.CFrame
                                    local x = n38.X
                                    local y = n38.Y
                                    local z = n38.Z
                                    n37 = math.min(n37 or math.huge, cFrame2.Position.Y - math.abs(cFrame2.RightVector.Y) * x + math.abs(cFrame2.UpVector.Y) * y + math.abs(cFrame2.LookVector.Y) * z)
                                end
                            end

                            return n37
                        end

                        fn26 = function(arg, arg2)
                            local v22 = nil
                            local v23 = nil

                            for k in pairs(arg.Members) do
                                if k.Root and k.Root.Parent then
                                    local v24 = fn32(k)

                                    if v24 and (not v22 or v24 < v22) then
                                        v22 = v24
                                        v23 = k
                                    end
                                end
                            end

                            return v23 or arg2
                        end

                        fn27 = function(arg)
                            local assemblyLinearVelocity = arg.AssemblyLinearVelocity
                            local assemblyAngularVelocity = arg.AssemblyAngularVelocity

                            if assemblyLinearVelocity.Magnitude > 50 then
                                arg.AssemblyLinearVelocity = assemblyLinearVelocity.Unit * 50
                            end

                            if assemblyAngularVelocity.Magnitude > 15 then
                                arg.AssemblyAngularVelocity = assemblyAngularVelocity.Unit * 15
                            end
                        end

                        fn28 = function(arg)
                            local v22 = ipairs
                            local grabConnections = arg.GrabConnections or {}

                            for _, grabConnection in v22(grabConnections) do
                                grabConnection:Disconnect()
                            end

                            arg.GrabConnections = nil
                            arg.Held = nil
                            arg.HeldRoot = nil
                            fn30(arg)

                            for _, connection in ipairs(arg.Connections) do
                                connection:Disconnect()
                            end

                            for _, node in pairs(arg.Nodes) do
                                fn31(node)
                            end

                            table.clear(arg.Connections)
                            table.clear(arg.Nodes)

                            if arg.Highlight then
                                arg.Highlight:Destroy()
                                arg.Highlight = nil
                            end

                            arg.Root = nil
                            arg.Model = nil
                            arg.Parts = nil
                        end

                        fn29 = function(arg, model, root)
                            if arg.Model ~= model then
                                fn28(arg)
                                arg.Model = model

                                local function fn33(descendant)
                                    if descendant:IsA("BasePart") then
                                        arg.Dirty = true
                                    end
                                end

                                arg.Connections[1] = model.DescendantAdded:Connect(fn33)
                                arg.Connections[2] = model.DescendantRemoving:Connect(fn33)
                            end

                            arg.Root = root
                            arg.Dirty = false
                            local parts

                            if model:IsA("BasePart") then
                                parts = { model }
                            else
                                parts = model:QueryDescendants("BasePart")
                            end

                            arg.Parts = parts
                            local v22 = pairs
                            local collisions = arg.Collisions or {}

                            for k, collision in v22(collisions) do
                                if k ~= model and not k:IsDescendantOf(model) then
                                    collision.Connection:Disconnect()

                                    if k.Parent then
                                        k.CanCollide = collision.Value
                                    end

                                    arg.Collisions[k] = nil
                                end
                            end

                            local tbl17 = {}
                            local grabParts = workspace:FindFirstChild("GrabParts")
                            grabParts = grabParts and grabParts:FindFirstChild("GrabPart")
                            grabParts = grabParts and grabParts:FindFirstChild("WeldConstraint")
                            grabParts = grabParts and grabParts.Part1
                            local assemblyRootPart

                            if grabParts and (grabParts == model or grabParts:IsDescendantOf(model)) then
                                assemblyRootPart = grabParts.AssemblyRootPart
                            else
                                assemblyRootPart = nil
                            end

                            for _, part4 in ipairs(parts) do
                                local assemblyRootPart2 = part4.AssemblyRootPart or part4

                                if not assemblyRootPart2.Anchored then
                                    if assemblyRootPart2 == model or assemblyRootPart2:IsDescendantOf(model) then
                                        tbl17[assemblyRootPart2] = true
                                    elseif assemblyRootPart2 == assemblyRootPart then
                                        tbl17[root] = true
                                    end
                                end
                            end

                            for k, node in pairs(arg.Nodes) do
                                if not tbl17[k] then
                                    fn31(node)
                                    arg.Nodes[k] = nil
                                end
                            end

                            for k in pairs(tbl17) do
                                if not arg.Nodes[k] then
                                    local attachment = Instance.new("Attachment", k)
                                    attachment.Name = "AnchorAttachment"
                                    local alignPosition = Instance.new("AlignPosition", k)
                                    alignPosition.Name = "AnchorPosition"
                                    alignPosition.Attachment0 = attachment
                                    alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
                                    alignPosition.ApplyAtCenterOfMass = true
                                    alignPosition.RigidityEnabled = true
                                    alignPosition.MaxForce = math.huge
                                    alignPosition.MaxVelocity = math.huge
                                    alignPosition.Enabled = false
                                    local alignOrientation = Instance.new("AlignOrientation", k)
                                    alignOrientation.Name = "AnchorOrientation"
                                    alignOrientation.Attachment0 = attachment
                                    alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
                                    alignOrientation.RigidityEnabled = true
                                    alignOrientation.MaxTorque = math.huge
                                    alignOrientation.MaxAngularVelocity = math.huge
                                    alignOrientation.Enabled = false

                                    arg.Nodes[k] = {
                                        Part = k,
                                        Attachment = attachment,
                                        Position = alignPosition,
                                        Orientation = alignOrientation,
                                        Offset = root.CFrame:ToObjectSpace(k.CFrame),
                                        Physics = k.CustomPhysicalProperties,
                                        Massless = k.Massless,
                                    }
                                end
                            end

                            if arg.Group then
                                local group = arg.Group
                                group.CollisionDirty = true

                                if not arg.Held and (not group.Driver or group.Driver == arg) then
                                    local v23 = fn26(group, arg)
                                    group.Leader = v23
                                    group.Driver = v23
                                end
                            end

                            fn24(arg)
                        end
                    end
                end

                do
                    local fn30, fn31, fn32

                    do
                        do
                            local function fn33()
                                tbl12.SetRuntimeConnection("Anchors", RunService.Heartbeat, not flag11 and next(objectStates) ~= nil, tbl12.UpdateAnchors)
                            end

                            fn30 = function(arg)
                                local v22 = objectStates[arg]

                                if v22 then
                                    if not (v22.Root and v22.Root.Parent) then
                                        v22 = nil
                                    end

                                    return v22
                                end

                                if arg:IsA("Player") and tbl16[arg.UserId] then
                                    return
                                end
                                local v23, v24 = fn23(arg)
                                if not (v23 and v24 and v24.Parent) or v24.Anchored then
                                    return
                                end
                                local tbl17 = { Target = arg, CFrame = v24.CFrame, Nodes = {}, Connections = {}, RetryAt = 0 }

                                if tbl12.ClearObjectAura then
                                    tbl12.ClearObjectAura(v23)
                                end

                                objectStates[arg] = tbl17
                                fn29(tbl17, v23, v24)

                                if not next(tbl17.Nodes) then
                                    objectStates[arg] = nil
                                    fn28(tbl17)
                                    return
                                end

                                local grabParts = workspace:FindFirstChild("GrabParts")
                                local grabPart = grabParts and grabParts:FindFirstChild("GrabPart")
                                local weldConstraint = grabPart and grabPart:FindFirstChild("WeldConstraint")

                                if weldConstraint and fn22(weldConstraint.Part1) == arg then
                                    tbl12.HandleAnchorGrab(weldConstraint.Part1, grabParts)
                                end

                                fn33()
                                return tbl17
                            end

                            fn31 = function(arg, anchored)
                                if arg.Anchored == anchored then
                                    return
                                end
                                arg.Anchored = anchored
                                local anchored2 = tbl7.Anchored
                                local target = arg.Target
                                local v22

                                if anchored then
                                    v22 = arg
                                else
                                    v22 = nil
                                end

                                anchored2[target] = v22

                                if arg.Target:IsA("Player") then
                                    local v23 = tbl16
                                    local userId = arg.Target.UserId
                                    local v24

                                    if anchored then
                                        v24 = arg
                                    else
                                        v24 = nil
                                    end

                                    v23[userId] = v24
                                end

                                if anchored and arg.Root and arg.Root.Parent then
                                    arg.CFrame = arg.Root.CFrame
                                end

                                if not anchored then
                                    for _, node in pairs(arg.Nodes) do
                                        node.Position.Enabled = false
                                        node.Orientation.Enabled = false

                                        if node.Part.Parent then
                                            node.Part.CustomPhysicalProperties = node.Physics
                                            node.Part.Massless = node.Massless
                                            tbl12.ResetVelocity(node.Part)
                                        end
                                    end
                                end

                                fn24(arg)
                            end

                            fn32 = function(arg)
                                objectStates[arg.Target] = nil
                                tbl7.Anchored[arg.Target] = nil

                                if arg.Target:IsA("Player") then
                                    tbl16[arg.Target.UserId] = nil
                                end

                                fn28(arg)
                                fn33()
                            end
                        end
                    end

                    tbl12.GetObjectTarget = function()
                        local grabParts = workspace:FindFirstChild("GrabParts")
                        local grabPart = grabParts and grabParts:FindFirstChild("GrabPart")
                        grabPart = grabPart and grabPart:FindFirstChild("WeldConstraint")
                        local part1 = grabPart and grabPart.Part1
                        return fn22(part1 or tbl12.GetTarget()), part1 and grabParts
                    end

                    tbl12.SetAnchored = function(arg, anchored)
                        local v22

                        if objectStates[arg] then
                            v22 = arg
                        else
                            v22 = fn22(arg)
                        end

                        if not v22 or anchored and flag11 then
                            return false
                        end
                        local v23 = objectStates[v22]
                        local v24

                        if v23 then
                            v24 = v23
                        elseif anchored then
                            v24 = fn30(v22)
                        else
                            v24 = nil
                        end

                        if not v24 then
                            return false
                        end
                        local group = v24.Group

                        if group then
                            group.Anchored = anchored

                            for k in pairs(group.Members) do
                                fn31(k, anchored)
                            end
                        else
                            fn31(v24, anchored)

                            if not anchored then
                                fn32(v24)
                            end
                        end

                        return true
                    end

                    tbl12.ToggleAnchor = function()
                        local v22 = tbl12.GetObjectTarget()
                        if v22 then
                            return tbl12.SetAnchored(v22, not tbl7.Anchored[v22])
                        end
                    end

                    do
                        local function fn33(arg, arg2, arg3)
                            if objectStates[arg.Target] ~= arg or arg.Held ~= arg2 then
                                return
                            end

                            if arg.HeldRoot and arg.HeldRoot.Parent then
                                arg.CFrame = arg.HeldRoot.CFrame * arg.HeldOffset:Inverse()
                            end

                            if arg.Group then
                                local group = arg.Group
                                local n37 = arg.CFrame * group.Members[arg]:Inverse()

                                for k, member in pairs(group.Members) do
                                    k.CFrame = n37 * member
                                end

                                local v22 = fn26(group, arg)
                                group.Leader = v22
                                group.Driver = v22
                            end

                            arg.Held = nil
                            arg.HeldRoot = nil
                            arg.Dirty = true
                            arg.RetryAt = 0
                            local v22 = ipairs
                            local grabConnections = arg.GrabConnections or {}

                            for _, grabConnection in v22(grabConnections) do
                                grabConnection:Disconnect()
                            end

                            arg.GrabConnections = nil

                            if not flag11 and not arg3 then
                                tbl12.UpdateAnchors()
                            end
                        end

                        tbl12.HandleAnchorGrab = function(heldRoot, held)
                            local v22 = objectStates[fn22(heldRoot)]
                            if not v22 or v22.Held == held then
                                return
                            end
                            tbl12.DisableEndGrabEarly()
                            local v23 = ipairs
                            local grabConnections = v22.GrabConnections or {}

                            for _, grabConnection in v23(grabConnections) do
                                grabConnection:Disconnect()
                            end

                            v22.Held = held
                            v22.HeldRoot = heldRoot
                            v22.HeldOffset = v22.Root.CFrame:ToObjectSpace(heldRoot.CFrame)

                            if v22.Group then
                                v22.Group.Leader = v22
                                v22.Group.Driver = v22
                            end

                            for _, node in pairs(v22.Nodes) do
                                node.Position.Enabled = false
                                node.Orientation.Enabled = false

                                if node.Part.Parent then
                                    node.Part.CustomPhysicalProperties = node.Physics
                                    node.Part.Massless = node.Massless
                                end
                            end

                            v22.GrabConnections = {
                                held.Destroying:Connect(function()
                                    fn33(v22, held)
                                end),
                            }

                            local grabPart = held:FindFirstChild("GrabPart")
                            local weldConstraint = grabPart and grabPart:FindFirstChild("WeldConstraint")

                            if weldConstraint then
                                v22.GrabConnections[2] = weldConstraint:GetPropertyChangedSignal("Part1"):Connect(function()
                                    local target = v22.Target

                                    if fn22(weldConstraint.Part1) ~= target then
                                        fn33(v22, held)
                                    end
                                end)
                            end
                        end

                        local function fn34(arg, arg2, arg3, arg4)
                            local flag12 = arg.HeldRoot and arg4.AssemblyRootPart == arg.HeldRoot.AssemblyRootPart

                            if arg.Held then
                                arg2 = not flag12
                            else
                                arg2 = arg.Anchored or arg2 and arg2.Driver ~= arg

                                if not arg2 then
                                    arg2 = arg4 ~= (arg3.AssemblyRootPart or arg3)
                                end
                            end

                            return flag12, arg2 and not arg4.Anchored
                        end

                        tbl12.UpdateAnchors = function()
                            local now3 = os.clock()

                            for k, v22 in pairs(tbl16) do
                                if not v22.Target.Parent then
                                    local playerByUserId = Players:GetPlayerByUserId(k)

                                    if playerByUserId then
                                        objectStates[v22.Target] = nil
                                        tbl7.Anchored[v22.Target] = nil
                                        fn28(v22)
                                        v22.Target = playerByUserId
                                        v22.RetryAt = 0
                                        objectStates[playerByUserId] = v22
                                        tbl7.Anchored[playerByUserId] = v22
                                    end
                                end
                            end

                            for k, objectState in pairs(objectStates) do
                                local v22, v23 = fn23(k)

                                if not (v22 and v23 and v23.Parent) then
                                    if k:IsA("Player") and (k.Parent or objectState.Anchored) then
                                        if objectState.Root then
                                            fn28(objectState)
                                        end
                                    else
                                        tbl12.RemoveObjectFromGroup(k)

                                        if objectStates[k] then
                                            fn32(objectState)
                                        end
                                    end
                                else
                                    if v22 ~= objectState.Model or v23 ~= objectState.Root or objectState.Dirty and not objectState.Held then
                                        fn29(objectState, v22, v23)
                                    end

                                    if objectState.Held then
                                        local grabPart = objectState.Held:FindFirstChild("GrabPart")
                                        grabPart = grabPart and grabPart:FindFirstChild("WeldConstraint")

                                        if objectState.HeldRoot and objectState.HeldRoot.Parent then
                                            objectState.CFrame = objectState.HeldRoot.CFrame * objectState.HeldOffset:Inverse()
                                        end

                                        if not objectState.Held.Parent or not grabPart or fn22(grabPart.Part1) ~= k then
                                            fn33(objectState, objectState.Held, true)
                                        end
                                    end
                                end
                            end

                            for _, objectGroup in pairs(objectGroups) do
                                if objectGroup.CollisionDirty then
                                    tbl12.UpdateGroupCollisions(objectGroup)
                                end

                                local leader = objectGroup.Leader

                                for k in pairs(objectGroup.Members) do
                                    if k.Held and k.Root and k.Root.Parent then
                                        leader = k
                                        break
                                    end
                                end

                                if leader and leader.Root and leader.Root.Parent and (not objectGroup.Anchored or leader.Held) then
                                    local cFrame2

                                    if leader.Held then
                                        cFrame2 = leader.CFrame
                                    else
                                        cFrame2 = leader.Root.CFrame
                                    end

                                    local n37 = cFrame2 * objectGroup.Members[leader]:Inverse()

                                    for k, member in pairs(objectGroup.Members) do
                                        k.CFrame = n37 * member
                                    end
                                end

                                if leader and not leader.Held and not objectGroup.Anchored then
                                    for k in pairs(objectGroup.Members) do
                                        for k2 in pairs(k.Nodes) do
                                            if k2.Parent then
                                                fn27(k2)
                                            end
                                        end
                                    end
                                end

                                objectGroup.Driver = leader
                            end

                            for k, objectState in pairs(objectStates) do
                                local root = objectState.Root

                                if root and root.Parent then
                                    local group = objectState.Group

                                    if group and group.Driver == objectState and not objectState.Anchored and not objectState.Held then
                                        objectState.CFrame = root.CFrame
                                    end

                                    local anchored = objectState.Anchored or group and group.Highlight

                                    if anchored then
                                        anchored = not (objectState.Highlight and objectState.Highlight.Parent)
                                    end

                                    if anchored then
                                        fn24(objectState)
                                    end

                                    local tbl17 = nil

                                    for k2 in pairs(objectState.Nodes) do
                                        if k2.Parent then
                                            local v22, flag12 = fn34(objectState, group, root, k2)
                                            local flag13 = (k2.AssemblyRootPart or k2) == k2 or v22

                                            if flag13 then
                                                flag12 = group ~= nil or flag12
                                            else
                                                flag12 = flag13
                                            end

                                            if flag12 and not fn21(k2) then
                                                tbl17 = tbl17 or {}
                                                tbl17[#tbl17 + 1] = k2
                                            end
                                        end
                                    end

                                    if tbl17 then
                                        for _, node in pairs(objectState.Nodes) do
                                            node.Position.Enabled = false
                                            node.Orientation.Enabled = false
                                        end

                                        if not objectState.Acquiring and now3 >= objectState.RetryAt then
                                            objectState.Acquiring = true

                                            task.spawn(function()
                                                local model = objectState.Model

                                                local function fn35(arg)
                                                    return objectStates[k] == objectState and objectState.Model == model and (not arg or objectState.Nodes[arg] ~= nil)
                                                end

                                                for _, v22 in ipairs(tbl17) do
                                                    if fn35() then
                                                        if v22.Parent and fn35(v22) and not fn21(v22) then
                                                            if pcall(tbl12.SNO, v22, 0.75, function()
                                                                    return fn35(v22)
                                                                end) then
                                                                continue
                                                            end
                                                        else
                                                            continue
                                                        end
                                                    end

                                                    break
                                                end

                                                objectState.Acquiring = false
                                                objectState.RetryAt = os.clock() + 0.25
                                            end)
                                        end
                                    else
                                        for k2, node in pairs(objectState.Nodes) do
                                            if not k2.Parent then
                                                objectState.Dirty = true
                                            else
                                                local v22, v23 = fn34(objectState, group, root, k2)

                                                if (k2.AssemblyRootPart or k2) ~= k2 and not v22 then
                                                    objectState.Dirty = true
                                                elseif not v23 then
                                                    node.Position.Enabled = false
                                                    node.Orientation.Enabled = false
                                                    fn25(node)

                                                    if k2.CustomPhysicalProperties ~= node.Physics then
                                                        k2.CustomPhysicalProperties = node.Physics
                                                    end

                                                    if k2.Massless ~= node.Massless then
                                                        k2.Massless = node.Massless
                                                    end
                                                else
                                                    local physics = node.Physics
                                                    local massless = node.Massless

                                                    if k2.CustomPhysicalProperties ~= physics then
                                                        k2.CustomPhysicalProperties = physics
                                                    end

                                                    if k2.Massless ~= massless then
                                                        k2.Massless = massless
                                                    end

                                                    local n37 = objectState.CFrame * node.Offset
                                                    local flag12 = objectState.Anchored == true

                                                    if flag12 then
                                                        flag12 = not (group and group.Driver and group.Driver.Held)
                                                    end

                                                    local driver = not flag12 and group and group.Driver
                                                    local heldRoot

                                                    if not driver then
                                                        heldRoot = nil
                                                    elseif driver.HeldRoot and driver.HeldRoot.Parent then
                                                        heldRoot = driver.HeldRoot
                                                    else
                                                        heldRoot = driver.Root
                                                    end

                                                    if heldRoot and heldRoot.Parent then
                                                        local v24 = group.Members[objectState]
                                                        local n38 = group.Members[driver]:Inverse() * v24 * node.Offset

                                                        if heldRoot == driver.HeldRoot then
                                                            n38 = driver.HeldOffset:Inverse() * n38
                                                        end

                                                        fn25(node, heldRoot, n38)
                                                    else
                                                        fn25(node)
                                                        node.Position.Position = n37.Position
                                                        node.Orientation.CFrame = n37.Rotation
                                                    end

                                                    node.Position.Enabled = v23
                                                    node.Orientation.Enabled = v23

                                                    if flag12 then
                                                        local flag13 = math.floor(now3 * 15) % 2 == 0
                                                        local vector3

                                                        if flag13 then
                                                            vector3 = Vector3.new(0, 0.002, 0)
                                                        else
                                                            vector3 = -vector
                                                        end

                                                        k2.CFrame = n37 + vector3
                                                        local vector4

                                                        if flag13 then
                                                            vector4 = Vector3.new(0, 0.05, 0)
                                                        else
                                                            vector4 = -vector2
                                                        end

                                                        k2.AssemblyLinearVelocity = vector4
                                                        k2.AssemblyAngularVelocity = Vector3.zero
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end

                    tbl12.ClearAnchors = function()
                        for _, objectGroup in pairs(objectGroups) do
                            objectGroup.Anchored = false
                        end

                        for _, objectState in pairs(objectStates) do
                            fn31(objectState, false)

                            if not objectState.Group then
                                fn32(objectState)
                            end
                        end
                    end

                    tbl12.UpdateAnchorColors = function()
                        for _, v22 in pairs(tbl7.Anchored) do
                            fn24(v22)
                        end
                    end

                    tbl12.UpdateGroupCollisions = function(arg)
                        if arg.CollisionFolder then
                            arg.CollisionFolder:Destroy()
                        end

                        arg.CollisionFolder = nil
                        arg.CollisionDirty = false
                        if arg.Deleting or not next(arg.Members) then
                            return
                        end
                        local folder2 = Instance.new("Folder", workspace)
                        local tbl17 = {}
                        folder2.Name = "ObjectGroupCollisions"
                        arg.CollisionFolder = folder2

                        for k in pairs(arg.Members) do
                            local v22 = ipairs
                            local parts = k.Parts or {}

                            for _, part4 in v22(parts) do
                                if part4.Parent then
                                    for _, v23 in ipairs(tbl17) do
                                        if v23.State ~= k then
                                            local noCollisionConstraint = Instance.new("NoCollisionConstraint")
                                            noCollisionConstraint.Part0 = part4
                                            noCollisionConstraint.Part1 = v23.Part
                                            noCollisionConstraint.Parent = folder2
                                        end
                                    end

                                    tbl17[#tbl17 + 1] = { Part = part4, State = k }
                                end
                            end
                        end
                    end

                    tbl12.UpdateObjectGroup = function(arg)
                        for k in pairs(arg.Members) do
                            fn24(k)
                        end
                    end

                    tbl12.RefreshObjectGroups = function()
                        if flag11 then
                            return
                        end
                        local tbl17 = {}

                        for k in pairs(objectGroups) do
                            tbl17[#tbl17 + 1] = k
                        end

                        table.sort(tbl17, function(arg, arg2)
                            return objectGroups[arg].Index < objectGroups[arg2].Index
                        end)

                        local objectGroup = options.ObjectGroup
                        local objectGroup2 = tbl9.ObjectGroup

                        if objectGroup then
                            objectGroup:SetValues(tbl17)
                            local v22 = objectGroup
                            local setValue = v22.SetValue

                            if not objectGroups[objectGroup2] then
                                objectGroup2 = nil
                            end

                            setValue(v22, objectGroup2)
                        end

                        local v22 = objectGroups[tbl9.ObjectGroup]
                        local objects = 0

                        if v22 then
                            for k in pairs(v22.Members) do
                                objects += 1
                            end
                        end

                        if tbl9.ObjectGroupLabel then
                            tbl9.ObjectGroupLabel:SetText("Objects: " .. objects)
                        end
                    end

                    tbl12.CreateObjectGroup = function()
                        n36 += 1
                        local objectGroup = "Group " .. n36

                        objectGroups[objectGroup] = {
                            Name = objectGroup,
                            Index = n36,
                            Members = {},
                            Anchored = false,
                            Noclip = false,
                            Highlight = false,
                            FillColor = anchorSettings.FillColor,
                            OutlineColor = anchorSettings.OutlineColor,
                        }

                        tbl9.ObjectGroup = objectGroup
                        tbl12.RefreshObjectGroups()
                    end

                    tbl12.RemoveObjectFromGroup = function(arg)
                        if not objectStates[arg] then
                            arg = fn22(arg) or arg
                        end

                        local v22 = objectStates[arg]
                        local group = v22 and v22.Group
                        if not group then
                            return false
                        end
                        group.Members[v22] = nil
                        v22.Group = nil
                        tbl12.UpdateGroupCollisions(group)
                        fn24(v22)

                        if group.Leader == v22 then
                            group.Leader = next(group.Members)
                        end

                        if group.Driver == v22 then
                            group.Driver = group.Leader
                        end

                        if not v22.Anchored then
                            fn32(v22)
                        end

                        tbl12.RefreshObjectGroups()
                        return true
                    end

                    tbl12.AddObjectToGroup = function()
                        if flag11 then
                            return
                        end
                        local v22 = tbl12.GetObjectTarget()
                        local v23 = objectGroups[tbl9.ObjectGroup]
                        if not v23 then
                            return fn18("Select an object group first.")
                        end

                        if not v22 or v22:IsA("Player") then
                            return fn18("Grab a movable toy first.")
                        end
                        local v24 = fn30(v22)
                        if not v24 then
                            return fn18("This object cannot be grouped.")
                        end

                        if v24.Group == v23 then
                            return
                        end

                        if v24.Group then
                            return fn18("Remove this object from its current group first.")
                        end
                        local leader = v23.Leader

                        if leader then
                            leader = not (v23.Leader.Root and v23.Leader.Root.Parent)
                        end

                        if leader then
                            tbl12.RemoveObjectFromGroup(v23.Leader.Target)
                        end

                        v23.Leader = v23.Leader or v24
                        local leader2 = v23.Leader
                        local n37

                        if v23.Members[leader2] then
                            n37 = leader2.Root.CFrame * v23.Members[leader2]:Inverse()
                        else
                            n37 = v24.Root.CFrame
                        end

                        v23.Members[v24] = n37:ToObjectSpace(v24.Root.CFrame)
                        v24.Group = v23

                        if not v23.Driver then
                            local v25 = fn26(v23, v24)
                            v23.Leader = v25
                            v23.Driver = v25
                        end

                        tbl12.UpdateGroupCollisions(v23)

                        if v23.Anchored or v24.Anchored then
                            v23.Anchored = true

                            for k in pairs(v23.Members) do
                                fn31(k, true)
                            end
                        end

                        fn24(v24)
                        tbl12.RefreshObjectGroups()
                    end

                    tbl12.DeleteObjectGroup = function(arg)
                        local v22 = objectGroups[arg]
                        if not v22 then
                            return
                        end
                        v22.Deleting = true

                        while next(v22.Members) do
                            tbl12.RemoveObjectFromGroup(next(v22.Members).Target)
                        end

                        if v22.CollisionFolder then
                            v22.CollisionFolder:Destroy()
                        end

                        objectGroups[arg] = nil
                        tbl12.RefreshObjectGroups()
                    end

                    tbl12.ReleaseObject = function(arg)
                        if not objectStates[arg] then
                            arg = fn22(arg) or arg
                        end

                        tbl12.RemoveObjectFromGroup(arg)
                        local v22 = objectStates[arg]

                        if v22 then
                            fn32(v22)
                        end
                    end
                end

                do
                    do
                        tbl12.ClearObjectGroups = function()
                            for k in pairs(objectGroups) do
                                tbl12.DeleteObjectGroup(k)
                            end
                        end

                        tbl12.BananaRagdoll = function(arg)
                            local v22, v23, v24 = tbl12.Char()
                            local rightLeg, v25, v26 = tbl12.Char(arg)
                            rightLeg = rightLeg and rightLeg:FindFirstChild("Right Leg")

                            if rightLeg and v25 and v26 and v26.Health > 0 and v23 and v24.Health > 0 and tbl12.GetMagnitude(v25, workspace.SpawnLocation) < 3000 then
                                local rscBanana = v17:FindFirstChild("RSCBanana") or tbl12.SpawnToy("FoodBanana")
                                local weight = rscBanana and rscBanana:WaitForChild("Weight", 0.25)
                                local hitboxPart = weight and rscBanana:WaitForChild("HitboxPart", 0.25)
                                local main = hitboxPart and rscBanana:WaitForChild("Main", 0.25)
                                if not main or not tbl12.MakeFoodEaten(rscBanana, true) or not v25 then
                                    return tbl12.DestroyToy(rscBanana)
                                end

                                if weight.ReceiveAge ~= 0 then
                                    if not tbl12.SNO(hitboxPart) then
                                        return tbl12.DestroyToy(rscBanana)
                                    end
                                    tbl12.RNO(hitboxPart)
                                end

                                if rscBanana.Name ~= "RSCBanana" then
                                    for _, child in pairs(rscBanana:GetChildren()) do
                                        if child:IsA("BasePart") then
                                            child.CanCollide = false
                                            child.CanTouch = true
                                            child.Transparency = 1
                                        end
                                    end

                                    rscBanana.Name = "RSCBanana"
                                end

                                local now3 = tick()

                                while tick() - now3 <= 0.075 do
                                    main.CFrame = rightLeg.CFrame
                                    main.Velocity = Vector3.new(0.1, 0.1, 0.1)
                                    RunService.Heartbeat:Wait()
                                    tbl12.ResetVelocity(main)
                                end
                            end
                        end

                        tbl12.MakeBlack = function(arg)
                            local v22, v23, v24 = tbl12.Char()
                            local v25, v26, v27 = tbl12.Char(arg)

                            if v24 and v24.Health > 0 and v23 and v26 and v27 and v27.Health > 0 and tbl12.GetMagnitude(v26, workspace.SpawnLocation) < 3000 and (not localPlayer.InPlot.Value or tbl9.IsBarrierBroken) then
                                local rscOven = v17:FindFirstChild("RSCOven") or tbl12.SpawnToy("OvenDarkGray")
                                if not rscOven then
                                    return
                                end
                                local buttonOven = rscOven:WaitForChild("ButtonOven", 0.25)
                                if not buttonOven then
                                    return tbl12.DestroyToy(rscOven)
                                end
                                local main = rscOven:WaitForChild("Main", 0.25)
                                if not main then
                                    return tbl12.DestroyToy(rscOven)
                                end
                                local v28 = tbl12.FindNicePart(rscOven)
                                if not tbl12.SNO(v28) then
                                    return tbl12.DestroyToy(rscOven)
                                end

                                if buttonOven.Transparency ~= 1 then
                                    main.CFrame = v23.CFrame * CFrame.new(0, 5, 0)
                                    task.wait(0.15)
                                    tbl12.Grab(buttonOven)
                                    task.wait(0.15)
                                end

                                if rscOven.Name ~= "RSCOven" then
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
