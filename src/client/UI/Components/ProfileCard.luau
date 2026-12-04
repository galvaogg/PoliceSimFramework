--!strict
-- ProfileCard: always-on HUD card with the player's avatar, name, rank and rank progress.
-- props: name, avatar (image string | () -> string), rank (string | () -> string),
--        xpText (string | () -> string), progress (0..1 | () -> number), layoutOrder

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local Chip = require(script.Parent.Chip)
local Progress = require(script.Parent.Progress)
local Text = require(script.Parent.Text)
local Textures = require(script.Parent.Textures)
local create = Vide.create

export type Props = {
    name: any,
    avatar: any,
    rank: any,
    onDuty: () -> boolean,
    xpText: any,
    progress: any,
    layoutOrder: number?,
}

local color = Theme.color
local space = Theme.space

local WIDTH = 440
local HEIGHT = 112
local EDGE = 6
local AVATAR = 88

return function(props: Props)
    local columnX = EDGE + space.md + AVATAR + space.lg
    return create("Frame")({
        Name = "ProfileCard",
        LayoutOrder = props.layoutOrder or 0,
        Size = UDim2.fromOffset(WIDTH, HEIGHT),
        BackgroundColor3 = color.surface.dialog,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Textures.backdrop({ halftone = 0.14, halftoneHeight = UDim.new(0, 64), speedlines = 0.06 }),
        create("UIStroke")({
            Thickness = 1,
            Color = color.border.muted,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
        create("Frame")({
            Name = "Edge",
            Size = UDim2.new(0, EDGE, 1, 0),
            BackgroundColor3 = color.accent.primary,
            BorderSizePixel = 0,
            ZIndex = 2,
        }),
        create("Frame")({
            Name = "Avatar",
            Position = UDim2.fromOffset(EDGE + space.md, (HEIGHT - AVATAR) / 2),
            Size = UDim2.fromOffset(AVATAR, AVATAR),
            BackgroundColor3 = color.surface.raised,
            BorderSizePixel = 0,
            ZIndex = 2,
            create("ImageLabel")({
                Name = "Headshot",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Image = props.avatar,
                ScaleType = Enum.ScaleType.Crop,
            }),
            create("UIStroke")({
                Thickness = Theme.stroke,
                Color = color.border.default,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            }),
        }),
        create("Frame")({
            Name = "Info",
            Position = UDim2.fromOffset(columnX, 0),
            Size = UDim2.new(1, -(columnX + space.lg), 1, 0),
            BackgroundTransparency = 1,
            ZIndex = 2,
            create("UIListLayout")({
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, space.sm),
            }),
            create("TextLabel")({
                Name = "Name",
                LayoutOrder = 1,
                Size = UDim2.new(1, -98, 0, 34),
                BackgroundTransparency = 1,
                Text = props.name,
                FontFace = Theme.text.heading.font,
                TextSize = Theme.text.heading.size,
                TextColor3 = color.text.primary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }),
            create("Frame")({
                Name = "RankRow",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                Chip({
                    text = function()
                        return string.upper(Vide.read(props.rank))
                    end,
                    tone = "alert",
                    name = "Rank",
                }),
                create("Frame")({
                    Name = "Xp",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.fromScale(1, 0.5),
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    Text("caption", { text = props.xpText, color = color.text.secondary, name = "XpText" }),
                }),
            }),
            Progress({ value = props.progress, height = 6, layoutOrder = 3 }),
        }),
        Vide.apply(Chip({
            text = function()
                return if props.onDuty() then "ON DUTY" else "OFF DUTY"
            end,
            tone = function()
                return if props.onDuty() then "success" else "neutral"
            end,
            name = "DutyStatus",
        }))({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -space.lg, 0, space.md),
            ZIndex = 3,
        }),
    })
end
