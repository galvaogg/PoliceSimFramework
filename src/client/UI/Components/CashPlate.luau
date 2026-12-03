--!strict
-- CashPlate: always-on HUD balance. The amount eases to each new value and a short +/- delta
-- shows under it. props: cash (number | () -> number), layoutOrder
-- Must be created inside a Vide root (it owns an effect and a timer).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Motion = require(script.Parent.Parent.Motion)
local Theme = require(script.Parent.Parent.Theme)
local Text = require(script.Parent.Text)
local create = Vide.create

export type Props = { cash: any, layoutOrder: number? }

local color = Theme.color
local space = Theme.space

local EDGE = 6
local HOLD_SECONDS = 1.8

local function formatMoney(amount: number): string
    local digits = tostring(math.abs(math.round(amount)))
    local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
    if grouped:sub(1, 1) == "," then
        grouped = grouped:sub(2)
    end
    return (if amount < 0 then "-$" else "$") .. grouped
end

local function signedMoney(amount: number): string
    return (if amount >= 0 then "+" else "-") .. formatMoney(math.abs(amount))
end

return function(props: Props)
    local displayed = Motion.spring(props.cash, Theme.motion.slow)

    -- Gains and losses made within the hold window add up into one delta. Plain locals mirror
    -- the sources so the effect below only depends on the cash value.
    local delta = Vide.source(0)
    local active = Vide.source(false)
    local accumulated = 0
    local last: number? = nil
    local hideTimer: thread? = nil

    Vide.cleanup(function()
        if hideTimer then
            task.cancel(hideTimer)
        end
    end)

    Vide.effect(function()
        local now = Vide.read(props.cash)
        local previous = last
        last = now
        if previous == nil or previous == now then
            return
        end
        if hideTimer then
            task.cancel(hideTimer)
        end
        accumulated += now - previous
        delta(accumulated)
        active(true)
        hideTimer = task.delay(HOLD_SECONDS, function()
            hideTimer = nil
            accumulated = 0
            active(false)
        end)
    end)

    local tone = Motion.spring(function()
        if not active() then
            return color.text.primary
        end
        return if delta() >= 0 then color.feedback.success else color.accent.primary
    end, Theme.motion.fast)

    local deltaAlpha = Motion.spring(function()
        return if active() then 0 else 1
    end, Theme.motion.base, 1)

    local style = Theme.text.hudValue
    return create("Frame")({
        Name = "CashPlate",
        LayoutOrder = props.layoutOrder or 0,
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        create("UIListLayout")({
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, space.sm),
        }),
        -- Red edge on the right: the outer frame is red, the inner frame leaves a stripe.
        create("Frame")({
            Name = "Plate",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(0, 0),
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundColor3 = color.accent.primary,
            BorderSizePixel = 0,
            create("UIPadding")({ PaddingRight = UDim.new(0, EDGE) }),
            create("Frame")({
                Name = "Body",
                Size = UDim2.fromOffset(0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundColor3 = color.surface.dialog,
                BackgroundTransparency = 0.08,
                BorderSizePixel = 0,
                create("UIStroke")({
                    Thickness = 1,
                    Color = color.border.muted,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                }),
                create("UIPadding")({
                    PaddingTop = UDim.new(0, space.md),
                    PaddingBottom = UDim.new(0, space.md),
                    PaddingLeft = UDim.new(0, space.xl),
                    PaddingRight = UDim.new(0, space.xl),
                }),
                create("UIListLayout")({
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 0),
                }),
                Text("label", { text = "CASH", color = color.text.secondary, layoutOrder = 1, name = "Label" }),
                create("TextLabel")({
                    Name = "Amount",
                    LayoutOrder = 2,
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    Text = function()
                        return formatMoney(displayed())
                    end,
                    FontFace = style.font,
                    TextSize = style.size,
                    TextColor3 = tone,
                }),
            }),
        }),
        create("TextLabel")({
            Name = "Delta",
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 26),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = function()
                return signedMoney(delta())
            end,
            FontFace = Theme.text.label.font,
            TextSize = Theme.text.label.size,
            TextColor3 = tone,
            TextTransparency = deltaAlpha,
        }),
    })
end
