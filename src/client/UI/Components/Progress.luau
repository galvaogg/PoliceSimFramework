--!strict
-- Progress: thin bar. value is 0..1 (number | () -> number). The fill eases to each new
-- value and grows in from empty when the bar first appears.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Motion = require(script.Parent.Parent.Motion)
local Theme = require(script.Parent.Parent.Theme)
local create = Vide.create

export type Props = { value: any, size: UDim2?, height: number?, layoutOrder: number?, name: string? }

return function(props: Props)
    local height = props.height or 8
    local fill = Motion.spring(function()
        return math.clamp(Vide.read(props.value), 0, 1)
    end, Theme.motion.slow, 0)

    return create("Frame")({
        Name = props.name or "Progress",
        LayoutOrder = props.layoutOrder or 0,
        Size = props.size or UDim2.new(1, 0, 0, height),
        BackgroundColor3 = Theme.color.surface.raised,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        create("Frame")({
            Name = "Fill",
            Size = function()
                return UDim2.fromScale(math.clamp(fill(), 0, 1), 1)
            end,
            BackgroundColor3 = Theme.color.accent.primary,
            BorderSizePixel = 0,
        }),
    })
end
