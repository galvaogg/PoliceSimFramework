local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local catalog = require(ReplicatedStorage.Shared.ArmoryCatalog)
local ui = script.Parent.Parent.UI
local AutoScale = require(ui.AutoScale)
local Button = require(ui.Components.Button)
local ItemCard = require(ui.Components.ItemCard)
local Panel = require(ui.Components.Panel)
local Text = require(ui.Components.Text)
local Theme = require(ui.Theme)
local mountScreen = require(ui.MountScreen)
local create = Vide.create

local function preview(name)
    local camera = Instance.new("Camera")
    camera.FieldOfView = 35
    local world = Instance.new("WorldModel")
    local template = ReplicatedStorage.ACS_Engine.GunModels:FindFirstChild(name)
    if template then
        local model = template:Clone()
        for _, descendant in model:GetDescendants() do
            if descendant:IsA("LuaSourceContainer") then
                descendant:Destroy()
            elseif descendant:IsA("BasePart") then
                descendant.Anchored = true
            end
        end
        model.Parent = world
        local bounds, size = model:GetBoundingBox()
        model:PivotTo(model:GetPivot() - bounds.Position)
        local direction = Vector3.new(1, 0.17, 0.21).Unit
        camera.CFrame = CFrame.lookAt(direction * size.Magnitude * 1.5, Vector3.zero)
    end
    return create("ViewportFrame")({
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 2,
        CurrentCamera = camera,
        Ambient = Color3.fromRGB(215, 219, 226),
        LightColor = Color3.fromRGB(255, 255, 255),
        LightDirection = Vector3.new(-1, -1, -0.5),
        camera,
        world,
    })
end

return function(playerGui, character, initialWeapon, collect, close)
    local update
    local dispose = mountScreen(function()
        local issued = Vide.source(initialWeapon)
        local selected = Vide.source(1)
        local result = Vide.source("")
        update = function(success, message)
            if success then
                issued(message)
            end
            result(if success then message .. " issued." else message)
        end
        local cards = {}
        for index, weapon in catalog do
            if weapon.name == initialWeapon then
                selected(index)
            end
            cards[index] = ItemCard({
                name = weapon.name,
                price = "",
                subtitle = weapon.category,
                layoutOrder = index,
                state = function()
                    return if selected() == index then "selected" else "default"
                end,
                equipped = function()
                    return issued() == weapon.name
                end,
                activated = function()
                    selected(index)
                    result("")
                end,
                preview = preview(weapon.name),
                fillCell = true,
            })
        end
        local onDuty = character:GetAttribute("DutyStatus") ~= nil
        return create("ScreenGui")({
            Name = "ArmoryGui",
            IgnoreGuiInset = true,
            DisplayOrder = 20,
            create("Frame")({
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.color.surface.dialog,
                BackgroundTransparency = 0.24,
                create("Frame")({
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(900, 400),
                    BackgroundTransparency = 1,
                    AutoScale(980, 490),
                    Panel({ title = "Police armory" }, {
                        create("Frame")({
                            Name = "WeaponCatalog",
                            LayoutOrder = 1,
                            Size = UDim2.new(1, 0, 0, 214),
                            BackgroundTransparency = 1,
                            create("UIGridLayout")({
                                CellSize = UDim2.new(1 / #catalog, -8, 1, 0),
                                CellPadding = UDim2.fromOffset(12, 0),
                                SortOrder = Enum.SortOrder.LayoutOrder,
                            }),
                            cards,
                        }),
                        Text("body", {
                            text = function()
                                if result() ~= "" then
                                    return result()
                                end
                                return if onDuty then "Exchange your current duty weapon at the armory."
                                    else "Start your shift with Sergeant Reed to collect a weapon."
                            end,
                            layoutOrder = 2,
                            wrap = true,
                        }),
                        create("Frame")({
                            LayoutOrder = 3,
                            Size = UDim2.new(1, 0, 0, 52),
                            BackgroundTransparency = 1,
                            create("UIListLayout")({
                                FillDirection = Enum.FillDirection.Horizontal,
                                Padding = UDim.new(0, Theme.space.md),
                            }),
                            Button({
                                name = "CollectWeapon",
                                text = function()
                                    return if issued() == catalog[selected()].name then "Issued" else "Collect"
                                end,
                                variant = "primary",
                                disabled = function()
                                    return not onDuty or issued() == catalog[selected()].name
                                end,
                                activated = function()
                                    collect(selected())
                                end,
                            }),
                            Button({ name = "CloseArmory", text = "Close", activated = close }),
                        }),
                    }),
                }),
            }),
        })
    end, playerGui)
    return dispose, update
end
