local AURA_ASSETS = {
    starlight = "rbxassetid://134645216613107",
    heavenly = "rbxassetid://139300897520961",
    ribbon = "rbxassetid://132069507632161",
    sakura = "rbxassetid://81755778619404",
    angel = "rbxassetid://97658130917593",
    wind = "rbxassetid://80694081850877",
    flow = "rbxassetid://119913533725648",
    star = "rbxassetid://73754563740680",
}
task.spawn(function()
    for name, id in pairs(AURA_ASSETS) do
        local ok, obj = pcall(function() return game:GetObjects(id)[1] end)
        if ok and obj then EterniumState.auraAssets[name] = obj end
    end
end)
local function clearAuras()
    for _, part in ipairs(EterniumState.auraParts) do pcall(function() part:Destroy() end) end
    EterniumState.auraParts = {}
end
local function applyAuras()
    clearAuras()
    if not EterniumVisualSettings.AuraOn then return end
    local char = LocalPlayer.Character
    if not char then return end
    local count = 0
    for _ in pairs(EterniumVisualSettings.AuraSel) do count = count + 1 end
    if count == 0 then return end
    for name in pairs(EterniumVisualSettings.AuraSel) do
        local asset = EterniumState.auraAssets[name]
        if asset then
            local clone = asset:Clone()
            for _, part in ipairs(clone:GetChildren()) do
                local target = char:FindFirstChild(part.Name)
                if target then
                    for _, child in ipairs(part:GetChildren()) do
                        local c = child:Clone()
                        c.Parent = target
                        table.insert(EterniumState.auraParts, c)
                    end
                end
            end
            clone:Destroy()
        end
    end
end

local function applyForceField()
    local char = LocalPlayer.Character
    if not char then return end
    if not EterniumVisualSettings.ForceField then
        for part, data in pairs(EterniumState.ffOrig) do
            if part and part.Parent then
                part.Material = data.mat
                part.Color = data.col
            end
        end
        EterniumState.ffOrig = {}
        return
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") or part:IsA("MeshPart") then
            local insideTool = false
            local par = part.Parent
            while par and par ~= char do
                if par:IsA("Tool") then insideTool = true; break end
                par = par.Parent
            end
            if not insideTool then
                if not EterniumState.ffOrig[part] then
                    EterniumState.ffOrig[part] = { mat = part.Material, col = part.Color }
                end
                part.Material = Enum.Material.ForceField
                part.Color = EterniumVisualSettings.ForceFieldColor
            end
        end
    end
end

local function applyChinaHat()
    for _, part in ipairs(EterniumState.hatParts) do pcall(function() part:Destroy() end) end
    EterniumState.hatParts = {}
    if not EterniumVisualSettings.ChinaHat then return end
    local char = LocalPlayer.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local hat = Instance.new("Part")
    hat.Name = "ChinaHat"
    hat.Size = Vector3.new(1, 1, 1)
    hat.Color = EterniumVisualSettings.ChinaHatColor
    hat.Material = Enum.Material.Neon
    hat.Transparency = 0.2
    hat.CanCollide = false
    hat.Anchored = false
    hat.Parent = char
    table.insert(EterniumState.hatParts, hat)
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = "rbxassetid://1033714"
    mesh.Scale = Vector3.new(1.7, 1.1, 1.7)
    mesh.Parent = hat
    table.insert(EterniumState.hatParts, mesh)
    local weld = Instance.new("Weld")
    weld.Part0 = head
    weld.Part1 = hat
    weld.C0 = CFrame.new(0, 0.9, 0)
    weld.Parent = hat
    table.insert(EterniumState.hatParts, weld)
    local light = Instance.new("PointLight")
    light.Color = EterniumVisualSettings.ChinaHatColor
    light.Brightness = 1
    light.Range = 12
    light.Shadows = true
    light.Parent = hat
    table.insert(EterniumState.hatParts, light)
end

local function disconnectHeadlessTracking()
    if EterniumState.headlessCharacterConnection then
        pcall(function() EterniumState.headlessCharacterConnection:Disconnect() end)
        EterniumState.headlessCharacterConnection = nil
    end
    EterniumState.headlessCharacter = nil
    for object, record in pairs(EterniumState.headlessOriginals) do
        if record.connections then
            for _, connection in pairs(record.connections) do
                if connection then pcall(function() connection:Disconnect() end) end
            end
        end
        if object and object.Parent and record.values then
            for property, original in pairs(record.values) do
                pcall(function() object[property] = original end)
            end
        end
        EterniumState.headlessOriginals[object] = nil
    end
end

local function stopAccessoryRemoval(restore)
    local state = EterniumState.accessoryRemoval
    if state.connection then
        pcall(function() state.connection:Disconnect() end)
        state.connection = nil
    end
    for accessory, record in pairs(state.detached) do
        if record.weaponConnection then
            pcall(function() record.weaponConnection:Disconnect() end)
            record.weaponConnection = nil
        end
        if restore and accessory and accessory.Parent == nil then
            local parent = record.parent
            local canRestore = parent ~= nil and parent.Parent ~= nil
            if canRestore then
                pcall(function() accessory.Parent = parent end)
            end
        end
        state.detached[accessory] = nil
    end
    state.character = nil
end

local protectedWeaponDisplayRoots = setmetatable({}, { __mode = "k" })
local protectedWeaponDisplayObjects = setmetatable({}, { __mode = "k" })

local function isWeaponDisplayName(name)
    local normalized = tostring(name or ""):lower():gsub("[^%w]", "")
    return normalized:find("gun", 1, true) ~= nil or normalized:find("knife", 1, true) ~= nil
end

local function protectWeaponRoot(root)
    if not root then return end
    local protectedRoot = root
    local ancestor = root.Parent
    while ancestor do
        if ancestor:IsA("Accessory") or ancestor:IsA("Tool") then
            protectedRoot = ancestor
            break
        end
        ancestor = ancestor.Parent
    end
    protectedWeaponDisplayRoots[protectedRoot] = true
    protectedWeaponDisplayObjects[protectedRoot] = true
    for _, descendant in ipairs(protectedRoot:GetDescendants()) do
        protectedWeaponDisplayObjects[descendant] = true
    end
end

local function refreshWeaponDisplayProtection()
    local displays = workspace:FindFirstChild("WeaponDisplays")
    if displays then
        protectedWeaponDisplayRoots[displays] = true
        protectedWeaponDisplayObjects[displays] = true
        for _, object in ipairs(displays:GetDescendants()) do
            protectedWeaponDisplayObjects[object] = true
            if isWeaponDisplayName(object.Name) then
                protectWeaponRoot(object)
            end
        end
    end
    local function scanContainer(container)
        if not container then return end
        for _, object in ipairs(container:GetDescendants()) do
            if isWeaponDisplayName(object.Name) then
                protectWeaponRoot(object)
            end
        end
    end
    scanContainer(LocalPlayer.Character)
    scanContainer(LocalPlayer:FindFirstChildOfClass("Backpack"))
end

local weaponDisplayRoot = workspace:FindFirstChild("WeaponDisplays")
if weaponDisplayRoot then
    table.insert(EterniumState.listenerConns, weaponDisplayRoot.DescendantAdded:Connect(function(object)
        protectedWeaponDisplayObjects[object] = true
        local ancestor = object
        while ancestor and ancestor ~= weaponDisplayRoot do
            if isWeaponDisplayName(ancestor.Name) then
                protectWeaponRoot(ancestor)
                break
            end
            ancestor = ancestor.Parent
        end
    end))
end

table.insert(EterniumState.listenerConns, workspace.ChildAdded:Connect(function(child)
    if child.Name == "WeaponDisplays" then
        protectedWeaponDisplayRoots[child] = true
        protectedWeaponDisplayObjects[child] = true
        table.insert(EterniumState.listenerConns, child.DescendantAdded:Connect(function(object)
            protectedWeaponDisplayObjects[object] = true
            local ancestor = object
            while ancestor and ancestor ~= child do
                if isWeaponDisplayName(ancestor.Name) then
                    protectWeaponRoot(ancestor)
                    break
                end
                ancestor = ancestor.Parent
            end
        end))
    end
end))

local function isProtectedWeaponDisplay(object, includeContainers)
    if not object then return false end
    refreshWeaponDisplayProtection()
    if protectedWeaponDisplayObjects[object] then return true end
    local current = object
    while current do
        if current.Name == "WeaponDisplays" and current.Parent == workspace then return true end
        if current.Name == "GunDisplay" or current.Name == "KnifeDisplay" then return true end
        if isWeaponDisplayName(current.Name) and (current:IsA("Model") or current:IsA("Tool") or current:IsA("Accessory") or current:IsA("BasePart")) then
            return true
        end
        if protectedWeaponDisplayObjects[current] then return true end
        current = current.Parent
    end
    if includeContainers then
        for _, descendant in ipairs(object:GetDescendants()) do
            if protectedWeaponDisplayObjects[descendant] or (isWeaponDisplayName(descendant.Name) and (descendant:IsA("Model") or descendant:IsA("Tool") or descendant:IsA("Accessory") or descendant:IsA("BasePart"))) then
                return true
            end
        end
    end
    for display in pairs(protectedWeaponDisplayRoots) do
        local ok, related = pcall(function()
            return object == display or object:IsDescendantOf(display) or (includeContainers and display:IsDescendantOf(object))
        end)
        if ok and related then return true end
    end
    return false
end

local function restoreProtectedAccessory(accessory, record, state)
    if not accessory or state.detached[accessory] ~= record or not isProtectedWeaponDisplay(accessory, true) then return false end
    local parent = record.parent
    if parent and parent.Parent then
        pcall(function() accessory.Parent = parent end)
    end
    if record.weaponConnection then
        pcall(function() record.weaponConnection:Disconnect() end)
        record.weaponConnection = nil
    end
    state.detached[accessory] = nil
    return true
end

local function detachCharacterAccessory(accessory, character)
    if EterniumVisualSettings.Headless then return end
    if not accessory or not character or not accessory.Parent then return end
    if isProtectedWeaponDisplay(accessory, true) then return end
    if not (accessory:IsA("Accessory") or accessory:IsA("Accoutrement")) then return end
    if not accessory:IsDescendantOf(character) then return end
    local state = EterniumState.accessoryRemoval
    if state.detached[accessory] then return end
    local record = { parent = accessory.Parent }
    state.detached[accessory] = record
    record.weaponConnection = accessory.DescendantAdded:Connect(function()
        task.defer(function()
            restoreProtectedAccessory(accessory, record, state)
        end)
    end)
    pcall(function() accessory.Parent = nil end)
    task.delay(0.25, function()
        restoreProtectedAccessory(accessory, record, state)
    end)
end

local function getHeadAncestor(object, character)
    local current = object
    while current and current ~= character do
        if current:IsA("Accessory") or current:IsA("Accoutrement") or current:IsA("Tool") then
            return nil
        end
        if current:IsA("BasePart") and current.Name == "Head" and current.Parent == character then
            return current
        end
        current = current.Parent
    end
    return nil
end

local function trackHeadlessProperty(object, property)
    if not object or not object.Parent then return end
    local character = EterniumState.headlessCharacter
    if not character then return end
    local isHeadPart = object:IsA("BasePart") and object.Name == "Head" and object.Parent == character and property == "LocalTransparencyModifier"
    local isHeadFace = (object:IsA("Decal") or object:IsA("Texture")) and property == "Transparency" and getHeadAncestor(object, character) ~= nil
    if not isHeadPart and not isHeadFace then return end

    local record = EterniumState.headlessOriginals[object]
    if not record then
        record = { values = {}, connections = {} }
        EterniumState.headlessOriginals[object] = record
    end
    if record.values[property] == nil then
        local ok, original = pcall(function() return object[property] end)
        if not ok then return end
        record.values[property] = original
    end
    if not record.connections[property] then
        local ok, connection = pcall(function()
            return object:GetPropertyChangedSignal(property):Connect(function()
                local stillHeadVisual = (property == "LocalTransparencyModifier" and object:IsA("BasePart") and object.Name == "Head" and object.Parent == character)
                    or (property == "Transparency" and (object:IsA("Decal") or object:IsA("Texture")) and getHeadAncestor(object, character) ~= nil)
                if EterniumVisualSettings.Headless and object.Parent and stillHeadVisual then
                    pcall(function()
                        if object[property] ~= 1 then object[property] = 1 end
                    end)
                end
            end)
        end)
        if ok then record.connections[property] = connection end
    end
    pcall(function()
        if object[property] ~= 1 then object[property] = 1 end
    end)
end

local function hideHeadlessPart(head)
    local character = EterniumState.headlessCharacter
    if not character or not head or not head:IsA("BasePart") or head.Name ~= "Head" or head.Parent ~= character then return end
    trackHeadlessProperty(head, "LocalTransparencyModifier")
    for _, object in ipairs(head:GetDescendants()) do
        if object:IsA("Decal") or object:IsA("Texture") then
            trackHeadlessProperty(object, "Transparency")
        end
    end
end

local KORBLOX_ASSET_IDS = { Korblox = 139607718, Korblox2 = 139607673 }
local KORBLOX_R15_PARTS = {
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
local korbloxAssetRoots = {}

local function getKorbloxDescendants(roots)
    local descendants = {}
    for _, root in ipairs(roots) do
        table.insert(descendants, root)
        for _, object in ipairs(root:GetDescendants()) do
            table.insert(descendants, object)
        end
    end
    return descendants
end

local function findKorbloxFolder(roots, names)
    for _, object in ipairs(getKorbloxDescendants(roots)) do
        if (object:IsA("Folder") or object:IsA("Model")) and names[object.Name] then
            return object
        end
    end
end

local function findKorbloxCharacterMesh(roots)
    for _, object in ipairs(getKorbloxDescendants(roots)) do
        if object:IsA("CharacterMesh") and object.BodyPart == Enum.BodyPart.RightLeg then
            return object
        end
    end
end

local function findKorbloxSpecialMesh(roots)
    for _, object in ipairs(getKorbloxDescendants(roots)) do
        if object:IsA("SpecialMesh") then return object end
    end
end

local function findKorbloxMeshPart(roots)
    for _, object in ipairs(getKorbloxDescendants(roots)) do
        if object:IsA("MeshPart") then return object end
    end
end

local function findKorbloxBodyPart(roots, partName)
    local normalized = partName:lower():gsub("[^%w]", "")
    for _, object in ipairs(getKorbloxDescendants(roots)) do
        if object:IsA("BasePart") then
            local name = object.Name:lower():gsub("[^%w]", "")
            if name == normalized then return object end
        end
    end
end

local function loadKorbloxAsset(assetId)
    if korbloxAssetRoots[assetId] then return korbloxAssetRoots[assetId] end
    local ok, objects = pcall(function()
        return game:GetObjects("rbxassetid://" .. assetId)
    end)
    if not ok then return nil, tostring(objects) end
    if type(objects) ~= "table" or #objects == 0 then
        return nil, "Roblox did not return the Korblox asset."
    end
    korbloxAssetRoots[assetId] = objects
    return objects
end

local function newKorbloxState()
    return {
        character = nil,
        humanoid = nil,
        kind = nil,
        applied = false,
        r6Created = {},
        r6Detached = {},
        r15Originals = {},
        r15Replacements = {},
        r6Target = nil,
        r6TargetLocalTransparency = nil,
        r6OriginalDescription = nil,
    }
end

local function restoreKorblox()
    local state = EterniumState.korbloxState
    local character = state and state.character
    local restoreFailed = false

    if state and state.kind == "R15" then
        if state.humanoid and state.humanoid.Parent and character and character.Parent then
            for _, side in ipairs({ "Right", "Left" }) do
                for _, entry in ipairs(KORBLOX_R15_PARTS[side]) do
                    local original = state.r15Originals[entry.name]
                    if original then
                        local ok, restored = pcall(function()
                            return state.humanoid:ReplaceBodyPartR15(entry.bodyPart, original)
                        end)

                        if ok and restored then
                            local replacement = state.r15Replacements[entry.name]
                            if replacement and replacement ~= original then
                                pcall(function()
                                    if replacement.Parent then
                                        replacement:Destroy()
                                    end
                                end)
                            end
                            state.r15Originals[entry.name] = nil
                            state.r15Replacements[entry.name] = nil
                        else
                            restoreFailed = true
                        end
                    end
                end
            end
        else
            for _, original in pairs(state.r15Originals) do
                if original then pcall(function() original:Destroy() end) end
            end
        end
    elseif state and state.kind == "R6" then
        if state.humanoid and state.humanoid.Parent and state.r6OriginalDescription then
            local ok = pcall(function()
                state.humanoid:ApplyDescription(state.r6OriginalDescription)
            end)
            if not ok then restoreFailed = true end
        end
        for _, object in ipairs(state.r6Created) do
            if object then pcall(function() object:Destroy() end) end
        end
        for _, entry in ipairs(state.r6Detached) do
            if entry.object and entry.parent then
                pcall(function() entry.object.Parent = entry.parent end)
            end
        end
        if state.r6Target and state.r6Target.Parent and state.r6TargetLocalTransparency ~= nil then
            pcall(function()
                state.r6Target.LocalTransparencyModifier = state.r6TargetLocalTransparency
            end)
        end
    end

    if restoreFailed then
        state.applied = false
        return false
    end
    if state and state.r6OriginalDescription then
        pcall(function() state.r6OriginalDescription:Destroy() end)
    end

    EterniumState.korbloxState = newKorbloxState()
    return true
end

local function applyKorbloxR15(character, humanoid, roots, state, side)
    local parts = KORBLOX_R15_PARTS[side]
    local fixed = findKorbloxFolder(roots, { R15Fixed = true })
    if not fixed then
        fixed = findKorbloxFolder(roots, { R15 = true })
    end
    local artistIntent = findKorbloxFolder(roots, { R15ArtistIntent = true })
    local sources = {}

    for _, entry in ipairs(parts) do
        sources[entry.name] = fixed and findKorbloxBodyPart({ fixed }, entry.name) or nil
        if not sources[entry.name] and artistIntent then
            sources[entry.name] = findKorbloxBodyPart({ artistIntent }, entry.name)
        end
    end

    local count = 0
    for _, entry in ipairs(parts) do
        local source = sources[entry.name]
        local original = character:FindFirstChild(entry.name)
        if source and original and original:IsA("BasePart") then
            local originalBackup = original:Clone()
            originalBackup.Name = entry.name
            originalBackup.Parent = nil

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
                state.r15Originals[entry.name] = originalBackup
                state.r15Replacements[entry.name] = replacement
                count += 1
            else
                pcall(function() originalBackup:Destroy() end)
                pcall(function() replacement:Destroy() end)
            end
        end
    end
    return count == #parts
end

local function applyKorblox()
    EterniumState.korbloxToken += 1
    local token = EterniumState.korbloxToken
    local selected = {}

    if EterniumVisualSettings.Korblox then
        table.insert(selected, { side = "Right", assetId = KORBLOX_ASSET_IDS.Korblox })
    end
    if EterniumVisualSettings.Korblox2 then
        table.insert(selected, { side = "Left", assetId = KORBLOX_ASSET_IDS.Korblox2 })
    end

    if #selected == 0 then
        local restored = restoreKorblox()
        if not restored and not eterniumClosing then
            EterniumUI:Notify({ Title = "Korblox", Content = "Could not restore every original R15 leg part. Reset your character and try again.", Style = "Error", Duration = 5 })
        end
        return
    end

    local character = LocalPlayer.Character
    if not character then
        EterniumUI:Notify({ Title = "Korblox", Content = "Your character is not ready yet.", Style = "Warning", Duration = 3 })
        return
    end

    if EterniumState.korbloxState.character then
        if not restoreKorblox() then
            EterniumUI:Notify({ Title = "Korblox", Content = "Could not restore the previous leg parts. Reset your character and try again.", Style = "Error", Duration = 5 })
            return
        end
    end

    task.spawn(function()
        local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 10)
        if token ~= EterniumState.korbloxToken or LocalPlayer.Character ~= character then return end
        if not humanoid then
            EterniumUI:Notify({ Title = "Korblox", Content = "Could not find your character's humanoid.", Style = "Error", Duration = 4 })
            return
        end

        if humanoid.RigType == Enum.HumanoidRigType.R6 then
            local state = newKorbloxState()
            state.character = character
            state.humanoid = humanoid
            state.kind = "R6"
            EterniumState.korbloxState = state
            local ok, originalDescription = pcall(function()
                return humanoid:GetAppliedDescription()
            end)
            if not ok or not originalDescription then
                restoreKorblox()
                EterniumUI:Notify({ Title = "Korblox", Content = "Could not read your current avatar description.", Style = "Error", Duration = 4 })
                return
            end
            state.r6OriginalDescription = originalDescription:Clone()
            local description = originalDescription:Clone()
            for _, selection in ipairs(selected) do
                if selection.side == "Right" then
                    description.RightLeg = selection.assetId
                else
                    description.LeftLeg = selection.assetId
                end
            end
            local applyOk, applyError = pcall(function()
                humanoid:ApplyDescription(description)
            end)
            description:Destroy()
            if not applyOk then
                restoreKorblox()
                EterniumUI:Notify({ Title = "Korblox", Content = "Could not apply the R6 leg assets: " .. tostring(applyError), Style = "Error", Duration = 5 })
                return
            end
            state.applied = true
            EterniumUI:Notify({ Title = "Korblox", Content = "Selected Korblox leg replacements applied to R6.", Style = "Success", Duration = 3 })
            return
        end

        local state = newKorbloxState()
        state.character = character
        state.humanoid = humanoid
        state.kind = "R15"
        EterniumState.korbloxState = state

        for _, selection in ipairs(selected) do
            if token ~= EterniumState.korbloxToken or LocalPlayer.Character ~= character then
                if EterniumState.korbloxState == state then restoreKorblox() end
                return
            end

            local roots, assetError = loadKorbloxAsset(selection.assetId)
            if token ~= EterniumState.korbloxToken or LocalPlayer.Character ~= character then
                if EterniumState.korbloxState == state then restoreKorblox() end
                return
            end
            if not roots then
                restoreKorblox()
                EterniumUI:Notify({ Title = "Korblox", Content = "Could not load asset " .. tostring(selection.assetId) .. ". " .. tostring(assetError or "Asset unavailable."), Style = "Error", Duration = 5 })
                return
            end

            local applyOk, success = pcall(function()
                return applyKorbloxR15(character, humanoid, roots, state, selection.side)
            end)
            if not applyOk or not success then
                restoreKorblox()
                local message = applyOk and (selection.side .. " leg parts were not found in the asset.") or tostring(success)
                EterniumUI:Notify({ Title = "Korblox", Content = "Could not apply Korblox. " .. message, Style = "Error", Duration = 5 })
                return
            end
        end

        if token ~= EterniumState.korbloxToken or LocalPlayer.Character ~= character then
            if EterniumState.korbloxState == state then restoreKorblox() end
            return
        end

        state.applied = true
        local appliedSides = {}
        for _, selection in ipairs(selected) do
            table.insert(appliedSides, selection.side:lower())
        end
        EterniumUI:Notify({ Title = "Korblox", Content = table.concat(appliedSides, " and ") .. " Korblox applied.", Style = "Success", Duration = 3 })
    end)
end

local function setupKillEffect()
    for _, c in ipairs(EterniumState.killConns) do
        if c then c:Disconnect() end
    end
    EterniumState.killConns = {}
    if not EterniumVisualSettings.KillEffect then return end
    local function onDeath(victim, victimChar)
        if victim == LocalPlayer then return end
        if not isLocalMurderer() and not isLocalSheriff() then return end
        local hrp = victimChar and victimChar:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local clone = victimChar:Clone()
        local cloneHrp = clone:FindFirstChild("HumanoidRootPart")
        if cloneHrp then cloneHrp.Transparency = 1 end
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                if part.Name ~= "HumanoidRootPart" then
                    part.Anchored = true
                    part.CanCollide = false
                    part.Material = Enum.Material.Neon
                    part.Color = EterniumVisualSettings.KillEffectColor
                    part.Transparency = 0
                    if part:IsA("MeshPart") then part.TextureID = "" end
                end
            elseif part:IsA("Decal") or part:IsA("Texture") then
                part:Destroy()
            elseif part:IsA("Script") or part:IsA("LocalScript") or part:IsA("ModuleScript") then
                part:Destroy()
            elseif part:IsA("Humanoid") or part:IsA("Tool") then
                part:Destroy()
            end
        end
        for _, w in ipairs(clone:GetDescendants()) do
            if w:IsA("Weld") or w:IsA("Motor6D") then w:Destroy() end
        end
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then part.Anchored = true end
        end
        pcall(function() clone:SetPrimaryPartCFrame(hrp.CFrame) end)
        clone.Parent = workspace
        task.spawn(function()
            for i = 1, 60 do
                task.wait(2 / 60)
                for _, part in ipairs(clone:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = math.min(1, part.Transparency + 1 / 60)
                    end
                end
            end
            clone:Destroy()
        end)
    end
    local function bindChar(plr, char)
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            table.insert(EterniumState.killConns, hum.Died:Connect(function() onDeath(plr, char) end))
        end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            if plr.Character then bindChar(plr, plr.Character) end
            table.insert(EterniumState.killConns, plr.CharacterAdded:Connect(function(char)
                task.wait(0.3)
                if EterniumVisualSettings.KillEffect then bindChar(plr, char) end
            end))
        end
    end
    table.insert(EterniumState.killConns, Players.PlayerAdded:Connect(function(plr)
        table.insert(EterniumState.killConns, plr.CharacterAdded:Connect(function(char)
            task.wait(0.3)
            if EterniumVisualSettings.KillEffect then bindChar(plr, char) end
        end))
    end))
end

EterniumState.knifeParticleConns = {}
EterniumState.knifeParticleConns = {}
EterniumState.removedKnifeEffects = {}
EterniumState.knifeEffectClasses = { "ParticleEmitter", "Fire", "Smoke", "Sparkles" }

EterniumState.isKnifeEffect = function(object)
    for _, className in ipairs(EterniumState.knifeEffectClasses) do
        if object:IsA(className) then return true end
    end
    return false
end

EterniumState.isKnifeParticle = function(object)
    if not EterniumState.isKnifeEffect(object) then return false end
    local inWorkspace = object:IsDescendantOf(workspace)
    local inBackpack = LocalPlayer.Backpack and object:IsDescendantOf(LocalPlayer.Backpack)
    if not (inWorkspace or inBackpack) then return false end
    local ancestor = object.Parent
    while ancestor and ancestor ~= game do
        local name = tostring(ancestor.Name):lower()
        if name:find("knife", 1, true) then return true end
        if inWorkspace and name:find("raggy", 1, true) then return true end
        ancestor = ancestor.Parent
    end
    return false
end

EterniumState.removeKnifeEffect = function(object)
    if not object.Enabled then return false end
    object.Enabled = false
    table.insert(EterniumState.removedKnifeEffects, object)
    return true
end

EterniumState.restoreKnifeEffects = function()
    for _, object in ipairs(EterniumState.removedKnifeEffects) do
        if object.Parent then
            object.Enabled = true
        end
    end
    EterniumState.removedKnifeEffects = {}
end

EterniumState.sweepKnifeParticles = function()
    local removed = 0
    local roots = { workspace }
    if LocalPlayer.Backpack then table.insert(roots, LocalPlayer.Backpack) end
    for _, root in ipairs(roots) do
        for _, object in ipairs(root:GetDescendants()) do
            if EterniumState.isKnifeParticle(object) and EterniumState.removeKnifeEffect(object) then
                removed = removed + 1
            end
        end
    end
    return removed
end

EterniumState.stopKnifeParticles = function()
    for _, connection in ipairs(EterniumState.knifeParticleConns) do
        pcall(function() connection:Disconnect() end)
    end
    EterniumState.knifeParticleConns = {}
end

EterniumState.applyKnifeParticles = function()
    EterniumState.stopKnifeParticles()
    if not EterniumVisualSettings.RemoveKnifeParticles then
        EterniumState.restoreKnifeEffects()
        return 0
    end
    local removed = EterniumState.sweepKnifeParticles()
    local function watch(root)
        table.insert(EterniumState.knifeParticleConns, root.DescendantAdded:Connect(function(object)
            if EterniumState.isKnifeParticle(object) then
                EterniumState.removeKnifeEffect(object)
            end
        end))
    end
    watch(workspace)
    if LocalPlayer.Backpack then watch(LocalPlayer.Backpack) end
    table.insert(EterniumState.knifeParticleConns, LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if EterniumVisualSettings.RemoveKnifeParticles then
            EterniumState.applyKnifeParticles()
        end
    end))
    return removed
end
