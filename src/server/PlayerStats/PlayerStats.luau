--!strict
-- Server-owned player stats (cash and XP). Other server systems call this module to pay or
-- charge a player; clients never send amounts. Values are published to the client as Player
-- attributes: "Cash", "Xp" and "Rank" (index in RankCatalog.ranks). "StatsLoaded" turns true
-- once the first values are in place.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RankCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("RankCatalog"))
local Store = require(script.Parent.PlayerStatsStore)

type Profile = {
    cash: number,
    xp: number,
    ownedWeapons: Store.OwnedWeapons,
    dirty: boolean,
    canSave: boolean,
    saving: boolean,
}

local PlayerStats = {}

local profiles: { [Player]: Profile } = {}

local function publish(player: Player, profile: Profile)
    player:SetAttribute("Cash", profile.cash)
    player:SetAttribute("Xp", profile.xp)
    player:SetAttribute("Rank", RankCatalog.standing(profile.xp).index)
end

-- Whole, positive amount within limits, otherwise nil.
local function validAmount(amount: any): number?
    if typeof(amount) ~= "number" or amount ~= amount or amount == math.huge then
        return nil
    end
    local whole = math.floor(amount)
    if whole < 1 or whole > Store.MAX_VALUE then
        return nil
    end
    return whole
end

-- canSave = false keeps the session in memory only (data could not be loaded, Studio without API access).
function PlayerStats.register(player: Player, data: Store.Data, canSave: boolean)
    local profile = {
        cash = data.cash,
        xp = data.xp,
        ownedWeapons = table.clone(data.ownedWeapons),
        dirty = false,
        canSave = canSave,
        saving = false,
    }
    profiles[player] = profile
    publish(player, profile)
    player:SetAttribute("StatsLoaded", true)
end

function PlayerStats.isLoaded(player: Player): boolean
    return profiles[player] ~= nil
end

function PlayerStats.getCash(player: Player): number
    local profile = profiles[player]
    return if profile then profile.cash else 0
end

function PlayerStats.getXp(player: Player): number
    local profile = profiles[player]
    return if profile then profile.xp else 0
end

function PlayerStats.getOwnedWeapons(player: Player): Store.OwnedWeapons
    local profile = profiles[player]
    return if profile then table.clone(profile.ownedWeapons) else {}
end

function PlayerStats.getRank(player: Player): RankCatalog.Standing
    return RankCatalog.standing(PlayerStats.getXp(player))
end

function PlayerStats.addCash(player: Player, amount: number): boolean
    local profile = profiles[player]
    local whole = validAmount(amount)
    if not profile or not whole then
        return false
    end
    profile.cash = math.min(profile.cash + whole, Store.MAX_VALUE)
    profile.dirty = true
    publish(player, profile)
    return true
end

-- Charges the player only when the balance covers it.
function PlayerStats.trySpend(player: Player, amount: number): boolean
    local profile = profiles[player]
    local whole = validAmount(amount)
    if not profile or not whole or profile.cash < whole then
        return false
    end
    profile.cash -= whole
    profile.dirty = true
    publish(player, profile)
    return true
end

function PlayerStats.tryBuyWeapon(player: Player, weaponId: string, price: number): boolean
    local profile = profiles[player]
    if not profile or not Store.validWeaponId(weaponId) then
        return false
    end
    if profile.ownedWeapons[weaponId] then
        return true
    end
    local cost = validAmount(price)
    if not cost or profile.cash < cost then
        return false
    end
    local ownedCount = 0
    for _ in profile.ownedWeapons do
        ownedCount += 1
    end
    if ownedCount >= Store.MAX_OWNED_WEAPONS then
        return false
    end

    profile.cash -= cost
    profile.ownedWeapons[weaponId] = true
    profile.dirty = true
    publish(player, profile)
    return true
end

-- Returns true and whether the award promoted the player to a new rank.
function PlayerStats.addXp(player: Player, amount: number): (boolean, boolean)
    local profile = profiles[player]
    local whole = validAmount(amount)
    if not profile or not whole then
        return false, false
    end
    local before = RankCatalog.standing(profile.xp).index
    profile.xp = math.min(profile.xp + whole, Store.MAX_VALUE)
    profile.dirty = true
    publish(player, profile)
    return true, RankCatalog.standing(profile.xp).index > before
end

function PlayerStats.awardMission(player: Player, cash: number, xp: number): (number, number)
    local profile = profiles[player]
    local cashAmount = validAmount(cash)
    local xpAmount = validAmount(xp)
    if not profile or not cashAmount or not xpAmount then
        return 0, 0
    end
    local cashAwarded = math.min(cashAmount, Store.MAX_VALUE - profile.cash)
    local xpAwarded = math.min(xpAmount, Store.MAX_VALUE - profile.xp)
    profile.cash += cashAwarded
    profile.xp += xpAwarded
    profile.dirty = true
    publish(player, profile)
    return cashAwarded, xpAwarded
end

-- Writes the profile when it changed. Returns false only when a save was needed and failed.
function PlayerStats.save(player: Player): boolean
    local profile = profiles[player]
    if not profile or not profile.canSave then
        return true
    end
    while profile.saving do
        task.wait()
    end
    if not profile.dirty then
        return true
    end
    profile.saving = true
    profile.dirty = false
    local ok = Store.save(player.UserId, profile)
    profile.saving = false
    if not ok then
        profile.dirty = true
    end
    return ok
end

function PlayerStats.release(player: Player)
    PlayerStats.save(player)
    profiles[player] = nil
end

function PlayerStats.players(): { Player }
    local list = {}
    for player in profiles do
        table.insert(list, player)
    end
    return list
end

return PlayerStats
