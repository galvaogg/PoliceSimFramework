--!strict
-- Design tokens for the Siren UI direction. Values mirror the Figma file
-- "PoliceSimFramework UI" (Color, Spacing and text styles). Change values here only.

local FONT_FAMILY = "rbxasset://fonts/families/Oswald.json"

local function font(weight: Enum.FontWeight): Font
    return Font.new(FONT_FAMILY, weight, Enum.FontStyle.Normal)
end

local fonts = {
    regular = font(Enum.FontWeight.Regular),
    medium = font(Enum.FontWeight.Medium),
    bold = font(Enum.FontWeight.Bold),
}

local Theme = {}

Theme.color = {
    surface = {
        dialog = Color3.fromHex("0A0A0A"),
        panel = Color3.fromHex("141414"),
        raised = Color3.fromHex("1F1F1F"),
    },
    accent = {
        primary = Color3.fromHex("FF1E2D"),
        secondary = Color3.fromHex("0A47FF"),
    },
    text = {
        primary = Color3.fromHex("FFFFFF"),
        secondary = Color3.fromHex("B3B3B3"),
        muted = Color3.fromHex("7A7A7A"),
    },
    border = {
        default = Color3.fromHex("FFFFFF"),
        muted = Color3.fromHex("3A3A3A"),
    },
    button = {
        primary = Color3.fromHex("FF1E2D"),
        primaryHover = Color3.fromHex("FF4D59"),
        secondary = Color3.fromHex("0A0A0A"),
        secondaryHover = Color3.fromHex("1F1F1F"),
        disabled = Color3.fromHex("2A2A2A"),
    },
    feedback = {
        success = Color3.fromHex("00E676"),
        warning = Color3.fromHex("FFC400"),
    },
}

-- Every spacing value is an integer number of pixels.
Theme.space = { xs = 4, sm = 8, md = 12, lg = 16, xl = 24, xxl = 32, huge = 48 }

Theme.stroke = 2

Theme.fonts = fonts

export type TextStyle = { font: Font, size: number }

-- Responsive scales these sizes from a 1080p reference.
Theme.text = {
    display = { font = fonts.bold, size = 56 },
    hudValue = { font = fonts.bold, size = 44 },
    title = { font = fonts.bold, size = 38 },
    heading = { font = fonts.bold, size = 30 },
    button = { font = fonts.bold, size = 24 },
    body = { font = fonts.regular, size = 24 },
    label = { font = fonts.medium, size = 20 },
    caption = { font = fonts.regular, size = 18 },
    dialogueSpeaker = { font = fonts.bold, size = 38 },
    dialogueBody = { font = fonts.regular, size = 34 },
    dialogueChoice = { font = fonts.bold, size = 30 },
    dialogueCancel = { font = fonts.bold, size = 28 },
} :: { [string]: TextStyle }

-- Spring periods in seconds (critically damped, no overshoot). Smaller is snappier.
Theme.motion = { fast = 0.12, base = 0.22, slow = 0.38 }

-- Texture asset IDs (white PNGs from the kek pack, tinted with ImageColor3).
-- These are the Image assets created by the Decal uploads (not the Decal IDs themselves).
-- Leave a value empty to skip that texture layer.
-- Sources: assets/kek_square_halftone_1.png, kek_speedlines_1.png, kek_light_1.png, kek_slash_1.png
Theme.textures = {
    halftone = "rbxassetid://72473914833198",
    speedlines = "rbxassetid://83860541193756",
    light = "rbxassetid://76809292300186",
    slash = "rbxassetid://120970796168889",
}

return Theme
