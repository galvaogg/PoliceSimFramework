--!strict
-- Panel(props, body): framed container with a title header and a textured backdrop.
-- props: title, width (number, default fills parent), headerRight (Instance?), layoutOrder, name
-- body: array of instances placed in the padded body area.
-- The inner layout supplies the panel height.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local Responsive = require(script.Parent.Parent.Responsive)
local Text = require(script.Parent.Text)
local Textures = require(script.Parent.Textures)
local create = Vide.create

export type Props = {
    title: any,
    width: number?,
    headerRight: Instance?,
    layoutOrder: number?,
    name: string?,
}

local color = Theme.color
local space = Theme.space

return function(props: Props, body: { any }?)
    -- Height follows the measured layout: scale-sized textures would inflate AutomaticSize.
    local layoutHeight = Vide.source(0)
    local bodyProps = {
        Name = "Body",
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        create("UIPadding")({
            PaddingTop = UDim.new(0, space.xl),
            PaddingBottom = UDim.new(0, space.xl),
            PaddingLeft = UDim.new(0, space.xl),
            PaddingRight = UDim.new(0, space.xl),
        }),
        create("UIListLayout")({
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, space.md),
        }),
    }
    for _, child in body or {} do
        table.insert(bodyProps, child)
    end

    local headerChildren = {
        Name = "Header",
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = color.surface.dialog,
        BorderSizePixel = 0,
        create("Frame")({
            Name = "Row",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            create("UIPadding")({
                PaddingTop = UDim.new(0, 14),
                PaddingBottom = UDim.new(0, 14),
                PaddingLeft = UDim.new(0, space.xl),
                PaddingRight = UDim.new(0, space.xl),
            }),
            create("UIListLayout")({
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, space.md),
            }),
            create("Frame")({
                Name = "Edge",
                LayoutOrder = 1,
                Size = UDim2.fromOffset(6, 28),
                BackgroundColor3 = color.accent.primary,
                BorderSizePixel = 0,
            }),
            Text("title", { text = props.title, name = "Title", layoutOrder = 2 }),
        }),
    }
    if props.headerRight then
        table.insert(
            headerChildren,
            create("Frame")({
                Name = "Right",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -space.xl, 0.5, 0),
                Size = UDim2.fromOffset(0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                props.headerRight,
            })
        )
    end

    return create("Frame")({
        Name = props.name or "Panel",
        LayoutOrder = props.layoutOrder or 0,
        Size = function()
            return UDim2.new(props.width and 0 or 1, props.width or 0, 0, layoutHeight())
        end,
        BackgroundColor3 = color.surface.panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Textures.backdrop({ halftone = 0.3, halftoneHeight = UDim.new(0, 110), speedlines = 0.10 }),
        create("UIStroke")({
            Thickness = Theme.stroke,
            Color = color.border.default,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
        create("Frame")({
            Name = "Layout",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 1,
            Responsive.measure(function(size: Vector2)
                layoutHeight(size.Y)
            end),
            create("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder }),
            create("Frame")(headerChildren),
            create("Frame")(bodyProps),
        }),
    })
end
