local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local create = Vide.create

local FIELD_OF_VIEW = 32
local MIN_ZOOM = 0.7
local MAX_ZOOM = 1.55
local REST_ANGLE = Vector2.new(math.rad(-14), math.rad(12))
local PITCH_LIMIT = math.rad(65)
local ORBIT_SENSITIVITY = 0.008
local RELEASE_WINDOW = 0.12
local MAX_RELEASE_SPEED = 7
local UP = Vector3.yAxis

local function boundAngle(angle)
    return Vector2.new(angle.X, math.clamp(angle.Y, -PITCH_LIMIT, PITCH_LIMIT))
end

local function findModel(name)
    local assets = ReplicatedStorage:FindFirstChild("SPH_Assets")
    local models = assets and assets:FindFirstChild("WeaponModels")
    local model = models and models:FindFirstChild(name)
    return if model and model:IsA("Model") then model else nil
end

local function cloneModel(template)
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
    local grip = model:FindFirstChild("Grip")
    local muzzle = grip and grip:FindFirstChild("Muzzle")
    local forward = if muzzle and muzzle:IsA("Attachment") then muzzle.WorldPosition - bounds.Position
        elseif muzzle and muzzle:IsA("BasePart") then muzzle.Position - bounds.Position
        else Vector3.zAxis
    forward *= Vector3.new(1, 0, 1)
    forward = if forward.Magnitude > 0.001 then forward.Unit else Vector3.zAxis
    model:PivotTo(model:GetPivot() - bounds.Position)
    return model, UP:Cross(forward), size.Magnitude
end

local WeaponInspect = {}

function WeaponInspect.thumbnail(name)
    local template = findModel(name)
    local camera = Instance.new("Camera")
    camera.FieldOfView = FIELD_OF_VIEW
    local world = Instance.new("WorldModel")
    if template then
        local model, side, diameter = cloneModel(template)
        model.Parent = world
        camera.CFrame = CFrame.lookAt((side + UP * 0.12).Unit * diameter * 1.1, Vector3.zero)
    end

    return create("ViewportFrame")({
        Name = "Thumbnail",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0, 44),
        Size = UDim2.fromOffset(110, 52),
        BackgroundTransparency = 1,
        CurrentCamera = camera,
        ZIndex = 2,
        camera,
        world,
    })
end

function WeaponInspect.mount(selectedWeapon)
    local camera = Instance.new("Camera")
    camera.FieldOfView = FIELD_OF_VIEW
    local world = Instance.new("WorldModel")
    local subject = Vide.source(nil)
    local aspect = Vide.source(1)
    local angle = Vide.source(REST_ANGLE)
    local animatedAngle, steer = Vide.spring(angle, 0.42, 0.78)
    local zoom = Vide.source(1)
    local animatedZoom = Vide.spring(zoom, 0.31, 1)
    local reveal = Vide.spring(function() return 1 end, 0.55, 0.91)
    local dragging = Vide.source(false)
    local reducedMotion = Vide.source(GuiService.ReducedMotionEnabled)
    local drag
    local lastPoint
    local lastSample
    local velocity = Vector2.zero

    Vide.cleanup(GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
        reducedMotion(GuiService.ReducedMotionEnabled)
        if reducedMotion() then
            animatedAngle(angle())
            animatedZoom(zoom())
            reveal(1)
        end
    end))

    local function clearDrag()
        drag = nil
        dragging(false)
    end

    local function reset()
        local shown = if dragging() or reducedMotion() then angle() else animatedAngle()
        local delta = REST_ANGLE.X - shown.X
        clearDrag()
        steer({ position = shown, velocity = Vector2.zero })
        angle(Vector2.new(shown.X + math.atan2(math.sin(delta), math.cos(delta)), REST_ANGLE.Y))
        zoom(1)
    end

    -- The weapon is held by springs: letting go carries it back to the rest pose.
    local homeToken = 0
    local function returnHome(releaseVelocity: Vector2?)
        homeToken += 1
        local shown = if dragging() or reducedMotion() then angle() else boundAngle(animatedAngle())
        local delta = REST_ANGLE.X - shown.X
        local target = Vector2.new(shown.X + math.atan2(math.sin(delta), math.cos(delta)), REST_ANGLE.Y)
        if reducedMotion() then
            angle(target)
            return
        end
        steer({ position = shown, velocity = releaseVelocity or Vector2.zero })
        angle(target)
    end

    local function adjustZoom(amount)
        zoom(math.clamp(zoom() * amount, MIN_ZOOM, MAX_ZOOM))
    end

    local function applyDelta(delta)
        local previous = angle()
        local nextAngle = boundAngle(previous + Vector2.new(-delta.X, delta.Y) * ORBIT_SENSITIVITY)
        angle(nextAngle)
        return nextAngle - previous
    end

    local function entranceAmount()
        return if reducedMotion() then 0 else 1 - math.clamp(reveal(), 0, 1)
    end

    Vide.effect(function()
        local name = selectedWeapon().name
        local template = findModel(name)
        world:ClearAllChildren()
        clearDrag()
        angle(REST_ANGLE)
        animatedAngle(REST_ANGLE)
        zoom(1)
        animatedZoom(1)
        reveal(if GuiService.ReducedMotionEnabled then 1 else 0)
        if not template then
            subject(nil)
            return
        end

        local model, side, diameter = cloneModel(template)
        model.Parent = world
        subject({ side = side, diameter = diameter })
    end)

    Vide.effect(function()
        local model = subject()
        if model then
            local shown = if dragging() or reducedMotion() then angle() else boundAngle(animatedAngle())
            local elevation = shown.Y
            local side = CFrame.fromAxisAngle(UP, shown.X):VectorToWorldSpace(model.side)
            local direction = side * math.cos(elevation) + UP * math.sin(elevation)
            local fit = model.diameter * 1.22 / math.min(aspect(), 1)
            local distance = if reducedMotion() then zoom() else animatedZoom()
            local entry = entranceAmount()
            local focus = UP * (entry * model.diameter * 0.075)
            camera.CFrame = CFrame.lookAt(focus + direction * fit * distance * (1 + entry * 0.24), focus)
        end
    end)

    local viewport = create("ViewportFrame")({
        Name = "WeaponViewport",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        CurrentCamera = camera,
        ImageTransparency = function() return entranceAmount() * 0.8 end,
        LightColor = Color3.fromRGB(255, 253, 250),
        LightDirection = Vector3.new(-1, -1, -0.6),
        Ambient = Color3.fromRGB(245, 248, 255),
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
                    local shown = if reducedMotion() then angle() else boundAngle(animatedAngle())
                    angle(shown)
                    homeToken += 1
                    steer({ position = shown, velocity = Vector2.zero })
                    drag = input
                    lastPoint = input.Position
                    lastSample = os.clock()
                    velocity = Vector2.zero
                    dragging(true)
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
            local now = os.clock()
            local delta = applyDelta(input.Position - lastPoint)
            local duration = math.max(now - lastSample, 1 / 240)
            local sampleVelocity = delta / duration
            local speed = sampleVelocity.Magnitude
            if speed > MAX_RELEASE_SPEED then
                sampleVelocity *= MAX_RELEASE_SPEED / speed
            end
            velocity = velocity:Lerp(sampleVelocity, 1 - math.exp(-duration * 45))
            steer({ position = angle(), velocity = Vector2.zero })
            lastPoint = input.Position
            lastSample = now
        end
    end))
    Vide.cleanup(UserInputService.InputEnded:Connect(function(input)
        if input == drag then
            local shown = angle()
            local age = os.clock() - lastSample
            local throw = Vector2.zero
            if not reducedMotion() and age < RELEASE_WINDOW then
                throw = velocity * (1 - age / RELEASE_WINDOW)
            end
            clearDrag()
            angle(shown)
            returnHome(throw)
            clearDrag()
        end
    end))
    Vide.cleanup(UserInputService.WindowFocusReleased:Connect(function()
        clearDrag()
    end))

    local function nudge(delta: Vector3)
        applyDelta(Vector2.new(delta.X, delta.Y))
        homeToken += 1
        local token = homeToken
        task.delay(0.55, function()
            if token == homeToken and not drag then
                returnHome()
            end
        end)
    end

    return viewport, reset, adjustZoom, nudge
end

return WeaponInspect
