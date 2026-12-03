local ServerStorage = game:GetService("ServerStorage")

local Duty = {}
local SIDEARM = "Glock 22"
local ISSUED_TAG = "DutySidearm"

local function findIssued(container)
    for _, item in container:GetChildren() do
        if item:IsA("Tool") and item:HasTag(ISSUED_TAG) then
            return item
        end
    end
end

local function issue(player, character)
    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then
        return false
    end
    if findIssued(backpack) or findIssued(character) then
        return true
    end
    local tools = ServerStorage:FindFirstChild("ACS_Tools")
    local template = tools and tools:FindFirstChild(SIDEARM)
    if not template or not template:IsA("Tool") or not template.Archivable then
        return false
    end
    local sidearm = template:Clone()
    sidearm.CanBeDropped = false
    sidearm:AddTag(ISSUED_TAG)
    sidearm.Parent = backpack
    return true
end

function Duty.startNode(character, dialogueId)
    local status = character:GetAttribute("DutyStatus")
    if dialogueId == "reed" then
        return status
    elseif dialogueId == "bennett" and status == "active" then
        return "assigned"
    end
end

function Duty.startShift(player, character, dispatchAvailable)
    local status = character:GetAttribute("DutyStatus")
    if status then
        return status
    end
    if not dispatchAvailable or not issue(player, character) then
        return "unavailable"
    end
    character:SetAttribute("DutyStatus", "active")
    return "active"
end

function Duty.endShift(player, character)
    character:SetAttribute("DutyStatus", nil)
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

function Duty.collectSidearm(player, character)
    if not character:GetAttribute("DutyStatus") then
        return "offDuty"
    end
    return if issue(player, character) then "issued" else "unavailable"
end

function Duty.completeCheck(_, character)
    if character:GetAttribute("DutyStatus") ~= "active" then
        return "greeting"
    end
    character:SetAttribute("DutyStatus", "available")
    return "complete"
end

return Duty
