local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local create = Vide.create

local FIELD_OF_VIEW = 32
local MIN_ZOOM = 0.7
local MAX_ZOOM = 1.55
local START_YAW = math.rad(-14)
local START_PITCH = math.rad(12)
local UP = Vector3.yAxis

return function(selectedWeapon)
    local camera = Instance.new("Camera")
    camera.FieldOfView = FIELD_OF_VIEW
    local world = Instance.new("WorldModel")
    local subject = Vide.source(nil)
    local aspect = Vide.source(1)
    local yaw = Vide.source(START_YAW)
    local pitch = Vide.source(START_PITCH)
    local zoom = Vide.source(1)
    local drag
    local lastPoint

    local function reset()
        yaw(START_YAW)
        pitch(START_PITCH)
        zoom(1)
    end

    local function adjustZoom(amount)
        zoom(math.clamp(zoom() * amount, MIN_ZOOM, MAX_ZOOM))
    end

    local function orbit(delta)
        yaw(yaw() - delta.X * 0.008)
        pitch(math.clamp(pitch() + delta.Y * 0.008, -math.rad(65), math.rad(65)))
    end

    Vide.effect(function()
        local name = selectedWeapon().name
        local engine = ReplicatedStorage:FindFirstChild("ACS_Engine")
        local models = engine and engine:FindFirstChild("GunModels")
        local template = models and models:FindFirstChild(name)
        world:ClearAllChildren()
        drag = nil
        reset()
        if not template or not template:IsA("Model") then
            subject(nil)
            return
        end

        local model = template:Clone()
        for _, instance in model:GetDescendants() do
            if instance:IsA("LuaSourceContainer") or instance:IsA("Sound") or instance:IsA("Light")
                or instance:IsA("ParticleEmitter") or instance:IsA("Beam") or instance:IsA("Trail") then
                instance:Destroy()
            elseif instance:IsA("BasePart") then
                instance.Anchored = true
            end
        end
        local bounds, size = model:GetBoundingBox()
        local handle = model:FindFirstChild("Handle")
        local muzzle = handle and handle:FindFirstChild("Muzzle")
        local forward = if muzzle and muzzle:IsA("Attachment") then muzzle.WorldPosition - bounds.Position
            elseif muzzle and muzzle:IsA("BasePart") then muzzle.Position - bounds.Position
            else Vector3.zAxis
        forward *= Vector3.new(1, 0, 1)
        forward = if forward.Magnitude > 0.001 then forward.Unit else Vector3.zAxis
        model:PivotTo(model:GetPivot() - bounds.Position)
        model.Parent = world
        subject({ side = UP:Cross(forward), diameter = size.Magnitude })
    end)

    Vide.effect(function()
        local model = subject()
        if model then
            local elevation = pitch()
            local side = CFrame.fromAxisAngle(UP, yaw()):VectorToWorldSpace(model.side)
            local direction = side * math.cos(elevation) + UP * math.sin(elevation)
            local fit = model.diameter * 1.22 / math.min(aspect(), 1)
            camera.CFrame = CFrame.lookAt(direction * fit * zoom(), Vector3.zero)
        end
    end)

    local viewport = create("ViewportFrame")({
        Name = "WeaponViewport",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        CurrentCamera = camera,
        LightColor = Color3.fromRGB(255, 253, 250),
        LightDirection = Vector3.new(-1, -1, -0.6),
        Ambient = Color3.fromRGB(210, 218, 235),
        camera,
        world,
        create("TextButton")({
            Name = "InspectSurface",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Selectable = false,
            ZIndex = 2,
            InputBegan = function(input)
                local kind = input.UserInputType
                if not drag and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch) then
                    drag = input
                    lastPoint = input.Position
                end
            end,
            InputChanged = function(input)
                if input.UserInputType == Enum.UserInputType.MouseWheel then
                    adjustZoom(0.88 ^ input.Position.Z)
                end
            end,
        }),
    })

    Vide.cleanup(viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        local size = viewport.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            aspect(size.X / size.Y)
        end
    end))
    Vide.cleanup(UserInputService.InputChanged:Connect(function(input)
        if drag and (drag == input or (drag.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement)) then
            orbit(input.Position - lastPoint)
            lastPoint = input.Position
        end
    end))
    Vide.cleanup(UserInputService.InputEnded:Connect(function(input)
        if input == drag then
            drag = nil
        end
    end))
    Vide.cleanup(UserInputService.WindowFocusReleased:Connect(function()
        drag = nil
    end))

    return viewport, reset, adjustZoom, orbit
end
