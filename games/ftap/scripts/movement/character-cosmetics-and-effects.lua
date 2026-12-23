                    tbl12.UpdateCustomCrosshair()
                end

                local tbl16 = {}

                local function fn21(arg, arg2)
                    tbl7.CharacterHighlightParts[arg] = nil
                    arg2.MaterialConnection:Disconnect()
                    arg2.ColorConnection:Disconnect()

                    if arg.Parent then
                        local color = arg2.Color
                        local physical = arg2.Physical
                        arg.Material = arg2.Material
                        arg.Color = color
                        arg.CustomPhysicalProperties = physical
                    end
                end

                tbl12.ApplyCharacterHighlightPart = function(arg, affect)
                    if not (arg and arg:IsA("BasePart")) then
                        return
                    end
                    local tbl17 = tbl7.CharacterHighlightParts[arg]

                    if arg.Parent and not flag11 and tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects[affect] then
                        if not tbl17 then
                            tbl17 = {
                                Material = arg.Material,
                                Color = arg.Color,
                                Affect = affect,
                                Physical = arg.CustomPhysicalProperties,
                                CurrentPhysical = arg.CurrentPhysicalProperties,
                            }

                            tbl7.CharacterHighlightParts[arg] = tbl17

                            tbl17.MaterialConnection = arg:GetPropertyChangedSignal("Material"):Connect(function()
                                if arg.Material ~= Enum.Material.ForceField and tbl7.CharacterHighlightParts[arg] == tbl17 and not flag11 and tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects[tbl17.Affect] then
                                    arg.Material = Enum.Material.ForceField
                                end
                            end)

                            tbl17.ColorConnection = arg:GetPropertyChangedSignal("Color"):Connect(function()
                                if arg.Color ~= tbl9.ForcefieldColor and tbl7.CharacterHighlightParts[arg] == tbl17 and not flag11 and tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects[tbl17.Affect] then
                                    arg.Color = tbl9.ForcefieldColor
                                end
                            end)
                        end

                        tbl17.Affect = affect

                        if affect == "Character" and arg.CustomPhysicalProperties ~= tbl17.CurrentPhysical then
                            arg.CustomPhysicalProperties = tbl17.CurrentPhysical
                        end

                        if arg.Material ~= Enum.Material.ForceField then
                            arg.Material = Enum.Material.ForceField
                        end

                        if arg.Color ~= tbl9.ForcefieldColor then
                            arg.Color = tbl9.ForcefieldColor
                        end
                    elseif tbl17 then
                        fn21(arg, tbl17)
                    end
                end

                tbl12.UpdateCharacterHighlightAffects = function()
                    for k, characterHighlightPart in pairs(tbl7.CharacterHighlightParts) do
                        if not k.Parent or flag11 or not tbl8.ForcefieldChar or not tbl7.CharacterHighlightAffects[characterHighlightPart.Affect] then
                            fn21(k, characterHighlightPart)
                        end
                    end

                    if not flag11 and tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects["Coconut Forms"] then
                        for _, v23 in tbl7.CoconutForms.Models, nil, nil do
                            for _, v24 in v23:QueryDescendants("BasePart") do
                                tbl12.ApplyCharacterHighlightPart(v24, "Coconut Forms")
                            end
                        end
                    end

                    if not flag11 and tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects["Anti Kick"] and v18 then
                        for _, v23 in v18:GetChildren() do
                            tbl12.ApplyCharacterHighlightPart(v23, "Anti Kick")
                        end
                    end

                    tbl12.UpdateChinaHat()
                end

                tbl12.ClearChinaHat = function()
                    if tbl16.Hat then
                        tbl16.Hat:Destroy()
                        tbl16.Hat = nil
                    end
                end

                tbl12.UpdateChinaHat = function()
                    local hat = tbl16.Hat
                    if not (hat and hat.Parent) then
                        return
                    end
                    local chinaHat = tbl8.ForcefieldChar and tbl7.CharacterHighlightAffects["China Hat"]
                    local forceField

                    if chinaHat then
                        forceField = Enum.Material.ForceField
                    else
                        forceField = Enum.Material.Neon
                    end

                    local forcefieldColor

                    if chinaHat then
                        forcefieldColor = tbl9.ForcefieldColor
                    else
                        forcefieldColor = tbl9.ChinaHatColor
                    end

                    local transparency

                    if chinaHat then
                        transparency = 0
                    else
                        transparency = 0.75
                    end

                    if hat.Material ~= forceField then
                        hat.Material = forceField
                    end

                    if hat.Color ~= forcefieldColor then
                        hat.Color = forcefieldColor
                    end

                    if hat.Transparency ~= transparency then
                        hat.Transparency = transparency
                    end
                end

                tbl12.CreateChinaHat = function(arg)
                    local head = arg and arg:WaitForChild("Head", 5)
                    if flag11 or not tbl8.ChinaHat or arg ~= localPlayer.Character or not head then
                        return
                    end
                    tbl12.ClearChinaHat()
                    local meshPart = Instance.new("MeshPart")
                    tbl16.Hat = meshPart
                    meshPart.Name = "RSCChinaHat"
                    meshPart.MeshId = "rbxassetid://1778999"
                    meshPart.Size = Vector3.new(3, 0.7, 3)
                    meshPart.Transparency = 0.75
                    meshPart.CanCollide = false
                    meshPart.CanTouch = false
                    meshPart.CanQuery = false
                    meshPart.Massless = true
                    meshPart.CastShadow = false
                    meshPart.DoubleSided = true
                    local v23 = currentCamera
                    meshPart.CFrame = head.CFrame * CFrame.new(0, 1, 0)
                    meshPart.Parent = v23
                    local weldConstraint = Instance.new("WeldConstraint", meshPart)
                    weldConstraint.Part0 = meshPart
                    weldConstraint.Part1 = head
                    tbl12.UpdateChinaHat()
                end

                tbl12.SetChinaHat = function(chinaHat)
                    tbl8.ChinaHat = chinaHat

                    tbl12.SetRuntimeConnection("ChinaHatRespawn", localPlayer.CharacterAdded, chinaHat, function(arg)
                        task.defer(tbl12.CreateChinaHat, arg)
                    end)

                    tbl12.SetRuntimeConnection("ChinaHatVisibility", RunService.RenderStepped, chinaHat, function()
                        if tbl16.Hat then
                            local hat = tbl16.Hat
                            local localTransparencyModifier

                            if (currentCamera.CFrame.Position - currentCamera.Focus.Position).Magnitude <= 0.6 then
                                localTransparencyModifier = 1
                            else
                                localTransparencyModifier = 0
                            end

                            hat.LocalTransparencyModifier = localTransparencyModifier
                        end
                    end)

                    if chinaHat then
                        task.defer(tbl12.CreateChinaHat, localPlayer.Character)
                    else
                        tbl12.ClearChinaHat()
                    end
                end

                local function fn22()
                    if tbl16.Connection then
                        tbl16.Connection:Disconnect()
                        tbl16.Connection = nil
                    end

                    tbl16.Character = nil

                    for k, characterHighlightPart in pairs(tbl7.CharacterHighlightParts) do
                        if characterHighlightPart.Affect == "Character" then
                            fn21(k, characterHighlightPart)
                        end
                    end
                end

                local function fn23(descendant)
                    if not tbl16.Character or not descendant:IsDescendantOf(tbl16.Character) then
                        return
                    end
                    tbl12.ApplyCharacterHighlightPart(descendant, "Character")
                end

                local function fn24(character)
                    fn22()
                    if flag11 or not tbl8.ForcefieldChar or not tbl7.CharacterHighlightAffects.Character or not character then
                        return
                    end
                    tbl16.Character = character
                    tbl16.Connection = character.DescendantAdded:Connect(fn23)

                    for _, v23 in ipairs(character:QueryDescendants("BasePart")) do
                        fn23(v23)
                    end
                end

                tbl12.UpdateCharacterHighlight = function()
                    if flag11 or not tbl8.ForcefieldChar then
                        return
                    end
                    local character = tbl16.Character
                    local forcefieldColor = tbl9.ForcefieldColor

                    for k, characterHighlightPart in pairs(tbl7.CharacterHighlightParts) do
                        if not k.Parent or not tbl7.CharacterHighlightAffects[characterHighlightPart.Affect] or characterHighlightPart.Affect == "Character" and (not character or not k:IsDescendantOf(character)) then
                            fn21(k, characterHighlightPart)
                        elseif k.Color ~= forcefieldColor then
                            k.Color = forcefieldColor
                        end
                    end

                    tbl12.UpdateChinaHat()
                end

                tbl12.SetCharacterHighlight = function(forcefieldChar)
                    tbl8.ForcefieldChar = forcefieldChar
                    local character = forcefieldChar and tbl7.CharacterHighlightAffects.Character

                    tbl12.SetRuntimeConnection("CharacterHighlightRespawn", localPlayer.CharacterAdded, character, function(arg)
                        task.defer(fn24, arg)
                    end)

                    tbl12.SetRuntimeConnection("CharacterHighlightAppearance", localPlayer.CharacterAppearanceLoaded, character, function(arg)
                        if arg ~= tbl16.Character then
                            return
                        end
                        tbl12.UpdateCharacterHighlight()
                    end)

                    if not character then
                        fn22()
                    elseif tbl16.Character ~= localPlayer.Character then
                        fn24(localPlayer.Character)
                    end

                    tbl12.UpdateCharacterHighlightAffects()
                end
            end

            tbl12.UpdateParticles = function(arg)
                local particleSettings = tbl7.ParticleSettings
                local flag12 = not arg

                if flag12 or arg == "BoxSize" then
                    part2.Size = Vector3.one * particleSettings.BoxSize
                end

                if flag12 or arg == "Texture" then
                    particleEmitter.Texture = particleSettings.Texture
                end

                if flag12 or arg == "Count" then
                    particleEmitter.Rate = particleSettings.Count
                end

                if flag12 or arg == "LifeTime" then
                    particleEmitter.Lifetime = NumberRange.new(particleSettings.LifeTime)
                end

                if flag12 or arg == "SpeedMin" or arg == "SpeedMax" then
                    particleEmitter.Speed = NumberRange.new(particleSettings.SpeedMin, particleSettings.SpeedMax)
                end

                if flag12 or arg == "Color" then
                    particleEmitter.Color = ColorSequence.new(particleSettings.Color)
                end

                if flag12 or arg == "ParticleSize" then
                    local v23 = particleEmitter
                    local numberSequence = NumberSequence.new
                    local tbl16 = {}
                    local v24 = NumberSequenceKeypoint.new(0, 0)
                    local v25 = NumberSequenceKeypoint.new(0.1, particleSettings.ParticleSize)
                    local v26 = NumberSequenceKeypoint.new(0.9, particleSettings.ParticleSize)
                    local new = NumberSequenceKeypoint.new
                    tbl16[1] = v24
                    tbl16[2] = v25
                    tbl16[3] = v26

                    do
                        local values = table.pack(new(1, 0))
                        table.move(values, 1, values.n, 4, tbl16)
                    end

                    v23.Size = numberSequence(tbl16)
                end

                if flag12 or arg == "Transparency" then
                    particleEmitter.Transparency = NumberSequence.new(particleSettings.Transparency)
                end
            end

            tbl12.UpdateParticlePosition = function()
                if currentCamera then
                    part2.CFrame = currentCamera.CFrame
                end
            end

            tbl12.SetParticlesEnabled = function(enabled)
                tbl7.ParticleSettings.Enabled = enabled
                local updateParticlePosition = tbl12.UpdateParticlePosition
                tbl12.SetRuntimeConnection("Particles", currentCamera:GetPropertyChangedSignal("CFrame"), enabled, updateParticlePosition)
                particleEmitter.Enabled = enabled

                if enabled then
                    tbl12.UpdateParticles()
                    tbl12.UpdateParticlePosition()
                else
                    particleEmitter:Clear()
                end
            end

            do
                local tbl16 = {}
                local flag12 = false
                local flag13 = false
                local flag14 = false
                local flag15 = false
                local tbl17 = { Materials = true, Textures = true, Reflections = true, Shadows = true }

                local function fn21(arg, arg2, arg3)
                    local v23 = arg[arg2]
                    if v23 == arg3 then
                        return
                    end

                    if not pcall(function()
                            arg[arg2] = arg3
                        end) then
                        return
                    end
                    tbl16[arg] = tbl16[arg] or {}
                    tbl16[arg][arg2] = tbl16[arg][arg2] or { v23, arg3 }
                end

                local function fn22(arg)
                    if not flag12 then
                        return
                    end

                    if arg:IsA("BasePart") and not arg:IsA("Terrain") then
                        if tbl17.Materials and arg.Material ~= Enum.Material.ForceField then
                            fn21(arg, "Material", Enum.Material.SmoothPlastic)
                            fn21(arg, "MaterialVariant", "")
                        end

                        if tbl17.Reflections then
                            fn21(arg, "Reflectance", 0)
                        end

                        if tbl17.Shadows then
                            fn21(arg, "CastShadow", false)
                        end

                        if tbl17.Textures and arg:IsA("MeshPart") then
                            fn21(arg, "TextureID", "")
                        end
                    elseif tbl17.Textures and (arg:IsA("Decal") or arg:IsA("Texture")) then
                        fn21(arg, "Transparency", 1)
                    elseif tbl17.Textures and arg:IsA("SpecialMesh") then
                        fn21(arg, "TextureId", "")
                    end
                end

                tbl12.SetBoostFPS = function(arg)
                    flag12 = arg and not flag11
                    local v23 = flag14
                    local flag16

                    if flag14 then
                        flag16 = v23
                    else
                        flag16 = flag12 == flag13 and not flag15
                    end

                    if flag16 then
                        return
                    end
                    flag14 = true

                    task.spawn(function()
                        while true do
                            local now3 = os.clock()

                            if flag12 and not flag13 then
                                flag13 = true
                                flag15 = false

                                if tbl17.Shadows then
                                    fn21(Lighting, "GlobalShadows", false)
                                end

                                tbl12.SetRuntimeConnection("BoostFPSAdded", workspace.DescendantAdded, true, fn22)

                                for _, v24 in workspace:QueryDescendants("BasePart, Decal, Texture, SpecialMesh") do
                                    if flag12 then
                                        fn22(v24)

                                        if os.clock() - now3 > 0.004 then
                                            task.wait()
                                            now3 = os.clock()
                                        end

                                        continue
                                    end

                                    break
                                end
                            else
                                tbl12.SetRuntimeConnection("BoostFPSAdded", nil, false)

                                for k, v24 in tbl16, nil, nil do
                                    if k.Parent then
                                        for k2, v25 in v24, nil, nil do
                                            if k[k2] == v25[2] then
                                                pcall(function()
                                                    k[k2] = v25[1]
                                                end)
                                            end
                                        end
                                    end

                                    if not flag11 and os.clock() - now3 > 0.004 then
                                        task.wait()
                                        now3 = os.clock()
                                    end
                                end

                                table.clear(tbl16)
                                flag13 = false

                                if not flag12 then
                                    flag15 = false
                                end
                            end

                            if not (flag12 == flag13 and not flag15) then
                                continue
                            end
                            break
                        end

                        flag14 = false
                    end)
                end

                tbl12.SetBoostFPSOptions = function(arg)
                    tbl17 = arg
                    flag15 = flag12
                    tbl12.SetBoostFPS(flag12)
                end
            end
        end

        do
            do
                local anchorSettings, objectStates, objectGroups, tbl16, n36, vector, vector2, fn21, fn22, fn23
                local fn24, fn25, fn26, fn27, fn28, fn29

                do
                    do
                        local fn30

                        do
                            local fn31

                            do
                                tbl12.SetCameraOcclusionMode = function(devCameraOcclusionMode)
                                    if pcall(function()
                                            localPlayer.DevCameraOcclusionMode = devCameraOcclusionMode
                                        end) and localPlayer.DevCameraOcclusionMode == devCameraOcclusionMode then
                                        return true
                                    end
                                    return sethiddenproperty and pcall(sethiddenproperty, localPlayer, "DevCameraOcclusionMode", devCameraOcclusionMode)
                                end

                                tbl12.SetCameraPopper = function(arg)
                                    local states = tbl7.States
                                    local cameraPopperPatch = states.CameraPopperPatch

                                    if not arg then
                                        if not cameraPopperPatch then
                                            return true
                                        end
                                        local ok = pcall(cameraPopperPatch[1], cameraPopperPatch[2], cameraPopperPatch[3])

                                        if ok then
                                            states.CameraPopperPatch = nil
                                        end

                                        return ok
                                    end

                                    if cameraPopperPatch then
                                        return true
                                    end
                                    local v22 = hookfunction or replaceclosure
                                    local playerModule = localPlayer.PlayerScripts:FindFirstChild("PlayerModule")
                                    playerModule = playerModule and playerModule:FindFirstChild("CameraModule")
                                    playerModule = playerModule and playerModule:FindFirstChild("ZoomController")
                                    playerModule = playerModule and playerModule:FindFirstChild("Popper")
                                    if not v22 or not playerModule then
                                        return false
                                    end
                                    local ok, result = pcall(require, playerModule)
                                    if not ok or type(result) ~= "function" then
                                        return false
                                    end

                                    local ok2, result2 = pcall(v22, result, function(arg2, arg3)
                                        return arg3
                                    end)

                                    if ok2 then
                                        states.CameraPopperPatch = { v22, result, result2 }
                                    end

                                    return ok2
                                end

                                tbl12.SetCameraNoclip = function(cameraNoclip)
                                    local states = tbl7.States
                                    tbl8.CameraNoclip = cameraNoclip
                                    local v22 = cameraNoclip and tbl12.SetCameraPopper(true)

                                    if cameraNoclip then
                                        if states.CameraOcclusionMode == nil then
                                            states.CameraOcclusionMode = localPlayer.DevCameraOcclusionMode
                                        end

                                        if not v22 then
                                            tbl12.SetCameraOcclusionMode(Enum.DevCameraOcclusionMode.Invisicam)
                                        end
                                    end

                                    tbl12.SetRuntimeConnection("CameraNoclip", localPlayer:GetPropertyChangedSignal("DevCameraOcclusionMode"), cameraNoclip and not v22, function()
                                        if tbl8.CameraNoclip and localPlayer.DevCameraOcclusionMode ~= Enum.DevCameraOcclusionMode.Invisicam then
                                            tbl12.SetCameraOcclusionMode(Enum.DevCameraOcclusionMode.Invisicam)
                                        end
                                    end)

                                    if not cameraNoclip then
                                        tbl12.SetCameraPopper(false)

                                        if states.CameraOcclusionMode ~= nil then
                                            tbl12.SetCameraOcclusionMode(states.CameraOcclusionMode)
                                            states.CameraOcclusionMode = nil
                                        end
                                    end
                                end

                                tbl12.UpdateAspectRatio = function()
                                    currentCamera.CFrame = currentCamera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, tbl9.AspectRatio, 0, 0, 0, 1)
                                end

                                tbl12.SetAspectRatio = function(aspectRatio)
                                    tbl9.AspectRatio = aspectRatio

                                    if aspectRatio == 1 then
                                        if tbl7.States.AspectRatio then
                                            RunService:UnbindFromRenderStep("RSC-AR")
                                        end

                                        tbl7.States.AspectRatio = nil
                                    elseif not tbl7.States.AspectRatio then
                                        tbl7.States.AspectRatio = true
                                        RunService:BindToRenderStep("RSC-AR", Enum.RenderPriority.Camera.Value + 1, tbl12.UpdateAspectRatio)
                                    end
                                end

                                do
                                    local n37 = 2147483648
                                    local n38 = 1e9

                                    fn31 = function(arg)
                                        local function fn32(arg2)
                                            if not arg2 or not arg2:IsA("BasePart") then
                                                return false
                                            end
                                            local position = arg2.Position
                                            return math.abs(math.abs(position.X) - n37) > n38 and math.abs(math.abs(position.Z) - n37) > n38
                                        end

                                        return fn32(arg.Part0) and fn32(arg.Part1)
                                    end
                                end
