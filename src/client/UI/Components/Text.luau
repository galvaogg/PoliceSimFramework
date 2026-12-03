--!strict
-- Text(styleName, props): TextLabel using a Theme text style.
-- props: text (string | () -> string), color (Color3 | () -> Color3), wrap, align,
--        size (UDim2, forces fixed size), layoutOrder, name

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local create = Vide.create

export type Props = {
    text: any,
    color: any?,
    wrap: boolean?,
    align: Enum.TextXAlignment?,
    size: UDim2?,
    layoutOrder: number?,
    name: string?,
}

return function(styleName: string, props: Props)
    local style = assert(Theme.text[styleName], `Unknown text style: {styleName}`)
    local fixedSize = props.size
    local wrap = props.wrap == true
    return create("TextLabel")({
        Name = props.name or "Text",
        LayoutOrder = props.layoutOrder or 0,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = props.text,
        FontFace = style.font,
        TextSize = style.size,
        TextColor3 = props.color or Theme.color.text.primary,
        TextWrapped = wrap,
        TextXAlignment = props.align or Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = fixedSize or (wrap and UDim2.new(1, 0, 0, 0) or UDim2.fromOffset(0, 0)),
        AutomaticSize = fixedSize and Enum.AutomaticSize.None
            or (wrap and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY),
    })
end
