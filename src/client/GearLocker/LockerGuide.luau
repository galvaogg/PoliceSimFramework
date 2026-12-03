local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local ui = script.Parent.Parent.UI
local DirectionArrow = require(ui.Components.DirectionArrow)
local mountScreen = require(ui.MountScreen)

local horizontal = Vector3.new(1, 0, 1)
local ARRIVAL_DISTANCE = 8

return function(playerGui, character, target, arrived)
    return mountScreen(function()
        local rotation = Vide.source(0)
        local distance = Vide.source("")
        local visible = Vide.source(false)
        Vide.cleanup(RunService.RenderStepped:Connect(function()
            local root = character.PrimaryPart
            local camera = workspace.CurrentCamera
            if not root or not camera then
                visible(false)
                return
            end
            local delta = target - root.Position
            if delta.Magnitude <= ARRIVAL_DISTANCE then
                arrived()
                return
            end

            local right = (camera.CFrame.RightVector * horizontal).Unit
            local forward = Vector3.yAxis:Cross(right)
            rotation(math.deg(math.atan2(delta:Dot(right), delta:Dot(forward))))
            distance(`{math.round(delta.Magnitude * 0.28)} m`)
            visible(true)
        end))
        return Vide.create("ScreenGui")({
            Name = "GearLockerGuide",
            Enabled = visible,
            DisplayOrder = 5,
            DirectionArrow(distance, rotation, "Gear locker"),
        })
    end, playerGui)
end
