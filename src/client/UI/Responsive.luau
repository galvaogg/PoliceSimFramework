--!strict
-- Responsive.container(children): fills the screen in a logical space scaled from a 1080p
-- reference (clamped), so layouts written in pixels and text sizes stay proportional.
-- Responsive.measure(callback): action that reports an element's size with every ancestor
-- UIScale removed, for sizing parents from measured content.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local create = Vide.create

local REFERENCE_HEIGHT = 1080
local MIN_SCALE = 0.85
local MAX_SCALE = 2

local Responsive = {}

function Responsive.container(children: { any }, name: string?, minScale: number?)
    local camera = workspace.CurrentCamera
    local scale = Vide.source(1)

    local function update()
        scale(math.clamp(camera.ViewportSize.Y / REFERENCE_HEIGHT, minScale or MIN_SCALE, MAX_SCALE))
    end
    update()
    Vide.cleanup(camera:GetPropertyChangedSignal("ViewportSize"):Connect(update))

    local props = {
        Name = name or "Scaled",
        BackgroundTransparency = 1,
        Size = function()
            local s = scale()
            return UDim2.fromScale(1 / s, 1 / s)
        end,
        create("UIScale")({ Scale = scale }),
    }
    for _, child in children do
        table.insert(props, child)
    end
    return create("Frame")(props)
end

function Responsive.measure(callback: (Vector2) -> ())
    return Vide.action(function(instance: Instance)
        local gui = instance :: GuiObject
        local pending: thread? = nil

        local function schedule()
            if pending then
                return
            end
            -- Vide actions run before parenting. Measure once the layout has its UIScales.
            pending = task.defer(function()
                pending = nil
                local factor = 1
                local ancestor: Instance? = gui
                while ancestor and ancestor:IsA("GuiObject") do
                    local uiScale = ancestor:FindFirstChildOfClass("UIScale")
                    if uiScale then
                        factor *= uiScale.Scale
                    end
                    ancestor = ancestor.Parent
                end
                if factor > 0 then
                    local size = gui.AbsoluteSize / factor
                    callback(Vector2.new(math.round(size.X), math.round(size.Y)))
                end
            end)
        end

        Vide.cleanup(gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(schedule))
        Vide.cleanup(gui.AncestryChanged:Connect(schedule))
        Vide.cleanup(function()
            if pending then
                task.cancel(pending)
            end
        end)
        schedule()
    end)
end

return Responsive
