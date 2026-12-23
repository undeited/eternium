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
