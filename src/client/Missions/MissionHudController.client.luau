--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local UI = script.Parent.Parent.UI
local Button = require(UI.Components.Button)
local mountScreen = require(UI.MountScreen)
local ObjectiveCard = require(UI.Components.ObjectiveCard)
local Panel = require(UI.Components.Panel)
local Responsive = require(UI.Responsive)
local Text = require(UI.Components.Text)
local Theme = require(UI.Theme)
local UISounds = require(UI.UISounds)
local MissionRewardBurst = require(script.Parent.MissionRewardBurst)
local create = Vide.create

local HIDEOUT = "hideout-clear"
local WIDTH = 360
local prepInstructions = {
    uniform = "Equip a patrol uniform at the gear locker.",
    armory = "Collect your duty weapon at the armory.",
    patrol = "Head out on patrol and listen for a radio call.",
}
local player = Players.LocalPlayer
local dispatchEvent = ReplicatedStorage:WaitForChild("DispatchEvent") :: RemoteEvent

type Completion = { title: string, hideout: boolean }

local unmount = mountScreen(function()
    local function watch(name: string)
        local value = Vide.source(player:GetAttribute(name))
        Vide.cleanup(player:GetAttributeChangedSignal(name):Connect(function()
            value(player:GetAttribute(name))
        end))
        return value
    end

    local id = watch("MissionId")
    local title = watch("MissionTitle")
    local remaining = watch("MissionRemaining")
    local total = watch("MissionTotal")
    local warning = watch("MissionWarning")
    local rewardCash = watch("MissionRewardCash")
    local rewardXp = watch("MissionRewardXp")
    local duty = watch("DutyStatus")
    local stage = watch("PatrolStage")
    local offer = watch("DispatchOffer")
    local offerTitle = watch("DispatchTitle")
    local result = Vide.source(nil :: Completion?)
    local burst = Vide.source(false)
    local lastMissionId = player:GetAttribute("MissionId")

    local function hasOffer()
        local value = offer()
        return duty() ~= nil and id() == nil and typeof(value) == "string" and value ~= ""
    end

    local function hasResult()
        return duty() ~= nil and id() == nil and result() ~= nil
    end

    local function hasPrep()
        return duty() ~= nil and id() == nil and not hasResult() and not hasOffer()
            and prepInstructions[stage()] ~= nil
    end

    local function showResult(playSound: boolean)
        local value = player:GetAttribute("MissionResult")
        if player:GetAttribute("DutyStatus") == nil or typeof(value) ~= "string" or value == "" then
            result(nil)
            return
        end

        result({
            title = value,
            hideout = lastMissionId == HIDEOUT or value == "Clear the hideout",
        })
        if playSound then
            burst(true)
            UISounds.playMissionReward()
        end
    end

    Vide.cleanup(player:GetAttributeChangedSignal("MissionId"):Connect(function()
        local value = player:GetAttribute("MissionId")
        if value ~= nil then
            lastMissionId = value
            result(nil)
            burst(false)
        end
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("DutyStatus"):Connect(function()
        if player:GetAttribute("DutyStatus") == nil then
            lastMissionId = nil
            result(nil)
            burst(false)
        end
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("MissionResult"):Connect(function()
        showResult(true)
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("DispatchOffer"):Connect(function()
        if player:GetAttribute("DispatchOffer") ~= nil then
            UISounds.playDispatch()
        end
    end))
    if player:GetAttribute("MissionId") == nil then
        showResult(false)
    end

    return create("ScreenGui")({
        Name = "ActiveMissionHud",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 5,
        Enabled = function()
            return id() ~= nil or hasResult() or hasOffer() or hasPrep() or burst()
        end,
        Responsive.container({
            Vide.show(burst, function()
                return MissionRewardBurst(rewardCash, rewardXp, function() burst(false) end)
            end),
            create("Frame")({
                Name = "MissionObjective",
                Position = UDim2.fromOffset(24, 176),
                Size = UDim2.fromOffset(WIDTH, 0),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y,
                create("UIListLayout")({
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, Theme.space.md),
                }),
                Vide.show(function()
                    return id() ~= nil
                end, function()
                    return ObjectiveCard({
                        width = WIDTH,
                        title = function()
                            return title() or "Active call"
                        end,
                        subtitle = function()
                            local caution = warning()
                            if caution then
                                return if typeof(caution) == "string" then caution else "Incoming gunfire."
                            end
                            if id() ~= HIDEOUT then
                                return "Speak to Bennett at the station entrance."
                            end
                            return `Targets remaining: {remaining() or 0}/{total() or 0}`
                        end,
                        progress = function()
                            local count = total() or 0
                            return if count > 0 then 1 - math.clamp((remaining() or count) / count, 0, 1) else 0
                        end,
                    })
                end),
                Vide.show(hasResult, function()
                    return Panel({
                        title = "Mission complete",
                        name = "MissionCompletion",
                        layoutOrder = 2,
                    }, {
                        Text("heading", {
                            text = function()
                                local completed = result()
                                return if completed then completed.title else ""
                            end,
                            layoutOrder = 1,
                            wrap = true,
                        }),
                        Text("body", {
                            text = function()
                                local completed = result()
                                return if completed and completed.hideout then "All suspects stopped. Return to patrol."
                                    else "Assignment resolved. Return to patrol."
                            end,
                            color = Theme.color.text.secondary,
                            layoutOrder = 2,
                            wrap = true,
                        }),
                        Button({
                            text = "Dismiss",
                            name = "DismissMissionResult",
                            size = UDim2.fromOffset(124, 44),
                            layoutOrder = 4,
                            activated = function()
                                result(nil)
                            end,
                        }),
                        Text("label", {
                            name = "MissionRewards",
                            text = function()
                                return ("+$%d  •  +%d XP"):format(rewardCash() or 0, rewardXp() or 0)
                            end,
                            color = Theme.color.accent.primary,
                            layoutOrder = 3,
                        }),
                    })
                end),
                Vide.show(hasOffer, function()
                    return Panel({
                        title = "Radio dispatch",
                        name = "RadioDispatch",
                        layoutOrder = 1,
                    }, {
                        Text("heading", {
                            text = function() return offerTitle() or "New assignment" end,
                            layoutOrder = 1,
                            wrap = true,
                        }),
                        Button({
                            text = "Accept",
                            name = "AcceptDispatch",
                            variant = "primary",
                            siren = "action",
                            size = UDim2.new(1, 0, 0, 48),
                            layoutOrder = 2,
                            activated = function()
                                if hasOffer() then
                                    UISounds.play("activate")
                                    dispatchEvent:FireServer("accept", offer())
                                end
                            end,
                        }),
                    })
                end),
                Vide.show(hasPrep, function()
                    return Panel({ title = "Patrol briefing", name = "PatrolBriefing" }, {
                        Text("body", {
                            text = function() return prepInstructions[stage()] or "" end,
                            wrap = true,
                        }),
                    })
                end),
            }),
        }),
    })
end, player:WaitForChild("PlayerGui"))

script.Destroying:Once(unmount)
