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
local Chip = require(script.Parent.Chip)
local create = Vide.create

export type Props = {
    name: any,
    price: any,
    subtitle: (string | () -> string)?,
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
    local pressed = Vide.source(false)
    local function state(): string
        return Vide.read(props.state) or "default"
    end

    local background = Motion.spring(function()
        if props.fillCell then
            return if hover() then color.surface.raised:Lerp(color.accent.secondary, 0.14) else color.surface.panel
        end
        return hover() and color.surface.raised or color.surface.panel
    end, Theme.motion.fast)

    local border = Motion.spring(function()
        local s = state()
        if s == "selected" then
            return color.accent.primary
        elseif s == "owned" then
            return color.feedback.success
        end
        if props.fillCell then
            return hover() and color.accent.secondary or color.border.muted
        end
        return hover() and color.border.default or color.border.muted
    end, Theme.motion.base)

    local previewChildren = {
        Name = "Preview",
        Size = if props.fillCell then UDim2.new(1, 0, 1, -60) else UDim2.new(1, 0, 0, 150),
        BackgroundColor3 = color.surface.raised,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }
    if props.preview then
        if props.fillCell and props.preview:IsA("GuiObject") then
            local preview = props.preview
            preview.AnchorPoint = Vector2.new(0.5, 0.5)
            preview.Position = UDim2.fromScale(0.5, 0.5)
            local zoom = Motion.spring(function()
                return if pressed() then 0.97 elseif hover() then 1.095 elseif state() == "selected" then 1.035 else 1
            end)
            create("UIScale")({ Scale = zoom }).Parent = preview
        end
        table.insert(previewChildren, props.preview)
    end
    if props.fillCell then
        local strength = Motion.spring(function()
            return if hover() or state() == "selected" then 0.46 else 0.68
        end)
        table.insert(
            previewChildren,
            create("ImageLabel")({
                Name = "Halftone",
                BackgroundTransparency = 1,
                ImageTransparency = strength,
                Image = Theme.textures.halftone,
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Crop,
                create("UIGradient")({
                    Color = ColorSequence.new(color.accent.secondary, color.accent.primary),
                    Rotation = 30,
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.1),
                        NumberSequenceKeypoint.new(0.6, 0.66),
                        NumberSequenceKeypoint.new(1, 0.06),
                    }),
                }),
            })
        )
        table.insert(
            previewChildren,
            create("ImageLabel")({
                Name = "Speedlines",
                BackgroundTransparency = 1,
                ImageTransparency = Motion.spring(function()
                    return if hover() then 0.76 elseif state() == "selected" then 0.84 else 0.94
                end),
                Image = Theme.textures.speedlines,
                ImageColor3 = color.text.primary,
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Crop,
            })
        )
        table.insert(
            previewChildren,
            create("Frame")({
                Name = "SelectionStripe",
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = Motion.spring(function()
                    return UDim2.new(if state() == "selected" then 1 elseif hover() then 0.56 else 0.2, 0, 0, 3)
                end),
                BackgroundColor3 = color.text.primary,
                BackgroundTransparency = Motion.spring(function()
                    return if state() == "selected" or hover() then 0 else 0.6
                end),
                BorderSizePixel = 0,
                ZIndex = 3,
                create("UIGradient")({
                    Color = ColorSequence.new(color.accent.primary, color.accent.secondary),
                }),
            })
        )
    end
    if props.fillCell and props.equipped then
        local badge = Chip({ text = "Equipped", tone = "success", name = "Equipped" })
        badge.Position = UDim2.fromOffset(space.xs, space.xs)
        badge.ZIndex = 3
        table.insert(previewChildren, Vide.apply(badge)({ Visible = props.equipped }))
    end

    local function enter()
        hover(true)
        UISounds.play("focus")
    end

    local inset = UDim.new(0, if props.fillCell then space.md else space.lg)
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
            pressed(false)
        end,
        SelectionLost = function()
            hover(false)
            pressed(false)
        end,
        MouseButton1Down = if props.fillCell
            then function()
                pressed(true)
            end
            else nil,
        MouseButton1Up = if props.fillCell
            then function()
                pressed(false)
            end
            else nil,
        Activated = props.activated,
        create("UIPadding")({
            PaddingTop = inset,
            PaddingBottom = inset,
            PaddingLeft = inset,
            PaddingRight = inset,
        }),
        create("UIListLayout")({
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, if props.fillCell then space.sm else space.md),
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
        props.subtitle and Text("caption", {
            name = "Subtitle",
            text = props.subtitle,
            color = color.text.secondary,
            layoutOrder = 3,
        }),
        not props.fillCell and Text("label", {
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
