--!strict
-- Gear shop screen (design preview with placeholder data). Mount with Shop(playerGui).
-- Layout from Figma "02 Gear shop" at 1920 x 1080, fitted to the viewport by AutoScale.
-- The preview box is a placeholder; a ViewportFrame belongs in `Preview` when the shop is wired.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local mountScreen = require(script.Parent.Parent.MountScreen)
local Theme = require(script.Parent.Parent.Theme)
local AutoScale = require(script.Parent.Parent.AutoScale)
local Button = require(script.Parent.Parent.Components.Button)
local Chip = require(script.Parent.Parent.Components.Chip)
local ItemCard = require(script.Parent.Parent.Components.ItemCard)
local Panel = require(script.Parent.Parent.Components.Panel)
local Progress = require(script.Parent.Parent.Components.Progress)
local Text = require(script.Parent.Parent.Components.Text)
local Textures = require(script.Parent.Parent.Components.Textures)
local create = Vide.create

local color = Theme.color
local space = Theme.space

local ITEMS = {
    { name = "Ballistic vest", price = "$450", owned = false, desc = "Level III vest worn under the uniform. Reduces damage taken on duty.", protection = 0.8, mobility = 0.6 },
    { name = "Patrol uniform", price = "$0", owned = true, desc = "Standard department uniform. Already part of your gear.", protection = 0.2, mobility = 1 },
    { name = "Duty belt", price = "$300", owned = false, desc = "Keeps your radio, handcuffs and flashlight within reach.", protection = 0.1, mobility = 0.9 },
    { name = "Radio", price = "$180", owned = false, desc = "Receives dispatch calls anywhere in the city.", protection = 0, mobility = 1 },
    { name = "Flashlight", price = "$90", owned = false, desc = "Lights up dark scenes and doubles as backup during stops.", protection = 0.1, mobility = 1 },
    { name = "Handcuffs", price = "$120", owned = false, desc = "Restrains a suspect safely.", protection = 0, mobility = 1 },
    { name = "Patrol cap", price = "$60", owned = false, desc = "Cap with the department badge.", protection = 0, mobility = 1 },
    { name = "Body camera", price = "$520", owned = false, desc = "Records the incident and raises your rating at the end.", protection = 0, mobility = 0.9 },
}

local function statRow(order: number, label: string, value: () -> number)
    return create("Frame")({
        Name = "Stat",
        LayoutOrder = order,
        Size = UDim2.new(1, 0, 0, 24),
        BackgroundTransparency = 1,
        create("UIListLayout")({
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, space.lg),
        }),
        Text("label", { text = label, color = color.text.muted, size = UDim2.fromOffset(120, 24) }),
        Progress({ value = value, size = UDim2.fromOffset(400, 8) }),
    })
end

return function(parent: Instance)
    return mountScreen(function()
        local selected = Vide.source(1)
        local function item()
            return ITEMS[selected()]
        end

        local cards = {}
        for index, entry in ITEMS do
            table.insert(
                cards,
                ItemCard({
                    name = entry.name,
                    price = entry.price,
                    layoutOrder = index,
                    state = function()
                        if selected() == index then
                            return "selected"
                        end
                        return entry.owned and "owned" or "default"
                    end,
                    activated = function()
                        selected(index)
                    end,
                    preview = Text("caption", {
                        text = "3D preview",
                        color = color.text.muted,
                        align = Enum.TextXAlignment.Center,
                        size = UDim2.fromScale(1, 1),
                    }),
                })
            )
        end

        local shopBody = {
            create("Frame")({
                Name = "Tabs",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 52),
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, space.md),
                }),
                Button({ text = "Uniforms", variant = "primary" }),
                Button({ text = "Equipment" }),
                Button({ text = "Accessories" }),
            }),
            create("Frame")({
                Name = "Grid",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    Wraps = true,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, space.lg),
                }),
                cards,
            }),
        }

        local detailBody = {
            create("Frame")({
                Name = "ViewportPlaceholder",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 340),
                BackgroundColor3 = color.surface.raised,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                create("UIStroke")({ Thickness = 1, Color = color.border.muted, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
                Textures.backdrop({ halftone = 0.35, halftoneHeight = UDim.new(0, 110), speedlines = 0.12 }),
                Text("caption", {
                    text = "ViewportFrame: 3D preview of the selected item",
                    color = color.text.muted,
                    align = Enum.TextXAlignment.Center,
                    size = UDim2.fromScale(1, 1),
                }),
            }),
            create("Frame")({
                Name = "Tags",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                create("UIListLayout")({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, space.sm) }),
                Chip({ text = "Equipment", tone = "neutral" }),
                Chip({ text = "Required on duty", tone = "alert" }),
            }),
            Text("body", {
                text = function()
                    return item().desc
                end,
                color = color.text.secondary,
                wrap = true,
                layoutOrder = 3,
            }),
            statRow(4, "Protection", function()
                return item().protection
            end),
            statRow(5, "Mobility", function()
                return item().mobility
            end),
            create("Frame")({
                Name = "Actions",
                LayoutOrder = 6,
                Size = UDim2.new(1, 0, 0, 52),
                BackgroundTransparency = 1,
                create("UIListLayout")({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, space.md) }),
                Button({
                    text = function()
                        return item().owned and "Owned" or `Buy · {item().price}`
                    end,
                    variant = "primary",
                    disabled = function()
                        return item().owned
                    end,
                }),
                Button({ text = "Close" }),
            }),
        }

        return create("ScreenGui")({
            Name = "GearShopGui",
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
                    Size = UDim2.fromOffset(1920, 1080),
                    BackgroundTransparency = 1,
                    AutoScale(1920, 1080),
                    create("Frame")({
                        Name = "ShopPanel",
                        Position = UDim2.fromOffset(176, 80),
                        Size = UDim2.fromOffset(896, 0),
                        BackgroundTransparency = 1,
                        Panel({
                            title = "Gear shop",
                            width = 896,
                            headerRight = Chip({ text = "Cash $2,400" }),
                        }, shopBody),
                    }),
                    create("Frame")({
                        Name = "DetailPanel",
                        Position = UDim2.fromOffset(1104, 80),
                        Size = UDim2.fromOffset(640, 0),
                        BackgroundTransparency = 1,
                        Panel({
                            title = function()
                                return item().name
                            end,
                            width = 640,
                        }, detailBody),
                    }),
                }),
            }),
        })
    end, parent)
end
