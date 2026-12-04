local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local catalog = require(ReplicatedStorage.Shared.ArmoryCatalog)
local WeaponInspect = require(script.Parent.WeaponInspect)
local thumbnails = require(script.Parent.Thumbnails)
local ui = script.Parent.Parent.UI
local Button = require(ui.Components.Button)
local Motion = require(ui.Motion)
local Responsive = require(ui.Responsive)
local Text = require(ui.Components.Text)
local Textures = require(ui.Components.Textures)
local Theme = require(ui.Theme)
local UISounds = require(ui.UISounds)
local UserInputService = game:GetService("UserInputService")
local mountScreen = require(ui.MountScreen)
local create = Vide.create
local color = Theme.color
local space = Theme.space

local SLOT = 230
local CARD_W = 184
local CARD_H = 124
local CAROUSEL_H = 184
local BUTTON_H = 68
local MARGIN = 48
local BOTTOM = 24
local TOPBAR_MIN = 58
local STAGE_RESERVE = BOTTOM + CAROUSEL_H + 14 + BUTTON_H + 14 + 100 + 10

local function priceLabel(price)
    return if price == 0 then "Standard issue" else "$" .. tostring(price)
end

local function weaponCard(weapon, index, position, selected, issued, owned, xp, reducedMotion, span, activate)
    local hovered = Vide.source(false)
    local pressed = Vide.source(false)
    local function offset()
        return index - position()
    end
    local function current()
        return selected().id == weapon.id
    end
    local function locked()
        return not owned()[weapon.id] and xp() < weapon.requiredXp
    end
    local function availability()
        if issued() == weapon.name then
            return "Issued"
        end
        if locked() then
            return `{weapon.requiredXp} XP`
        end
        return if owned()[weapon.id] or weapon.price == 0 then "Owned" else priceLabel(weapon.price)
    end
    local function focus()
        hovered(true)
        UISounds.play("focus")
    end
    local function unfocus()
        hovered(false)
        pressed(false)
    end
    local function selectionTarget()
        return if current() then 1 else 0
    end
    local selectionSpring = Motion.spring(selectionTarget, Theme.motion.base)
    local hoverSpring = Motion.spring(function()
        return if hovered() then 1 else 0
    end, Theme.motion.fast)
    local function selectedAmount()
        return if reducedMotion() then selectionTarget() else selectionSpring()
    end
    local function hoverAmount()
        return if reducedMotion() then (if hovered() then 1 else 0) else hoverSpring()
    end
    local function visible()
        return math.abs(offset()) <= span() + 0.6
    end
    local function distance()
        return math.min(math.abs(offset()), 3)
    end
    return create("TextButton")({
        Name = "WeaponCard_" .. weapon.id,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = function()
            return UDim2.new(0.5, offset() * SLOT, 0.5, 0)
        end,
        Size = UDim2.fromOffset(CARD_W, CARD_H),
        Visible = visible,
        ZIndex = function()
            return 10 - math.floor(distance() * 2)
        end,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        BackgroundColor3 = function()
            local base = color.surface.panel:Lerp(color.surface.raised, hoverAmount())
            local tinted = base:Lerp(color.accent.secondary, 0.25 * selectedAmount())
            return if pressed() then tinted:Lerp(color.accent.secondary, 0.2) else tinted
        end,
        BackgroundTransparency = function()
            return 0.28 - 0.2 * selectedAmount() + 0.1 * (1 - hoverAmount()) * (1 - selectedAmount()) + 0.1 * distance() / 3
        end,
        MouseEnter = focus,
        SelectionGained = focus,
        MouseLeave = unfocus,
        SelectionLost = unfocus,
        InputBegan = function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then
                pressed(true)
            end
        end,
        InputEnded = function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then
                pressed(false)
            end
        end,
        Activated = activate,
        create("UIScale")({
            Scale = function()
                local s = 0.82 - 0.04 * distance() + 0.42 * selectedAmount() + 0.04 * hoverAmount()
                return if pressed() then s * 0.97 else s
            end,
        }),
        create("ImageLabel")({
            Name = "SelectionHalftone",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = Theme.textures.halftone,
            ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = function() return 1 - selectedAmount() * 0.42 end,
            create("UIGradient")({
                Color = ColorSequence.new(color.accent.primary, color.accent.secondary),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.1),
                    NumberSequenceKeypoint.new(0.5, 0.75),
                    NumberSequenceKeypoint.new(1, 0.12),
                }),
            }),
        }),
        create("ImageLabel")({
            Name = "ThumbnailGlow",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 44),
            Size = UDim2.fromOffset(230, 120),
            BackgroundTransparency = 1,
            Image = Theme.textures.light,
            ImageColor3 = color.accent.secondary,
            ImageTransparency = function() return 0.88 - 0.38 * selectedAmount() - 0.1 * hoverAmount() end,
            ZIndex = 1,
        }),
        create("ImageLabel")({
            Name = "Thumbnail",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0, 44),
            Size = UDim2.fromOffset(150, 70),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Image = thumbnails[weapon.id],
            ZIndex = 2,
        }),
        create("Frame")({
            Name = "XpLock",
            Position = UDim2.new(1, -34, 0, 7),
            Size = UDim2.fromOffset(27, 27),
            BackgroundColor3 = color.surface.dialog,
            BorderSizePixel = 0,
            Visible = locked,
            ZIndex = 4,
            create("UIStroke")({ Color = color.border.muted, Thickness = 1 }),
            create("Frame")({
                Name = "Shackle",
                Position = UDim2.fromOffset(10, 6),
                Size = UDim2.fromOffset(7, 9),
                BackgroundTransparency = 1,
                ZIndex = 5,
                create("UICorner")({ CornerRadius = UDim.new(0, 4) }),
                create("UIStroke")({ Color = color.text.primary, Thickness = 1.5 }),
            }),
            create("Frame")({
                Name = "LockBody",
                Position = UDim2.fromOffset(7, 12),
                Size = UDim2.fromOffset(13, 9),
                BackgroundColor3 = color.text.primary,
                BorderSizePixel = 0,
                ZIndex = 5,
                create("Frame")({
                    Position = UDim2.fromOffset(5, 3),
                    Size = UDim2.fromOffset(3, 4),
                    BackgroundColor3 = color.surface.dialog,
                    BorderSizePixel = 0,
                    ZIndex = 6,
                }),
            }),
        }),
        create("Frame")({
            Position = UDim2.fromOffset(8, 84),
            Size = UDim2.new(1, -16, 0, 38),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Text("label", {
                text = weapon.name,
                size = UDim2.new(1, 0, 0, 20),
                align = Enum.TextXAlignment.Center,
            }),
            create("Frame")({
                Position = UDim2.fromOffset(0, 20),
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
                Text("caption", {
                    text = availability,
                    size = UDim2.fromScale(1, 1),
                    align = Enum.TextXAlignment.Center,
                    color = function()
                        return if issued() == weapon.name then color.feedback.success else color.text.secondary
                    end,
                }),
            }),
        }),
        create("Frame")({
            Name = "SelectionStripe",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = function()
                return UDim2.new(0.1 * hoverAmount() + 0.9 * selectedAmount(), 0, 0, 3)
            end,
            BackgroundColor3 = color.text.primary,
            BackgroundTransparency = function()
                return 1 - math.max(selectedAmount(), hoverAmount() * 0.65)
            end,
            BorderSizePixel = 0,
            ZIndex = 3,
            create("UIGradient")({ Color = ColorSequence.new(color.accent.primary, color.accent.secondary) }),
        }),
    })
end

return function(playerGui, player, initialWeapon, initialOwned, collect, close)
    local update
    local dispose = mountScreen(function()
        local picked = catalog[1]
        for _, weapon in catalog do
            if weapon.name == initialWeapon then
                picked = weapon
                break
            end
        end
        local selected = Vide.source(picked)
        local issued = Vide.source(initialWeapon)
        local owned = Vide.source(initialOwned or {})
        local cash = Vide.source(player:GetAttribute("Cash") or 0)
        local xp = Vide.source(player:GetAttribute("Xp") or 0)
        local feedback = Vide.source("")
        local rejection = Vide.source(1)
        local failure = Vide.source(false)
        local feedbackMotion
        local reducedMotion = Vide.source(GuiService.ReducedMotionEnabled)
        Vide.cleanup(GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
            reducedMotion(GuiService.ReducedMotionEnabled)
        end))
        local entranceSpring = Motion.spring(0, Theme.motion.slow, space.xl)
        local function entrance()
            return if reducedMotion() then 0 else entranceSpring()
        end
        local camera = workspace.CurrentCamera
        local top = Vide.source(TOPBAR_MIN + 10)
        local span = Vide.source(2)
        local function updateLayout()
            local size = camera.ViewportSize
            -- Same scale as Responsive.container, so insets are in logical pixels.
            local scale = math.clamp(size.Y / 1080, 0.85, 2)
            top((math.max(GuiService:GetGuiInset().Y, TOPBAR_MIN) + 10) / scale)
            -- How many neighbours fit beside the centre card, leaving room for the arrows.
            local half = (size.X / scale - 240) / 2 / SLOT
            span(math.clamp(math.floor(half), 1, 3))
        end
        updateLayout()
        Vide.cleanup(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout))
        Vide.cleanup(player:GetAttributeChangedSignal("Cash"):Connect(function()
            cash(player:GetAttribute("Cash") or 0)
        end))
        Vide.cleanup(player:GetAttributeChangedSignal("Xp"):Connect(function()
            xp(player:GetAttribute("Xp") or 0)
        end))

        local function stopFeedbackMotion()
            if feedbackMotion then
                feedbackMotion:Disconnect()
                feedbackMotion = nil
            end
            rejection(1)
        end
        Vide.cleanup(stopFeedbackMotion)

        local function reject(message)
            stopFeedbackMotion()
            feedback(message)
            failure(true)
            UISounds.play("reject")
            rejection(0)
            local start = os.clock()
            feedbackMotion = RunService.RenderStepped:Connect(function()
                local progress = (os.clock() - start) / 0.48
                if progress >= 1 then
                    stopFeedbackMotion()
                else
                    rejection(progress)
                end
            end)
        end

        update = function(success, message)
            if success then
                failure(false)
                issued(message)
                for _, weapon in catalog do
                    if weapon.name == message and weapon.price > 0 then
                        local updated = table.clone(owned())
                        updated[weapon.id] = true
                        owned(updated)
                        break
                    end
                end
                feedback(message .. " issued.")
            else
                reject(message)
            end
        end

        local function indexOf()
            return table.find(catalog, selected()) or 1
        end
        local indexSpring = Motion.spring(indexOf, Theme.motion.base)
        local function position()
            return if reducedMotion() then indexOf() else indexSpring()
        end
        local function choose(weapon)
            if selected() ~= weapon then
                UISounds.play("activate")
                selected(weapon)
                feedback("")
                failure(false)
                stopFeedbackMotion()
            end
        end
        local function step(direction)
            choose(catalog[math.clamp(indexOf() + direction, 1, #catalog)])
        end
        Vide.cleanup(UserInputService.InputBegan:Connect(function(input, processed)
            if processed then
                return
            end
            if input.KeyCode == Enum.KeyCode.Left or input.KeyCode == Enum.KeyCode.DPadLeft then
                step(-1)
            elseif input.KeyCode == Enum.KeyCode.Right or input.KeyCode == Enum.KeyCode.DPadRight then
                step(1)
            end
        end))

        local cards = {}
        for index, weapon in catalog do
            cards[index] = weaponCard(weapon, index, position, selected, issued, owned, xp, reducedMotion, span, function()
                choose(weapon)
            end)
        end

        local function blockedReason(weapon)
            if weapon.price == 0 or owned()[weapon.id] then
                return nil
            elseif xp() < weapon.requiredXp then
                return `{xp()}/{weapon.requiredXp} XP required • {priceLabel(weapon.price)}`
            end
            local missing = weapon.price - cash()
            return if missing > 0 then `Need {priceLabel(missing)} more` else nil
        end

        local function status()
            if feedback() ~= "" then
                return feedback()
            end
            local weapon = selected()
            if issued() == weapon.name then
                return "Currently issued"
            elseif weapon.price == 0 or owned()[weapon.id] then
                return "Owned. Ready to equip."
            end
            return blockedReason(weapon) or "Available to buy"
        end

        local viewport, resetView, zoomView, orbitView = WeaponInspect(selected)
        local function ghost(name, text, width, order, activated)
            return Button({
                name = name,
                text = text,
                variant = "ghost",
                size = UDim2.fromOffset(width, 44),
                layoutOrder = order,
                activated = activated,
            })
        end
        local function arrow(name, text, direction)
            return Button({
                name = name,
                text = text,
                variant = "ghost",
                size = UDim2.fromOffset(56, 80),
                textSize = 44,
                activated = function() step(direction) end,
            })
        end

        return create("ScreenGui")({
            Name = "ArmoryGui",
            IgnoreGuiInset = true,
            DisplayOrder = 20,
            create("Frame")({
                Name = "Backdrop",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = color.text.primary,
                BorderSizePixel = 0,
                create("UIGradient")({
                    Rotation = 90,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, color.surface.dialog),
                        ColorSequenceKeypoint.new(0.62, color.surface.dialog),
                        ColorSequenceKeypoint.new(1, color.surface.panel),
                    }),
                }),
                Textures.backdrop({
                    halftone = 0.10,
                    halftoneHeight = UDim.new(0.24, 0),
                    speedlines = 0.05,
                }),
            }),
            Responsive.container({
                -- Stage: the selected weapon, centred and large, with a Siren band behind it.
                create("Frame")({
                    Name = "Inspection",
                    Position = function() return UDim2.new(0, MARGIN, 0, top() + 56) end,
                    Size = function() return UDim2.new(1, -MARGIN * 2, 1, -(top() + 56 + STAGE_RESERVE)) end,
                    BackgroundTransparency = 1,
                    create("Frame")({
                        Name = "SirenBand",
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromScale(1.3, 0.8),
                        Rotation = -7,
                        BackgroundColor3 = color.text.primary,
                        BorderSizePixel = 0,
                        create("UIGradient")({
                            Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0, color.accent.primary),
                                ColorSequenceKeypoint.new(0.5, color.surface.raised),
                                ColorSequenceKeypoint.new(1, color.accent.secondary),
                            }),
                            Transparency = NumberSequence.new({
                                NumberSequenceKeypoint.new(0, 1),
                                NumberSequenceKeypoint.new(0.22, 0.55),
                                NumberSequenceKeypoint.new(0.5, 0.35),
                                NumberSequenceKeypoint.new(0.78, 0.55),
                                NumberSequenceKeypoint.new(1, 1),
                            }),
                        }),
                        create("Frame")({
                            Name = "TopEdge",
                            Size = UDim2.new(1, 0, 0, 3),
                            BackgroundColor3 = color.accent.primary,
                            BorderSizePixel = 0,
                            create("UIGradient")({
                                Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 1),
                                    NumberSequenceKeypoint.new(0.3, 0),
                                    NumberSequenceKeypoint.new(1, 1),
                                }),
                            }),
                        }),
                        create("Frame")({
                            Name = "BottomEdge",
                            AnchorPoint = Vector2.new(0, 1),
                            Position = UDim2.fromScale(0, 1),
                            Size = UDim2.new(1, 0, 0, 3),
                            BackgroundColor3 = color.accent.secondary,
                            BorderSizePixel = 0,
                            create("UIGradient")({
                                Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 1),
                                    NumberSequenceKeypoint.new(0.7, 0),
                                    NumberSequenceKeypoint.new(1, 1),
                                }),
                            }),
                        }),
                    }),
                    create("Frame")({
                        Name = "Model",
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        ZIndex = 2,
                        viewport,
                    }),
                    create("Frame")({
                        Name = "InspectControls",
                        AnchorPoint = Vector2.new(1, 1),
                        Position = UDim2.fromScale(1, 1),
                        Size = UDim2.fromOffset(0, 44),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        ZIndex = 3,
                        create("UIListLayout")({
                            FillDirection = Enum.FillDirection.Horizontal,
                            Padding = UDim.new(0, space.sm),
                            SortOrder = Enum.SortOrder.LayoutOrder,
                        }),
                        ghost("RotateWeapon", "Rotate", 76, 1, function() orbitView(Vector3.new(-80, 0, 0)) end),
                        ghost("ZoomOut", "−", 44, 2, function() zoomView(1.15) end),
                        ghost("ZoomIn", "+", 44, 3, function() zoomView(1 / 1.15) end),
                        ghost("ResetView", "Reset view", 120, 4, resetView),
                    }),
                    create("Frame")({
                        Name = "InspectHintAnchor",
                        AnchorPoint = Vector2.new(0, 1),
                        Position = UDim2.fromScale(0, 1),
                        Size = UDim2.fromOffset(320, 44),
                        BackgroundTransparency = 1,
                        ZIndex = 3,
                        Text("caption", {
                            name = "InspectHint",
                            text = "Drag to rotate  ·  Scroll to zoom",
                            color = color.text.muted,
                            size = UDim2.fromScale(1, 1),
                        }),
                    }),
                }),
                create("Frame")({
                    Name = "Header",
                    Position = function() return UDim2.fromOffset(MARGIN, top()) end,
                    Size = UDim2.fromOffset(520, 56),
                    BackgroundTransparency = 1,
                    create("Frame")({
                        Name = "SirenMarker",
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(5, 40),
                        BackgroundColor3 = color.accent.primary,
                        BorderSizePixel = 0,
                    }),
                    create("TextLabel")({
                        Name = "Title",
                        Text = "Police weapon shop",
                        FontFace = Theme.text.display.font,
                        TextSize = 44,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = color.text.primary,
                        Position = UDim2.fromOffset(18, 0),
                        Size = UDim2.new(1, -18, 1, 0),
                        BackgroundTransparency = 1,
                    }),
                }),
                create("Frame")({
                    Name = "HeaderActions",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = function() return UDim2.new(1, -MARGIN, 0, top() + 6) end,
                    Size = UDim2.fromOffset(0, 44),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    create("UIListLayout")({
                        FillDirection = Enum.FillDirection.Horizontal,
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        Padding = UDim.new(0, space.lg),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                    Text("heading", {
                        name = "Balance",
                        text = function() return `${cash()}` end,
                        color = color.feedback.success,
                        layoutOrder = 1,
                    }),
                    Button({
                        name = "CloseArmory",
                        text = "Close",
                        variant = "ghost",
                        size = UDim2.fromOffset(96, 44),
                        layoutOrder = 2,
                        activated = close,
                    }),
                }),
                -- Selection summary and the main action, centred above the carousel.
                create("Frame")({
                    Name = "WeaponDetails",
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = function()
                        return UDim2.new(0.5, 0, 1, -(BOTTOM + CAROUSEL_H + 14) + entrance())
                    end,
                    Size = UDim2.fromOffset(640, BUTTON_H + 14 + 100),
                    BackgroundTransparency = 1,
                    create("UIListLayout")({
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        VerticalAlignment = Enum.VerticalAlignment.Bottom,
                        Padding = UDim.new(0, 4),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                    Text("label", {
                        name = "SelectedCategory",
                        text = function() return selected().category end,
                        color = color.accent.primary,
                        layoutOrder = 1,
                        align = Enum.TextXAlignment.Center,
                        size = UDim2.new(1, 0, 0, 22),
                    }),
                    create("TextLabel")({
                        Name = "SelectedWeapon",
                        Text = function() return selected().name end,
                        TextColor3 = color.text.primary,
                        FontFace = Theme.text.display.font,
                        TextSize = Theme.text.display.size,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Size = UDim2.new(1, 0, 0, 62),
                        BackgroundTransparency = 1,
                        LayoutOrder = 2,
                    }),
                    Text("body", {
                        name = "PurchaseFeedback",
                        text = status,
                        color = function() return if failure() then color.accent.primary else color.text.secondary end,
                        layoutOrder = 3,
                        align = Enum.TextXAlignment.Center,
                        size = UDim2.new(1, 0, 0, 26),
                    }),
                    create("Frame")({
                        Name = "Transaction",
                        LayoutOrder = 4,
                        Size = UDim2.new(1, 0, 0, BUTTON_H + 10),
                        BackgroundTransparency = 1,
                        create("UIListLayout")({
                            HorizontalAlignment = Enum.HorizontalAlignment.Center,
                            VerticalAlignment = Enum.VerticalAlignment.Bottom,
                        }),
                        create("Frame")({
                            Name = "PurchaseAction",
                            Size = UDim2.fromOffset(380, BUTTON_H),
                            BackgroundTransparency = 1,
                            create("UIScale")({
                                Scale = function()
                                    return if reducedMotion() then 1 else 1 + 0.12 * math.sin(math.pi * rejection())
                                end,
                            }),
                            Rotation = function()
                                return if reducedMotion() then 0 else math.sin(rejection() * math.pi * 6) * (1 - rejection()) * 5
                            end,
                            Button({
                                name = "CollectWeapon",
                                siren = "action",
                                variant = function()
                                    return if rejection() < 1 or not blockedReason(selected()) then "primary" else "secondary"
                                end,
                                size = UDim2.fromScale(1, 1),
                                textSize = 30,
                                text = function()
                                    local weapon = selected()
                                    if issued() == weapon.name then
                                        return "Issued"
                                    elseif not owned()[weapon.id] and xp() < weapon.requiredXp then
                                        return "Locked"
                                    end
                                    return if weapon.price > 0 and not owned()[weapon.id]
                                        then "Buy  " .. priceLabel(weapon.price)
                                        else "Equip"
                                end,
                                disabled = function() return issued() == selected().name end,
                                activated = function()
                                    local reason = blockedReason(selected())
                                    if reason then
                                        reject(reason)
                                        return
                                    end
                                    UISounds.play("activate")
                                    collect(table.find(catalog, selected()))
                                end,
                            }),
                        }),
                    }),
                }),
                -- Carousel: centred at the bottom, the selected card is larger.
                create("Frame")({
                    Name = "WeaponCatalog",
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = function() return UDim2.new(0.5, 0, 1, -BOTTOM + entrance() * 2) end,
                    Size = UDim2.new(1, -MARGIN * 2, 0, CAROUSEL_H),
                    BackgroundTransparency = 1,
                    create("Frame")({
                        Name = "Cards",
                        Size = UDim2.new(1, -240, 1, 0),
                        Position = UDim2.fromOffset(120, 0),
                        BackgroundTransparency = 1,
                        cards,
                    }),
                    create("Frame")({
                        Name = "PreviousArea",
                        Size = UDim2.fromOffset(60, 84),
                        Position = UDim2.new(0, 20, 0.5, -42),
                        BackgroundTransparency = 1,
                        arrow("PreviousWeapon", "<", -1),
                    }),
                    create("Frame")({
                        Name = "NextArea",
                        Size = UDim2.fromOffset(60, 84),
                        Position = UDim2.new(1, -80, 0.5, -42),
                        BackgroundTransparency = 1,
                        arrow("NextWeapon", ">", 1),
                    }),
                }),
            }, nil, 0.50),
        })
    end, playerGui)
    return dispose, update
end
