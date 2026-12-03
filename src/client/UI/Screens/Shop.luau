--!strict
-- Gear shop screen, shared by the design preview and the station locker.
-- Layout from Figma "02 Gear shop" at 1920 x 1080, fitted to the viewport by AutoScale.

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
local UISounds = require(script.Parent.Parent.UISounds)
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

type Item = {
    name: string,
    id: string?,
    slot: string?,
    price: string?,
    owned: boolean?,
    desc: string?,
    protection: number?,
    mobility: number?,
}

type Locker = {
    tabs: { { name: string, items: { Item } } },
    preview: (() -> Item) -> Instance,
    equipped: (Item) -> boolean,
    equip: (Item) -> (),
    status: () -> string,
    close: () -> (),
}

return function(parent: Instance, locker: Locker?)
    return mountScreen(function()
        local tabs: { { name: string, items: { Item } } } = if locker then locker.tabs else {
            { name = "Uniforms", items = ITEMS },
            { name = "Equipment", items = {} },
            { name = "Accessories", items = {} },
        }
        local activeTab = Vide.source(1)
        local item = Vide.source(tabs[1].items[1])
        local function equipped(entry: Item): boolean
            return if locker then locker.equipped(entry) else entry.owned == true
        end

        local cards = {}
        local tabButtons = {}
        for tabIndex, tab in tabs do
            table.insert(tabButtons, Button({
                text = tab.name,
                layoutOrder = tabIndex,
                variant = function()
                    return activeTab() == tabIndex and "primary" or "secondary"
                end,
                activated = if locker then function()
                    UISounds.play("activate")
                    activeTab(tabIndex)
                    item(tab.items[1])
                end else nil,
            }))
            for index, entry in tab.items do
                table.insert(cards, ItemCard({
                    name = entry.name,
                    price = if locker then function()
                        return if equipped(entry) then "Equipped" else ""
                    end else entry.price,
                    ownedLabel = if locker then "Equipped" else nil,
                    visible = function()
                        return activeTab() == tabIndex
                    end,
                    layoutOrder = index,
                    state = function()
                        if item() == entry then
                            return "selected"
                        end
                        return equipped(entry) and "owned" or "default"
                    end,
                    activated = function()
                        UISounds.play("activate")
                        item(entry)
                    end,
                    preview = if locker then locker.preview(function()
                        return entry
                    end) else Text("caption", {
                        text = "3D preview",
                        color = color.text.muted,
                        align = Enum.TextXAlignment.Center,
                        size = UDim2.fromScale(1, 1),
                    }),
                }))
            end
        end

        local shopBody = {
            create("Frame")({
                Name = "Tabs",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 52),
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, space.md),
                }),
                tabButtons,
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
                Name = "Preview",
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 340),
                BackgroundColor3 = color.surface.raised,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                create("UIStroke")({ Thickness = 1, Color = color.border.muted, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
                Textures.backdrop({ halftone = 0.35, halftoneHeight = UDim.new(0, 110), speedlines = 0.12 }),
                if locker then locker.preview(item) else Text("caption", {
                    text = "ViewportFrame: 3D preview of the selected item",
                    color = color.text.muted,
                    align = Enum.TextXAlignment.Center,
                    size = UDim2.fromScale(1, 1),
                }),
            }),
            not locker and create("Frame")({
                Name = "Tags",
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                create("UIListLayout")({ FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, space.sm) }),
                Chip({ text = "Equipment", tone = "neutral" }),
                Chip({ text = "Required on duty", tone = "alert" }),
            }),
            not locker and Text("body", {
                text = function()
                    return item().desc or ""
                end,
                color = color.text.secondary,
                wrap = true,
                layoutOrder = 3,
            }),
            not locker and statRow(4, "Protection", function()
                return item().protection or 0
            end),
            not locker and statRow(5, "Mobility", function()
                return item().mobility or 0
            end),
            create("Frame")({
                Name = "Actions",
                LayoutOrder = 6,
                Size = UDim2.new(1, 0, 0, 52),
                BackgroundTransparency = 1,
                create("UIListLayout")({
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, space.md),
                }),
                Button({
                    name = if locker then "Equip" else nil,
                    text = function()
                        if locker then
                            return equipped(item()) and "Equipped" or "Equip"
                        end
                        return equipped(item()) and "Owned" or `Buy · {item().price}`
                    end,
                    variant = "primary",
                    disabled = function()
                        return equipped(item())
                    end,
                    activated = if locker then function()
                        UISounds.play("activate")
                        locker.equip(item())
                    end else nil,
                }),
                Button({
                    name = "Close",
                    text = "Close",
                    layoutOrder = 2,
                    modal = locker ~= nil,
                    activated = locker and locker.close,
                }),
            }),
            locker and Vide.show(function()
                return locker.status() ~= ""
            end, function()
                return Text("body", { text = locker.status, layoutOrder = 7, wrap = true })
            end),
        }

        return create("ScreenGui")({
            Name = if locker then "GearLockerGui" else "GearShopGui",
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
                            title = if locker then "Gear locker" else "Gear shop",
                            width = 896,
                            headerRight = if locker then nil else Chip({ text = "Cash $2,400" }),
                        }, shopBody),
                    }),
                    create("Frame")({
                        Name = "DetailPanel",
                        Position = UDim2.fromOffset(1104, 80),
                        Size = UDim2.fromOffset(640, 0),
                        BackgroundTransparency = 1,
                        Panel({
                            title = function()
                                return if locker and activeTab() >= 3
                                    then tabs[activeTab()].name .. " · " .. item().name
                                    else item().name
                            end,
                            width = 640,
                        }, detailBody),
                    }),
                }),
            }),
        })
    end, parent)
end
