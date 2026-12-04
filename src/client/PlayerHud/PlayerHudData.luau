--!strict
-- Reactive view of the local player's HUD data. The server owns the values and publishes
-- them as Player attributes: "Cash" (number) and "Xp" (number). The client only reads.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local RankCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RankCatalog"))
local RewardTiming = require(script.Parent.Parent.UI.RewardTiming)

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

    local function bindStat(name: string, value: (number) -> (), default: number, arrival: number)
        local refreshAt = 0
        local pending: thread? = nil
        local function refresh(delaySeconds: number)
            if pending then
                task.cancel(pending)
            end
            pending = task.delay(delaySeconds, function()
                pending = nil
                value(readNumber(player, name, default))
            end)
        end
        Vide.cleanup(player:GetAttributeChangedSignal("MissionResult"):Connect(function()
            if player:GetAttribute("MissionResult") then
                refreshAt = os.clock() + arrival
                refresh(arrival)
            elseif pending then
                refreshAt = 0
                refresh(0)
            end
        end))
        Vide.cleanup(player:GetAttributeChangedSignal(name):Connect(function()
            -- Give the other attributes from this payout time to replicate before displaying it.
            refresh(math.max(0.12, refreshAt - os.clock()))
        end))
        Vide.cleanup(function()
            if pending then
                task.cancel(pending)
            end
        end)
    end
    bindStat("Cash", cash, defaults.cash or 0, RewardTiming.cashArrival)
    bindStat("Xp", xp, defaults.xp or 0, RewardTiming.xpArrival)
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
