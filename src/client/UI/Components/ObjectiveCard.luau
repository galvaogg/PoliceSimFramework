--!strict
-- ObjectiveCard: mission objective for the HUD.
-- props: title, subtitle, distance (string), progress (0..1), tag (chip text, default "Objective")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local Chip = require(script.Parent.Chip)
local Progress = require(script.Parent.Progress)
local Responsive = require(script.Parent.Parent.Responsive)
local Text = require(script.Parent.Text)
local create = Vide.create

export type Props = {
    title: any,
    subtitle: any,
    distance: any?,
    progress: any?,
    tag: any?,
    layoutOrder: number?,
    width: number?,
}

local color = Theme.color
local space = Theme.space

return function(props: Props)
    -- Height follows the measured content: the scale-sized edge would inflate AutomaticSize.
    local contentHeight = Vide.source(0)
    return create("Frame")({
        Name = "ObjectiveCard",
        LayoutOrder = props.layoutOrder or 0,
        Size = function()
            return UDim2.fromOffset(props.width or 400, contentHeight())
        end,
        BackgroundColor3 = color.surface.panel,
        BorderSizePixel = 0,
        create("UIStroke")({
            Thickness = 1,
            Color = color.border.muted,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
        create("Frame")({
            Name = "Edge",
            Size = UDim2.new(0, 8, 1, 0),
            BackgroundColor3 = color.accent.primary,
            BorderSizePixel = 0,
        }),
        create("Frame")({
            Name = "Content",
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -8, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Responsive.measure(function(size: Vector2)
                contentHeight(size.Y)
            end),
            create("UIPadding")({
                PaddingTop = UDim.new(0, space.lg),
                PaddingBottom = UDim.new(0, space.lg),
                PaddingLeft = UDim.new(0, space.xl - 4),
                PaddingRight = UDim.new(0, space.xl - 4),
            }),
            create("UIListLayout")({ SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10) }),
            create("Frame")({
                Name = "Top",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Chip({ text = props.tag or "Objective", tone = "alert" }),
                create("TextLabel")({
                    Name = "Distance",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.fromScale(1, 0.5),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    Text = props.distance or "",
                    FontFace = Theme.text.label.font,
                    TextSize = Theme.text.label.size,
                    TextColor3 = color.text.secondary,
                }),
            }),
            Text("heading", { text = props.title, name = "Title", layoutOrder = 2, wrap = true }),
            Text("body", {
                text = props.subtitle,
                name = "Subtitle",
                layoutOrder = 3,
                wrap = true,
                color = color.text.secondary,
            }),
            Progress({ value = props.progress or 0, height = 6, layoutOrder = 4 }),
        }),
    })
end
