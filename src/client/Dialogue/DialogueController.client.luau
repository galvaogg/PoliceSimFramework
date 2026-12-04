local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local DialogueCamera = require(script.Parent.DialogueCamera)
local mountPrompts = require(script.Parent.DialoguePromptView)
local mountView = require(script.Parent.DialogueView)
local mountGuide = require(script.Parent.Parent.GearLocker.LockerGuide)
local mountLocker = require(script.Parent.Parent.GearLocker.LockerView)
local mountArmory = require(script.Parent.Parent.Armory.ArmoryView)
local UISounds = require(script.Parent.Parent.UI.UISounds)
local packages = ReplicatedStorage:WaitForChild("Packages")
local Vide = require(packages:WaitForChild("Vide"))
local Trove = require(packages:WaitForChild("Trove"))
local event = ReplicatedStorage:WaitForChild("DialogueEvent")

local player = Players.LocalPlayer
local trove = Trove.new()
local state = Vide.source(nil)
local lockerOpen = Vide.source(false)
local current
local disposeGuide
local disposeLocker
local onEquipped
local disposeArmory
local onWeaponCollected

local function clearGuide()
    if disposeGuide then
        disposeGuide()
        disposeGuide = nil
    end
end

local function closeLocker()
    if disposeLocker then
        disposeLocker()
        disposeLocker = nil
        onEquipped = nil
        lockerOpen(false)
    end
    if disposeArmory then
        disposeArmory()
        disposeArmory = nil
        onWeaponCollected = nil
        lockerOpen(false)
    end
end

local function cancel()
    if current then
        event:FireServer("cancel", current.id)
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
local function showRoute(payload)
    local character = player.Character
    if payload.clearWaypoint then
        clearGuide()
    end
    if payload.waypoint and character then
        clearGuide()
        disposeGuide = mountGuide(
            playerGui,
            character,
            payload.waypoint,
            clearGuide,
            payload.waypointLabel,
            payload.waypointTrail
        )
    end
end

trove:Add(mountView(playerGui, state, choose, cancel))
trove:Add(mountPrompts(playerGui, function()
    return if lockerOpen() then true else state()
end))
trove:Connect(event.OnClientEvent, function(action, payload, result, itemIds)
    if action == "node" then
        if not current or current.id ~= payload.id then
            player:SetAttribute("StationInteractionOpen", true)
            if not payload.opensArmory then
                DialogueCamera.focus(payload.focus)
            end
            UISounds.play("open")
        end
        current = payload
        local character = player.Character
        showRoute(payload)
        if payload.opensLocker and character then
            clearGuide()
            lockerOpen(true)
            state(nil)
            DialogueCamera.release(true)
            disposeLocker, onEquipped = mountLocker(
                playerGui,
                character,
                function(ids)
                    event:FireServer("equip", payload.id, payload.revision, ids)
                end,
                cancel
            )
        elseif payload.opensArmory and character then
            lockerOpen(true)
            state(nil)
            disposeArmory, onWeaponCollected = mountArmory(
                playerGui,
                player,
                payload.issuedWeapon,
                payload.ownedWeapons,
                function(index)
                    event:FireServer("collectWeapon", payload.id, payload.revision, index)
                end,
                cancel
            )
        else
            state(payload)
        end
    elseif action == "route" then
        showRoute(payload)
    elseif action == "close" and current and current.id == payload then
        current = nil
        state(nil)
        closeLocker()
        UISounds.play("close")
        DialogueCamera.release(true)
        player:SetAttribute("StationInteractionOpen", nil)
    elseif action == "equipped" and current and current.id == payload and onEquipped then
        onEquipped(result, itemIds)
    elseif action == "weaponCollected" and current and current.id == payload and onWeaponCollected then
        onWeaponCollected(result, itemIds)
    end
end)

trove:Connect(player.CharacterRemoving, function()
    cancel()
    current = nil
    state(nil)
    closeLocker()
    clearGuide()
    DialogueCamera.release(true)
    player:SetAttribute("StationInteractionOpen", nil)
end)

trove:Connect(player:GetAttributeChangedSignal("MissionId"), function()
    if player:GetAttribute("MissionId") == nil then
        clearGuide()
    end
end)

trove:Connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
    DialogueCamera.release(true)
end)

trove:Connect(UserInputService.InputBegan, function(input)
    if current and not UserInputService:GetFocusedTextBox()
        and (input.KeyCode == Enum.KeyCode.X or input.KeyCode == Enum.KeyCode.ButtonB) then
        cancel()
    end
end)

script.Destroying:Connect(function()
    cancel()
    closeLocker()
    clearGuide()
    DialogueCamera.release(true)
    player:SetAttribute("StationInteractionOpen", nil)
    trove:Destroy()
end)
