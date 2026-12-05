local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArmoryCatalog"))
local playerStats = require(script.Parent.Parent.PlayerStats.PlayerStats)
local missions = require(script.Parent.Parent.Missions.MissionService)
local dispatch = require(script.Parent.Parent.Missions.DispatchService)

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
    local tools = ServerStorage:FindFirstChild("SPH_Tools")
    local template = tools and tools:FindFirstChild(weapon.name)
    if not template or not template:IsA("Tool") or not template.Archivable
        or not template:FindFirstChild("SPH_Weapon") then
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
        if playerStats.getXp(player) < weapon.requiredXp and not playerStats.getOwnedWeapons(player)[weapon.id] then
            issuedTool:Destroy()
            return false, `Reach {weapon.requiredXp} XP to unlock this weapon.`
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
    local stage = player:GetAttribute("PatrolStage")
    if dialogueId == "dispatch" then
        return if status == "available" then stage else status
    elseif dialogueId == "bennett" and activeMission == "entrance-check" then
        return "assigned"
    elseif dialogueId == "armory" and stage == "uniform" then
        return "uniform"
    elseif dialogueId == "jonas" and not Duty.isOnDuty(player) then
        return "offDuty"
    end
end

function Duty.startShift(player, character)
    local status = player:GetAttribute("DutyStatus")
    if status then
        return Duty.startNode(player, "dispatch")
    end
    local police = Teams:FindFirstChild("Police")
    local civilian = Teams:FindFirstChild("Civilian")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not police or not police:IsA("Team")
        or not civilian or not civilian:IsA("Team") or not humanoid or humanoid.Health <= 0 then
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
    player:SetAttribute("PatrolStage", "uniform")
    player:SetAttribute("DutyStatus", "available")
    return "uniform"
end

function Duty.endShift(player, character)
    local shift = shifts[player]
    if not shift or shift.character ~= character then
        return "ended"
    end
    shifts[player] = nil
    shift.death:Disconnect()
    shift.removing:Disconnect()
    dispatch.cancel(player)
    missions.cancel(player)
    player.Team = shift.civilian
    player.Neutral = false
    player:SetAttribute("DutyStatus", nil)
    player:SetAttribute("PatrolStage", nil)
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
        return false, "Start your shift with Dispatcher Hayes to collect a weapon."
    end
    local weapon = type(index) == "number" and index % 1 == 0 and catalog[index]
    if not weapon then
        return false, "This weapon could not be issued."
    end
    local stage = player:GetAttribute("PatrolStage")
    if stage ~= "armory" and stage ~= "patrol" then
        return false, "Equip your patrol uniform before collecting a weapon."
    end
    local issued, message = issue(player, character, weapon)
    if issued and stage == "armory" then
        player:SetAttribute("PatrolStage", "patrol")
        dispatch.schedule(player, character)
    end
    return issued, message
end

function Duty.finishUniform(player, character)
    if not Duty.isOnDuty(player) or player.Character ~= character
        or player:GetAttribute("PatrolStage") ~= "uniform" or not character:GetAttribute("Locker_Uniform") then
        return false
    end
    player:SetAttribute("PatrolStage", "armory")
    return true
end

function Duty.acceptDispatch(player, character, offeredMission)
    if type(offeredMission) == "string" and Duty.isOnDuty(player) and player.Character == character
        and dispatch.getOffer(player) == offeredMission then
        return dispatch.accept(player, character)
    end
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
