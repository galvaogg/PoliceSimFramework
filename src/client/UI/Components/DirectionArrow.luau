local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local Text = require(script.Parent.Text)
local create = Vide.create

return function(distance, rotation, title)
    return create("Frame")({
        Name = "DirectionArrow",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 48),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        create("UIListLayout")({
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, Theme.space.xs),
        }),
        create("Frame")({
            Name = "ArrowSlot",
            LayoutOrder = 1,
            Size = UDim2.fromOffset(56, 48),
            BackgroundTransparency = 1,
            -- The list layout controls the slot, leaving the glyph free to rotate.
            create("TextLabel")({
                Name = "Arrow",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Rotation = rotation,
                Text = "▲",
                Font = Enum.Font.SourceSansBold,
                TextSize = 48,
                TextColor3 = Theme.color.accent.primary,
                TextStrokeTransparency = 0.2,
            }),
        }),
        Text("heading", {
            text = distance,
            layoutOrder = 2,
            align = Enum.TextXAlignment.Center,
        }),
        if title
            then Text("label", {
                text = title,
                layoutOrder = 3,
                align = Enum.TextXAlignment.Center,
            })
            else nil,
    })
end
