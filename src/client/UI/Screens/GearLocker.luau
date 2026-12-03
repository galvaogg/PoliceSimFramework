local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local ui = script.Parent.Parent
local Button = require(ui.Components.Button)
local ItemCard = require(ui.Components.ItemCard)
local Text = require(ui.Components.Text)
local Textures = require(ui.Components.Textures)
local Responsive = require(ui.Responsive)
local Motion = require(ui.Motion)
local mountScreen = require(ui.MountScreen)
local Theme = require(ui.Theme)
local UISounds = require(ui.UISounds)
local create = Vide.create
local color = Theme.color
local space = Theme.space
local CATALOG_HEADER = 54
local SCROLLBAR = 4

local function padding(amount)
    local inset = UDim.new(0, amount)
    return create("UIPadding")({
        PaddingTop = inset,
        PaddingBottom = inset,
        PaddingLeft = inset,
        PaddingRight = inset,
    })
end

local function panelStroke()
    return create("UIStroke")({
        Thickness = Theme.stroke,
        Color = color.border.muted,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    })
end

return function(parent, locker)
    return mountScreen(function()
        local entrance = Motion.spring(0, Theme.motion.slow, space.lg)
        local backdropOpacity = Motion.spring(0.24, Theme.motion.slow, 0.7)
        local screenSize = Vide.source(Vector2.new(1600, 980))
        local topInset = Vide.source(GuiService.TopbarInset.Max.Y)
        Vide.cleanup(GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
            topInset(GuiService.TopbarInset.Max.Y)
        end))
        local active = Vide.source(1)
        local selected = {}
        local initialOutfit = {}
        for index, tab in locker.tabs do
            local initial = tab.items[1]
            for _, entry in tab.items do
                if locker.equipped(entry) then
                    initial = entry
                    initialOutfit[entry.slot] = entry
                    break
                end
            end
            selected[index] = Vide.source(initial)
        end
        local function item()
            return selected[active()]()
        end
        initialOutfit[item().slot] = item()
        local outfit = Vide.source(initialOutfit)
        local function outfitEquipped()
            for _, entry in outfit() do
                if not locker.equipped(entry) then
                    return false
                end
            end
            return true
        end
        local function tryOn(entry)
            local current = outfit()
            if current[entry.slot] ~= entry then
                local nextOutfit = table.clone(current)
                nextOutfit[entry.slot] = entry
                outfit(nextOutfit)
            end
        end

        local layout = Vide.derive(function()
            local viewport = screenSize()
            local compact = viewport.X < 1050
            local gap = compact and space.md or space.xl
            local scale = workspace.CurrentCamera.ViewportSize.Y / math.max(viewport.Y, 1)
            local safeTop = math.max(space.xl, math.ceil(topInset() / math.max(scale, 0.01)) + space.sm)
            local width = if compact then viewport.X - 2 * space.md else math.min(viewport.X * 0.88, 1760)
            local margin = (viewport.X - width) * 0.5
            local availableHeight = viewport.Y - safeTop - 64 - gap - space.lg
            local height = if compact then availableHeight else math.min(availableHeight * 0.9, 840)
            local headerY = safeTop + (availableHeight - height) * 0.5
            local top = headerY + 64 + gap
            local railWidth = if compact then math.clamp(width * 0.27, 128, 190) else math.clamp(width * 0.14, 182, 232)
            local workWidth = width - railWidth - gap
            local galleryWidth = compact and workWidth or math.floor((workWidth - gap) * 0.4)
            local previewHeight = compact and math.floor((height - gap) * 0.51) or height
            local galleryHeight = compact and (height - previewHeight - gap) or height
            local inset = compact and space.sm or space.lg
            local gridWidth = galleryWidth - 2 * (inset + space.xs) - SCROLLBAR
            local gridHeight = galleryHeight - CATALOG_HEADER - inset - 2 * space.xs - space.md
            local columns = if gridWidth >= 224 + space.md then 2 else 1
            local cellWidth = (gridWidth - (columns - 1) * space.md) / columns
            local cell = math.max(1, math.floor(math.min(cellWidth, math.max(gridHeight / 2, 144), 268)))
            return {
                margin = margin,
                headerY = headerY,
                top = top,
                height = height,
                width = width,
                cell = cell,
                columns = columns,
                railWidth = railWidth,
                galleryX = railWidth + gap,
                galleryY = compact and previewHeight + gap or 0,
                galleryWidth = galleryWidth,
                galleryHeight = galleryHeight,
                previewX = compact and railWidth + gap or railWidth + galleryWidth + 2 * gap,
                previewWidth = compact and workWidth or workWidth - galleryWidth - gap,
                previewHeight = previewHeight,
                inset = inset,
                compact = compact,
            }
        end)

        local categories = {}
        local galleries = {}
        for index, tab in locker.tabs do
            table.insert(
                categories,
                Button({
                    name = "Category" .. index,
                    text = tab.name,
                    size = UDim2.new(1, 0, 0, 64),
                    siren = "rail",
                    align = Enum.TextXAlignment.Left,
                    horizontalInset = space.md,
                    layoutOrder = index,
                    variant = function()
                        return active() == index and "primary" or "secondary"
                    end,
                    activated = function()
                        UISounds.play("activate")
                        tryOn(selected[index]())
                        active(index)
                    end,
                })
            )

            local cards = {}
            for order, entry in tab.items do
                table.insert(
                    cards,
                    ItemCard({
                        name = entry.name,
                        fillCell = true,
                        equipped = function()
                            return locker.equipped(entry)
                        end,
                        layoutOrder = order,
                        state = function()
                            if selected[index]() == entry then
                                return "selected"
                            end
                            return locker.equipped(entry) and "owned" or "default"
                        end,
                        activated = function()
                            UISounds.play("activate")
                            tryOn(entry)
                            selected[index](entry)
                        end,
                        preview = locker.preview(function()
                            return entry
                        end, true),
                    })
                )
            end
            table.insert(
                galleries,
                create("ScrollingFrame")({
                    Name = "Gallery" .. index,
                    Position = function()
                        local l = layout()
                        return UDim2.fromOffset(l.inset, CATALOG_HEADER)
                    end,
                    Size = function()
                        local l = layout()
                        return UDim2.new(1, -2 * l.inset, 1, -(CATALOG_HEADER + l.inset))
                    end,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromOffset(0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    ScrollBarThickness = SCROLLBAR,
                    ScrollBarImageColor3 = color.text.secondary,
                    VerticalScrollBarInset = Enum.ScrollBarInset.Always,
                    Visible = function()
                        return active() == index
                    end,
                    padding(space.xs),
                    create("UIGridLayout")({
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        FillDirectionMaxCells = function()
                            return layout().columns
                        end,
                        CellPadding = UDim2.fromOffset(space.md, space.md),
                        CellSize = function()
                            local side = layout().cell
                            return UDim2.fromOffset(side, side)
                        end,
                    }),
                    cards,
                })
            )
        end

        local title = Text("display", { text = "Gear locker", size = UDim2.fromScale(1, 1) })
        title.Position = UDim2.fromOffset(space.xxl, 0)
        title.Size = UDim2.new(1, -166, 1, 0)
        Vide.effect(function()
            title.TextSize = if layout().compact then Theme.text.title.size else Theme.text.display.size
        end)
        local close = Button({
            name = "Close",
            text = "Close",
            size = UDim2.fromOffset(112, 52),
            siren = "action",
            horizontalInset = space.md,
            modal = true,
            activated = locker.close,
        })
        close.AnchorPoint = Vector2.new(1, 0.5)
        close.Position = UDim2.new(1, -space.sm, 0.5, 0)

        local selectedName = Text("heading", {
            text = function()
                return item().name
            end,
            size = UDim2.new(1, -158, 1, 0),
            wrap = true,
        })
        local equip = Button({
            name = "Equip",
            text = function()
                return outfitEquipped() and "Equipped" or "Equip outfit"
            end,
            variant = "primary",
            siren = "action",
            size = UDim2.fromOffset(144, 56),
            horizontalInset = space.md,
            disabled = outfitEquipped,
            activated = function()
                UISounds.play("activate")
                locker.equip(outfit())
            end,
        })
        equip.AnchorPoint = Vector2.new(1, 0.5)
        equip.Position = UDim2.fromScale(1, 0.5)

        return create("ScreenGui")({
            Name = "GearLockerGui",
            IgnoreGuiInset = true,
            DisplayOrder = 20,
            create("Frame")({
                Name = "Backdrop",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = color.surface.dialog,
                BackgroundTransparency = backdropOpacity,
                BorderSizePixel = 0,
                create("ImageLabel")({
                    Name = "Halftone",
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Image = Theme.textures.halftone,
                    ScaleType = Enum.ScaleType.Crop,
                    ImageTransparency = 0.68,
                    create("UIGradient")({
                        Rotation = 10,
                        Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, color.accent.primary),
                            ColorSequenceKeypoint.new(0.33, color.accent.primary),
                            ColorSequenceKeypoint.new(0.66, color.accent.secondary),
                            ColorSequenceKeypoint.new(1, color.accent.secondary),
                        }),
                        Transparency = NumberSequence.new({
                            NumberSequenceKeypoint.new(0, 0.05),
                            NumberSequenceKeypoint.new(0.5, 0.64),
                            NumberSequenceKeypoint.new(1, 0.05),
                        }),
                    }),
                }),
            }),
            Responsive.container({
                Responsive.measure(screenSize),
                create("Frame")({
                    Name = "Header",
                    BackgroundColor3 = color.text.primary,
                    BackgroundTransparency = 0.1,
                    BorderSizePixel = 0,
                    Position = function()
                        return UDim2.fromOffset(layout().margin, layout().headerY + entrance() * 0.7)
                    end,
                    Size = function()
                        return UDim2.fromOffset(layout().width, 64)
                    end,
                    create("UIGradient")({
                        Color = ColorSequence.new(
                            color.surface.dialog,
                            color.surface.panel:Lerp(color.accent.secondary, 0.16)
                        ),
                    }),
                    create("Frame")({
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, space.sm, 0.5, 0),
                        Size = UDim2.fromOffset(6, 40),
                        BorderSizePixel = 0,
                        BackgroundColor3 = color.accent.primary,
                    }),
                    create("Frame")({
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, space.md + space.sm, 0.5, 0),
                        Size = UDim2.fromOffset(3, 28),
                        BorderSizePixel = 0,
                        BackgroundColor3 = color.accent.secondary,
                    }),
                    title,
                    close,
                }),
                create("Frame")({
                    Name = "WorkArea",
                    BackgroundTransparency = 1,
                    Position = function()
                        local l = layout()
                        return UDim2.fromOffset(l.margin, l.top + entrance())
                    end,
                    Size = function()
                        local l = layout()
                        return UDim2.fromOffset(l.width, l.height)
                    end,
                    create("Frame")({
                        Name = "Categories",
                        Size = function()
                            return UDim2.new(0, layout().railWidth, 1, 0)
                        end,
                        BackgroundColor3 = color.surface.dialog,
                        BackgroundTransparency = 0.14,
                        BorderSizePixel = 0,
                        panelStroke(),
                        padding(space.sm),
                        create("UIListLayout")({
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, space.md),
                        }),
                        categories,
                    }),
                    create("Frame")({
                        Name = "Catalog",
                        Position = function()
                            local l = layout()
                            return UDim2.fromOffset(l.galleryX, l.galleryY)
                        end,
                        Size = function()
                            local l = layout()
                            return UDim2.fromOffset(l.galleryWidth, l.galleryHeight)
                        end,
                        BorderSizePixel = 0,
                        BackgroundColor3 = color.surface.dialog,
                        BackgroundTransparency = 0.12,
                        panelStroke(),
                        Textures.backdrop({ halftone = 0.09, speedlines = 0.04 }),
                        create("Frame")({
                            BackgroundTransparency = 1,
                            Size = UDim2.new(1, 0, 0, CATALOG_HEADER),
                            padding(space.md),
                            Text("heading", {
                                name = "CategoryTitle",
                                text = function()
                                    return locker.tabs[active()].name
                                end,
                                size = UDim2.fromScale(1, 1),
                            }),
                        }),
                        galleries,
                    }),
                    create("Frame")({
                        Name = "PreviewPanel",
                        Position = function()
                            return UDim2.fromOffset(layout().previewX, 0)
                        end,
                        Size = function()
                            local l = layout()
                            return UDim2.fromOffset(l.previewWidth, l.previewHeight)
                        end,
                        BorderSizePixel = 0,
                        BackgroundColor3 = color.surface.panel,
                        panelStroke(),
                        create("Frame")({
                            Name = "AvatarStage",
                            Size = UDim2.new(1, 0, 1, -84),
                            BorderSizePixel = 0,
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            create("UIGradient")({
                                Color = ColorSequence.new(color.surface.raised, color.surface.dialog),
                                Rotation = 90,
                            }),
                            create("ImageLabel")({
                                Name = "BlueLight",
                                Size = UDim2.fromScale(1, 1),
                                BackgroundTransparency = 1,
                                Image = Theme.textures.light,
                                ImageColor3 = color.accent.secondary,
                                ImageTransparency = 0.77,
                                ScaleType = Enum.ScaleType.Fit,
                            }),
                            create("ImageLabel")({
                                Name = "SpeedAccent",
                                AnchorPoint = Vector2.new(1, 1),
                                Position = UDim2.fromScale(1, 1),
                                Size = UDim2.fromScale(0.64, 0.92),
                                BackgroundTransparency = 1,
                                Image = Theme.textures.slash,
                                ImageColor3 = color.accent.secondary,
                                ImageTransparency = 0.92,
                                ScaleType = Enum.ScaleType.Fit,
                            }),
                            Textures.backdrop({ halftone = 0.27, speedlines = 0.13 }),
                            locker.preview(item, false, outfit),
                            Vide.show(function()
                                return locker.status() ~= nil
                            end, function()
                                local notice = Text("label", {
                                    name = "EquipNotice",
                                    text = function()
                                        local status = locker.status()
                                        return status and status.text or ""
                                    end,
                                    color = function()
                                        local status = locker.status()
                                        return if status and status.success
                                            then color.feedback.success
                                            else color.feedback.warning
                                    end,
                                    align = Enum.TextXAlignment.Center,
                                    wrap = true,
                                    size = UDim2.new(1, -24, 0, 42),
                                })
                                notice.Position = UDim2.new(0, 12, 1, -54)
                                notice.BackgroundColor3 = color.surface.dialog
                                notice.BackgroundTransparency = 0.08
                                notice.ZIndex = 3
                                Vide.cleanup(notice)
                                return notice
                            end),
                        }),
                        create("Frame")({
                            Name = "SirenEdge",
                            Size = UDim2.new(1, 0, 0, 3),
                            BackgroundColor3 = color.text.primary,
                            BorderSizePixel = 0,
                            ZIndex = 4,
                            create("UIGradient")({
                                Color = ColorSequence.new(color.accent.primary, color.accent.secondary),
                                Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 0),
                                    NumberSequenceKeypoint.new(0.5, 0.9),
                                    NumberSequenceKeypoint.new(1, 0),
                                }),
                            }),
                        }),
                        create("Frame")({
                            Name = "Actions",
                            AnchorPoint = Vector2.new(0, 1),
                            Position = UDim2.fromScale(0, 1),
                            Size = UDim2.new(1, 0, 0, 84),
                            BorderSizePixel = 0,
                            BackgroundColor3 = color.surface.dialog,
                            padding(space.md),
                            selectedName,
                            equip,
                        }),
                    }),
                }),
            }, "Layout", 0.57),
        })
    end, parent)
end
