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

