--!strict
-- Chip: small status tag. tone: "alert" (red), "neutral", "success".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local create = Vide.create

export type Props = { text: any, tone: ("alert" | "neutral" | "success")?, layoutOrder: number?, name: string? }

local color = Theme.color

return function(props: Props)
    local tone = props.tone or "neutral"
    local background = tone == "alert" and color.accent.primary
        or tone == "success" and color.feedback.success
        or color.surface.raised
    local textColor = tone == "alert" and color.text.primary
        or tone == "success" and color.surface.dialog
        or color.text.secondary
    local style = Theme.text.label

    return create("TextLabel")({
        Name = props.name or "Chip",
        LayoutOrder = props.layoutOrder or 0,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = background,
        BorderSizePixel = 0,
        Text = props.text,
        FontFace = style.font,
        TextSize = style.size,
        TextColor3 = textColor,
        create("UIPadding")({
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
        }),
    })
end
