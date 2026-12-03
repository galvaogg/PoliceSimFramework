local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))
local Motion = require(script.Parent.Parent.UI.Motion)

local FIELD_OF_VIEW = 35
local FIELD_SLOPE = 2 * math.tan(math.rad(FIELD_OF_VIEW / 2))

local R6_OFFSETS = {
    HumanoidRootPart = Vector3.zero,
    Torso = Vector3.zero,
    Head = Vector3.new(0, 1.5, 0),
    ["Left Arm"] = Vector3.new(-1.5, 0, 0),
    ["Right Arm"] = Vector3.new(1.5, 0, 0),
    ["Left Leg"] = Vector3.new(-0.5, -2, 0),
    ["Right Leg"] = Vector3.new(0.5, -2, 0),
}

local function restPose(part)
    for _, joint in part:GetChildren() do
        if joint:IsA("Motor6D") and joint.Part0 == part and joint.Part1 then
            local nextPart = joint.Part1
            nextPart.CFrame = part.CFrame * joint.C0 * joint.C1:Inverse()
            restPose(nextPart)
        end
    end
end

local function snapshot(character)
    local archivable = character.Archivable
    character.Archivable = true
    local avatar = character:Clone()
    character.Archivable = archivable
    avatar.Name = "PreviewAvatar"
    local humanoid = avatar:FindFirstChildOfClass("Humanoid")
    local isR6 = humanoid and humanoid.RigType == Enum.HumanoidRigType.R6

    for _, child in avatar:GetChildren() do
        if
            not (
                (child:IsA("BasePart") and (not isR6 or R6_OFFSETS[child.Name]))
                or child:IsA("Humanoid")
                or child:IsA("Accessory")
                or child:IsA("BodyColors")
                or child:IsA("CharacterMesh")
                or child:IsA("Clothing")
                or child:IsA("ShirtGraphic")
            )
        then
            child:Destroy()
        end
    end
    for _, child in avatar:GetDescendants() do
        if
            child:IsA("BaseScript")
            or child:IsA("LayerCollector")
            or child:IsA("Sound")
            or child:IsA("ProximityPrompt")
            or child:IsA("Animator")
        then
            child:Destroy()
        elseif child:IsA("BasePart") then
            child.Anchored = true
            child.LocalTransparencyModifier = 0
        elseif child:IsA("Decal") then
            child.LocalTransparencyModifier = 0
        end
    end
    if humanoid then
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end

    avatar:PivotTo(CFrame.identity)
    local root = avatar:FindFirstChild("HumanoidRootPart")
    if root then
        if isR6 then
            for name, offset in R6_OFFSETS do
                local part = avatar:FindFirstChild(name)
                if part then
                    part.CFrame = CFrame.new(offset)
                end
            end
        else
            restPose(root)
        end
    end

    -- The body and accessory handles are anchored, so place each handle on its welded body part again.
    for _, accessory in avatar:GetChildren() do
        if accessory:IsA("Accessory") then
            local handle = accessory:FindFirstChild("Handle")
            local weld = handle and handle:FindFirstChild("AccessoryWeld")
            if weld and weld:IsA("Weld") and weld.Part0 == handle and weld.Part1 then
                handle.CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse()
            end
        end
    end
    return avatar
end

local function frame(center, width, height, depth, yaw)
    return {
        center = center,
        width = width,
        height = height,
        depth = depth,
        yaw = math.rad(yaw),
    }
end

local function avatarFrame(avatar, item, limb)
    if item.slot == "belt" then
        local chest = avatar:FindFirstChild("UpperTorso") or limb
        local bottom = limb.Position.Y - limb.Size.Y * 0.8
        local top = chest.Position.Y + chest.Size.Y * 0.5
        return frame(
            Vector3.new(limb.Position.X, (bottom + top) / 2, limb.Position.Z),
            limb.Size.X * 1.55,
            top - bottom,
            limb.Size.Z * 0.7,
            20
        )
    end
    local right = item.slot == "Rpatch"
    return frame(
        limb.Position + Vector3.new(0, limb.Size.Y * 0.17, 0),
        1.5,
        math.max(limb.Size.Y, 1.6),
        0.5,
        right and 80 or -80
    )
end

return function(itemSource, character, isThumbnail, outfitSource)
    local world = Instance.new("WorldModel")
    local camera = Instance.new("Camera")
    camera.FieldOfView = FIELD_OF_VIEW
    local viewport = Vide.create("ViewportFrame")({
        Name = "GearPreview",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Ambient = Color3.fromRGB(218, 218, 218),
        LightColor = Color3.fromRGB(255, 255, 255),
        LightDirection = Vector3.new(-1, -1, -1),
        CurrentCamera = camera,
        ZIndex = 2,
        camera,
        world,
    })

    local initialItem = itemSource()
    local avatar, full
    local clothes = {}
    if not isThumbnail or initialItem.slot == "Uniform" then
        avatar = snapshot(character)
        avatar.Parent = world
        local bounds, size = avatar:GetBoundingBox()
        full = frame(bounds.Position, size.X, size.Y, size.Z, 10)
        for _, child in avatar:GetChildren() do
            if child:IsA("Shirt") or child:IsA("Pants") then
                table.insert(clothes, child)
            end
        end
    end

    Vide.cleanup(function()
        for _, piece in clothes do
            if not piece.Parent then
                piece:Destroy()
            end
        end
    end)

    local function mountItem(item)
        if item.slot == "Uniform" then
            local shirt = catalog.getAsset(item, "Shirt", "Shirt")
            local pants = catalog.getAsset(item, "Pants", "Pants")
            if shirt and pants then
                for _, piece in clothes do
                    piece.Parent = nil
                end
                local previewShirt, previewPants = shirt:Clone(), pants:Clone()
                previewShirt.Parent = avatar
                previewPants.Parent = avatar
                return { previewShirt, previewPants }, full
            end
            for _, piece in clothes do
                piece.Parent = avatar
            end
            return {}, full
        end
        local gear, anchor = catalog.cloneGear(item)
        if not gear then
            return {}, full
        end
        if avatar then
            local limb = catalog.placeGear(avatar, item, gear, anchor)
            if not limb then
                gear:Destroy()
                return {}, full
            end
            gear.Name = "Preview_" .. item.slot
            gear.Parent = avatar
            return { gear }, avatarFrame(avatar, item, limb)
        end

        gear.PrimaryPart = anchor
        gear:PivotTo(CFrame.identity)
        gear.Parent = world
        local bounds, size = gear:GetBoundingBox()
        local belt = item.slot == "belt"
        local yaw = if belt then 28 elseif item.slot == "Rpatch" then 90 else -90
        return { gear },
            frame(bounds.Position, if belt then size.X else size.Z, size.Y, if belt then size.Z else size.X, yaw)
    end

    local applied = {}
    local framing = Vide.source(full)
    Vide.effect(function()
        local active = itemSource()
        local outfit = if outfitSource then outfitSource() else { [active.slot] = active }
        for slot, item in outfit do
            local previous = applied[slot]
            if not previous or previous.item ~= item then
                if previous then
                    for _, piece in previous.pieces do
                        piece:Destroy()
                    end
                end
                local pieces, view = mountItem(item)
                applied[slot] = { item = item, pieces = pieces, view = view }
            end
        end
        local focus = applied[active.slot]
        framing(if focus then focus.view else full)
    end)

    local aspect = Vide.source(1)
    Vide.cleanup(viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local size = viewport.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            aspect(size.X / size.Y)
        end
    end))
    local function center()
        local view = framing()
        return view and view.center or Vector3.zero
    end
    local function yaw()
        local view = framing()
        return view and view.yaw or 0
    end
    local function distance()
        local view = framing()
        if not view then
            return 8
        end
        return math.max(view.height, view.width / aspect()) * 1.12 / FIELD_SLOPE + view.depth * 0.45
    end
    local focus = if isThumbnail then center else Motion.spring(center)
    local angle = if isThumbnail then yaw else Motion.spring(yaw)
    local zoom = if isThumbnail then distance else Motion.spring(distance)
    Vide.effect(function()
        local point = focus()
        local bearing = angle()
        local direction = Vector3.new(math.sin(bearing), 0.08, -math.cos(bearing)).Unit
        camera.CFrame = CFrame.lookAt(point + direction * zoom(), point)
    end)

    return viewport
end
