--!strict
-- AutoScale(refWidth, refHeight): UIScale that fits a fixed-size layout (designed at
-- refWidth x refHeight, e.g. 1920 x 1080 from Figma) inside the current viewport.
-- Call it inside a Vide component or mount scope so the connection is cleaned up.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local create = Vide.create

return function(refWidth: number, refHeight: number)
    local camera = workspace.CurrentCamera
    local scale = Vide.source(1)

    local function update()
        local size = camera.ViewportSize
        scale(math.clamp(math.min(size.X / refWidth, size.Y / refHeight), 0.4, 1.5))
    end

    update()
    Vide.cleanup(camera:GetPropertyChangedSignal("ViewportSize"):Connect(update))

    return create("UIScale")({ Scale = scale })
end
