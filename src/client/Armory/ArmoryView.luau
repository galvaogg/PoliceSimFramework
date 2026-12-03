local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
local mountScreen = require(ui.MountScreen)
local create = Vide.create
local color = Theme.color
local space = Theme.space

local function priceLabel(price)
    return if price == 0 then "Standard issue" else `${price}`
end

local function weaponRow(weapon, order, selected, issued, owned, reducedMotion, activate)
    local hovered = Vide.source(false)
    local pressed = Vide.source(false)
    local function highlighted()
        return selected().id == weapon.id
    end
    local function availability()
        if issued() == weapon.name then
            return "Issued"
        end
        return if owned()[weapon.id] then "Owned" else priceLabel(weapon.price)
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
        return if highlighted() then 1 else 0
    end
    local function hoverTarget()
        return if hovered() then 1 else 0
    end
    local selectionSpring = Motion.spring(selectionTarget, Theme.motion.base)
    local hoverSpring = Motion.spring(hoverTarget, Theme.motion.fast)
    local function selectedAmount()
        return if reducedMotion() then selectionTarget() else selectionSpring()
    end
    local function hoverAmount()
        return if reducedMotion() then hoverTarget() else hoverSpring()
    end
    local thumbnailScale = Motion.spring(function()
        if pressed() then
            return 0.93
        end
        return if highlighted() then 1.08 elseif hovered() then 1.04 else 1
    end, Theme.motion.fast)
    return create("TextButton")({
        Name = "WeaponRow_" .. weapon.id,
        Size = UDim2.new(1, 0, 0, 72),
        LayoutOrder = order,
        Text = "",
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        BackgroundColor3 = function()
            local surface = color.surface.dialog:Lerp(color.surface.raised, hoverAmount())
            local base = surface:Lerp(color.accent.secondary, 0.22 * selectedAmount())
            return if pressed() then base:Lerp(color.accent.secondary, 0.22) else base
        end,
        BackgroundTransparency = function()
            return 0.42 - 0.30 * selectedAmount() - 0.07 * hoverAmount()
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
        create("ImageLabel")({
            Name = "SelectionHalftone",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = Theme.textures.halftone,
            ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = function() return 1 - selectedAmount() * 0.46 end,
            create("UIGradient")({
                Color = ColorSequence.new(color.accent.primary, color.accent.secondary),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0.12),
                    NumberSequenceKeypoint.new(0.45, 0.76),
                    NumberSequenceKeypoint.new(1, 0.13),
                }),
            }),
        }),
        create("ImageLabel")({
            Name = "Thumbnail",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(65, 36),
            Size = UDim2.fromOffset(114, 70),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Image = thumbnails[weapon.id],
            ZIndex = 2,
            ImageTransparency = function() return 0.08 * (1 - selectedAmount()) end,
            create("UIScale")({ Scale = function() return if reducedMotion() then 1 else thumbnailScale() end }),
        }),
        create("Frame")({
            Position = UDim2.fromOffset(128, 7),
            Size = UDim2.new(1, -138, 1, -14),
            BackgroundTransparency = 1,
            ZIndex = 2,
            Text("button", {
                text = weapon.name,
                size = UDim2.new(1, 0, 0, 28),
            }),
            create("Frame")({
                Position = UDim2.fromOffset(0, 30),
                Size = UDim2.new(1, 0, 0, 23),
                BackgroundTransparency = 1,
                Text("caption", {
                    text = weapon.category,
                    color = color.text.secondary,
                    size = UDim2.new(1, -84, 1, 0),
                }),
                Text("caption", {
                    text = availability,
                    size = UDim2.fromScale(1, 1),
                    align = Enum.TextXAlignment.Right,
                    color = function()
                        return if issued() == weapon.name then color.feedback.success else color.text.primary
                    end,
                }),
            }),
        }),
        create("Frame")({
            Name = "SelectionStripe",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = function()
                return UDim2.new(0.08 * hoverAmount() + 0.92 * selectedAmount(), 0, 0, 3)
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
        local feedback = Vide.source("")
        local reducedMotion = Vide.source(GuiService.ReducedMotionEnabled)
        Vide.cleanup(GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
            reducedMotion(GuiService.ReducedMotionEnabled)
        end))
        local entranceSpring = Motion.spring(0, Theme.motion.slow, space.xl)
        local function entrance()
            return if reducedMotion() then 0 else entranceSpring()
        end
        local camera = workspace.CurrentCamera
        local compact = Vide.source(false)
        local function updateLayout()
            local size = camera.ViewportSize
            compact(size.X < size.Y * 1.28)
        end
        updateLayout()
        Vide.cleanup(camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateLayout))
        Vide.cleanup(player:GetAttributeChangedSignal("Cash"):Connect(function()
            cash(player:GetAttribute("Cash") or 0)
        end))

        update = function(success, message)
            if success then
                issued(message)
                for _, weapon in catalog do
                    if weapon.name == message and weapon.price > 0 then
                        local updated = table.clone(owned())
                        updated[weapon.id] = true
                        owned(updated)
                        break
                    end
                end
            end
            feedback(if success then message .. " issued." else message)
        end

        local rows = {}
        for index, weapon in catalog do
            rows[index] = weaponRow(weapon, index, selected, issued, owned, reducedMotion, function()
                if selected() ~= weapon then
                    UISounds.play("activate")
                    selected(weapon)
                    feedback("")
                end
            end)
        end

        local viewport, resetView, zoomView, orbitView = WeaponInspect(selected)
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
                    Rotation = 20,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, color.surface.dialog),
                        ColorSequenceKeypoint.new(0.60, color.surface.dialog:Lerp(color.accent.secondary, 0.07)),
                        ColorSequenceKeypoint.new(1, color.surface.dialog),
                    }),
                }),
                Textures.backdrop({
                    halftone = 0.20,
                    halftoneHeight = UDim.new(0.49, 0),
                    speedlines = 0.13,
                }),
            }),
            Responsive.container({
                create("Frame")({
                    Name = "Inspection",
                    Position = function()
                        return if compact() then UDim2.new(0, 22, 0, 96) else UDim2.new(0.23, 0, 0.10, 0)
                    end,
                    Size = function()
                        return if compact() then UDim2.new(1, -44, 0.33, -24) else UDim2.new(0.74, 0, 0.62, 0)
                    end,
                    BackgroundTransparency = 1,
                    create("ImageLabel")({
                        Name = "SirenSlash",
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.54, 0.49),
                        Size = UDim2.fromScale(1.12, 0.92),
                        Image = Theme.textures.slash,
                        ImageColor3 = color.text.primary,
                        ImageTransparency = 0.72,
                        BackgroundTransparency = 1,
                        ScaleType = Enum.ScaleType.Fit,
                        create("UIGradient")({
                            Rotation = 24,
                            Color = ColorSequence.new(color.accent.primary, color.accent.secondary),
                        }),
                    }),
                    create("ImageLabel")({
                        Name = "BlueGlow",
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.62, 0.46),
                        Size = UDim2.fromScale(0.78, 1.05),
                        Image = Theme.textures.light,
                        ImageColor3 = color.accent.secondary,
                        ImageTransparency = 0.64,
                        BackgroundTransparency = 1,
                    }),
                    create("ImageLabel")({
                        Name = "RedGlow",
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.35, 0.60),
                        Size = UDim2.fromScale(0.68, 0.90),
                        Image = Theme.textures.light,
                        ImageColor3 = color.accent.primary,
                        ImageTransparency = 0.69,
                        BackgroundTransparency = 1,
                    }),
                    create("Frame")({
                        Name = "Model",
                        Size = UDim2.new(1, 0, 1, -48),
                        BackgroundTransparency = 1,
                        ZIndex = 2,
                        viewport,
                    }),
                    create("Frame")({
                        Name = "InspectControls",
                        AnchorPoint = Vector2.new(0.5, 1),
                        Position = UDim2.fromScale(0.5, 1),
                        Size = UDim2.fromOffset(0, 47),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        ZIndex = 3,
                        create("UIListLayout")({
                            FillDirection = Enum.FillDirection.Horizontal,
                            Padding = UDim.new(0, space.sm),
                            SortOrder = Enum.SortOrder.LayoutOrder,
                        }),
                        Button({
                            name = "RotateWeapon",
                            text = "Rotate",
                            variant = "ghost",
                            size = UDim2.fromOffset(68, 44),
                            layoutOrder = 1,
                            activated = function() orbitView(Vector3.new(-80, 0, 0)) end,
                        }),
                        Button({
                            name = "ZoomOut",
                            text = "−",
                            variant = "ghost",
                            size = UDim2.fromOffset(44, 44),
                            layoutOrder = 2,
                            activated = function() zoomView(1.15) end,
                        }),
                        Button({
                            name = "ZoomIn",
                            text = "+",
                            variant = "ghost",
                            size = UDim2.fromOffset(44, 44),
                            layoutOrder = 3,
                            activated = function() zoomView(1 / 1.15) end,
                        }),
                        Button({
                            name = "ResetView",
                            text = "Reset view",
                            variant = "ghost",
                            size = UDim2.fromOffset(115, 44),
                            layoutOrder = 4,
                            activated = resetView,
                        }),
                    }),
                }),
                create("Frame")({
                    Name = "Header",
                    Position = function() return UDim2.fromOffset(if compact() then 24 else 52, 42) end,
                    Size = UDim2.fromOffset(420, 48),
                    BackgroundTransparency = 1,
                    create("TextLabel")({
                        Name = "Title",
                        Text = "Police weapon shop",
                        FontFace = Theme.text.display.font,
                        TextSize = function() return if compact() then 32 else 48 end,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = color.text.primary,
                        Position = UDim2.fromOffset(14, 0),
                        Size = UDim2.new(1, -14, 1, 0),
                        BackgroundTransparency = 1,
                    }),
                    create("Frame")({
                        Name = "SirenMarker",
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(4, 30),
                        BackgroundColor3 = color.accent.primary,
                        BorderSizePixel = 0,
                    }),
                }),
                create("Frame")({
                    Name = "HeaderActions",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = function() return UDim2.new(1, if compact() then -24 else -52, 0, 44) end,
                    Size = UDim2.fromOffset(0, 44),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    create("UIListLayout")({
                        FillDirection = Enum.FillDirection.Horizontal,
                        VerticalAlignment = Enum.VerticalAlignment.Center,
                        Padding = UDim.new(0, space.lg),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                    Text("label", { name = "Balance", text = function() return `${cash()}` end, layoutOrder = 1 }),
                    Button({
                        name = "CloseArmory",
                        text = "Close",
                        variant = "ghost",
                        size = UDim2.fromOffset(88, 44),
                        layoutOrder = 2,
                        activated = close,
                    }),
                }),
                create("ScrollingFrame")({
                    Name = "WeaponCatalog",
                    AnchorPoint = Vector2.new(0, 1),
                    Position = function()
                        return if compact() then UDim2.new(0, 24, 1, -154 + entrance())
                            else UDim2.new(0, 52 - entrance(), 1, -48)
                    end,
                    Size = function()
                        return if compact() then UDim2.new(1, -48, 0.37, 0) else UDim2.new(0.19, 60, 0, 392)
                    end,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    ScrollBarThickness = 3,
                    ScrollBarImageColor3 = color.accent.secondary,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Active = true,
                    Selectable = false,
                    create("UIListLayout")({
                        Padding = UDim.new(0, space.sm),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                    rows,
                }),
                create("Frame")({
                    Name = "WeaponDetails",
                    AnchorPoint = Vector2.new(1, 1),
                    Position = function()
                        return if compact() then UDim2.new(1, -24, 1, -43 + entrance())
                            else UDim2.new(0.93, entrance(), 1, -43)
                    end,
                    Size = function()
                        return if compact() then UDim2.new(1, -48, 0, 100) else UDim2.new(0.40, 80, 0, 180)
                    end,
                    BackgroundTransparency = 1,
                    create("UIListLayout")({
                        HorizontalAlignment = Enum.HorizontalAlignment.Right,
                        VerticalAlignment = Enum.VerticalAlignment.Bottom,
                        Padding = UDim.new(0, 6),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                    Text("label", {
                        name = "SelectedCategory",
                        text = function() return selected().category end,
                        color = color.text.secondary,
                        layoutOrder = 1,
                        align = Enum.TextXAlignment.Right,
                    }),
                    create("TextLabel")({
                        Name = "SelectedWeapon",
                        Text = function() return selected().name end,
                        TextColor3 = color.text.primary,
                        FontFace = Theme.text.display.font,
                        TextSize = function() return if compact() then 32 else Theme.text.display.size end,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Size = function() return UDim2.new(1, 0, 0, if compact() then 40 else 62) end,
                        BackgroundTransparency = 1,
                        LayoutOrder = 2,
                    }),
                    create("Frame")({
                        Name = "Transaction",
                        LayoutOrder = 3,
                        Size = UDim2.new(1, 0, 0, 51),
                        BackgroundTransparency = 1,
                        Button({
                            name = "CollectWeapon",
                            siren = "action",
                            variant = "primary",
                            size = UDim2.fromOffset(176, 50),
                            text = function()
                                local weapon = selected()
                                if issued() == weapon.name then
                                    return "Issued"
                                end
                                return if weapon.price > 0 and not owned()[weapon.id]
                                    then "Buy  " .. priceLabel(weapon.price)
                                    else "Equip"
                            end,
                            disabled = function() return issued() == selected().name end,
                            activated = function()
                                UISounds.play("activate")
                                collect(table.find(catalog, selected()))
                            end,
                        }),
                        create("UIListLayout")({
                            FillDirection = Enum.FillDirection.Horizontal,
                            HorizontalAlignment = Enum.HorizontalAlignment.Right,
                            VerticalAlignment = Enum.VerticalAlignment.Center,
                        }),
                    }),
                    Text("caption", {
                        name = "PurchaseFeedback",
                        text = feedback,
                        color = color.text.secondary,
                        layoutOrder = 4,
                        size = UDim2.new(1, 0, 0, 25),
                        align = Enum.TextXAlignment.Right,
                    }),
                }),
            }, nil, 0.50),
        })
    end, playerGui)
    return dispose, update
end
