--!strict
-- Design preview. Does nothing unless ReplicatedStorage has a "UIPreview" attribute set to
-- "shop", "hud", "playerhud" or "result". Set it from the command bar or an MCP execute call to look at a
-- screen in Play mode; clear it (nil) to remove the screen. Gameplay never sets this attribute.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if not RunService:IsStudio() then
    return
end

local screens: { [string]: string } = {
    shop = "Shop",
    hud = "MissionHud",
    playerhud = "PlayerHud",
    result = "IncidentResult",
}

local PlayerHudData = require(script.Parent.Parent.PlayerHud.PlayerHudData)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local dispose: (() -> ())? = nil
local revision = 0

local function refresh()
    revision += 1
    local currentRevision = revision
    if dispose then
        dispose()
        dispose = nil
    end

    local name = ReplicatedStorage:GetAttribute("UIPreview")
    local screenName = if typeof(name) == "string" then screens[name] else nil
    if not screenName then
        return
    end

    -- Clone the local UI tree so relative requires load fresh component modules too.
    local snapshot = script.Parent:Clone()
    local ok, unmount = pcall(function()
        local module = snapshot.Screens:FindFirstChild(screenName) :: ModuleScript
        return require(module)(playerGui, function()
            -- Placeholder values; Cash and Xp attributes on the player still override them.
            return PlayerHudData(player, { cash = 2400, xp = 3180 })
        end)
    end)
    if not ok then
        snapshot:Destroy()
        error(unmount, 0)
    end

    local function disposePreview()
        unmount()
        snapshot:Destroy()
    end

    if currentRevision == revision then
        dispose = disposePreview
    else
        disposePreview()
    end
end

local changed = ReplicatedStorage:GetAttributeChangedSignal("UIPreview"):Connect(refresh)
script.Destroying:Once(function()
    changed:Disconnect()
    revision += 1
    if dispose then
        dispose()
        dispose = nil
    end
end)
refresh()
