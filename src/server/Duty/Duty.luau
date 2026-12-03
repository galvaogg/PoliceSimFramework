local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local catalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ArmoryCatalog"))

local Duty = {}
local ISSUED_TAG = "DutyWeapon"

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
        return false
    end
    local carried = findIssued(backpack)
    local equipped = findIssued(character)
    local current = carried or equipped
    if current and current.Name == weapon.name then
        return true
    end
    local tools = ServerStorage:FindFirstChild("ACS_Tools")
    local template = tools and tools:FindFirstChild(weapon.name)
    if not template or not template:IsA("Tool") or not template.Archivable then
        return false
    end
    local issuedTool = template:Clone()
    issuedTool.CanBeDropped = false
    issuedTool:AddTag(ISSUED_TAG)
    if current then
        current:Destroy()
    end
    issuedTool.Parent = backpack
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
    if not dispatchAvailable or not issue(player, character, catalog[1]) then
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

function Duty.currentWeapon(player, character)
    local backpack = player:FindFirstChildOfClass("Backpack")
    local tool = findIssued(character) or (backpack and findIssued(backpack))
    return tool and tool.Name
end

function Duty.collectWeapon(player, character, index)
    if not character:GetAttribute("DutyStatus") then
        return false, "Start your shift with Sergeant Reed to collect a weapon."
    end
    local weapon = type(index) == "number" and index % 1 == 0 and catalog[index]
    if not weapon or not issue(player, character, weapon) then
        return false, "This weapon could not be issued."
    end
    return true, weapon.name
end

function Duty.completeCheck(_, character)
    if character:GetAttribute("DutyStatus") ~= "active" then
        return "greeting"
    end
    character:SetAttribute("DutyStatus", "available")
    return "complete"
end

return Duty
