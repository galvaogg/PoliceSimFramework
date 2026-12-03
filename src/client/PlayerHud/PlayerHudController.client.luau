--!strict
-- Mounts the always-on player HUD. Values come from the Player attributes "Cash" and "Xp",
-- which the server owns (src/server/PlayerStats). The HUD waits for "StatsLoaded" so it opens
-- on the saved values instead of counting up from zero.

local Players = game:GetService("Players")

local PlayerHudData = require(script.Parent.PlayerHudData)
local mountPlayerHud = require(script.Parent.Parent.UI.Screens.PlayerHud)

local LOAD_TIMEOUT = 15

local player = Players.LocalPlayer

if not player:GetAttribute("StatsLoaded") then
    local loaded = Instance.new("BindableEvent")
    local connection = player:GetAttributeChangedSignal("StatsLoaded"):Connect(function()
        if player:GetAttribute("StatsLoaded") then
            loaded:Fire()
        end
    end)
    task.delay(LOAD_TIMEOUT, function()
        loaded:Fire()
    end)
    loaded.Event:Wait()
    connection:Disconnect()
    loaded:Destroy()
end

local unmount = mountPlayerHud(player:WaitForChild("PlayerGui"), function()
    return PlayerHudData(player)
end)

script.Destroying:Once(unmount)
