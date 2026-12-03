--!strict
-- ItemCard: shop item. state: "default" | "selected" | "owned" (string | () -> string).
-- props: name, price (string), state, activated, preview (Instance?, e.g. a ViewportFrame),
--        layoutOrder
-- Border and background ease between states and on hover.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Motion = require(script.Parent.Parent.Motion)
local Theme = require(script.Parent.Parent.Theme)
local UISounds = require(script.Parent.Parent.UISounds)
local Text = require(script.Parent.Text)
local create = Vide.create

export type Props = {
    name: any,
    price: any,
    state: any?,
    activated: (() -> ())?,
    preview: Instance?,
    layoutOrder: number?,
    fillCell: boolean?,
    equipped: (() -> boolean)?,
}

local color = Theme.color
local space = Theme.space

return function(props: Props)
    local hover = Vide.source(false)
    local function state(): string
        return Vide.read(props.state) or "default"
    end

    local background = Motion.spring(function()
        return hover() and color.surface.raised or color.surface.panel
    end, Theme.motion.fast)

    local border = Motion.spring(function()
        local s = state()
        if s == "selected" then
            return color.accent.primary
        elseif s == "owned" then
            return color.feedback.success
        end
        return hover() and color.border.default or color.border.muted
    end, Theme.motion.base)

    local previewChildren = {
        Name = "Preview",
        Size = if props.fillCell then UDim2.new(1, 0, 1, -76) else UDim2.new(1, 0, 0, 150),
        BackgroundColor3 = color.surface.raised,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }
    if props.preview then
        table.insert(previewChildren, props.preview)
    end

    local function enter()
        hover(true)
        UISounds.play("focus")
    end

    return create("TextButton")({
        Name = "ItemCard",
        LayoutOrder = props.layoutOrder or 0,
        Text = "",
        AutoButtonColor = false,
        Size = UDim2.fromOffset(200, 0),
        AutomaticSize = if props.fillCell then Enum.AutomaticSize.None else Enum.AutomaticSize.Y,
        BackgroundColor3 = background,
        BorderSizePixel = 0,
        MouseEnter = enter,
        SelectionGained = enter,
        MouseLeave = function()
            hover(false)
        end,
        SelectionLost = function()
            hover(false)
        end,
        Activated = props.activated,
        create("UIPadding")({
            PaddingTop = UDim.new(0, space.lg),
            PaddingBottom = UDim.new(0, space.lg),
            PaddingLeft = UDim.new(0, space.lg),
            PaddingRight = UDim.new(0, space.lg),
        }),
        create("UIListLayout")({
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, space.md),
        }),
        create("UIStroke")({
            Thickness = Theme.stroke,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = border,
        }),
        create("Frame")(previewChildren),
        Text(if props.fillCell then "button" else "heading", {
            text = props.name,
            name = "Name",
            layoutOrder = 2,
            wrap = true,
        }),
        if props.fillCell and props.equipped then Vide.show(props.equipped, function()
            return Text("caption", {
                name = "Equipped",
                text = "Equipped",
                color = color.feedback.success,
                layoutOrder = 3,
            })
        end) else Text("label", {
            name = "Price",
            layoutOrder = 3,
            text = function()
                return state() == "owned" and "Owned" or Vide.read(props.price)
            end,
            color = function()
                return state() == "owned" and color.feedback.success or color.feedback.warning
            end,
        }),
    })
end
