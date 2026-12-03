local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local DialogueCamera = {}
local saved
local activeTween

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
    camera.CameraType = state.cameraType
    UserInputService.MouseBehavior = state.mouseBehavior
    UserInputService.MouseIconEnabled = state.mouseIconEnabled
end

function DialogueCamera.focus(head)
    local camera = workspace.CurrentCamera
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
    params.FilterDescendantsInstances = { head.Parent, player.Character }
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
        }
    camera.CameraType = Enum.CameraType.Scriptable
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
    activeTween = TweenService:Create(camera, TweenInfo.new(0.42, Enum.EasingStyle.Quint), {
        CFrame = CFrame.lookAt(target + offset.Unit * distance, target),
        Focus = CFrame.new(target),
        FieldOfView = math.min(saved.fieldOfView, 54),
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
