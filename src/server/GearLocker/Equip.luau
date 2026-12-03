local ReplicatedStorage = game:GetService("ReplicatedStorage")
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))

return function(character, item)
    if item.slot == "Uniform" then
        local shirt = catalog.getAsset(item, "Shirt", "Shirt")
        local pants = catalog.getAsset(item, "Pants", "Pants")
        if not shirt or not pants then
            return false
        end
        for _, child in character:GetChildren() do
            if child:IsA("Shirt") or child:IsA("Pants") then
                child:Destroy()
            end
        end
        shirt:Clone().Parent = character
        pants:Clone().Parent = character
    else
        local model, anchor = catalog.cloneGear(item)
        if not model then
            return false
        end
        local limb = catalog.placeGear(character, item, model, anchor)
        if not limb then
            model:Destroy()
            return false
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
        local previous = character:FindFirstChild(model.Name)
        if previous then
            previous:Destroy()
        end
        model.Parent = character
    end
    character:SetAttribute("Locker_" .. item.slot, item.id)
    return true
end
