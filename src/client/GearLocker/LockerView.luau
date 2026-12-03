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
    local status = Vide.source(nil)
    local dismissal
    local function clearStatus()
        if dismissal then
            task.cancel(dismissal)
            dismissal = nil
        end
        status(nil)
    end

    local unmount = LockerScreen(playerGui, {
        tabs = catalog.tabs,
        preview = function(item, isThumbnail, outfit)
            return GearPreview(item, character, isThumbnail, outfit)
        end,
        equipped = function(item)
            return equipped[item.slot]() == item.id
        end,
        equip = function(outfit)
            local ids = {}
            for _, tab in catalog.tabs do
                local item = outfit[tab.items[1].slot]
                if item then
                    table.insert(ids, item.id)
                end
            end
            clearStatus()
            equip(ids)
        end,
        status = status,
        close = close,
    })

    local function onEquipped(applied, itemIds)
        clearStatus()
        if applied then
            for _, itemId in itemIds do
                local item = catalog.byId[itemId]
                equipped[item.slot](itemId)
            end
            status({ text = "Outfit equipped", success = true })
        else
            status({ text = "Could not equip this outfit. Try again.", success = false })
        end
        dismissal = task.delay(2.8, function()
            dismissal = nil
            status(nil)
        end)
    end

    return function()
        clearStatus()
        unmount()
    end, onEquipped
end
