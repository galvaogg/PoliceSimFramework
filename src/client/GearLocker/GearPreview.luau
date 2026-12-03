local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))

local function uniform(item, mannequin)
    local shirt = catalog.getAsset(item, "Shirt", "Shirt")
    local pants = catalog.getAsset(item, "Pants", "Pants")
    local model = mannequin and mannequin:Clone()
    if not (shirt and pants and model) then
        if model then
            model:Destroy()
        end
        return nil
    end
    for _, child in model:GetChildren() do
        if
            not (child:IsA("BasePart") or child:IsA("Humanoid") or child:IsA("BodyColors") or child:IsA("Accessory"))
            or child.Name == "TITULO"
        then
            child:Destroy()
        end
    end
    for _, child in model:GetDescendants() do
        if
            child:IsA("BaseScript")
            or child:IsA("LayerCollector")
            or child:IsA("Sound")
            or child:IsA("ProximityPrompt")
        then
            child:Destroy()
        elseif child:IsA("BasePart") then
            child.Anchored = true
        end
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
    end
    local torso = model:FindFirstChild("Torso")
    if torso then
        for _, name in { "Left Shoulder", "Right Shoulder" } do
            local joint = torso:FindFirstChild(name)
            if joint and joint:IsA("Motor6D") and joint.Part1 then
                joint.Part1.CFrame = torso.CFrame * joint.C0 * joint.C1:Inverse()
            end
        end
    end
    model:PivotTo(CFrame.identity)
    shirt:Clone().Parent = model
    pants:Clone().Parent = model
    return model
end

return function(itemSource, mannequin)
    local world = Instance.new("WorldModel")
    local camera = Instance.new("Camera")
    camera.FieldOfView = 35
    local viewport = Vide.create("ViewportFrame")({
        Name = "GearPreview",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Ambient = Color3.fromRGB(210, 210, 210),
        LightDirection = Vector3.new(-1, -1, 1),
        CurrentCamera = camera,
        ZIndex = 2,
        camera,
        world,
    })

    Vide.effect(function()
        local item = itemSource()
        world:ClearAllChildren()
        local model, direction
        if item.slot == "Uniform" then
            model = uniform(item, mannequin)
            direction = Vector3.new(0.18, 0.08, -1)
        else
            local anchor
            model, anchor = catalog.cloneGear(item)
            if model then
                model.PrimaryPart = anchor
                model:PivotTo(CFrame.identity)
            end
            direction = if item.slot == "belt"
                then Vector3.new(0.75, 0.5, -1)
                elseif item.slot == "Rpatch" then Vector3.xAxis
                else -Vector3.xAxis
        end
        if model then
            local bounds, size = model:GetBoundingBox()
            model.Parent = world
            local distance = math.max(size.Y, size.X, size.Z) * 1.9
            camera.CFrame = CFrame.lookAt(bounds.Position + direction.Unit * distance, bounds.Position)
        end
    end)

    return viewport
end
