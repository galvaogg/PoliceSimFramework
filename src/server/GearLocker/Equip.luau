local ReplicatedStorage = game:GetService("ReplicatedStorage")
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))

local function prepare(character, item)
    if item.slot == "Uniform" then
        local shirt = catalog.getAsset(item, "Shirt", "Shirt")
        local pants = catalog.getAsset(item, "Pants", "Pants")
        if not shirt or not pants or not shirt.Archivable or not pants.Archivable then
            return nil
        end
        return { shirt:Clone(), pants:Clone() }
    end

    local model, anchor = catalog.cloneGear(item)
    if not model then
        return nil
    end
    local limb = catalog.placeGear(character, item, model, anchor)
    if not limb then
        model:Destroy()
        return nil
    end
    for _, part in model:GetDescendants() do
        if part:IsA("BasePart") then
            part.Anchored = false
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.Massless = true
            local weld = Instance.new("WeldConstraint")
            weld.Part0 = limb
            weld.Part1 = part
            weld.Parent = part
        end
    end
    model.Name = "Locker_" .. item.slot
    return { model }
end

return function(character, items)
    local prepared = {}
    -- Prepare every replacement before changing the character's current outfit.
    for index, item in items do
        local pieces = prepare(character, item)
        if not pieces then
            for _, staged in prepared do
                for _, piece in staged do
                    piece:Destroy()
                end
            end
            return false
        end
        prepared[index] = pieces
    end

    for index, item in items do
        local slot = "Locker_" .. item.slot
        if item.slot == "Uniform" then
            for _, child in character:GetChildren() do
                if child:IsA("Shirt") or child:IsA("Pants") then
                    child:Destroy()
                end
            end
        else
            local previous = character:FindFirstChild(slot)
            if previous then
                previous:Destroy()
            end
        end
        for _, piece in prepared[index] do
            piece.Parent = character
        end
        character:SetAttribute(slot, item.id)
    end
    return true
end
