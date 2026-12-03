--!strict
-- Player stats lifecycle: load on join, autosave, save on leave and shutdown.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local PlayerStats = require(script.Parent.PlayerStats)
local Store = require(script.Parent.PlayerStatsStore)

local AUTOSAVE_SECONDS = 60

local function onJoin(player: Player)
    local ok, data = Store.load(player.UserId)
    if not player:IsDescendantOf(Players) then
        return
    end
    if ok then
        PlayerStats.register(player, data, true)
    elseif RunService:IsStudio() then
        -- Studio without API access: play with a temporary, unsaved profile.
        warn("PlayerStats: DataStore unavailable in Studio, using an unsaved session")
        PlayerStats.register(player, data, false)
    else
        -- Never start from zero over a profile we could not read: it would be overwritten.
        player:Kick("Your progress could not be loaded. Please rejoin.")
    end
end

local function onLeave(player: Player)
    PlayerStats.release(player)
end

Players.PlayerAdded:Connect(function(player)
    task.spawn(onJoin, player)
end)
Players.PlayerRemoving:Connect(onLeave)
for _, player in Players:GetPlayers() do
    task.spawn(onJoin, player)
end

task.spawn(function()
    while true do
        task.wait(AUTOSAVE_SECONDS)
        for _, player in PlayerStats.players() do
            task.spawn(PlayerStats.save, player)
        end
    end
end)

game:BindToClose(function()
    local pending = 0
    for _, player in PlayerStats.players() do
        pending += 1
        task.spawn(function()
            PlayerStats.release(player)
            pending -= 1
        end)
    end
    while pending > 0 do
        task.wait()
    end
end)

-- Studio-only test commands typed in chat: /cash 500, /spend 200, /xp 800.
if RunService:IsStudio() then
    local commands: { [string]: (Player, number) -> () } = {
        cash = function(player, amount)
            PlayerStats.addCash(player, amount)
        end,
        spend = function(player, amount)
            PlayerStats.trySpend(player, amount)
        end,
        xp = function(player, amount)
            PlayerStats.addXp(player, amount)
        end,
    }
    local function listen(player: Player)
        player.Chatted:Connect(function(message)
            local name, value = string.match(message, "^/(%a+)%s+(%d+)$")
            local handler = if name then commands[string.lower(name)] else nil
            if handler then
                handler(player, tonumber(value) :: number)
            end
        end)
    end
    Players.PlayerAdded:Connect(listen)
    for _, player in Players:GetPlayers() do
        listen(player)
    end
end
