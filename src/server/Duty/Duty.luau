local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArmoryCatalog"))
local playerStats = require(script.Parent.Parent.PlayerStats.PlayerStats)
local missions = require(script.Parent.Parent.Missions.MissionService)

local Duty = {}
local ISSUED_TAG = "DutyWeapon"
local shifts = {}

local function findIssued(container)
    for _, item in container:GetChildren() do
        if item:IsA("Tool") and item:HasTag(ISSUED_TAG) then
            return item
        end
    end
end

local function issue(player, character, weapon)
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then
        return false, "Your inventory is unavailable."
    end
    local carried = findIssued(backpack)
    local equipped = findIssued(character)
    local current = carried or equipped
    if current and current.Name == weapon.name then
        return true, weapon.name
    end
    local tools = ServerStorage:FindFirstChild("ACS_Tools")
    local template = tools and tools:FindFirstChild(weapon.name)
    if not template or not template:IsA("Tool") or not template.Archivable then
        return false, "This weapon is unavailable."
    end
    local issuedTool = template:Clone()
    issuedTool.CanBeDropped = false
    issuedTool:AddTag(ISSUED_TAG)
    if weapon.price > 0 then
        if not playerStats.isLoaded(player) then
            issuedTool:Destroy()
            return false, "Your profile is still loading. Try again."
        end
        if not playerStats.tryBuyWeapon(player, weapon.id, weapon.price) then
            issuedTool:Destroy()
            return false, "You don't have enough cash for this weapon."
        end
    end
    if current then
        current:Destroy()
    end
    issuedTool.Parent = backpack
    return true, weapon.name
end

function Duty.isOnDuty(player)
    local shift = shifts[player]
    return shift ~= nil and player.Character == shift.character and player.Team == shift.team
end

function Duty.startNode(player, dialogueId)
    local status = player:GetAttribute("DutyStatus")
    local activeMission = missions.getActiveId(player)
    if dialogueId == "reed" then
        if activeMission == "hideout-clear" then
            return "activeHideout"
        end
        return status
    elseif dialogueId == "dispatch" and activeMission == "hideout-clear" then
        return "assignedHideout"
    elseif (dialogueId == "bennett" or dialogueId == "dispatch") and activeMission == "entrance-check" then
        return "assigned"
    elseif dialogueId == "jonas" and not Duty.isOnDuty(player) then
        return "offDuty"
    end
end

function Duty.startShift(player, character, dispatchAvailable)
    local status = player:GetAttribute("DutyStatus")
    if status then
        return status
    end
    local police = Teams:FindFirstChild("Police")
    local civilian = Teams:FindFirstChild("Civilian")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not dispatchAvailable or not police or not police:IsA("Team")
        or not civilian or not civilian:IsA("Team") or not humanoid or humanoid.Health <= 0
        or not issue(player, character, catalog[1]) then
        return "unavailable"
    end
    local function endOnCharacterLoss()
        Duty.endShift(player, character)
    end
    shifts[player] = {
        character = character,
        team = police,
        civilian = civilian,
        death = humanoid.Died:Connect(endOnCharacterLoss),
        removing = player.CharacterRemoving:Connect(endOnCharacterLoss),
    }
    player.Team = police
    player.Neutral = false
    player:SetAttribute("DutyStatus", "available")
    return "available"
end

function Duty.endShift(player, character)
    local shift = shifts[player]
    if not shift or shift.character ~= character then
        return "ended"
    end
    shifts[player] = nil
    shift.death:Disconnect()
    shift.removing:Disconnect()
    missions.cancel(player)
    player.Team = shift.civilian
    player.Neutral = false
    player:SetAttribute("DutyStatus", nil)
    local backpack = player:FindFirstChildOfClass("Backpack")
    local carried = backpack and findIssued(backpack)
    local equipped = findIssued(character)
    if carried then
        carried:Destroy()
    end
    if equipped then
        equipped:Destroy()
    end
    return "ended"
end

function Duty.currentWeapon(player, character)
    local backpack = player:FindFirstChildOfClass("Backpack")
    local tool = findIssued(character) or (backpack and findIssued(backpack))
    return tool and tool.Name
end

function Duty.collectWeapon(player, character, index)
    if not Duty.isOnDuty(player) or player.Character ~= character then
        return false, "Start your shift with Sergeant Reed to collect a weapon."
    end
    local weapon = type(index) == "number" and index % 1 == 0 and catalog[index]
    if not weapon then
        return false, "This weapon could not be issued."
    end
    return issue(player, character, weapon)
end

function Duty.acceptMission(player, character, missionId)
    return Duty.isOnDuty(player)
        and player.Character == character
        and missions.start(player, character, missionId)
end

function Duty.completeCheck(player, character)
    if not Duty.isOnDuty(player) or player.Character ~= character or not missions.complete(player, "entrance-check") then
        return "greeting"
    end
    return "complete"
end

Players.PlayerRemoving:Connect(function(player)
    local shift = shifts[player]
    if shift then
        Duty.endShift(player, shift.character)
    end
end)

return Duty
