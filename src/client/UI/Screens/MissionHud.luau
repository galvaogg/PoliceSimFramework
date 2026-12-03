--!strict
-- Mission HUD (design preview with placeholder data). Mount with MissionHud(playerGui).
-- Anchored to screen edges: objective card, direction arrow, duty status, interaction hint.
-- Cash and profile live in Screens/PlayerHud, which is always on screen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local mountScreen = require(script.Parent.Parent.MountScreen)
local Theme = require(script.Parent.Parent.Theme)
local Chip = require(script.Parent.Parent.Components.Chip)
local ObjectiveCard = require(script.Parent.Parent.Components.ObjectiveCard)
local Text = require(script.Parent.Parent.Components.Text)
local create = Vide.create

local color = Theme.color
local space = Theme.space

return function(parent: Instance)
    return mountScreen(function()
        return create("ScreenGui")({
            Name = "MissionHudGui",
            IgnoreGuiInset = true,
            DisplayOrder = 5,
            create("Frame")({
                Name = "Objective",
                -- Below the always-on profile card (Screens/PlayerHud).
                Position = UDim2.fromOffset(48, 176),
                Size = UDim2.fromOffset(400, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                ObjectiveCard({
                    title = "Respond to 5th Street",
                    subtitle = "Talk to the witness in front of the bank.",
                    distance = "320 m",
                    progress = 0.4,
                }),
            }),
            create("Frame")({
                Name = "DirectionArrow",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0, 48),
                Size = UDim2.fromOffset(0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    Padding = UDim.new(0, space.sm),
                }),
                create("TextLabel")({
                    Name = "Arrow",
                    LayoutOrder = 1,
                    Size = UDim2.fromOffset(56, 48),
                    BackgroundTransparency = 1,
                    Text = "▲",
                    Font = Enum.Font.SourceSansBold,
                    TextSize = 48,
                    TextColor3 = color.accent.primary,
                }),
                Text("heading", { text = "320 m", layoutOrder = 2 }),
            }),
            create("Frame")({
                Name = "Status",
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 48, 1, -48),
                Size = UDim2.fromOffset(0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, space.md),
                }),
                Chip({ text = "On duty", tone = "success", layoutOrder = 1 }),
                Text("body", { text = "Available for the next call", color = color.text.secondary, layoutOrder = 2 }),
            }),
            create("Frame")({
                Name = "Hint",
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -160),
                Size = UDim2.fromOffset(0, 0),
                AutomaticSize = Enum.AutomaticSize.XY,
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, space.md),
                }),
                Chip({ text = "E", layoutOrder = 1 }),
                Text("body", { text = "Talk to the witness", layoutOrder = 2 }),
            }),
        })
    end, parent)
end
