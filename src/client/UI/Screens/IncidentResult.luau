--!strict
-- Incident resolved screen (design preview with placeholder data).
-- Mount with IncidentResult(playerGui). Layout from Figma "04 Incident resolved".

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local mountScreen = require(script.Parent.Parent.MountScreen)
local Theme = require(script.Parent.Parent.Theme)
local AutoScale = require(script.Parent.Parent.AutoScale)
local Button = require(script.Parent.Parent.Components.Button)
local Chip = require(script.Parent.Parent.Components.Chip)
local Panel = require(script.Parent.Parent.Components.Panel)
local Text = require(script.Parent.Parent.Components.Text)
local create = Vide.create

local color = Theme.color
local space = Theme.space

local function stat(order: number, label: string, value: string, valueColor: Color3)
    return create("Frame")({
        Name = "Stat",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundTransparency = 1,
        Text("body", { text = label, color = color.text.secondary, size = UDim2.fromScale(0.5, 1) }),
        create("TextLabel")({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromScale(0.5, 1),
            BackgroundTransparency = 1,
            Text = value,
            FontFace = Theme.text.heading.font,
            TextSize = Theme.text.heading.size,
            TextColor3 = valueColor,
            TextXAlignment = Enum.TextXAlignment.Right,
        }),
        create("Frame")({
            Name = "Divider",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = color.border.muted,
            BorderSizePixel = 0,
        }),
    })
end

return function(parent: Instance)
    return mountScreen(function()
        return create("ScreenGui")({
            Name = "IncidentResultGui",
            IgnoreGuiInset = true,
            DisplayOrder = 20,
            create("Frame")({
                Name = "Dim",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = color.surface.dialog,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                create("Frame")({
                    Name = "Stage",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(640, 560),
                    BackgroundTransparency = 1,
                    AutoScale(1280, 900),
                    Panel({
                        title = "Incident resolved",
                        width = 640,
                        headerRight = Chip({ text = "Resolved", tone = "success" }),
                    }, {
                        stat(1, "Incident", "Bank disturbance", color.text.primary),
                        stat(2, "Response time", "02:14", color.text.primary),
                        stat(3, "Reward", "$350", color.feedback.warning),
                        stat(4, "Rating", "Excellent", color.feedback.success),
                        create("Frame")({
                            Name = "Actions",
                            LayoutOrder = 5,
                            Size = UDim2.new(1, 0, 0, 52),
                            BackgroundTransparency = 1,
                            create("UIListLayout")({
                                FillDirection = Enum.FillDirection.Horizontal,
                                Padding = UDim.new(0, space.md),
                            }),
                            Button({ text = "Next call", variant = "primary" }),
                            Button({ text = "End shift" }),
                        }),
                    }),
                }),
            }),
        })
    end, parent)
end
