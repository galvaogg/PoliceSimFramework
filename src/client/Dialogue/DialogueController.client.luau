local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local DialogueCamera = require(script.Parent.DialogueCamera)
local mountPrompts = require(script.Parent.DialoguePromptView)
local mountView = require(script.Parent.DialogueView)
local UISounds = require(script.Parent.Parent.UI.UISounds)
local packages = ReplicatedStorage:WaitForChild("Packages")
local Vide = require(packages:WaitForChild("Vide"))
local Trove = require(packages:WaitForChild("Trove"))
local event = ReplicatedStorage:WaitForChild("DialogueEvent")

local player = Players.LocalPlayer
local trove = Trove.new()
local state = Vide.source(nil)

local function cancel()
    local node = state()
    if node then
        event:FireServer("cancel", node.id)
    end
end

local function choose(index)
    local node = state()
    if node then
        UISounds.play("activate")
        event:FireServer("choose", node.id, node.revision, index)
    end
end

local playerGui = player:WaitForChild("PlayerGui")
trove:Add(mountView(playerGui, state, choose, cancel))
trove:Add(mountPrompts(playerGui, state))
trove:Connect(event.OnClientEvent, function(action, payload, reason)
    local current = state()
    if action == "node" then
        if not current or current.id ~= payload.id then
            DialogueCamera.focus(payload.focus)
            UISounds.play("open")
        end
        state(payload)
    elseif action == "close" and current and current.id == payload then
        state(nil)
        UISounds.play("close")
        DialogueCamera.release(reason == "unavailable")
    end
end)

trove:Connect(player.CharacterRemoving, function()
    cancel()
    state(nil)
    DialogueCamera.release(true)
end)

trove:Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    DialogueCamera.release(true)
end)

trove:Connect(UserInputService.InputBegan, function(input, processed)
    if not processed and (input.KeyCode == Enum.KeyCode.X or input.KeyCode == Enum.KeyCode.ButtonB) then
        cancel()
    end
end)

script.Destroying:Connect(function()
    cancel()
    DialogueCamera.release(true)
    trove:Destroy()
end)
