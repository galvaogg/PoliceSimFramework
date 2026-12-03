--!strict
-- DataStore persistence for player stats. Plain data in, plain data out; no player state here.

local DataStoreService = game:GetService("DataStoreService")

export type OwnedWeapons = { [string]: boolean }
export type Data = { cash: number, xp: number, ownedWeapons: OwnedWeapons }

local STORE_NAME = "PlayerStats_v1"
local ATTEMPTS = 3
local MAX_VALUE = 1_000_000_000
local MAX_OWNED_WEAPONS = 64

local PlayerStatsStore = {}

PlayerStatsStore.MAX_VALUE = MAX_VALUE
PlayerStatsStore.MAX_OWNED_WEAPONS = MAX_OWNED_WEAPONS

local store = DataStoreService:GetDataStore(STORE_NAME)

local function keyFor(userId: number): string
    return `Player_{userId}`
end

local function sanitize(value: any): number
    if typeof(value) ~= "number" or value ~= value then
        return 0
    end
    return math.clamp(math.floor(value), 0, MAX_VALUE)
end

function PlayerStatsStore.validWeaponId(value: any): boolean
    return typeof(value) == "string" and #value <= 64 and value:match("^[a-z][a-z0-9%-]*$") ~= nil
end

local function sanitizeOwnedWeapons(value: any): OwnedWeapons
    local owned = {}
    if typeof(value) ~= "table" then
        return owned
    end
    local count = 0
    for id, unlocked in value do
        if unlocked == true and PlayerStatsStore.validWeaponId(id) then
            owned[id] = true
            count += 1
            if count == MAX_OWNED_WEAPONS then
                break
            end
        end
    end
    return owned
end

-- Returns ok, data. ok is false when the store could not be read (never treat that as new).
-- A player with no saved data yet returns ok = true and zeroed data.
function PlayerStatsStore.load(userId: number): (boolean, Data)
    for attempt = 1, ATTEMPTS do
        local ok, saved = pcall(store.GetAsync, store, keyFor(userId))
        if ok then
            local record = if typeof(saved) == "table" then saved else {}
            return true, {
                cash = sanitize(record.cash),
                xp = sanitize(record.xp),
                ownedWeapons = sanitizeOwnedWeapons(record.ownedWeapons),
            }
        end
        warn(`PlayerStats load failed for {userId} (attempt {attempt}): {saved}`)
        if attempt < ATTEMPTS then
            task.wait(attempt)
        end
    end
    return false, { cash = 0, xp = 0, ownedWeapons = {} }
end

function PlayerStatsStore.save(userId: number, data: Data): boolean
    local snapshot = {
        cash = sanitize(data.cash),
        xp = sanitize(data.xp),
        ownedWeapons = sanitizeOwnedWeapons(data.ownedWeapons),
    }
    for attempt = 1, ATTEMPTS do
        local ok, err = pcall(store.UpdateAsync, store, keyFor(userId), function()
            return snapshot
        end)
        if ok then
            return true
        end
        warn(`PlayerStats save failed for {userId} (attempt {attempt}): {err}`)
        if attempt < ATTEMPTS then
            task.wait(attempt)
        end
    end
    return false
end

return PlayerStatsStore
