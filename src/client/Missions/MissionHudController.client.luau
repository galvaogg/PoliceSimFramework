--!strict

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local UI = script.Parent.Parent.UI
local mountScreen = require(UI.MountScreen)
local ObjectiveCard = require(UI.Components.ObjectiveCard)
local Responsive = require(UI.Responsive)
local create = Vide.create

local HIDEOUT = "hideout-clear"
local RESULT_DURATION = 4
local player = Players.LocalPlayer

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
    local result = Vide.source("")
    local dismiss: thread?

    local function clearResult()
        if dismiss then
            task.cancel(dismiss)
            dismiss = nil
        end
        result("")
    end

    Vide.cleanup(function()
        if dismiss then
            task.cancel(dismiss)
        end
    end)
    Vide.cleanup(player:GetAttributeChangedSignal("MissionId"):Connect(function()
        if player:GetAttribute("MissionId") ~= nil then
            clearResult()
        end
    end))
    Vide.cleanup(player:GetAttributeChangedSignal("MissionResult"):Connect(function()
        clearResult()
        local value = player:GetAttribute("MissionResult")
        if typeof(value) == "string" and value ~= "" then
            result(value)
            dismiss = task.delay(RESULT_DURATION, function()
                dismiss = nil
                result("")
            end)
        end
    end))

    return create("ScreenGui")({
        Name = "ActiveMissionHud",
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 5,
        Enabled = function()
            return id() == HIDEOUT or result() ~= ""
        end,
        Responsive.container({
            create("Frame")({
                Name = "MissionObjective",
                Position = UDim2.fromOffset(48, 176),
                BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.XY,
                ObjectiveCard({
                    tag = function()
                        return if result() ~= "" then "Mission complete" else "Objective"
                    end,
                    title = function()
                        return if result() ~= "" then result() else title() or "Clear the hideout"
                    end,
                    subtitle = function()
                        if result() ~= "" then
                            return "Assignment resolved."
                        end
                        local caution = warning()
                        if caution then
                            return if typeof(caution) == "string" then caution else "Incoming gunfire."
                        end
                        return `Targets remaining: {remaining() or 0}/{total() or 0}`
                    end,
                    progress = function()
                        if result() ~= "" then
                            return 1
                        end
                        local count = total() or 0
                        return if count > 0 then 1 - math.clamp((remaining() or count) / count, 0, 1) else 0
                    end,
                }),
            }),
        }),
    })
end, player:WaitForChild("PlayerGui"))

script.Destroying:Once(unmount)
