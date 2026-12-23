            local _, myRoot, myHumanoid = tbl12.Char()

            if not (tbl14.GetBlobmanComponents() and myRoot and myHumanoid and myHumanoid.Health > 0) then
                return false
            end

            local targets = tbl12.GetTargets(true, tbl7.SelectedPlayersBlob)

            for player in pairs(tbl14.GrabServerHeld) do
                if not table.find(targets, player) then
                    tbl14.DropGrabServerEntry(player)
                end
            end

            tbl14.StartGrabServerUpdater()

            for _, player in ipairs(targets) do
                if not isActive() then
                    break
                end

                if not tbl14.GrabServerHeld[player] then
                    local _, root, humanoid = tbl12.Char(player)

                    if root and humanoid and humanoid.Health > 0 and not humanoid.SeatPart and tbl14.Release(player) then
                        local alignPosition, alignOrientation = tbl12.CreateAlign(root, true)
                        tbl14.GrabServerCounter += 1

                        tbl14.GrabServerHeld[player] = {
                            Id = tbl14.GrabServerCounter,
                            Root = root,
                            Position = alignPosition,
                            Orientation = alignOrientation,
                            Objects = { alignPosition, alignOrientation },
                        }
                    end
                end
            end

            return true
        end

        tbl14.Bring = function(arg)
            if not parent then
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v23 and v24 and v24.Health > 0) then
                return
            end
            local v25, v26, v27 = tbl12.Char(arg)
            if not (v26 and v27 and v27.Health > 0) then
                return
            end

            if tbl14.Release(arg) then
                return tbl12.BringPlayer(arg)
            end
        end

        tbl14.HoldEntry = nil
        tbl14.HoldConnection = nil
        tbl14.GrabEpoch = 0

        tbl14.StopHold = function()
            if tbl14.HoldConnection then
                tbl14.HoldConnection:Disconnect()
                tbl14.HoldConnection = nil
            end

            local entry = tbl14.HoldEntry
            tbl14.HoldEntry = nil

            if entry then
                for _, object in ipairs(entry.Objects) do
                    if object.Parent then
                        object:Destroy()
                    end
                end
            end
        end

        tbl14.ClampToOpen = function(position)
            local _, myRoot = tbl12.Char()

            if not myRoot then
                return position, false
            end

            local direction = position - myRoot.Position

            if direction.Magnitude < 1 then
                return position, false
            end

            local ignore = {}

            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then
                    ignore[#ignore + 1] = player.Character
                end
            end

            if parent then
                ignore[#ignore + 1] = parent
            end

            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = ignore
            params.IgnoreWater = true
            params.RespectCanCollide = true

            for _ = 1, 4 do
                local result = workspace:Raycast(myRoot.Position, direction, params)

                if not result then
                    return position, false
                end

                if result.Instance.Anchored then
                    return result.Position - direction.Unit * 3, true
                end

                ignore[#ignore + 1] = result.Instance
                params.FilterDescendantsInstances = ignore
            end

            return position, false
        end

        tbl14.FindSafeCFrame = function()
            local _, myRoot = tbl12.Char()

            if not myRoot then
                return nil
            end

            local ignore = {}

            for _, player in ipairs(Players:GetPlayers()) do
                if player.Character then
                    ignore[#ignore + 1] = player.Character
                end
            end

            if parent then
                ignore[#ignore + 1] = parent
            end

            local params = OverlapParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = ignore
            params.RespectCanCollide = true

            local base = myRoot.CFrame
            local offsets = {
                Vector3.new(0, 6, -8),
                Vector3.new(8, 6, 0),
                Vector3.new(-8, 6, 0),
                Vector3.new(0, 6, 8),
                Vector3.new(0, 10, 0),
                Vector3.new(0, 16, 0),
            }

            for _, offset in ipairs(offsets) do
                local position = (base * CFrame.new(offset)).Position

                if #workspace:GetPartBoundsInRadius(position, 4, params) == 0 then
                    return CFrame.new(position)
                end
            end

            return CFrame.new(base.Position + Vector3.new(0, 20, 0))
        end

        tbl14.SafeDrop = function(player)
            local character, root, humanoid = tbl12.Char(player)

            if not (character and root and humanoid and humanoid.Health > 0) then
                return false
            end

            if not tbl12.IsNetworkOwner(root) then
                return false
            end

            local cframe = tbl14.FindSafeCFrame()

            if cframe then
                tbl12.Teleport(root, cframe)
            end

            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if part.Anchored then
                        part.Anchored = false
                    end

                    tbl12.ResetVelocity(part)
                end
            end

            return true
        end

        tbl14.Ungrab = function(player)
            tbl14.StopHold()

            local components = tbl14.GetBlobmanComponents()
            local weld = components and components.RightWeld

            if weld and weld.Parent then
                local _, root = tbl12.Char(player)
                local attachment = root and root:FindFirstChild("RootAttachment")

                if weld.Attachment0 ~= nil and (not attachment or weld.Attachment0 == attachment) then
                    if components.CreatureDrop then
                        components.CreatureDrop:FireServer(weld)
                    end

                    task.wait()
                    weld.Attachment0 = nil
                    weld.Enabled = true
                end
            end

            task.wait()
            tbl14.SafeDrop(player)
        end

        tbl14.FixSelected = function()
            tbl14.GrabEpoch += 1

            local targets = {}
            local entry = tbl14.HoldEntry

            if entry and entry.Player then
                targets[entry.Player] = true
            end

            for player in pairs(tbl7.SelectedPlayersBlob) do
                targets[player] = true
            end

            for player in pairs(targets) do
                if player.Parent == Players then
                    pcall(tbl14.Ungrab, player)
                end
            end
        end

        tbl14.StartHold = function(player)
            local entry = tbl14.HoldEntry

            if entry and entry.Player == player and entry.Root.Parent and entry.Position.Parent then
                return true
            end

            tbl14.StopHold()

            local _, root = tbl12.Char(player)

            if not (root and tbl12.IsNetworkOwner(root)) then
                return false
            end

            local alignPosition, alignOrientation = tbl12.CreateAlign(root, true)

            entry = {
                Player = player,
                Root = root,
                Position = alignPosition,
                Orientation = alignOrientation,
                Objects = { alignPosition, alignOrientation },
                LostFrames = 0,
                BlockedFrames = 0,
                Attempt = 0,
                Epoch = tbl14.GrabEpoch,
            }

            tbl14.HoldEntry = entry

            tbl14.HoldConnection = RunService.Heartbeat:Connect(function()
                local components = tbl14.GetBlobmanComponents()
                local hand = components and components.RightDetector
                local _, _, humanoid = tbl12.Char(player)

                if flag11 or not hand or not humanoid or humanoid.Health <= 0 or not entry.Root.Parent or not alignPosition.Parent then
                    local dropPlayer = not flag11 and humanoid and humanoid.Health > 0 and entry.Root.Parent and entry.Player
                    tbl14.StopHold()

                    if dropPlayer then
                        task.spawn(tbl14.SafeDrop, dropPlayer)
                    end

                    return
                end

                if not tbl12.IsNetworkOwner(entry.Root) then
                    entry.LostFrames += 1

                    if entry.LostFrames >= 15 then
                        local nextAttempt = entry.Attempt + 1
                        tbl14.StopHold()

                        if nextAttempt <= 3 and entry.Epoch == tbl14.GrabEpoch then
                            task.spawn(tbl14.GrabHold, player, nextAttempt)
                        end
                    end

                    return
                end

                entry.LostFrames = 0

                local holdPosition, blocked = tbl14.ClampToOpen(hand.Position)

                if blocked then
                    entry.BlockedFrames += 1

                    if entry.BlockedFrames >= 45 then
                        local blockedPlayer = entry.Player
                        tbl14.StopHold()
                        task.spawn(tbl14.Ungrab, blockedPlayer)
                        return
                    end
                else
                    entry.BlockedFrames = 0
                end

                alignPosition.Position = holdPosition
                alignOrientation.CFrame = hand.CFrame.Rotation + holdPosition
            end)

            return true
        end

        tbl14.GrabHold = function(arg, attempt)
            if type(attempt) ~= "number" then
                attempt = 0
            end

            local epoch = tbl14.GrabEpoch
            local components = tbl14.GetBlobmanComponents()

            if not (components and components.RightWeld and components.RightDetector and components.CreatureGrab) then
                return
            end

            local _, root, humanoid = tbl12.Char(arg)

            if not (root and humanoid and humanoid.Health > 0) then
                return
            end

            local _, handBlocked = tbl14.ClampToOpen(components.RightDetector.Position)

            if handBlocked then
                return false
            end

            local entry = tbl14.HoldEntry

            if entry and entry.Player == arg and entry.Root == root and entry.Root.Parent and entry.Position.Parent and tbl12.IsNetworkOwner(root) then
                return true
            end

            if not tbl12.IsNetworkOwner(root) and not tbl14.Release(arg) then
                return false
            end

            if not tbl12.IsNetworkOwner(root) then
                return false
            end

            if not tbl14.StartHold(arg) then
                return false
            end

            if tbl14.HoldEntry then
                tbl14.HoldEntry.Attempt = attempt
            end

            local character = root.Parent

            root.CFrame = components.RightDetector.CFrame
            tbl12.ResetVelocity(root)
            task.wait(0.12)

            if epoch ~= tbl14.GrabEpoch then
                tbl14.StopHold()
                return false
            end

            if not (humanoid.Health > 0 and character and character.Parent and root.Parent and tbl12.IsNetworkOwner(root)) then
                tbl14.StopHold()
                return false
            end

            local current = tbl14.GetBlobmanComponents()

            if current and current.CreatureGrab and current.RightWeld then
                current.CreatureGrab:FireServer(character, root, current.RightWeld)
            end

            task.wait(0.12)

            if epoch ~= tbl14.GrabEpoch then
                tbl14.Ungrab(arg)
                return false
            end

            return tbl14.HoldEntry ~= nil and tbl14.HoldEntry.Player == arg
        end

        tbl14.Kill = function(arg)
            if not parent then
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v23 and v24 and v24.Health > 0) then
                return
            end
            local v25, v26, v27 = tbl12.Char(arg)
            if not (v26 and v27 and v27.Health > 0) then
                return
            end

            if not (v27.Sit and v27.SeatPart) and tbl14.Release(arg) then
                v27.BreakJointsOnDeath = false
                v27:ChangeState(Enum.HumanoidStateType.Dead)
                task.wait()
                return true
            end

            if v27.Sit and v27.SeatPart and tbl14.Bring(arg) then
                tbl12.Kill(arg)
                return true
            end
        end

        tbl14.RemoveGucci = function(arg)
            if not parent then
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v23 and v24 and v24.Health > 0) then
                return
            end
            local v25, v26, v27 = tbl12.Char(arg)
            local flag12 = v26 and v27 and v27.Health > 0

            if flag12 then
                flag12 = not (v27.Sit and v27.SeatPart)
            end

            if not flag12 then
                return
            end

            if tbl14.Release(arg) then
                v27.Sit = true

                task.delay(0.1, function()
                    v27.Sit = false
                end)
            end
        end

        tbl14.Lock = function(arg)
            if not parent then
                return
            end
            local v22 = tbl14.GetBlobmanComponents()
            if not (v22 and v22.RightWeld) then
                return
            end
            local v23, v24, v25 = tbl12.Char()
            if not (v24 and v25 and v25.Health > 0) then
                return
            end
            local v26, v27, v28 = tbl12.Char(arg)
            if not (v27 and v28 and v28.Health > 0) then
                return
            end

            if tbl14.Grab(arg) then
                v22.RightWeld.Attachment0 = nil
                task.wait(0.45)
                v25.Sit = false
                task.wait(0.45)
                v22.RightWeld.Attachment0 = v27.RootAttachment
            end
        end

        tbl14.Follow = function(arg)
            if not parent then
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v23 and v24 and v24.Health > 0) then
                return
            end
            local v25, v26, v27 = tbl12.Char(arg)
            if not (v26 and v27 and v27.Health > 0) then
                return
            end

            if tbl14.Release(arg) then
                task.spawn(function()
                    while v23.Parent and v24.Health > 0 and v27.Parent and v27.Health > 0 and tbl12.IsNetworkOwner(v26) do
                        if tbl12.GetMagnitude(v26, v23) > 50 then
                            tbl12.Teleport(v26, v23, CFrame.new(0, 10, 0))
                        end

                        v27.WalkToPoint = v23.Position
                        task.wait()
                    end
                end)
            end
        end

        tbl14.LoopKick = function(arg)
            if not parent then
                return
            end
            local v22, v23, v24 = tbl12.Char()
            if not (v23 and v24 and v24.SeatPart) then
                return
            end
            local v25, v26, v27 = tbl12.Char(arg)
            local rootAttachment = v26 and v26:FindFirstChild("RootAttachment")
            local flag12 = v26 and v27 and v27.Health > 0

            if flag12 then
                flag12 = not (v26.AssemblyRootPart or v26).Massless
            end

            if not (flag12 and rootAttachment) then
                return
            end
            local firePlayerPart = v26:FindFirstChild("FirePlayerPart")
            local weldConstraint = firePlayerPart and firePlayerPart:FindFirstChild("WeldConstraint")
            if not (firePlayerPart and weldConstraint and weldConstraint.Enabled) then
                return
            end
            local v28 = tbl14.GetBlobmanComponents()
            if not (v28 and v28.CreatureGrab and v28.CreatureDrop and v28.CreatureRelease and v28.RightWeld and v28.RightOri and v28.RightDetector) then
                return
            end
            v28.RightWeld.Enabled = false
            v28.RightOri.Enabled = false

            if tbl12.SNO(v26) or tbl14.Release(arg) then
                v27.Sit = true

                task.delay(0.5, function()
                    v27.Sit = false
                end)

                local n36 = v23.CFrame * CFrame.new(options.BlobKickX.Value, options.BlobKickY.Value, options.BlobKickZ.Value)
                tbl12.Teleport(v26, n36)
                local v29, v30 = tbl12.CreateAlign(v26, true)
                v29.Position = n36.Position

                task.delay(0.2, function()
                    tbl12.Grab(v26)
                    tbl12.RNO(v26)
                end)

                v28.CreatureDrop:FireServer(v28.RightWeld)
                v28.CreatureDrop:FireServer(v28.LeftWeld)
                task.wait(0.06)
                rootAttachment.Parent = v25

                while arg.Parent and v26.Parent and v27.Parent and v27.Health > 0 and parent and parent.Parent and tbl7.SelectedPlayersBlob[arg] and tbl8.LoopApplyMethod and tbl9.BlobMethod == "Kick" and tbl12.GetMagnitude(v23, v26) <= 41 and not v27.SeatPart and v24.Sit do
                    task.spawn(function()
                        v27.RequiresNeck = false
                        tbl12.ToggleMotor6D(v25, false, true)
                        tbl12.RepositionLimbs(v25)
                    end)

                    task.spawn(tbl12.ToggleCollisions, v25, false)
                    v28.RightOri.Enabled = false
                    v28.RightWeld.Enabled = false
                    v28.RightOri.Attachment0 = nil
                    v28.RightWeld.Attachment0 = nil
                    v29.Position = (v23.CFrame * CFrame.new(options.BlobKickX.Value, options.BlobKickY.Value, options.BlobKickZ.Value)).Position
                    tbl12.ResetVelocity(v26)

                    if tbl8.DeleteShurInBlobK then
                        task.spawn(tbl12.RemoveSticky, v25)
                    end

                    if tbl9.BKMethod == 1 then
                        v28.CreatureGrab:FireServer(nil, v26, v28.RightWeld)
                        task.wait()
                        v28.CreatureDrop:FireServer(v28.RightWeld)
                        task.wait()

                        if tbl8.NetworkOwnerInKick then
                            tbl12.Grab(v26)
                            tbl12.RNO(v26)
                        end
                    else
                        v28.CreatureGrab:FireServer(nil, v26, v28.RightWeld)
                        task.wait()
                        v28.CreatureRelease:FireServer(v28.RightWeld)
                        tbl12.Grab(v26)
                        task.spawn(tbl12.Ragdoll, v25)

                        if weldConstraint.Enabled then
                            tbl12.RNO(v26)
                        end

                        task.wait()
                    end
                end

                rootAttachment.Parent = v26
                task.spawn(tbl12.ToggleMotor6D, v25, true)
                task.spawn(tbl12.ToggleCollisions, v25, true)
                v30:Destroy()
                v29:Destroy()
            end
        end

        tbl14.LoopLock = function(arg, arg2)
            if not parent then
                return
            end
            local v22, v23 = tbl12.Char()
            local v24, v25, v26 = tbl12.Char(arg)
            if not v26 or v26.Health == 0 or not v25 then
                return false
            end
            local components = tbl14.GetBlobmanComponents()
            if not (components and components.CreatureGrab and components.CreatureRelease and components.LeftWeld and components.LeftDetector) then
                return false
            end
            local creatureGrab = components.CreatureGrab
            local creatureRelease = components.CreatureRelease
            local leftWeld = components.LeftWeld
            local leftDetector = components.LeftDetector

            if (not v25.Massless or v26.Sit and v26.SeatPart) and tbl14.Release(arg) then
                tbl12.Teleport(v25, v23, CFrame.new(0, 0, -5))
                local bodyPosition = Instance.new("BodyPosition")
                bodyPosition.Name = "BlobLockBP"
                bodyPosition.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
                bodyPosition.D = 250
                bodyPosition.Position = v23.Position + Vector3.new(options.BlobKickX.Value, options.BlobKickY.Value, options.BlobKickZ.Value)
                bodyPosition.Parent = v25
                tbl12.ResetVelocity(v25)
                leftWeld.Enabled = false

                while arg.Parent and v25.Parent and v26.Health ~= 0 and tbl8[arg2] and parent and tbl9.BlobMethod == "Lock" and tbl12.GetMagnitude(v23, v25) < 45 do
                    bodyPosition.Position = (v23.CFrame * CFrame.new(0, 0, -5)).Position
                    tbl12.ResetVelocity(v25)
                    creatureGrab:FireServer(nil, v25, leftWeld)
                    task.wait()
                    creatureRelease:FireServer(leftWeld)
                    task.wait()
                end

                bodyPosition:Destroy()

                if leftWeld then
                    leftWeld.Enabled = true
                end
            end
        end

        tbl12.NormalizeServerHopServer = function(arg)
            if typeof(arg) ~= "table" then
                return
            end
            local id = arg.Id or arg.id
            local num = tonumber(arg.Playing or arg.playing)
            local num2 = tonumber(arg.MaxPlayers or arg.maxPlayers)
            if type(id) ~= "string" or not num or not num2 or num2 <= 0 then
                return
            end

            return {
                Id = id,
                Playing = math.max(0, num),
                MaxPlayers = num2,
                Ping = tonumber(arg.Ping or arg.ping),
                FPS = tonumber(arg.FPS or arg.fps),
            }
        end

        tbl12.IsServerHopCandidate = function(arg, arg2)
            if arg.Id == jobId or tbl7.ServerHop.Rejected[arg.Id] then
                return false
            end

            if arg2 and not arg2[arg.Id] then
                return false
            end
            local n36 = math.min(tbl9.ServerHopMinPlayers, tbl9.ServerHopMaxPlayers)
            local n37 = math.max(tbl9.ServerHopMinPlayers, tbl9.ServerHopMaxPlayers)
            if arg.Playing < n36 or arg.Playing > n37 then
                return false
            end

            if not tbl8.ServerHopIncludeFull and arg.Playing >= arg.MaxPlayers then
                return false
            end
            return true
        end

        tbl12.LoadServerHopCache = function()
            if not readfile then
                return {}, nil, false, {}
            end

            if isfile and not isfile(tbl7.ServerHop.CachePath) then
                return {}, nil, false, {}
            end

            local ok, result = pcall(function()
                return HttpService:JSONDecode(readfile(tbl7.ServerHop.CachePath))
            end)

            if not ok or typeof(result) ~= "table" or result.PlaceId ~= placeId or result.Schema ~= 4 then
                return {}, nil, false, {}
            end
            local tbl16 = {}
            local tbl17 = {}
            local v22 = ipairs
            local servers = result.Servers or {}

            for _, server in v22(servers) do
                local v23 = tbl12.NormalizeServerHopServer(server)

                if v23 and v23.Id ~= jobId then
                    tbl16[#tbl16 + 1] = v23
                end
            end

            local v23 = pairs
            local regions = result.Regions or {}

            for k, region in v23(regions) do
                if type(k) == "string" and typeof(region) == "table" then
                    tbl17[k] = {}

                    for k2, v24 in pairs(region) do
                        if type(k2) == "string" and v24 == true then
                            tbl17[k][k2] = true
                        end
                    end
                end
            end

            local n36 = tonumber(result.CachedAt) or 0
            local n37 = os.time() - n36
            return tbl16, n36, n37 >= 0 and n37 <= 120, tbl17
        end

        tbl12.SaveServerHopCache = function(arg, arg2)
            tbl7.ServerHop.LastCacheError = nil
            if not writefile then
                tbl7.ServerHop.LastCacheError = "writefile is unavailable"
                return false
            end

            local ok, result = pcall(function()
                writefile(tbl7.ServerHop.CachePath, HttpService:JSONEncode({
                    Schema = 4,
                    PlaceId = placeId,
                    CachedAt = arg2 or os.time(),
                    Servers = arg,
                    Regions = tbl7.ServerHop.CachedRegions,
                }))
            end)

            if not ok then
                tbl7.ServerHop.LastCacheError = tostring(result)
            end

            return ok
        end

        tbl12.FetchServerHopPage = function(arg, arg2, arg3)
            local str5 = arg3 or "Roblox"
            local ok, result = pcall(game.HttpGet, game, arg, true)
            if not ok then
                return nil, tostring(result)
            end

            if type(result) ~= "string" or result == "" then
                return nil, str5 .. " returned an empty response"
            end
            local ok2, result2 = pcall(HttpService.JSONDecode, HttpService, result)
            if not ok2 or typeof(result2) ~= "table" then
                return nil, str5 .. " returned an invalid JSON response"
            end

            if arg2 and typeof(result2[arg2]) ~= "table" then
                local errors = result2.errors and result2.errors[1]
                local str6

                if errors then
                    str6 = tostring(errors.message)
                else
                    str6 = str5 .. " returned no server data"
                end

                return nil, str6
            end

            return result2
        end

        tbl12.GetServerHopContinent = function(arg)
            if type(arg) ~= "string" then
                return
            end
            local str5 = " " .. arg:upper() .. " "

            for _, regionName in ipairs(tbl7.ServerHop.RegionNames) do
                local v22 = tbl7.ServerHop.ContinentCountries[regionName]
                if v22 and v22:find(str5, 1, true) then
                    return regionName
                end
            end
        end

        tbl12.RefreshServerHopRegions = function()
            local list, v22 = tbl12.FetchServerHopPage("https://apis.rovalra.com/v1/datacenters/list", nil, "RoValra")
            if not list then
                return false, v22
            end
            local serverHop = tbl7.ServerHop
            local regionNames = tbl7.ServerHop.RegionNames
            local tbl16 = {}
            local regions = {}

            for i = 2, #regionNames do
                regions[regionNames[i]] = {}
            end

            for _, v23 in ipairs(list) do
                local location = v23.location
                local country = location and location.country
                local city = location and location.city
                local str5

                if type(country) == "string" then
                    str5 = country:upper()
                else
                    str5 = nil
                end

                local str6 = str5 and city and str5 .. "\0" .. city
                local v24 = tbl12.GetServerHopContinent(str5)

                if v23.inactive ~= true and str6 and v24 and not tbl16[str6] then
                    tbl16[str6] = true

                    regions[v24][#regions[v24] + 1] = {
                        Country = str5,
                        City = city,
                        Latitude = tonumber(location.latLong and location.latLong[1]),
                        Longitude = tonumber(location.latLong and location.latLong[2]),
                    }
                end
            end

            if not next(tbl16) then
                return false, "RoValra returned no active datacenters"
            end
            serverHop.Regions = regions
            serverHop.AutomaticCountry = nil
            serverHop.PlayerCoordinates = nil
            table.clear(serverHop.ResolvedRegions)
            return true
        end

        tbl12.GetServerHopPlayerCoordinates = function()
            local serverHop = tbl7.ServerHop
            local LocalizationService = game:GetService("LocalizationService")
            local ok, result = pcall(LocalizationService.GetCountryRegionForPlayerAsync, LocalizationService, localPlayer)
            if not ok or type(result) ~= "string" or result == "" then
                return
            end
            local automaticCountry = result:upper()
            if serverHop.AutomaticCountry == automaticCountry then
                local playerCoordinates = serverHop.PlayerCoordinates
                return playerCoordinates and playerCoordinates.X, playerCoordinates and playerCoordinates.Y, automaticCountry
            end
            local match = nil
            local v22 = nil

            for _, v23 in ipairs({
                "https://raw.githubusercontent.com/google/dspl/master/samples/google/canonical/countries.csv",
                "https://raw.githubusercontent.com/google/dspl/master/samples/google/canonical/countries.csv",
            }) do
                local ok2, result2 = pcall(game.HttpGet, game, v23, true)

                if ok2 and type(result2) == "string" then
                    match, v22 = result2:match("\n" .. automaticCountry .. ",([%d%.%-]+),([%d%.%-]+),")
                    if not match then
                        continue
                    end
                else
                    continue
                end

                break
            end

            local num = tonumber(match)
            local num2 = tonumber(v22)
            local v23 = serverHop.CountryCoordinates[automaticCountry]

            if not num and v23 then
                num = v23.X
                num2 = v23.Y
            end

            serverHop.AutomaticCountry = automaticCountry
            local vector2

            if num and num2 then
                vector2 = Vector2.new(num, num2)
            else
                vector2 = nil
            end

            serverHop.PlayerCoordinates = vector2
            table.clear(serverHop.ResolvedRegions)
            return num, num2, automaticCountry
        end

        tbl12.GetServerHopRegions = function()
            local serverHop = tbl7.ServerHop
            local serverHopRegion = tbl9.ServerHopRegion

            if not next(serverHop.Regions) then
                local v22, v23 = tbl12.RefreshServerHopRegions()
                if not v22 then
                    return nil, v23
                end
            end

            if serverHopRegion ~= "Automatic" and not serverHop.Regions[serverHopRegion] then
                tbl9.ServerHopRegion = "Automatic"
                serverHopRegion = "Automatic"

                if options.ServerHopRegion then
                    options.ServerHopRegion:SetValue("Automatic")
                end
            end

            local v22, v23, v24 = tbl12.GetServerHopPlayerCoordinates()
            local str5 = v24 and v24 .. "\0" .. serverHopRegion
            if str5 and serverHop.ResolvedRegions[str5] then
                return serverHop.ResolvedRegions[str5]
            end
            local v25 = v22 and math.rad(v22)

            local function fn21(arg)
                if not (v25 and arg.Latitude and arg.Longitude) then
                    return math.huge
                end
                local v26 = math.rad(arg.Latitude - v22)
                local v27 = math.rad(arg.Longitude - v23)
                local v28 = math.sin(v26 / 2)
                local v29 = math.sin(v27 / 2)
                return v28 * v28 + math.cos(v25) * math.cos(math.rad(arg.Latitude)) * v29 * v29
            end

            if serverHopRegion == "Automatic" then
                serverHopRegion = tbl12.GetServerHopContinent(v24)

                if not serverHopRegion and v22 then
                    local huge = math.huge

                    for i = 2, #serverHop.RegionNames do
                        local v26 = serverHop.RegionNames[i]
                        local v27 = ipairs
                        local tbl16 = serverHop.Regions[v26] or {}

                        for _, v28 in v27(tbl16) do
                            local v29 = fn21(v28)

                            if v29 < huge then
                                huge = v29
                                serverHopRegion = v26
                            end
                        end
                    end
                end
            end

            local v26 = serverHop.Regions[serverHopRegion]
            if not v26 or #v26 == 0 then
                return
            end
            local v27 = table.clone(v26)

            table.sort(v27, function(arg, arg2)
                local v28 = fn21(arg)
                local v29 = fn21(arg2)

                if v28 == v29 then
                    local flag12 = arg.Country == v24
                    if flag12 ~= arg2.Country == v24 then
                        return flag12
                    end
                    return tostring(arg.City) < tostring(arg2.City)
                end

                return v28 < v29
            end)

            if str5 then
                serverHop.ResolvedRegions[str5] = v27
            end

            return v27
        end

        tbl12.FetchServerHopRegionIds = function(arg)
            local str5 = "https://apis.rovalra.com/v1/servers/region?place_id=" .. placeId .. "&country=" .. HttpService:UrlEncode(arg.Country) .. "&cursor=0"

            if arg.City then
                str5 ..= "&city=" .. HttpService:UrlEncode(arg.City)
            end

            local v22, v23 = tbl12.FetchServerHopPage(str5, "servers", "RoValra")
            if not v22 then
                return nil, v23
            end
            local tbl16 = {}

            for _, server in ipairs(v22.servers) do
                local serverId = server.server_id or server.id

                if type(serverId) == "string" and serverId ~= jobId then
                    tbl16[serverId] = true
                end
            end

            return tbl16
        end

        tbl12.FetchServerHopServersPage = function(arg, arg2)
            local n36 = math.min(tbl9.ServerHopMinPlayers, tbl9.ServerHopMaxPlayers)
            local str5

            if tbl9.ServerHopSort == "Highest Players" or n36 >= Players.MaxPlayers / 2 then
                str5 = "Desc"
            else
                str5 = "Asc"
            end

            local str6 = "https://games.roblox.com/v1/Games/" .. placeId .. "/servers/Public?sortOrder=" .. str5 .. "&limit=100&excludeFullGames=" .. tostring(not tbl8.ServerHopIncludeFull)

            if type(arg) == "string" and arg ~= "" then
                str6 ..= "&cursor=" .. HttpService:UrlEncode(arg)
            end

            local v22, v23

            repeat
                if flag11 or arg2 ~= tbl7.ServerHop.Token then
                    return
                end
                v22, v23 = tbl12.FetchServerHopPage(str6, "data", "Roblox")
                local v24 = flag11
                local flag12

                if flag11 then
                    flag12 = v24
                else
                    flag12 = arg2 ~= tbl7.ServerHop.Token
                end

                if flag12 then
                    return
                end

                if not v22 and not flag11 then
                    task.wait(0.25)
                end
            until v22 or flag11 or arg2 ~= tbl7.ServerHop.Token

            if flag11 or arg2 ~= tbl7.ServerHop.Token then
                return
            end

            if not v22 then
                tbl7.ServerHop.LastFetchError = v23
                return
            end
            local tbl16 = {}

            for _, v24 in ipairs(v22.data) do
                local v25 = tbl12.NormalizeServerHopServer(v24)

                if v25 and v25.Id ~= jobId then
                    tbl16[#tbl16 + 1] = v25
                end
            end

            return tbl16, v22.nextPageCursor
        end

        tbl12.FilterServerHopServers = function(arg, arg2)
            local tbl16 = {}

            for _, v22 in ipairs(arg) do
                if tbl12.IsServerHopCandidate(v22, arg2) then
                    tbl16[#tbl16 + 1] = v22
                end
            end

            return tbl16
        end

        tbl12.SelectServerHopServer = function(arg)
            if #arg == 0 then
                return
            end

            if tbl9.ServerHopSort == "Closest Datacenter" or tbl9.ServerHopSort == "Lowest Ping" or tbl9.ServerHopSort == "Random" then
                return arg[math.random(1, #arg)]
            end

            table.sort(arg, function(arg2, arg3)
                local playing, playing2

                if tbl9.ServerHopSort == "Lowest Players" then
                    playing = arg2.Playing
                    playing2 = arg3.Playing
                elseif tbl9.ServerHopSort == "Highest Players" then
                    playing = -arg2.Playing
                    playing2 = -arg3.Playing
                elseif tbl9.ServerHopSort == "Highest FPS" then
                    playing = -(arg2.FPS or 0)
                    playing2 = -(arg3.FPS or 0)
                else
                    playing = arg2.Ping or math.huge
                    playing2 = arg3.Ping or math.huge
                end

                if playing == playing2 then
                    return arg2.Id < arg3.Id
                end
                return playing < playing2
            end)

            return arg[1]
        end

        tbl12.UpdateServerHopButton = function()
            local serverHop = tbl7.ServerHop
            if flag11 or not serverHop.Button then
                return
            end
            local busy = serverHop.Busy or serverHop.Pending or serverHop.Retrying
            serverHop.Button.DoubleClick = not busy
            local button = serverHop.Button
            local setText = button.SetText
            local str5

            if busy then
                str5 = "Cancel Server Hop"
            else
                str5 = "Server-Hop"
            end

            setText(button, str5)
        end

        tbl12.CancelServerHop = function()
            local serverHop = tbl7.ServerHop
            local pending = serverHop.Pending
            serverHop.Token = serverHop.Token + 1
            serverHop.AutoToken = serverHop.AutoToken + 1
            serverHop.Busy = false
            serverHop.Pending = nil
            serverHop.Retrying = false
            serverHop.Cancelled = true

            if serverHop.Notification then
                serverHop.Notification:Destroy()
                serverHop.Notification = nil
            end

            tbl12.UpdateServerHopButton()

            if not flag11 then
                if pending then
                    fn18("Server-hop retries cancelled. Roblox may still complete the teleport already requested.")
                end

                if tbl8.AutoServerHop then
                    tbl12.ScheduleAutoServerHop()
                end
            end
        end

        tbl12.ServerHop = function(arg, arg2)
            if flag11 then
                return false
            end

            if tbl7.ServerHop.Busy or tbl7.ServerHop.Pending or tbl7.ServerHop.Retrying then
                fn18("A server-hop is already in progress.")
                return false
            end
            local serverHop = tbl7.ServerHop
            serverHop.Token = serverHop.Token + 1
            local token = tbl7.ServerHop.Token

            local function fn21()
                return not flag11 and token == tbl7.ServerHop.Token
            end

            tbl7.ServerHop.Busy = true
            tbl7.ServerHop.Cancelled = false
            tbl12.UpdateServerHopButton()

            local v22 = lib:Notify({
                Title = "Eternium",
                Description = "Attempting to serverhop..",
                Persist = true,
                SoundId = n34,
                BigIcon = "rbxassetid://79685990879972",
                Volume = n35,
                IconColor = Color3.new(1, 1, 1),
            })

            if not fn21() then
                v22:Destroy()
                return false
            end
            tbl7.ServerHop.Notification = v22

            local ok, result = pcall(function()
                local v23, v24 = tbl12.GetServerHopRegions()
                if not fn21() then
                    return false
                end

                if not v23 then
                    local v25 = fn18
                    local str5

                    if v24 then
                        str5 = " Error: " .. v24
                    else
                        str5 = ""
                    end

                    v25("Couldn't determine the server-hop region; server-hop cancelled." .. str5)
                    return false
                end

                local tbl16, now3, v25, cachedRegions = tbl12.LoadServerHopCache()
                if not fn21() then
                    return false
                end

                if not v25 then
                    tbl16 = {}
                end

                local tbl17 = {}
                local v26 = nil
                local n36 = 0
                local n37 = 0
                local tbl18 = {}
                local tbl19 = {}
                local serverHop2 = tbl7.ServerHop

                if not v25 then
                    cachedRegions = {}
                end

                serverHop2.CachedRegions = cachedRegions
                tbl7.ServerHop.LastFetchError = nil

                for _, v27 in ipairs(tbl16) do
                    tbl19[v27.Id] = true
                end

                local function fn22(arg3)
                    for _, v27 in ipairs(v23) do
                        if not fn21() then
                            return {}
                        end
                        local str5 = v27.Country .. "\0" .. tostring(v27.City or "")
                        local v28 = tbl7.ServerHop.CachedRegions[str5]

                        if not v28 then
                            if n37 > 0 then
                                task.wait(1)
                            end

                            if not fn21() then
                                return {}
                            end
                            local v29
                            v28, v29 = tbl12.FetchServerHopRegionIds(v27)
                            v26 = v29
                            if not fn21() then
                                return {}
                            end
                            n37 += 1
                            if not v28 then
                                return {}
                            end
                            tbl7.ServerHop.CachedRegions[str5] = v28
                        end

                        if not tbl18[str5] then
                            tbl18[str5] = true
                            n36 += 1
                        end

                        local v29 = tbl12.FilterServerHopServers(arg3, v28)
                        if #v29 > 0 then
                            return v29
                        end
                    end

                    return {}
                end

                if v25 and #tbl12.FilterServerHopServers(tbl16) > 0 then
                    tbl17 = fn22(tbl16)
                end

                if #tbl17 == 0 and not v26 then
                    table.clear(tbl16)
                    table.clear(tbl19)
                    local str5 = ""

                    for i = 1, 10 do
                        if i > 1 then
                            task.wait(1)
                        end

                        if not fn21() then
                            return false
                        end
                        local v27, v28 = tbl12.FetchServerHopServersPage(str5, token)
                        if not fn21() then
                            return false
                        end

                        if not v27 then
                            break
                        end
                        now3 = os.time()

                        for _, v29 in ipairs(v27) do
                            if not tbl19[v29.Id] then
                                tbl19[v29.Id] = true
                                tbl16[#tbl16 + 1] = v29
                            end
                        end

                        if #tbl12.FilterServerHopServers(v27) > 0 then
                            tbl17 = fn22(v27)
                            if #tbl17 > 0 or v26 then
                                break
                            end
                        end

                        if type(v28) ~= "string" or v28 == "" then
                            break
                        end
                        str5 = v28
                    end
                end

                if not fn21() then
                    return false
                end

                if #tbl17 == 0 then
                    if v26 then
                        fn18("Region search failed. Error: " .. v26)
                    elseif tbl7.ServerHop.LastFetchError then
                        fn18("Roblox server search stopped. Error: " .. tbl7.ServerHop.LastFetchError)
                    elseif #tbl16 == 0 then
                        local v27 = fn18
                        local str5

                        if tbl7.ServerHop.LastFetchError then
                            str5 = " Error: " .. tbl7.ServerHop.LastFetchError
                        else
                            str5 = ""
                        end

                        v27("Roblox didn't return any public servers. Try again in a few seconds." .. str5)
                    else
                        local serverHopRegion = tbl9.ServerHopRegion
                        fn18(("Checked %d servers across %d datacenters, but none matched %d-%d players in %s."):format(#tbl16, n36, math.min(tbl9.ServerHopMinPlayers, tbl9.ServerHopMaxPlayers), math.max(tbl9.ServerHopMinPlayers, tbl9.ServerHopMaxPlayers), serverHopRegion))
                    end

                    if now3 then
                        tbl12.SaveServerHopCache(tbl16, now3)
                    end

                    return false
                end

                local v27 = tbl12.SelectServerHopServer(tbl17)

                for i = #tbl16, 1, -1 do
                    if tbl16[i].Id == v27.Id then
                        table.remove(tbl16, i)
                        break
                    end
                end

                local v28 = tbl12.SaveServerHopCache(tbl16, now3)
                if not fn21() then
                    return false
                end

                if not v28 then
                    fn18("Server cache couldn't be saved: " .. tostring(tbl7.ServerHop.LastCacheError))
                end

                tbl12.QueueTeleport(arg, arg2)
                if not fn21() then
                    return false
                end
                tbl7.ServerHop.Pending = { ServerId = v27.Id, AntiLag = arg, RestartScript = arg2 }
                local ok, result = pcall(TeleportService.TeleportToPlaceInstance, TeleportService, placeId, v27.Id, localPlayer)
                if not fn21() then
                    return false
                end

                if not ok then
                    local str5 = tostring(result)
                    if str5:lower():find("full", 1, true) then
                        return tbl12.RetryFullServerHop()
                    end
                    tbl7.ServerHop.Pending = nil
                    fn18("Server-hop failed: " .. str5)
                end

                return ok
            end)

            if not fn21() then
                return false
            end
            tbl7.ServerHop.Busy = false
            v22:Destroy()
            tbl7.ServerHop.Notification = nil
            local flag12 = not ok

            if flag12 then
                tbl7.ServerHop.Pending = nil
            end

            tbl12.UpdateServerHopButton()
            if flag12 then
                fn18("Server-hop failed: " .. tostring(result))
                return false
            end
            return result
        end

        tbl12.RetryFullServerHop = function()
            local v22 = flag11
            local cancelled

            if flag11 then
                cancelled = v22
            else
                cancelled = tbl7.ServerHop.Cancelled
            end

            if cancelled then
                return false
            end
            local pending = tbl7.ServerHop.Pending
            if not pending then
                return tbl7.ServerHop.Retrying == true
            end
            tbl7.ServerHop.Pending = nil
            tbl7.ServerHop.Rejected[pending.ServerId] = true
            tbl7.ServerHop.Busy = false
            tbl7.ServerHop.Retrying = true
            local token = tbl7.ServerHop.Token
            tbl12.UpdateServerHopButton()
            fn18("Server is full; trying another server in the selected region.")

            task.delay(1, function()
                if flag11 or token ~= tbl7.ServerHop.Token then
                    return
                end
                tbl7.ServerHop.Retrying = false

                if not flag11 then
                    tbl12.ServerHop(pending.AntiLag, pending.RestartScript)
                end
            end)

            return true
        end

        tbl12.ScheduleAutoServerHop = function(arg)
            local serverHop = tbl7.ServerHop
            serverHop.AutoToken = serverHop.AutoToken + 1
            local autoToken = tbl7.ServerHop.AutoToken
            local v22 = flag11
            local flag12

            if flag11 then
                flag12 = v22
            else
                flag12 = not tbl8.AutoServerHop
            end

            if flag12 then
                return
            end

            task.delay(arg or tbl9.AutoServerHopTime, function()
                if flag11 or autoToken ~= tbl7.ServerHop.AutoToken or not tbl8.AutoServerHop then
                    return
                end

                if not tbl12.ServerHop(tbl8.RejoinWithAntiLag ~= false, tbl8.RejoinWithScript) and autoToken == tbl7.ServerHop.AutoToken and tbl8.AutoServerHop then
                    tbl12.ScheduleAutoServerHop(math.min(15, tbl9.AutoServerHopTime))
                end
            end)
        end

        TeleportService.TeleportInitFailed:Connect(function(arg, arg2, arg3, arg4, arg5)
            if arg ~= localPlayer or flag11 then
                return
            end

            if tbl7.ServerHop.Cancelled or tbl7.ServerHop.Busy and not tbl7.ServerHop.Pending then
                return
            end

            if tbl7.ServerHop.Pending and arg5 and arg5.ServerInstanceId ~= "" and arg5.ServerInstanceId ~= tbl7.ServerHop.Pending.ServerId then
                return
            end
            local flag12 = arg2 == Enum.TeleportResult.GameFull

            if not flag12 then
                flag12 = tostring(arg3):lower():find("full", 1, true)
            end

            if flag12 then
                if tbl12.RetryFullServerHop() then
                    return
                end
            else
                tbl7.ServerHop.Pending = nil
            end

            tbl12.UpdateServerHopButton()

            if tbl8.AutoServerHop then
                tbl12.ScheduleAutoServerHop(10)
            end
        end)

        tbl12.CreatePlayerDropdown = function(arg, arg2, arg3, arg4, arg5, arg6, arg7)
            if not arg or not arg3 then
                fn18("Something went wrong, tell the owner about this notification.")
                return
            end
            local flag12 = arg5 ~= false
            local flag13 = arg4 ~= false
            local tbl16 = { Dropdown = nil, Values = arg3, Selected = {}, Index = arg2, Multi = flag13 }

            local v22 = arg:AddDropdown(arg2 .. "Dropdown", {
                SpecialType = "Player",
                Default = nil,
                ExcludeLocalPlayer = true,
                Multi = flag13,
                AllowNull = true,
                Searchable = true,
                Text = arg7 or "Targets",
                FormatListValue = tbl12.FormatPlayer,
                FormatDisplayValue = tbl12.FormatPlayer,
                EnablePlayerImages = true,
                Callback = function(arg8)
                    table.clear(arg3)

                    if flag13 then
                        for k, v22 in pairs(arg8) do
                            if not tbl12.IsProtectedPlayer(k) then
                                arg3[k] = v22
                            end
                        end
                    elseif arg8 and not tbl12.IsProtectedPlayer(arg8) then
                        arg3[arg8] = true
                    end

                    table.clear(tbl16.Selected)

                    if flag13 then
                        for k, v22 in pairs(arg8) do
                            if not tbl12.IsProtectedPlayer(k) then
                                tbl16.Selected[k] = v22
                            end
                        end
                    elseif arg8 and not tbl12.IsProtectedPlayer(arg8) then
                        tbl16.Selected[arg8] = true
                    end

                    if arg6 then
                        arg6(arg8)
                    end
                end,
            })

            tbl16.Dropdown = v22
            table.insert(tbl7.PlayerDropdowns, tbl16)

            return v22
        end

        tbl12.GetTargets = function(arg, arg2)
            local tbl16 = {}

            if arg then
                for _, v22 in ipairs(tbl7.PlayerList) do
                    if v22 ~= localPlayer and not tbl12.IsProtectedPlayer(v22, true) then
                        table.insert(tbl16, v22)
                    end
                end
            else
                for k in pairs(arg2) do
                    if k and k.Parent and not tbl12.IsProtectedPlayer(k) then
                        table.insert(tbl16, k)
                    else
                        arg2[k] = nil
                    end
                end
            end

            return tbl16
        end

        tbl12.RunPlayerMethod = function(arg, arg2, arg3, arg4, arg5)
            if not arg2 then
                return
            end

            if arg4 then
                tbl10.Enqueue(arg, arg2, arg3, arg5)
                return
            end
            local ok, result = pcall(arg2, arg3)

            if not ok then
            end
        end

        tbl12.ProcessPlayer = function(arg, arg2, arg3, arg4, arg5)
            local function fn21(arg6, arg7)
                tbl12.RunPlayerMethod(arg6, arg7, arg, arg2, arg5)
            end

            if arg4 then
                local blobMethod = tbl9.BlobMethod

                if blobMethod == "Bring" then
                    fn21("Blob_Bring", tbl14.Bring)
                elseif blobMethod == "Grab" then
                    fn21("Blob_Grab", tbl14.GrabHold)
                elseif blobMethod == "Kill" then
                    fn21("Blob_Kill", tbl14.Kill)
                elseif blobMethod == "Follow" then
                    fn21("Blob_Follow", tbl14.Follow)
                elseif blobMethod == "Remove Gucci" then
                    fn21("Blob_RemoveGucci", tbl14.RemoveGucci)
                elseif blobMethod == "Lock" then
                    local fn22

                    if arg2 then
                        fn22 = function(arg6)
                            tbl14.LoopLock(arg6, arg5)
                        end
                    else
                        fn22 = tbl14.Lock
                    end

                    fn21("Blob_Lock", fn22)
                elseif blobMethod == "Kick" and not arg3 then
                    local loopKick

                    if arg2 then
                        loopKick = tbl14.LoopKick
                    else
                        loopKick = tbl14.Kick
                    end

                    fn21("Blob_Kick", loopKick)
                end

                return
            end

            local targetMethods = tbl7.TargetMethods
            local v22, v23 = tbl12.Char(arg)

            if targetMethods["Remove Invisibility"] and v23 then
                v23.Massless = false
            end

            if targetMethods.Bring then
                fn21("Bring", tbl12.BringPlayer)
            end

            local kick = targetMethods.Kick
            local flag12

            if kick then
                local flag13 = arg3 and tbl9.KickServerMethod == "Void"

                if flag13 then
                    flag12 = flag13
                else
                    flag12 = not arg3 and not arg2
                end
            else
                flag12 = kick
            end

            if flag12 then
                fn21("Kick", tbl12.Void)
            end

            if targetMethods.Kill then
                fn21("Kill", tbl12.Kill)
            end

            if targetMethods.Void then
                fn21("Void", tbl12.Void)
            end

            if targetMethods["Remove Gucci"] then
                fn21("Remove Gucci", tbl12.RemoveGucci)
            end

            if targetMethods["Destroy Food"] then
                fn21("Destroy Food", tbl12.EatAntiInput)
            end

            if targetMethods["Delete Seatables"] then
                fn21("Delete Seatables", tbl12.DeleteSeatables)
            end
        end

        tbl12.ProcessToyEffects = function(arg, arg2, arg3, arg4, arg5)
            local toyEffects = tbl7.ToyEffects

            if toyEffects.Oven then
                tbl12.RunPlayerMethod("ToyEffect_Oven", tbl12.MakeBlack, arg, arg2, arg5)
            end

            if toyEffects.Microwave then
                tbl12.RunPlayerMethod("ToyEffect_Microwave", tbl12.Microwave, arg, arg2, arg5)
            end

            if toyEffects.Banana then
                tbl12.RunPlayerMethod("ToyEffect_Banana", tbl12.BananaRagdoll, arg, arg2, arg5)
            end

            if toyEffects["Delete Limbs"] then
                tbl12.RunPlayerMethod("ToyEffect_DeleteLimbs", function(arg6)
                    tbl12.BreakLimb(arg6, tbl9.TargetedLimbTE)
                end, arg, arg2, arg5)
            end

            if toyEffects.Campfire then
                tbl12.RunPlayerMethod("ToyEffect_Campfire", tbl12.Campfire, arg, arg2, arg5)
            end

            if toyEffects.Fling then
                tbl12.RunPlayerMethod("ToyEffect_Fling", tbl12.Fling, arg, arg2, arg5)
            end
        end

        tbl12.CreateLoopToggle = function(arg, arg2, arg3, arg4, arg5, arg6, arg7)
            local str5

            if arg4 then
                str5 = "Server"
            else
                str5 = "Selected"
            end

            local str6

            if arg4 then
                str6 = "all"
            else
                str6 = "selected"
            end

            local processPlayer = arg7 or tbl12.ProcessPlayer
            local flag12 = processPlayer == tbl12.ProcessPlayer

            arg:AddToggle(arg2, {
                Text = "Loop Apply Method " .. str5,
                Default = false,
                Tooltip = "Keeps applying selected methods to " .. str6 .. " players",
                Callback = function(arg8)
                    tbl12.SetRuntimeToggle(arg3, arg8)
                    tbl10.LoopTokens[arg3] = (tbl10.LoopTokens[arg3] or 0) + 1
                    tbl10.Cancel(arg3)
                    if not arg8 then
                        if arg5 and not arg4 and tbl9.BlobMethod == "Grab" then
                            task.spawn(tbl14.FixSelected)
                        end
                        return
                    end
                    local v22 = tbl10.LoopTokens[arg3]

                    task.spawn(function()
                        while not flag11 and tbl8[arg3] and tbl10.LoopTokens[arg3] == v22 do
                            if arg5 and arg4 and tbl9.BlobMethod ~= "Grab" and next(tbl14.GrabServerHeld) then
                                pcall(tbl14.ClearGrabServer)
                            end

                            if arg5 and arg4 and tbl9.BlobMethod == "Kick" then
                                pcall(tbl14.KickServer)
                                task.wait()
                            elseif arg5 and arg4 and tbl9.BlobMethod == "Grab" then
                                task.wait()
                            else
                                if flag12 and not arg5 and arg4 and tbl7.TargetMethods.Kick and tbl9.KickServerMethod == "Circle + Lag" then
                                    pcall(tbl12.KickServer, true)
                                end

                                for _, v23 in ipairs(tbl12.GetTargets(arg4, arg6)) do
                                    if not (not tbl8[arg3] or tbl10.LoopTokens[arg3] ~= v22) then
                                        processPlayer(v23, true, arg4, arg5, arg3)
                                        continue
                                    end
                                    break
                                end
                            end

                            task.wait()
                        end

                        if arg5 and arg4 and tbl10.LoopTokens[arg3] == v22 then
                            pcall(tbl14.ClearGrabServer)
                        end
                    end)
                end,
            })
        end

        tbl12.CreateApplyButton = function(arg, arg2, arg3, arg4, arg5)
            local str5

            if arg2 then
                str5 = "Server"
            else
                str5 = "Selected"
            end

