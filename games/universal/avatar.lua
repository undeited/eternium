local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local tabs = eternium and eternium.UniversalTabs
local VisualTab = tabs and tabs.Visual
local MovementTab = tabs and tabs.Movement
if not VisualTab or not MovementTab then return end

local function notify(title, content, style)
    local ui = eternium and eternium.WindUI
    if ui and type(ui.Notify) == "function" then
        ui:Notify({ Title = title, Content = content, Style = style or "Info", Duration = 4 })
    end
end

local KORBLOX_ASSET_IDS = { Korblox = 139607718, Korblox2 = 139607673 }
local KORBLOX_PARTS = {
    Right = {
        { name = "RightUpperLeg", bodyPart = Enum.BodyPartR15.RightUpperLeg },
        { name = "RightLowerLeg", bodyPart = Enum.BodyPartR15.RightLowerLeg },
        { name = "RightFoot", bodyPart = Enum.BodyPartR15.RightFoot },
    },
    Left = {
        { name = "LeftUpperLeg", bodyPart = Enum.BodyPartR15.LeftUpperLeg },
        { name = "LeftLowerLeg", bodyPart = Enum.BodyPartR15.LeftLowerLeg },
        { name = "LeftFoot", bodyPart = Enum.BodyPartR15.LeftFoot },
    },
}
local assetCache = {}
local korbloxEnabled = false
local korblox2Enabled = false
local korbloxToken = 0
local korbloxState = { character = nil, humanoid = nil, originals = {}, replacements = {} }

local function getDescendants(roots)
    local result = {}
    for _, root in ipairs(roots) do
        table.insert(result, root)
        for _, object in ipairs(root:GetDescendants()) do
            table.insert(result, object)
        end
    end
    return result
end

local function findFolder(roots, names)
    for _, object in ipairs(getDescendants(roots)) do
        if (object:IsA("Folder") or object:IsA("Model")) and names[object.Name] then
            return object
        end
    end
end

local function findBodyPart(roots, partName)
    local normalized = partName:lower():gsub("[^%w]", "")
    for _, object in ipairs(getDescendants(roots)) do
        if object:IsA("BasePart") then
            local name = object.Name:lower():gsub("[^%w]", "")
            if name == normalized then return object end
        end
    end
end

local function loadAsset(assetId)
    if assetCache[assetId] then return assetCache[assetId] end
    local ok, objects = pcall(function()
        return game:GetObjects("rbxassetid://" .. tostring(assetId))
    end)
    if not ok then return nil, tostring(objects) end
    if type(objects) ~= "table" or #objects == 0 then
        return nil, "Roblox did not return the requested avatar asset."
    end
    assetCache[assetId] = objects
    return objects
end

local function restoreKorblox()
    local state = korbloxState
    local failed = false
    if state.humanoid and state.humanoid.Parent and state.character and state.character.Parent then
        for _, side in ipairs({ "Right", "Left" }) do
            for _, entry in ipairs(KORBLOX_PARTS[side]) do
                local original = state.originals[entry.name]
                if original then
                    local ok, result = pcall(function()
                        return state.humanoid:ReplaceBodyPartR15(entry.bodyPart, original)
                    end)
                    if ok and result then
                        local replacement = state.replacements[entry.name]
                        if replacement and replacement ~= original then
                            pcall(function() if replacement.Parent then replacement:Destroy() end end)
                        end
                        state.originals[entry.name] = nil
                        state.replacements[entry.name] = nil
                    else
                        failed = true
                    end
                end
            end
        end
    else
        for _, original in pairs(state.originals) do
            if original then pcall(function() original:Destroy() end) end
        end
        for _, replacement in pairs(state.replacements) do
            if replacement then pcall(function() replacement:Destroy() end) end
        end
    end
    if failed then return false end
    korbloxState = { character = nil, humanoid = nil, originals = {}, replacements = {} }
    return true
end

local function applyKorbloxSide(character, humanoid, roots, state, side)
    local fixed = findFolder(roots, { R15Fixed = true }) or findFolder(roots, { R15 = true })
    local artistIntent = findFolder(roots, { R15ArtistIntent = true })
    local sideParts = KORBLOX_PARTS[side]
    local sources = {}
    for _, entry in ipairs(sideParts) do
        sources[entry.name] = fixed and findBodyPart({ fixed }, entry.name) or nil
        if not sources[entry.name] and artistIntent then
            sources[entry.name] = findBodyPart({ artistIntent }, entry.name)
        end
    end

    local replaced = 0
    for _, entry in ipairs(sideParts) do
        local source = sources[entry.name]
        local original = character:FindFirstChild(entry.name)
        if source and original and original:IsA("BasePart") then
            local backup = original:Clone()
            backup.Name = entry.name
            backup.Parent = nil
            local replacement = source:Clone()
            replacement.Name = entry.name
            replacement.Anchored = false
            replacement.CanCollide = false
            replacement.CanTouch = false
            replacement.CanQuery = false
            replacement.Massless = true
            replacement.CFrame = original.CFrame
            local ok, result = pcall(function()
                return humanoid:ReplaceBodyPartR15(entry.bodyPart, replacement)
            end)
            if ok and result then
                state.originals[entry.name] = backup
                state.replacements[entry.name] = replacement
                replaced += 1
            else
                pcall(function() backup:Destroy() end)
                pcall(function() replacement:Destroy() end)
            end
        end
    end
    return replaced == #sideParts
end

local function applyKorblox()
    korbloxToken += 1
    local token = korbloxToken
    local selected = {}
    if korbloxEnabled then
        table.insert(selected, { side = "Right", assetId = KORBLOX_ASSET_IDS.Korblox })
    end
    if korblox2Enabled then
        table.insert(selected, { side = "Left", assetId = KORBLOX_ASSET_IDS.Korblox2 })
    end
    if #selected == 0 then
        if not restoreKorblox() then
            notify("Korblox", "Could not restore every original leg part. Reset your character and try again.", "Error")
        end
        return
    end

    local character = LocalPlayer.Character
    if not character then
        notify("Korblox", "Your character is not ready yet.", "Warning")
        return
    end
    if korbloxState.character and not restoreKorblox() then
        notify("Korblox", "Could not restore the previous leg parts. Reset your character and try again.", "Error")
        return
    end

    task.spawn(function()
        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
        if token ~= korbloxToken or LocalPlayer.Character ~= character then return end
        if not humanoid then
            notify("Korblox", "Could not find your character's humanoid.", "Error")
            return
        end
        if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
            korbloxEnabled = false
            korblox2Enabled = false
            notify("Korblox", "Korblox leg replacements are available on R15 characters only.", "Warning")
            return
        end

        local state = { character = character, humanoid = humanoid, originals = {}, replacements = {} }
        korbloxState = state
        for _, selection in ipairs(selected) do
            if token ~= korbloxToken or LocalPlayer.Character ~= character then
                if korbloxState == state then restoreKorblox() end
                return
            end
            local roots, assetError = loadAsset(selection.assetId)
            if token ~= korbloxToken or LocalPlayer.Character ~= character then
                if korbloxState == state then restoreKorblox() end
                return
            end
            if not roots then
                restoreKorblox()
                notify("Korblox", "Could not load asset " .. tostring(selection.assetId) .. ". " .. tostring(assetError), "Error")
                return
            end
            local ok, success = pcall(function()
                return applyKorbloxSide(character, humanoid, roots, state, selection.side)
            end)
            if not ok or not success then
                restoreKorblox()
                notify("Korblox", "Could not apply the " .. selection.side:lower() .. " leg parts from the asset.", "Error")
                return
            end
        end
        if token == korbloxToken and LocalPlayer.Character == character then
            notify("Korblox", "Selected Korblox leg replacements applied.", "Success")
        end
    end)
end

VisualTab:AddSection({ Title = "Avatar" })
VisualTab:AddToggle({
    Title = "Korblox",
    Description = "Applies the Korblox right leg replacement.",
    Default = false,
    Callback = function(state)
        korbloxEnabled = state == true
        applyKorblox()
    end,
})
VisualTab:AddToggle({
    Title = "Korblox 2",
    Description = "Applies the Korblox left leg replacement; can be used with Korblox.",
    Default = false,
    Callback = function(state)
        korblox2Enabled = state == true
        applyKorblox()
    end,
})

local walkFlingEnabled = false
local walkFlingConnection
local walkFlingBurstUntil = 0
local spinRoot
local savedAngularVelocity
local collisionRoot
local savedRootCollision
local WALK_FLING_ANGULAR_VELOCITY = Vector3.new(0, 10000, 0)
local WALK_FLING_RANGE = 5.5

local function getCharacter()
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    return character, humanoid, root
end

local function getNearbyPlayer(root)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local targetRoot = character and character:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health > 0 and targetRoot
                and (targetRoot.Position - root.Position).Magnitude <= WALK_FLING_RANGE then
                return targetRoot
            end
        end
    end
    return nil
end

local function restoreWalkFlingPhysics()
    if spinRoot and spinRoot.Parent and savedAngularVelocity then
        pcall(function() spinRoot.AssemblyAngularVelocity = savedAngularVelocity end)
    end
    spinRoot = nil
    savedAngularVelocity = nil
    if collisionRoot and collisionRoot.Parent and savedRootCollision ~= nil then
        pcall(function() collisionRoot.CanCollide = savedRootCollision end)
    end
    collisionRoot = nil
    savedRootCollision = nil
    walkFlingBurstUntil = 0
end

local function updateWalkFling()
    if not walkFlingEnabled or (eternium and eternium.IsClosed and eternium.IsClosed()) then
        restoreWalkFlingPhysics()
        return
    end
    local _, humanoid, root = getCharacter()
    if not humanoid or humanoid.Health <= 0 or not root then
        restoreWalkFlingPhysics()
        return
    end

    if collisionRoot ~= root then
        restoreWalkFlingPhysics()
        collisionRoot = root
        savedRootCollision = root.CanCollide
    end
    pcall(function() root.CanCollide = true end)

    local nearby = getNearbyPlayer(root)
    local now = os.clock()
    if nearby then
        if spinRoot ~= root then
            spinRoot = root
            savedAngularVelocity = root.AssemblyAngularVelocity
        end
        walkFlingBurstUntil = now + 0.2
    end

    if spinRoot == root and now <= walkFlingBurstUntil then
        pcall(function() root.AssemblyAngularVelocity = WALK_FLING_ANGULAR_VELOCITY end)
    elseif spinRoot == root then
        restoreWalkFlingPhysics()
    end
end

eternium.IsWalkFlingBurst = function()
    return walkFlingEnabled and os.clock() <= walkFlingBurstUntil
end

MovementTab:AddSection({ Title = "Fling" })
MovementTab:AddToggle({
    Title = "Walk Fling",
    Description = "Uses brief contact spin bursts near other players. Compatible with Anti-Fling protection.",
    Default = false,
    Callback = function(state)
        walkFlingEnabled = state == true
        if walkFlingEnabled then
            if not walkFlingConnection then
                walkFlingConnection = RunService.Heartbeat:Connect(updateWalkFling)
                eternium.Track(walkFlingConnection)
            end
        else
            restoreWalkFlingPhysics()
            if walkFlingConnection then
                walkFlingConnection:Disconnect()
                walkFlingConnection = nil
            end
        end
    end,
})

local characterConnection = LocalPlayer.CharacterAdded:Connect(function()
    korbloxToken += 1
    restoreKorblox()
    restoreWalkFlingPhysics()
    task.wait(0.5)
    if korbloxEnabled or korblox2Enabled then applyKorblox() end
end)
eternium.Track(characterConnection)
eternium.OnClose(function()
    korbloxToken += 1
    korbloxEnabled = false
    korblox2Enabled = false
    walkFlingEnabled = false
    eternium.IsWalkFlingBurst = nil
    restoreKorblox()
    restoreWalkFlingPhysics()
    if walkFlingConnection then
        walkFlingConnection:Disconnect()
        walkFlingConnection = nil
    end
    if characterConnection then characterConnection:Disconnect() end
end)
