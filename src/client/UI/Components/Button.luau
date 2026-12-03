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
    siren: ("rail" | "action")?,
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
    local selected = Vide.source(false)
    local style = Theme.text.button

    local function isDisabled()
        return Vide.read(props.disabled) == true
    end

    local function darken(base: Color3)
        return pressed() and base:Lerp(Color3.new(0, 0, 0), PRESSED_DARKEN) or base
    end

    local function engaged()
        return hover() or selected()
    end

    local background = Motion.spring(function()
        if isDisabled() then
            return color.button.disabled
        elseif props.siren then
            if variantOf() == "primary" then
                local shade = if props.siren == "rail" then 0.82 else 0.42
                return darken(color.accent.primary:Lerp(color.surface.panel, shade - (engaged() and 0.12 or 0)))
            end
            local shade = if engaged() then 0.70 elseif props.siren == "action" then 0.83 else 1
            return darken(color.accent.secondary:Lerp(color.surface.panel, shade))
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
        local alreadyEngaged = props.siren and engaged()
        hover(true)
        if not alreadyEngaged and not isDisabled() then
            UISounds.play("focus")
        end
    end

    local function touchOrGamepadPress(input: InputObject)
        return input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA
    end

    local decoration
    if props.siren then
        local emphasis = Motion.spring(function()
            if isDisabled() then
                return 0
            end
            if pressed() then
                return 0.4
            end
            if engaged() then
                return 1
            end
            return variantOf() == "primary" and 0.65 or 0.2
        end, Theme.motion.base)
        local tint = Motion.spring(function()
            if isDisabled() then
                return color.border.muted
            end
            return variantOf() == "primary" and color.accent.primary or color.accent.secondary
        end, Theme.motion.base)

        decoration = create("Frame")({
            Name = "SirenFinish",
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Position = function()
                return UDim2.fromOffset(-horizontalPadding().Offset, -space.md)
            end,
            Size = function()
                return UDim2.new(1, 2 * horizontalPadding().Offset, 1, 2 * space.md)
            end,
            create("ImageLabel")({
                Name = "SlashSweep",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = function()
                    return UDim2.new(1, 12 - 16 * emphasis(), 0.5, 0)
                end,
                Size = UDim2.fromScale(0.75, 1.6),
                BackgroundTransparency = 1,
                Image = Theme.textures.slash,
                ImageColor3 = tint,
                ImageTransparency = function()
                    return 0.96 - 0.18 * emphasis()
                end,
                ScaleType = Enum.ScaleType.Crop,
                create("UIGradient")({
                    Transparency = NumberSequence.new(1, 0),
                }),
            }),
            create("Frame")({
                Name = "AccentRail",
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = function()
                    return UDim2.new(0, 2 + 2 * emphasis(), 0.38 + 0.62 * emphasis(), 0)
                end,
                BackgroundColor3 = tint,
                BackgroundTransparency = function()
                    return 0.46 - 0.46 * emphasis()
                end,
                BorderSizePixel = 0,
            }),
        })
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
        SelectionGained = function()
            if props.siren then
                selected(true)
                if not hover() and not isDisabled() then
                    UISounds.play("focus")
                end
            else
                enter()
            end
        end,
        MouseLeave = function()
            hover(false)
            pressed(false)
        end,
        SelectionLost = function()
            if props.siren then
                selected(false)
            else
                hover(false)
            end
            pressed(false)
        end,
        MouseButton1Down = function()
            pressed(true)
        end,
        MouseButton1Up = function()
            pressed(false)
        end,
        InputBegan = if props.siren
            then function(input: InputObject)
                if touchOrGamepadPress(input) and not isDisabled() then
                    pressed(true)
                end
            end
            else nil,
        InputEnded = if props.siren
            then function(input: InputObject)
                if touchOrGamepadPress(input) then
                    pressed(false)
                end
            end
            else nil,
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
        decoration,
        not props.siren and create("UIStroke")({
            Enabled = function()
                return not isGhost()
            end,
            Thickness = Theme.stroke,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = strokeColor,
        }),
    })
end
