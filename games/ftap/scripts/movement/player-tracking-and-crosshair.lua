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
                                        elseif exitTo == 31 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 32 then
                                            fn23()
                                            continue
                                        elseif exitTo == 33 then
                                            if tbl16 == v27 then
                                                fn22()
                                            end

                                            fn21(v26)
                                            continue
                                        elseif exitTo == 34 then
                                            flag19 = v26.Sit and seat.Occupant == v26
                                            flag20 = not flag19

                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            if flag20 then
                                                fn21(v26)
                                            end

                                            continue
                                        elseif exitTo == 35 then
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
                                        elseif exitTo == 36 then
                                            if tbl16 == v27 then
                                                fn23()
                                            end

                                            fn21(v26)
                                            continue
                                        end
                                    end
                                end

                                break
                            end
                        end

                        tbl12.SetGucciAntiGrab = function(arg)
                            tbl8.GucciAntiGrab = arg and not flag11
                            if not tbl8.GucciAntiGrab then
                                fn23()
                                return
                            end

                            if flag12 then
                                return
                            end
                            flag12 = true

                            task.spawn(function()
                                local ok, result = pcall(fn24)
                                fn23()
                                flag12 = nil

                                if not ok then
                                    if not flag11 then
                                        toggles.GucciAntiGrab:SetValue(false)
                                    end
                                end
                            end)
                        end
                    end
                end

                do
                    local espConfig, tbl16, tbl17, obj, fn21, fn22

                    do
                        tbl12.IsWaitingPCLD = function(arg)
                            return arg and arg.Position == Vector3.zero
                        end

                        tbl12.ClearPCLDAssignment = function(arg, arg2)
                            if not arg2 then
                                return
                            end
                            local player = arg2 and arg2.Player

                            if player and tbl7.PCLD[player] == arg then
                                tbl7.PCLD[player] = nil
                            end

                            table.clear(arg2)
                            arg2.Hits = 0

                            if arg and arg.Parent then
                                arg:SetAttribute("CurrentlyAssignedTo", nil)
                            end

                            if tbl8.PCLDESP and tbl12.UpdatePCLDESP then
                                tbl12.UpdatePCLDESP(arg)
                            end
                        end

                        tbl12.UpdatePCLDAssignments = function()
                            local pcldTracker = tbl7.PCLDTracker
                            local players = pcldTracker.Players
                            local positions = pcldTracker.Positions
                            table.clear(players)
                            table.clear(positions)
                            local flag12 = false

                            for k in tbl7.PCLDParts, nil, nil do
                                local v23 = pcldTracker.PartStates[k]
                                local flag13 = k.Parent and k.Name == "PlayerCharacterLocationDetector" and not tbl12.IsWaitingPCLD(k)

                                if flag13 then
                                    flag13 = not v23 or not v23.Player or v23.Player.Parent ~= Players
                                end

                                if flag13 then
                                    flag12 = true
                                    break
                                end
                            end

                            if flag12 then
                                for _, v23 in ipairs(tbl7.PlayerList) do
                                    local v24, v25, v26 = tbl12.Char(v23)

                                    if v25 and v26 and v26.Health > 0 then
                                        players[#players + 1] = v23
                                        positions[#positions + 1] = v25.Position
                                    end
                                end
                            end

                            for k in tbl7.PCLDParts, nil, nil do
                                if not k.Parent or k.Name ~= "PlayerCharacterLocationDetector" then
                                    local v23 = pcldTracker.PartStates[k]

                                    if v23 then
                                        tbl12.ClearPCLDAssignment(k, v23)
                                    end

                                    pcldTracker.PartStates[k] = nil
                                    tbl7.PCLDParts[k] = nil
                                else
                                    local tbl18 = pcldTracker.PartStates[k]

                                    if not tbl18 then
                                        tbl18 = { Hits = 0 }
                                        pcldTracker.PartStates[k] = tbl18
                                    end

                                    if tbl12.IsWaitingPCLD(k) then
                                        if tbl18.Player or tbl18.Candidate or tbl18.Hits ~= 0 or k:GetAttribute("CurrentlyAssignedTo") ~= nil then
                                            tbl12.ClearPCLDAssignment(k, tbl18)
                                        end
                                    else
                                        if tbl8.PCLDESP and tbl12.CreatePCLDESP then
                                            tbl12.CreatePCLDESP(k)
                                        end

                                        local position, huge, huge2, v23, n36, v24, v25, v26, flag13, pcldesp, updatePCLDESP

                                        if tbl18.Player then
                                            if tbl18.Player.Parent == Players then
                                                tbl7.PCLD[tbl18.Player] = k

                                                if tbl8.PCLDESP and tbl12.UpdatePCLDESP then
                                                    tbl12.UpdatePCLDESP(k)
                                                end
                                            else
                                                tbl12.ClearPCLDAssignment(k, tbl18)
                                                position = k.Position
                                                huge = math.huge
                                                huge2 = math.huge
                                                v23 = nil

                                                for i, player in ipairs(players) do
                                                    n36 = position - positions[i]
                                                    v24 = n36:Dot(n36)

                                                    if v24 < huge then
                                                        huge2 = huge
                                                        v23 = player
                                                        huge = v24
                                                    elseif v24 < huge2 then
                                                        huge2 = v24
                                                    end
                                                end

                                                v25 = math.sqrt(huge)
                                                v26 = math.sqrt(huge2)
                                                flag13 = v23 and not tbl7.PCLD[v23] and v25 <= pcldTracker.MaxDistance and v26 - v25 >= pcldTracker.MinMargin

                                                if flag13 then
                                                    if tbl18.Candidate == v23 then
                                                        tbl18.Hits = tbl18.Hits + 1
                                                    else
                                                        tbl18.Candidate = v23
                                                        tbl18.Hits = 1
                                                    end

                                                    if tbl18.Hits >= pcldTracker.Confirmations then
                                                        tbl18.Player = v23
                                                        tbl18.Candidate = nil
                                                        tbl18.Hits = 0
                                                        tbl7.PCLD[v23] = k
                                                        k:SetAttribute("CurrentlyAssignedTo", v23.Name)
                                                        pcldesp = tbl8.PCLDESP
                                                        updatePCLDESP = pcldesp and tbl12.UpdatePCLDESP

                                                        if updatePCLDESP then
                                                            tbl12.UpdatePCLDESP(k)
                                                        end
                                                    end
                                                else
                                                    tbl18.Candidate = nil
                                                    tbl18.Hits = 0
                                                end
                                            end
                                        else
                                            position = k.Position
                                            huge = math.huge
                                            huge2 = math.huge
                                            v23 = nil

                                            for i, player in ipairs(players) do
                                                n36 = position - positions[i]
                                                v24 = n36:Dot(n36)

                                                if v24 < huge then
                                                    huge2 = huge
                                                    v23 = player
                                                    huge = v24
                                                elseif v24 < huge2 then
                                                    huge2 = v24
                                                end
                                            end

                                            v25 = math.sqrt(huge)
                                            v26 = math.sqrt(huge2)
                                            flag13 = v23 and not tbl7.PCLD[v23] and v25 <= pcldTracker.MaxDistance and v26 - v25 >= pcldTracker.MinMargin

                                            if flag13 then
                                                if tbl18.Candidate == v23 then
                                                    tbl18.Hits = tbl18.Hits + 1
                                                else
                                                    tbl18.Candidate = v23
                                                    tbl18.Hits = 1
                                                end

                                                if tbl18.Hits >= pcldTracker.Confirmations then
                                                    tbl18.Player = v23
                                                    tbl18.Candidate = nil
                                                    tbl18.Hits = 0
                                                    tbl7.PCLD[v23] = k
                                                    k:SetAttribute("CurrentlyAssignedTo", v23.Name)
                                                    pcldesp = tbl8.PCLDESP
                                                    updatePCLDESP = pcldesp and tbl12.UpdatePCLDESP

                                                    if updatePCLDESP then
                                                        tbl12.UpdatePCLDESP(k)
                                                    end
                                                end
                                            else
                                                tbl18.Candidate = nil
                                                tbl18.Hits = 0
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        tbl12.DetectPCLD = function(arg)
                            return tbl7.PCLD[arg]
                        end

                        espConfig = tbl7.ESPConfig

                        do
                            local tbl18 = {}

                            tbl16 = {
                                Players = espConfig.Player.Objects,
                                PCLDs = espConfig.Server.Objects,
                                Stickies = espConfig.Sticky.Objects,
                                BlackHoles = espConfig.Blackhole.Objects,
                            }

                            tbl17 = {}
                            local obj2 = setmetatable({}, { __mode = "k" })
                            obj = setmetatable({}, { __mode = "k" })
                            local obj3 = setmetatable({}, { __mode = "k" })

                            local function fn23(arg)
                                if typeof(arg) == "Instance" then
                                    arg:Destroy()
                                end
                            end

                            fn21 = function(arg, arg2, arg3)
                                if arg[arg2] ~= arg3 then
                                    return
                                end
                                arg[arg2] = nil
                                local v23 = ipairs
                                local connections = arg3.Connections or {}

                                for _, connection in v23(connections) do
                                    connection:Disconnect()
                                end

                                local v24 = ipairs
                                local instances = arg3.Instances or {}

                                for _, instance in v24(instances) do
                                    fn23(instance)
                                end
                            end

                            tbl12.GetFont = function(arg)
                                local str5 = arg or "Arial"
                                if tbl18[str5] then
                                    return tbl18[str5]
                                end
                                local str6 = str5:gsub("|?Bold$", "")
                                local flag12 = str5:match("Bold$") ~= nil

                                local ok, result = pcall(function()
                                    return Enum.Font[str6]
                                end)

                                if not (ok and result) then
                                    result = Enum.Font.Arial
                                end

                                local bold

                                if flag12 then
                                    bold = Enum.FontWeight.Bold
                                else
                                    bold = Enum.FontWeight.Regular
                                end

                                local font = Font.new(Font.fromEnum(result).Family, bold)
                                tbl18[str5] = font
                                return font
                            end

                            tbl12.GetPlayerIcon = function(arg, arg2)
                                local ok, result = pcall(function()
                                    return Players:GetUserThumbnailAsync(arg.UserId, Enum.ThumbnailType.AvatarBust, Enum.ThumbnailSize["Size" .. (arg2 or "48x48")])
                                end)

                                local v23

                                if ok then
                                    v23 = result
                                else
                                    v23 = nil
                                end

                                return v23
                            end

                            fn22 = function(arg, arg2)
                                if obj3[arg2.Player] == arg2 then
                                    obj3[arg2.Player] = nil
                                end

                                fn21(tbl16.Players, arg, arg2)
                            end

                            tbl12.UpdatePlayerESP = function(arg)
                                local v23 = tbl16.Players[arg]
                                local player = espConfig.Player
                                if not v23 then
                                    return
                                end

                                if not (arg.Parent and v23.Player.Parent and v23.Head.Parent and v23.Highlight.Parent and v23.Billboard.Parent) then
                                    return fn22(arg, v23)
                                end
                                local playerESP = tbl8.PlayerESP
                                v23.Highlight.FillColor = player.FillColor
                                v23.Highlight.OutlineColor = Color3.new(1, 0, 0)
                                v23.Highlight.FillTransparency = 1
                                v23.Highlight.OutlineTransparency = player.OutlineTransparency
                                v23.Highlight.Enabled = playerESP and player.HighlightEnabled
                                v23.Billboard.StudsOffset = Vector3.new(0, player.NameYOffset, 0)
                                v23.Billboard.Enabled = playerESP and player.NameEnabled
                                v23.Icon.Size = UDim2.fromOffset(player.NameIconSize, player.NameIconSize)
                                v23.Icon.Visible = player.NameShowIcon and v23.Thumbnail ~= nil
                                v23.Label.TextSize = player.NameSize
                                v23.Label.TextColor3 = player.NameColor
                                v23.Label.TextTransparency = player.NameTransparency
                                v23.Label.TextStrokeColor3 = player.NameOutlineColor
                                v23.Label.TextStrokeTransparency = player.NameOutlineTransparency
                                v23.Label.FontFace = tbl12.GetFont(player.NameFont)
                            end

                            tbl12.RemovePlayerESP = function(arg)
                                local v23 = obj[arg]

                                if v23 then
                                    v23:Disconnect()
                                end

                                local v24 = obj2
                                obj[arg] = nil
                                v24[arg] = nil

                                for k, player in pairs(tbl16.Players) do
                                    if player.Player == arg then
                                        fn22(k, player)
                                    end
                                end
                            end

                            tbl12.CreatePlayerESP = function(arg)
                                local v23 = obj2[arg]
                                if v23 then
                                    task.spawn(v23, arg.Character)
                                    return
                                end
                                local v24 = nil

                                task.spawn(function()
                                    v24 = tbl12.GetPlayerIcon(arg)
                                    local v25 = obj3[arg]

                                    if v25 then
                                        v25.Thumbnail = v24

                                        if v24 and v25.Icon.Image ~= v24 then
                                            v25.Icon.Image = v24
                                        end

                                        tbl12.UpdatePlayerESP(v25.Character)
                                    end
                                end)

                                task.spawn(function()
                                    local lastUrl = nil
                                    while not flag11 and arg.Parent do
                                        task.wait(30)
                                        local entryRef = obj3[arg]
                                        if flag11 or not arg.Parent or not entryRef then
                                            continue
                                        end

                                        local okReq, body = pcall(game.HttpGet, game, string.format(
                                            "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=48x48&format=Png&isCircular=false",
                                            arg.UserId
                                        ))
                                        if okReq and type(body) == "string" then
                                            local okDec, decoded = pcall(function()
                                                return game:GetService("HttpService"):JSONDecode(body)
                                            end)
                                            local url = okDec and type(decoded) == "table" and decoded.data and decoded.data[1] and decoded.data[1].imageUrl

                                            if url and url ~= lastUrl then
                                                if lastUrl ~= nil and entryRef.Icon and entryRef.Icon.Parent then
                                                    local newIcon = tbl12.GetPlayerIcon(arg)
                                                    if newIcon then
                                                        entryRef.Thumbnail = newIcon
                                                        entryRef.Icon.Image = newIcon
                                                    end
                                                end
                                                lastUrl = url
                                            end
                                        end
                                    end
                                end)

                                local function fn24(character)
                                    if flag11 or not tbl8.PlayerESP or not character then
                                        return
                                    end

                                    if tbl16.Players[character] then
                                        return
                                    end
                                    local head = character:WaitForChild("Head", 5)
                                    if not head or flag11 or not tbl8.PlayerESP or not character.Parent then
                                        return
                                    end
                                    local clone = highlight:Clone()
                                    clone.Adornee = character
                                    clone.Parent = character
                                    local billboardGui = Instance.new("BillboardGui")
                                    billboardGui.Enabled = false
                                    billboardGui.Adornee = head
                                    billboardGui.Size = UDim2.fromOffset(200, 150)
                                    billboardGui.SizeOffset = Vector2.new(0, 0.5)
                                    billboardGui.AlwaysOnTop = true
                                    billboardGui.Parent = screenGui
                                    local uiListLayout = Instance.new("UIListLayout")
                                    uiListLayout.FillDirection = Enum.FillDirection.Vertical
                                    uiListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                                    uiListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
                                    uiListLayout.Parent = billboardGui
                                    local imageLabel = Instance.new("ImageLabel")
                                    imageLabel.BackgroundTransparency = 1
                                    imageLabel.Size = UDim2.fromOffset(35, 35)
                                    imageLabel.ScaleType = Enum.ScaleType.Crop
                                    imageLabel.Image = v24 or ""
                                    imageLabel.Parent = billboardGui
                                    local textLabel = Instance.new("TextLabel")
                                    textLabel.BackgroundTransparency = 1
                                    textLabel.Size = UDim2.new(1, 0, 0, 0)
                                    textLabel.AutomaticSize = Enum.AutomaticSize.Y
                                    textLabel.TextStrokeTransparency = 0
                                    textLabel.TextXAlignment = Enum.TextXAlignment.Center
                                    textLabel.TextYAlignment = Enum.TextYAlignment.Top
                                    textLabel.Text = tbl12.FormatPlayer(arg, true)
                                    textLabel.Parent = billboardGui

                                    local tbl19 = {
                                        Character = character,
                                        Player = arg,
                                        Head = head,
                                        Highlight = clone,
                                        Billboard = billboardGui,
                                        Icon = imageLabel,
                                        Label = textLabel,
                                        Thumbnail = v24,
                                        Connections = {},
                                        Instances = { billboardGui, clone },
                                    }

                                    tbl16.Players[character] = tbl19
                                    obj3[arg] = tbl19

                                    tbl19.Connections[1] = character.AncestryChanged:Connect(function(child, parent2)
                                        if not parent2 then
                                            fn22(character, tbl19)
                                        end
                                    end)

                                    tbl12.UpdatePlayerESP(character)
                                end

                                obj2[arg] = fn24
                                obj[arg] = arg.CharacterAdded:Connect(fn24)
                                task.spawn(fn24, arg.Character)
                            end
                        end
                    end

                    local fn23, fn24

                    do
                        fn23 = function(arg, arg2)
                            tbl17[arg2] = nil
                            fn21(tbl16.PCLDs, arg, arg2)

                            if tbl12.SetSmoothPCLDConnection then
                                tbl12.SetSmoothPCLDConnection()
                            end
                        end

                        tbl12.UpdatePCLDESP = function(arg)
                            local v23 = tbl16.PCLDs[arg]
                            local server = espConfig.Server
                            if not v23 then
                                return
                            end

                            if not (arg.Parent and v23.Clone.Parent and v23.Box.Parent and v23.Billboard.Parent) then
                                return fn23(arg, v23)
                            end
                            local v24 = tbl12.IsWaitingPCLD(arg)
                            v23.Waiting = v24
                            v23.Box.Color3 = server.OutlineColor
                            v23.Box.SurfaceColor3 = server.FillColor
                            v23.Box.Transparency = server.OutlineTransparency
                            v23.Box.SurfaceTransparency = server.FillTransparency
                            v23.Box.LineThickness = server.OutlineThickness
                            v23.Box.Visible = tbl8.PCLDESP and not v24
                            local player = tbl7.PCLDTracker.PartStates[arg]
                            player = player and player.Player
                            local value = player and select(2, tbl12.Char(player))
                            value = value and value.Position - arg.Position
                            local flag12 = server.NameEnabled and tbl8.PCLDESP and not v24 and value and value:Dot(value) >= server.NameDistance * server.NameDistance
                            v23.Billboard.StudsOffset = Vector3.new(0, server.NameYOffset, 0)
                            v23.Billboard.Enabled = flag12 == true
                            if not flag12 then
                                return
                            end

                            if v23.CachedPlayer ~= player then
                                v23.CachedPlayer = player
                                v23.CachedName = tbl12.FormatPlayer(player, true, true)
                            end

                            v23.NameLabel.Text = v23.CachedName
                            v23.NameLabel.TextSize = server.NameSize
                            v23.NameLabel.TextColor3 = server.NameColor
                            v23.NameLabel.TextTransparency = server.NameTransparency
                            v23.NameLabel.TextStrokeColor3 = server.NameOutlineColor
                            v23.NameLabel.TextStrokeTransparency = server.NameOutlineTransparency
                            v23.NameLabel.FontFace = tbl12.GetFont(server.NameFont)
                        end

                        tbl12.CreatePCLDESP = function(arg)
                            if not arg or not arg.Parent or arg.Name ~= "PlayerCharacterLocationDetector" or tbl12.IsWaitingPCLD(arg) then
                                return
                            end
                            tbl7.PCLDParts[arg] = true
                            if tbl16.PCLDs[arg] then
                                return
                            end
                            local clone = arg:Clone()
                            clone:ClearAllChildren()
                            clone.Name = "SmoothPCLD"
                            clone.CFrame = arg.CFrame
                            clone.Anchored = true
                            clone.CanCollide = false
                            clone.CanTouch = false
                            clone.CanQuery = false
                            clone.CastShadow = false
                            clone.Transparency = 1
                            clone.Parent = arg.Parent
                            local clone2 = selectionBox:Clone()
                            clone2.Adornee = clone
                            clone2.Visible = not tbl12.IsWaitingPCLD(arg)
                            clone2.Parent = clone
                            local billboardGui = Instance.new("BillboardGui")
                            billboardGui.Enabled = false
                            billboardGui.Adornee = clone
                            billboardGui.Size = UDim2.fromOffset(200, 150)
                            billboardGui.SizeOffset = Vector2.new(0, 0.5)
                            billboardGui.AlwaysOnTop = true
                            billboardGui.Parent = screenGui
                            local textLabel = Instance.new("TextLabel")
                            textLabel.BackgroundTransparency = 1
                            textLabel.Size = UDim2.new(1, 0, 0, 0)
                            textLabel.AutomaticSize = Enum.AutomaticSize.Y
                            textLabel.Position = UDim2.fromScale(0, 1)
                            textLabel.AnchorPoint = Vector2.new(0, 1)
                            textLabel.TextStrokeTransparency = 0
                            textLabel.TextXAlignment = Enum.TextXAlignment.Center
                            textLabel.TextYAlignment = Enum.TextYAlignment.Top
                            textLabel.Parent = billboardGui
                            local now3 = tick()

                            local tbl18 = {
                                Part = arg,
                                Clone = clone,
                                Box = clone2,
                                Billboard = billboardGui,
                                NameLabel = textLabel,
                                From = clone.CFrame,
                                Target = arg.CFrame,
                                StartedAt = now3,
                                LastUpdate = now3,
                                Duration = 0.32,
                                Waiting = false,
                                Moving = false,
                                Connections = {},
                                Instances = { billboardGui, clone },
                            }

                            tbl16.PCLDs[arg] = tbl18

                            tbl18.Connections[1] = arg:GetPropertyChangedSignal("CFrame"):Connect(function()
                                if flag11 or not clone.Parent then
                                    return
                                end
                                local v23 = tbl12.IsWaitingPCLD(arg)
                                tbl18.Waiting = v23

                                if v23 then
                                    tbl18.Moving = false
                                    tbl17[tbl18] = nil
                                else
                                    if not tbl8.PCLDESP then
                                        tbl12.UpdatePCLDESP(arg)
                                        return
                                    end

                                    if not tbl8.SmoothPCLD then
                                        local cFrame2 = arg.CFrame
                                        tbl18.Moving = false
                                        tbl17[tbl18] = nil
                                        clone.CFrame = cFrame2
                                        tbl18.From = cFrame2
                                        tbl18.Target = cFrame2
                                        tbl18.LastUpdate = tick()
                                    elseif arg.CFrame ~= tbl18.Target then
                                        local now4 = tick()
                                        local n36 = now4 - tbl18.LastUpdate
                                        tbl18.From = clone.CFrame
                                        tbl18.Target = arg.CFrame
                                        tbl18.StartedAt = now4
                                        tbl18.LastUpdate = now4
                                        tbl18.Duration = math.clamp(n36 * 1.05, 0.08, 0.5)
                                        tbl18.Moving = true
                                        tbl17[tbl18] = true
                                        tbl12.SetSmoothPCLDConnection()
                                    end
                                end

                                tbl12.UpdatePCLDESP(arg)
                            end)

                            tbl18.Connections[2] = arg.AncestryChanged:Connect(function(child, parent2)
                                if not parent2 then
                                    fn23(arg, tbl18)
                                end
                            end)

                            tbl12.UpdatePCLDESP(arg)
                        end

                        tbl12.SnapPCLDESP = function()
                            for k, pclD in pairs(tbl16.PCLDs) do
                                if k.Parent and pclD.Clone.Parent then
                                    pclD.Moving = false

                                    if not tbl12.IsWaitingPCLD(k) then
                                        pclD.Clone.CFrame = k.CFrame
                                        pclD.From = k.CFrame
                                        pclD.Target = k.CFrame
                                        pclD.LastUpdate = tick()
                                    end

                                    tbl12.UpdatePCLDESP(k)
                                else
                                    fn23(k, pclD)
                                end
                            end

                            table.clear(tbl17)
                            tbl12.SetSmoothPCLDConnection()
                        end

                        fn24 = function(arg, arg2)
                            fn21(tbl16.Stickies, arg, arg2)
                        end

                        do
                            local function fn25(arg, adornee)
                                if not adornee:IsA("BasePart") or adornee.Transparency >= 1 or adornee.LocalTransparencyModifier >= 1 or arg.Parts[adornee] then
                                    return
                                end
                                local boxHandleAdornment = Instance.new("BoxHandleAdornment")
                                local tbl18 = {}
                                local n36 = adornee.Size * 0.5

                                local function fn26(arg2, arg3)
                                    local lineHandleAdornment = Instance.new("LineHandleAdornment")
                                    local v23 = adornee
                                    local cframe = CFrame.lookAt(arg2, arg3)
                                    local magnitude = (arg3 - arg2).Magnitude
                                    lineHandleAdornment.Adornee = v23
                                    lineHandleAdornment.CFrame = cframe
                                    lineHandleAdornment.Length = magnitude
                                    local v24 = screenGui
                                    lineHandleAdornment.Thickness = 2
                                    lineHandleAdornment.AlwaysOnTop = true
                                    lineHandleAdornment.ZIndex = 2
                                    lineHandleAdornment.Parent = v24
                                    table.insert(tbl18, lineHandleAdornment)
                                    table.insert(arg.Instances, lineHandleAdornment)
                                end

                                for i = -1, 1, 2 do
                                    for i2 = -1, 1, 2 do
                                        local vector = Vector3.new
                                        local x = n36.X
                                        local n37 = i * n36.Y
                                        local n38 = i2 * n36.Z
                                        fn26(Vector3.new(-n36.X, i * n36.Y, i2 * n36.Z), vector(x, n37, n38))
                                        local vector2 = Vector3.new
                                        local n39 = i * n36.X
                                        local y = n36.Y
                                        local n40 = i2 * n36.Z
                                        fn26(Vector3.new(i * n36.X, -n36.Y, i2 * n36.Z), vector2(n39, y, n40))
                                        local vector3 = Vector3.new
                                        local n41 = i * n36.X
                                        local n42 = i2 * n36.Y
                                        local z = n36.Z
                                        fn26(Vector3.new(i * n36.X, i2 * n36.Y, -n36.Z), vector3(n41, n42, z))
                                    end
                                end

                                local size = adornee.Size
                                boxHandleAdornment.Adornee = adornee
                                boxHandleAdornment.Size = size
                                boxHandleAdornment.AlwaysOnTop = true
                                boxHandleAdornment.ZIndex = 1
                                boxHandleAdornment.Parent = screenGui
                                arg.Parts[adornee] = { tbl18, boxHandleAdornment }
                                table.insert(arg.Instances, boxHandleAdornment)
                            end

                            tbl12.UpdateStickyESP = function(arg)
                                local v23 = tbl16.Stickies[arg]
                                local sticky = espConfig.Sticky
                                if not v23 then
                                    return
                                end

                                if not (arg.Parent and v23.StickyWeld.Parent) then
                                    return fn24(arg, v23)
                                end
                                local part1 = v23.StickyWeld.Part1
                                local character = localPlayer.Character
                                local flag12 = tbl8.StickyESP and part1 ~= nil

                                if flag12 then
                                    flag12 = not (character and part1:IsDescendantOf(character))
                                end

                                for k, part4 in pairs(v23.Parts) do
                                    if not k.Parent then
                                        v23.Parts[k] = nil
                                    else
                                        local visible = flag12 and k.Transparency < 1 and k.LocalTransparencyModifier < 1
                                        local v24 = part4[1]
                                        local v25 = part4[2]
                                        local visible2 = visible and sticky.OutlineTransparency < 1
                                        visible = visible and sticky.FillTransparency < 1

                                        for _, v26 in ipairs(v24) do
                                            if v26.Visible ~= visible2 then
                                                v26.Visible = visible2
                                            end

                                            if v26.Color3 ~= sticky.OutlineColor then
                                                v26.Color3 = sticky.OutlineColor
                                            end

                                            if v26.Transparency ~= sticky.OutlineTransparency then
                                                v26.Transparency = sticky.OutlineTransparency
                                            end

                                            if v26.Thickness ~= sticky.OutlineThickness then
                                                v26.Thickness = sticky.OutlineThickness
                                            end
                                        end

                                        if v25.Visible ~= visible then
                                            v25.Visible = visible
                                        end

                                        if v25.Color3 ~= sticky.FillColor then
                                            v25.Color3 = sticky.FillColor
                                        end

                                        if v25.Transparency ~= sticky.FillTransparency then
                                            v25.Transparency = sticky.FillTransparency
                                        end
                                    end
                                end
                            end

                            tbl12.CreateStickyESP = function(arg)
                                if tbl16.Stickies[arg] then
                                    return
                                end
                                local stickyPart = arg:WaitForChild("StickyPart", 0.15)
                                stickyPart = stickyPart and stickyPart:WaitForChild("StickyWeld", 0.15)
                                if not stickyPart or flag11 or not tbl8.StickyESP or not arg.Parent or tbl16.Stickies[arg] then
                                    return
                                end
                                local tbl18 = { StickyWeld = stickyPart, Parts = {}, Connections = {}, Instances = {} }
                                tbl16.Stickies[arg] = tbl18

                                for _, v23 in arg:QueryDescendants("BasePart") do
                                    fn25(tbl18, v23)
                                end

                                tbl18.Connections[1] = stickyPart:GetPropertyChangedSignal("Part1"):Connect(function()
                                    tbl12.UpdateStickyESP(arg)
                                end)

                                tbl18.Connections[2] = arg.AncestryChanged:Connect(function(child, parent2)
                                    if not parent2 then
                                        fn24(arg, tbl18)
                                    end
                                end)

                                tbl18.Connections[3] = stickyPart.Destroying:Connect(function()
                                    fn24(arg, tbl18)
                                end)

                                tbl18.Connections[4] = arg.DescendantAdded:Connect(function(descendant)
                                    fn25(tbl18, descendant)
                                    tbl12.UpdateStickyESP(arg)
                                end)

                                tbl12.UpdateStickyESP(arg)
                            end
                        end
                    end

                    do
                        local function fn25(arg, arg2)
                            fn21(tbl16.BlackHoles, arg, arg2)
                        end

                        tbl12.UpdateBlackHoleESP = function(arg)
                            local v23 = tbl16.BlackHoles[arg]
                            local blackhole = espConfig.Blackhole
                            if not v23 then
                                return
                            end

                            if not (arg.Parent and v23.Hole.Parent and v23.Highlight.Parent and v23.Billboard.Parent) then
                                return fn25(arg, v23)
                            end
                            v23.Highlight.FillColor = blackhole.FillColor
                            v23.Highlight.OutlineColor = blackhole.OutlineColor
                            v23.Highlight.FillTransparency = blackhole.FillTransparency
                            v23.Highlight.OutlineTransparency = blackhole.OutlineTransparency
                            v23.Highlight.Enabled = tbl8.BlackholeESP
                            v23.Billboard.StudsOffset = Vector3.new(0, blackhole.NameYOffset, 0)
                            v23.Billboard.Enabled = tbl8.BlackholeESP and blackhole.NameEnabled
                            v23.Label.TextSize = blackhole.NameSize
                            v23.Label.TextColor3 = blackhole.NameColor
                            v23.Label.TextTransparency = blackhole.NameTransparency
                            v23.Label.TextStrokeColor3 = blackhole.NameOutlineColor
                            v23.Label.TextStrokeTransparency = blackhole.NameOutlineTransparency
                            v23.Label.FontFace = tbl12.GetFont(blackhole.NameFont)
                        end

                        tbl12.CreateBlackHoleESP = function(arg, arg2)
                            if flag11 or not arg then
                                return
                            end

                            if tbl16.BlackHoles[arg] then
                                return tbl16.BlackHoles[arg]
                            end
                            local hole = arg:WaitForChild("Hole", 1.5)
                            if not hole then
                                return
                            end
                            local clone = highlight:Clone()
                            clone.Name = "Blackhole"
                            clone.Adornee = hole
                            clone.Parent = hole
                            local billboardGui = Instance.new("BillboardGui")
                            billboardGui.Name = "BlackholeName"
                            billboardGui.Enabled = false
                            billboardGui.Size = UDim2.fromOffset(220, 60)
                            billboardGui.SizeOffset = Vector2.new(0, 0.5)
                            billboardGui.StudsOffset = Vector3.new(0, 5, 0)
                            billboardGui.AlwaysOnTop = true
                            billboardGui.Adornee = hole
                            billboardGui.Parent = screenGui
                            local textLabel = Instance.new("TextLabel")
                            textLabel.Name = "Label"
                            textLabel.BackgroundTransparency = 1
                            textLabel.Size = UDim2.fromScale(1, 1)
                            textLabel.TextStrokeTransparency = 0
                            textLabel.TextXAlignment = Enum.TextXAlignment.Center
                            textLabel.TextYAlignment = Enum.TextYAlignment.Center
                            textLabel.Text = "Kicked: " .. tbl12.FormatPlayer(arg2, true)
                            textLabel.Parent = billboardGui

                            local tbl18 = {
                                Hole = hole,
                                Player = arg2,
                                Highlight = clone,
                                Billboard = billboardGui,
                                Label = textLabel,
                                Connections = {},
                                Instances = { billboardGui, clone },
                            }

                            tbl16.BlackHoles[arg] = tbl18

                            tbl18.Connections[1] = arg.AncestryChanged:Connect(function(child, parent2)
                                if not parent2 then
                                    fn25(arg, tbl18)
                                end
                            end)

                            tbl12.UpdateBlackHoleESP(arg)
                            return tbl18
                        end

                        tbl12.RefreshESP = function(arg)
                            task.spawn(function()
                                if arg == "Player" then
                                    for _, v23 in ipairs(tbl7.PlayerList) do
                                        if v23 ~= localPlayer then
                                            tbl12.CreatePlayerESP(v23)
                                        end
                                    end
                                elseif arg == "Server" then
                                    for k in pairs(tbl7.PCLDParts) do
                                        if not k.Parent or k.Name ~= "PlayerCharacterLocationDetector" then
                                            tbl7.PCLDParts[k] = nil
                                        elseif not tbl12.IsWaitingPCLD(k) then
                                            tbl12.CreatePCLDESP(k)
                                        end
                                    end
                                elseif arg == "Sticky" then
                                    for _, v23 in ipairs(workspace:QueryDescendants("BasePart#StickyPart")) do
                                        if v23.Parent then
                                            tbl12.CreateStickyESP(v23.Parent)
                                        end
                                    end
                                end

                                tbl12.UpdateESP(arg)
                            end)
                        end

                        tbl12.UpdateESP = function(arg)
                            local v23 = espConfig[arg]
                            if not v23 then
                                return
                            end

                            for k in pairs(v23.Objects) do
                                if arg == "Player" then
                                    tbl12.UpdatePlayerESP(k)
                                elseif arg == "Server" then
                                    tbl12.UpdatePCLDESP(k)
                                elseif arg == "Sticky" then
                                    tbl12.UpdateStickyESP(k)
                                elseif arg == "Blackhole" then
                                    tbl12.UpdateBlackHoleESP(k)
                                end
                            end
                        end

                        tbl12.UpdateSmoothPCLD = function()
                            local now3 = tick()

                            for k in pairs(tbl17) do
                                if k.Moving and k.Part.Parent and k.Clone.Parent then
                                    local n36 = math.clamp((now3 - k.StartedAt) / k.Duration, 0, 1)
                                    k.Clone.CFrame = k.From:Lerp(k.Target, n36)

                                    if n36 >= 1 then
                                        k.Moving = false
                                        tbl17[k] = nil
                                    end
                                else
                                    tbl17[k] = nil
                                end
                            end

                            if not next(tbl17) then
                                tbl12.SetSmoothPCLDConnection()
                            end
                        end

                        tbl12.SetSmoothPCLDConnection = function()
                            if not tbl8.PCLDESP or not tbl8.SmoothPCLD then
                                for k in pairs(tbl17) do
                                    k.Moving = false
                                end

                                table.clear(tbl17)
                            end

                            tbl12.SetRuntimeConnection("SmoothPCLD", RunService.RenderStepped, tbl8.PCLDESP and tbl8.SmoothPCLD and next(tbl17) ~= nil, tbl12.UpdateSmoothPCLD)
                        end

                        tbl12.CleanupESP = function()
                            table.clear(tbl17)
                            tbl12.SetSmoothPCLDConnection()

                            for k in pairs(obj) do
                                tbl12.RemovePlayerESP(k)
                            end

                            for k, player in pairs(tbl16.Players) do
                                fn22(k, player)
                            end

                            for k, pclD in pairs(tbl16.PCLDs) do
                                fn23(k, pclD)
                            end

                            for k, sticky in pairs(tbl16.Stickies) do
                                fn24(k, sticky)
                            end

                            for k, blackHole in pairs(tbl16.BlackHoles) do
                                fn25(k, blackHole)
                            end
                        end
                    end
                end
            end

            do
                tbl12.UpdateCustomCrosshair = function()
                    local customCrosshair = tbl7.CustomCrosshair
                    local flag12 = tbl8.CustomCrosshair and type(tbl9.CustomCrosshairImage) == "string" and tbl9.CustomCrosshairImage ~= ""

                    tbl12.SetRuntimeConnection("CustomCrosshairAdded", playerGui.ChildAdded, flag12, function(arg)
                        if arg:IsA("ScreenGui") and arg.Name == "Crosshairs" then
                            tbl12.UpdateCustomCrosshair()
                        end
                    end)

                    if not flag12 then
                        tbl12.SetRuntimeConnection("CustomCrosshairEnabled", playerGui.ChildAdded, false)
                        customCrosshair.GameScreen = nil

                        if customCrosshair.Gui then
                            customCrosshair.Gui:Destroy()
                            customCrosshair.Gui = nil
                            customCrosshair.Image = nil
                        end

                        for k, v23 in customCrosshair.Hidden, nil, nil do
                            if k.Parent then
                                k.Enabled = v23
                            end

                            customCrosshair.Hidden[k] = nil
                        end

                        return
                    end

                    if not (customCrosshair.Gui and customCrosshair.Gui.Parent) then
                        local screenGui2 = Instance.new("ScreenGui")
                        local imageLabel = Instance.new("ImageLabel")
                        screenGui2.Name = "RSCCustomCrosshair"
                        screenGui2.IgnoreGuiInset = true
                        screenGui2.ResetOnSpawn = false
                        screenGui2.DisplayOrder = 100
                        local udim2 = UDim2.fromScale(0.5, 0.5)
                        imageLabel.Name = "Crosshair"
                        imageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
                        imageLabel.Position = udim2
                        local fit = Enum.ScaleType.Fit
                        imageLabel.BackgroundTransparency = 1
                        imageLabel.BorderSizePixel = 0
                        imageLabel.ScaleType = fit
                        imageLabel.Parent = screenGui2
                        screenGui2.Parent = playerGui
                        customCrosshair.Gui = screenGui2
                        customCrosshair.Image = imageLabel
                    end

                    customCrosshair.Image.Image = tbl9.CustomCrosshairImage
                    customCrosshair.Image.ImageColor3 = tbl9.CustomCrosshairColor
                    customCrosshair.Image.Size = UDim2.fromOffset(tbl9.CustomCrosshairSize, tbl9.CustomCrosshairSize)
                    local crosshairs = playerGui:FindFirstChild("Crosshairs")

                    if crosshairs and crosshairs:IsA("ScreenGui") then
                        if customCrosshair.Hidden[crosshairs] == nil then
                            customCrosshair.Hidden[crosshairs] = crosshairs.Enabled
                        end

                        crosshairs.Enabled = false

                        if customCrosshair.GameScreen ~= crosshairs then
                            tbl12.SetRuntimeConnection("CustomCrosshairEnabled", crosshairs:GetPropertyChangedSignal("Enabled"), false)
                            customCrosshair.GameScreen = crosshairs

                            tbl12.SetRuntimeConnection("CustomCrosshairEnabled", crosshairs:GetPropertyChangedSignal("Enabled"), true, function()
                                if tbl8.CustomCrosshair and crosshairs.Enabled then
                                    crosshairs.Enabled = false
                                end
                            end)
                        end
                    elseif customCrosshair.GameScreen then
                        tbl12.SetRuntimeConnection("CustomCrosshairEnabled", playerGui.ChildAdded, false)
                        customCrosshair.GameScreen = nil
                    end
                end

                tbl12.SetCustomCrosshair = function(customCrosshair)
                    tbl8.CustomCrosshair = customCrosshair
