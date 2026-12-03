local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))
local LockerScreen = require(script.Parent.Parent.UI.Screens.GearLocker)
local GearPreview = require(script.Parent.GearPreview)

return function(playerGui, character, equip, close)
    local equipped = {}
    for _, tab in catalog.tabs do
        local slot = tab.items[1].slot
        equipped[slot] = Vide.source(character:GetAttribute("Locker_" .. slot))
    end
    local status = Vide.source("")

    local unmount = LockerScreen(playerGui, {
        tabs = catalog.tabs,
        preview = function(item, isThumbnail, outfit)
            return GearPreview(item, character, isThumbnail, outfit)
        end,
        equipped = function(item)
            return equipped[item.slot]() == item.id
        end,
        equip = function(item)
            status("")
            equip(item.id)
        end,
        status = status,
        close = close,
    })

    local function onEquipped(applied, itemId)
        if applied then
            local item = catalog.byId[itemId]
            equipped[item.slot](itemId)
            status("")
        else
            status("Could not equip this item. Try again.")
        end
    end

    return unmount, onEquipped
end
