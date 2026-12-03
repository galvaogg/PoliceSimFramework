local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local DialogueCamera = {}
local saved
local activeTween
local DIALOGUE_SCREEN_SPACE = 240

local function hideCharacter(character)
    local transparency = {}

    local function hide(object)
        if transparency[object] == nil and (object:IsA("BasePart") or object:IsA("Decal")) then
            transparency[object] = object.LocalTransparencyModifier
            object.LocalTransparencyModifier = 1
        end
    end

    local function show(object)
        local previous = transparency[object]
        if previous ~= nil then
            object.LocalTransparencyModifier = previous
            transparency[object] = nil
        end
    end

    for _, object in character:GetDescendants() do
        hide(object)
    end
    local added = character.DescendantAdded:Connect(hide)
    local removing = character.DescendantRemoving:Connect(show)

    return function()
        added:Disconnect()
        removing:Disconnect()
        for object in transparency do
            show(object)
        end
    end
end

local function cancelTween()
    local tween = activeTween
    activeTween = nil
    if tween then
        tween:Cancel()
    end
end

local function restore()
    cancelTween()
    local state = saved
    saved = nil
    local camera = state.camera
    camera.FieldOfView = state.fieldOfView
    camera.CFrame = state.cframe
    camera.Focus = state.focus
    if state.showCharacter then
        state.showCharacter()
    end
    camera.CameraType = state.cameraType
    UserInputService.MouseBehavior = state.mouseBehavior
    UserInputService.MouseIconEnabled = state.mouseIconEnabled
end

function DialogueCamera.focus(head)
    local camera = workspace.CurrentCamera
    local character = player.Character
    if not camera or not head or not head:IsDescendantOf(workspace) then
        return
    end
    if saved and saved.camera ~= camera then
        restore()
    end
    cancelTween()

    local target = head.Position - Vector3.new(0, 0.15, 0)
    local offset = head.CFrame.LookVector * 5 + head.CFrame.RightVector * 1.85 + Vector3.new(0, 0.4, 0)
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { head.Parent, character }
    params.RespectCanCollide = true
    local hit = workspace:Raycast(target, offset, params)
    local distance = hit and hit.Distance - 0.35 or offset.Magnitude
    if distance < 1.5 then
        if saved then
            restore()
        end
        return
    end

    saved = saved
        or {
            camera = camera,
            cameraType = camera.CameraType,
            cframe = camera.CFrame,
            fieldOfView = camera.FieldOfView,
            focus = camera.Focus,
            mouseBehavior = UserInputService.MouseBehavior,
            mouseIconEnabled = UserInputService.MouseIconEnabled,
            showCharacter = character and hideCharacter(character),
        }
    camera.CameraType = Enum.CameraType.Scriptable
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
    local height = math.max(camera.ViewportSize.Y, 1)
    local fieldOfView = math.min(saved.fieldOfView, height < 420 and 60 or 54)
    -- shortcut: reserve space for the current dialogue layouts, measure the panel if taller layouts are added.
    local screenY = math.clamp((height - DIALOGUE_SCREEN_SPACE) / (2 * height), 0.10, 0.35)
    local pitch = math.atan((1 - 2 * screenY) * math.tan(math.rad(fieldOfView * 0.5)))
    local shot = CFrame.lookAt(target + offset.Unit * distance, target) * CFrame.Angles(-pitch, 0, 0)
    activeTween = TweenService:Create(camera, TweenInfo.new(0.42, Enum.EasingStyle.Quint), {
        CFrame = shot,
        Focus = CFrame.new(target),
        FieldOfView = fieldOfView,
    })
    activeTween:Play()
end

function DialogueCamera.release(immediate)
    if not saved then
        return
    end
    if immediate or workspace.CurrentCamera ~= saved.camera then
        restore()
        return
    end
    cancelTween()
    local tween = TweenService:Create(saved.camera, TweenInfo.new(0.26, Enum.EasingStyle.Quad), {
        CFrame = saved.cframe,
        Focus = saved.focus,
        FieldOfView = saved.fieldOfView,
    })
    activeTween = tween
    tween.Completed:Connect(function(playbackState)
        if activeTween == tween and playbackState == Enum.PlaybackState.Completed then
            activeTween = nil
            restore()
        end
    end)
    tween:Play()
end

return DialogueCamera
