local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LockerCatalog = {}

local function patchOptions(slot)
    local items = {}
    for number = 1, 4 do
        local suffix = string.format("%02d", number)
        items[number] = {
            id = slot .. suffix,
            slot = slot,
            folder = "Uniform" .. suffix,
            name = "Patch " .. suffix,
        }
    end
    return items
end

LockerCatalog.tabs = {
    {
        name = "Uniform",
        items = { { id = "Uniform01", slot = "Uniform", folder = "Uniform01", name = "Patrol uniform" } },
    },
    { name = "Duty belt", items = { { id = "belt01", slot = "belt", folder = "Uniform01", name = "Duty belt" } } },
    { name = "Right patch", items = patchOptions("Rpatch") },
    { name = "Left patch", items = patchOptions("Lpatch") },
}

LockerCatalog.byId = {}
for _, tab in LockerCatalog.tabs do
    for _, item in tab.items do
        assert(not LockerCatalog.byId[item.id], "Duplicate locker item ID")
        LockerCatalog.byId[item.id] = item
    end
end

local gearBodyParts = {
    belt = { "Torso", "LowerTorso" },
    Rpatch = { "Right Arm", "RightUpperArm" },
    Lpatch = { "Left Arm", "LeftUpperArm" },
}

function LockerCatalog.placeGear(character, item, model, anchor)
    local names = gearBodyParts[item.slot]
    local limb = character:FindFirstChild(names[1]) or character:FindFirstChild(names[2])
    if not limb or not limb:IsA("BasePart") then
        return nil
    end
    local offset = CFrame.identity
    if item.slot ~= "belt" then
        local right = item.slot == "Rpatch"
        local normal = right and 1 or -1
        offset = CFrame.new(normal * (limb.Size.X - 1) / 2 + (right and 0.026 or 0), (limb.Size.Y - 2) / 2, 0)
    end
    model.PrimaryPart = anchor
    model:PivotTo(limb.CFrame * offset)
    return limb
end

function LockerCatalog.getAsset(item, name, className)
    local equipment = ReplicatedStorage:FindFirstChild("Equipment")
    local folder = equipment and equipment:FindFirstChild(item.folder)
    local asset = folder and folder:FindFirstChild(name)
    return if asset and asset:IsA(className) then asset else nil
end

function LockerCatalog.cloneGear(item)
    local asset = LockerCatalog.getAsset(item, item.slot, "Model")
    local model = asset and asset:Clone()
    if not model then
        return nil
    end
    for _, child in model:GetDescendants() do
        local visual = child:IsA("BasePart")
            or child:IsA("Model")
            or child:IsA("Folder")
            or child:IsA("Decal")
            or child:IsA("SurfaceAppearance")
            or child:IsA("DataModelMesh")
        if not visual then
            child:Destroy()
        end
    end
    local anchor = model:FindFirstChild("middle")
    if not anchor or not anchor:IsA("BasePart") then
        model:Destroy()
        return nil
    end
    return model, anchor
end

return LockerCatalog
