--!strict
-- Button: primary (red), secondary (outlined) or ghost (text only).
-- props: text, variant, disabled (bool | () -> bool), activated, size (fixed UDim2),
--        layoutOrder, name, textSize, maxWidth (number | () -> number)
-- Colors ease smoothly on hover and press. Plays the "focus" UI cue on hover. The caller
-- plays "activate" (the dialogue controller already does), so a click is never doubled.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Motion = require(script.Parent.Parent.Motion)
local Theme = require(script.Parent.Parent.Theme)
local UISounds = require(script.Parent.Parent.UISounds)
local create = Vide.create

export type Props = {
    text: any,
    variant: any?, -- "primary" | "secondary" | "ghost" (string | () -> string)
    disabled: any?,
    activated: (() -> ())?,
    size: UDim2?,
    layoutOrder: number?,
    name: string?,
    textSize: number?,
    maxWidth: (number | () -> number)?,
    modal: boolean?,
    align: Enum.TextXAlignment?,
    horizontalInset: number?,
}

local color = Theme.color
local PRESSED_DARKEN = 0.22

return function(props: Props)
    local function variantOf()
        return Vide.read(props.variant) or "secondary"
    end

    local function isGhost()
        return variantOf() == "ghost"
    end

    local space = Theme.space
    local function horizontalPadding()
        return UDim.new(0, props.horizontalInset or (isGhost() and space.sm or space.xl + 4))
    end
    local hover = Vide.source(false)
    local pressed = Vide.source(false)
    local style = Theme.text.button

    local function isDisabled()
        return Vide.read(props.disabled) == true
    end

    local function darken(base: Color3)
        return pressed() and base:Lerp(Color3.new(0, 0, 0), PRESSED_DARKEN) or base
    end

    local background = Motion.spring(function()
        if isDisabled() then
            return color.button.disabled
        elseif variantOf() == "primary" then
            return darken(hover() and color.button.primaryHover or color.button.primary)
        end
        return darken(hover() and color.button.secondaryHover or color.button.secondary)
    end, Theme.motion.fast)

    local textColor = Motion.spring(function()
        if isDisabled() then
            return color.text.muted
        elseif isGhost() then
            return hover() and color.accent.primary or color.text.secondary
        end
        return color.text.primary
    end, Theme.motion.fast)

    local strokeColor = Motion.spring(function()
        if isDisabled() then
            return color.border.muted
        end
        return hover() and color.accent.primary or color.border.default
    end, Theme.motion.fast)

    local function enter()
        hover(true)
        if not isDisabled() then
            UISounds.play("focus")
        end
    end

    return create("TextButton")({
        Name = props.name or "Button",
        LayoutOrder = props.layoutOrder or 0,
        AutoButtonColor = false,
        Modal = props.modal,
        BorderSizePixel = 0,
        Size = props.size or UDim2.fromOffset(0, 0),
        AutomaticSize = props.size and Enum.AutomaticSize.None or Enum.AutomaticSize.XY,
        BackgroundTransparency = function()
            return isGhost() and 1 or 0
        end,
        BackgroundColor3 = background,
        Text = props.text,
        FontFace = style.font,
        TextSize = props.textSize or style.size,
        TextXAlignment = props.align,
        TextWrapped = function()
            return not isGhost()
        end,
        TextColor3 = textColor,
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
        MouseButton1Down = function()
            pressed(true)
        end,
        MouseButton1Up = function()
            pressed(false)
        end,
        Activated = function()
            if not isDisabled() and props.activated then
                props.activated()
            end
        end,
        props.maxWidth and create("UISizeConstraint")({
            MaxSize = function()
                return Vector2.new(Vide.read(props.maxWidth), math.huge)
            end,
        }),
        create("UIPadding")({
            PaddingTop = UDim.new(0, space.md),
            PaddingBottom = UDim.new(0, space.md),
            PaddingLeft = horizontalPadding,
            PaddingRight = horizontalPadding,
        }),
        create("UIStroke")({
            Enabled = function()
                return not isGhost()
            end,
            Thickness = Theme.stroke,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = strokeColor,
        }),
    })
end
