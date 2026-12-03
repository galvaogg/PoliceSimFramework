--!strict
-- Texture backdrop used by dialogue bars and panels: halftone (red left, blue right),
-- weak speed lines, and a red/blue glow on the edge stripe. Layers are skipped while
-- Theme.textures has no asset ID, so the UI works before the textures are uploaded.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Parent.Theme)
local create = Vide.create

local Textures = {}

local function image(name: string, id: string, tint: Color3, opacity: number, props: { [string]: any })
    props.Name = name
    props.BackgroundTransparency = 1
    props.Image = id
    props.ImageColor3 = tint
    props.ImageTransparency = 1 - opacity
    props.ScaleType = Enum.ScaleType.Crop
    props.Active = false
    return create("ImageLabel")(props)
end

export type BackdropOptions = {
    halftone: number?, -- opacity, 0 disables
    halftoneHeight: UDim?, -- vertical size of the halftone band, default full height
    speedlines: number?, -- opacity, 0 disables
    glow: boolean?, -- red/blue glow on the left edge stripe
}

function Textures.backdrop(options: BackdropOptions?)
    local opts = options or {}
    local ids = Theme.textures
    local layers = {}

    local speedOpacity = opts.speedlines or 0.10
    if ids.speedlines ~= "" and speedOpacity > 0 then
        table.insert(
            layers,
            image("Speedlines", ids.speedlines, Theme.color.text.primary, speedOpacity, {
                Size = UDim2.fromScale(1, 1),
            })
        )
    end

    local halftoneOpacity = opts.halftone or 0.24
    if ids.halftone ~= "" and halftoneOpacity > 0 then
        local height = opts.halftoneHeight or UDim.new(1, 0)
        table.insert(
            layers,
            image("HalftoneRed", ids.halftone, Theme.color.accent.primary, halftoneOpacity, {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(0.5, 0, height.Scale, height.Offset),
            })
        )
        table.insert(
            layers,
            image("HalftoneBlue", ids.halftone, Theme.color.accent.secondary, halftoneOpacity, {
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.fromScale(1, 1),
                Size = UDim2.new(0.5, 0, height.Scale, height.Offset),
            })
        )
    end

    if opts.glow and ids.light ~= "" then
        table.insert(
            layers,
            image("GlowRed", ids.light, Theme.color.accent.primary, 0.9, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.25),
                Size = UDim2.fromOffset(160, 160),
            })
        )
        table.insert(
            layers,
            image("GlowBlue", ids.light, Theme.color.accent.secondary, 0.9, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0, 0.75),
                Size = UDim2.fromOffset(160, 160),
            })
        )
    end

    return create("Frame")({
        Name = "Textures",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ClipsDescendants = true,
        ZIndex = 0,
        layers,
    })
end

return Textures
