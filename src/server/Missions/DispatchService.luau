local Players = game:GetService("Players")
local MissionService = require(script.Parent.MissionService)

local OFFER_DELAY = 12
local RETURN_TO_PATROL_DELAY = 45
local HIDEOUT = "hideout-clear"
local ENTRANCE = "entrance-check"

local DispatchService = {}
local entries = {}

local function canReceive(player, character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    return player.Parent == Players and player.Character == character
        and humanoid ~= nil and humanoid.Health > 0
        and player:GetAttribute("PatrolStage") == "patrol"
        and player:GetAttribute("DutyStatus") == "available"
end

local function publish(player, missionId)
    if missionId then
        player:SetAttribute("DispatchTitle", MissionService.getTitle(missionId))
        player:SetAttribute("DispatchOffer", missionId)
    else
        player:SetAttribute("DispatchOffer", nil)
        player:SetAttribute("DispatchTitle", nil)
    end
end

function DispatchService.cancel(player)
    local entry = entries[player]
    entries[player] = nil
    if entry and entry.timer then
        task.cancel(entry.timer)
    end
    if entry and entry.assignmentEnded then
        entry.assignmentEnded:Disconnect()
    end
    publish(player, nil)
end

function DispatchService.schedule(player, character, delaySeconds)
    if not canReceive(player, character) then
        return false
    end
    local previous = entries[player]
    if previous then
        if previous.character == character then
            return false
        end
        DispatchService.cancel(player)
    end

    local entry = { character = character }
    entries[player] = entry
    entry.timer = task.delay(delaySeconds or OFFER_DELAY, function()
        if entries[player] ~= entry then
            return
        end
        entry.timer = nil
        if not canReceive(player, character) then
            DispatchService.cancel(player)
            return
        end

        entry.missionId = if MissionService.isAvailable(HIDEOUT) then HIDEOUT else ENTRANCE
        publish(player, entry.missionId)
    end)
    return true
end

function DispatchService.getOffer(player)
    local entry = entries[player]
    return if entry and entry.missionId and canReceive(player, entry.character) then entry.missionId else nil
end

function DispatchService.accept(player, character)
    local entry = entries[player]
    local missionId = DispatchService.getOffer(player)
    if not missionId or entry.character ~= character then
        return nil
    end

    if MissionService.start(player, character, missionId) then
        entry.missionId = nil
        publish(player, nil)
        entry.assignmentEnded = player:GetAttributeChangedSignal("DutyStatus"):Connect(function()
            if not canReceive(player, character) then
                return
            end
            DispatchService.cancel(player)
            DispatchService.schedule(player, character, RETURN_TO_PATROL_DELAY)
        end)
        return missionId
    end

    if missionId == HIDEOUT and canReceive(player, character) and not MissionService.isAvailable(HIDEOUT) then
        entry.missionId = ENTRANCE
        publish(player, ENTRANCE)
    end
end

Players.PlayerRemoving:Connect(DispatchService.cancel)

return DispatchService
