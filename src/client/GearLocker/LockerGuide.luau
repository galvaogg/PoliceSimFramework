local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local ui = script.Parent.Parent.UI
local DirectionArrow = require(ui.Components.DirectionArrow)
local mountScreen = require(ui.MountScreen)
local bindTrail = require(script.Parent.GuideTrail)

local horizontal = Vector3.new(1, 0, 1)
local ARRIVAL_DISTANCE = 8

return function(playerGui, character, target, arrived, label, showTrail)
    return mountScreen(function()
        local rotation = Vide.source(0)
        local distance = Vide.source("")
        local visible = Vide.source(false)
        local drawTrail = if showTrail then bindTrail() else nil
        local heading
        if drawTrail then
            Vide.cleanup(drawTrail)
        end
        Vide.cleanup(RunService.PreRender:Connect(function(deltaTime)
            local root = character.PrimaryPart
            local camera = workspace.CurrentCamera
            if not root or not camera then
                visible(false)
                if drawTrail then
                    drawTrail()
                end
                return
            end
            local delta = target - root.Position
            if delta.Magnitude <= ARRIVAL_DISTANCE then
                arrived()
                return
            end

            local right = (camera.CFrame.RightVector * horizontal).Unit
            local forward = Vector3.yAxis:Cross(right)
            local targetAngle = math.deg(math.atan2(delta:Dot(right), delta:Dot(forward)))
            local blend = 1 - math.exp(-deltaTime * 15)
            heading = heading or targetAngle
            heading += ((targetAngle - heading + 180) % 360 - 180) * blend
            rotation(heading)
            if drawTrail then
                drawTrail(root.Position, target, deltaTime, blend)
            end
            distance(`{math.round(delta.Magnitude * 0.28)} m`)
            visible(true)
        end))
        return Vide.create("ScreenGui")({
            Name = "GearLockerGuide",
            Enabled = visible,
            DisplayOrder = 5,
            DirectionArrow(distance, rotation, label or "Gear locker", true),
        })
    end, playerGui)
end
