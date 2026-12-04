--!strict
-- Reactive view of the local player's HUD data. The server owns the values and publishes
-- them as Player attributes: "Cash" (number) and "Xp" (number). The client only reads.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local RankCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RankCatalog"))

export type Data = {
    name: string,
    userId: number,
    cash: () -> number,
    onDuty: () -> boolean,
    standing: () -> RankCatalog.Standing,
}

export type Fallback = { cash: number?, xp: number? }

local function readNumber(player: Player, attribute: string, fallback: number): number
    local value = player:GetAttribute(attribute)
    return if typeof(value) == "number" then value else fallback
end

-- Must run inside a Vide root: the attribute connections are released with that scope.
return function(player: Player, fallback: Fallback?): Data
    local defaults = fallback or {}
    local cash = Vide.source(readNumber(player, "Cash", defaults.cash or 0))
    local xp = Vide.source(readNumber(player, "Xp", defaults.xp or 0))
    local onDuty = Vide.source(player:GetAttribute("DutyStatus") ~= nil)

    Vide.cleanup(player:GetAttributeChangedSignal("Cash"):Connect(function()
        cash(readNumber(player, "Cash", defaults.cash or 0))
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("Xp"):Connect(function()
        xp(readNumber(player, "Xp", defaults.xp or 0))
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("DutyStatus"):Connect(function()
        onDuty(player:GetAttribute("DutyStatus") ~= nil)
    end))

    return {
        name = player.DisplayName,
        userId = player.UserId,
        cash = cash,
        onDuty = onDuty,
        standing = function()
            return RankCatalog.standing(xp())
        end,
    }
end
