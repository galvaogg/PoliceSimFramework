local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local PlayerStats = require(script.Parent.Parent.PlayerStats.PlayerStats)

local TARGET_TAG = "MissionTarget"
local WAYPOINT_TAG = "MissionWaypoint"
local OPENING_RANGE = 48
local OPENING_DELAY = 0.45
local OPENING_DAMAGE = 8

local definitions = {
    ["entrance-check"] = { title = "Station entrance check", kind = "report", cash = 150, xp = 50 },
    ["hideout-clear"] = { title = "Clear the hideout", kind = "targets", cash = 600, xp = 250 },
}

local MissionService = {}
local assignments = {}
local reserved = {}
-- shortcut: a cleared set lasts one server round, add more authored sets when repeat encounters are needed.
local retired = {}

local function isCurrent(assignment)
    local player = assignment.player
    return assignments[player] == assignment
        and player.Parent == Players
        and player.Character == assignment.character
        and player:GetAttribute("DutyStatus") == "active"
end

local function isLive(assignment)
    return isCurrent(assignment) and assignment.humanoid.Health > 0
end

local function release(assignment)
    local player = assignment.player
    assignments[player] = nil
    if reserved[assignment.id] == assignment then
        reserved[assignment.id] = nil
    end
    for _, connection in assignment.connections do
        connection:Disconnect()
    end
    player:SetAttribute("MissionId", nil)
    player:SetAttribute("MissionTitle", nil)
    player:SetAttribute("MissionRemaining", nil)
    player:SetAttribute("MissionTotal", nil)
    player:SetAttribute("MissionWarning", nil)
end

local function completeAssignment(assignment)
    if not isLive(assignment) then
        return false
    end
    release(assignment)
    local cash, xp = PlayerStats.awardMission(assignment.player, assignment.definition.cash, assignment.definition.xp)
    assignment.player:SetAttribute("MissionRewardCash", cash)
    assignment.player:SetAttribute("MissionRewardXp", xp)
    assignment.player:SetAttribute("DutyStatus", "available")
    assignment.player:SetAttribute("MissionResult", assignment.definition.title)
    return true
end

function MissionService.getWaypoint(missionId)
    for _, waypoint in CollectionService:GetTagged(WAYPOINT_TAG) do
        if waypoint:IsA("BasePart") and waypoint:IsDescendantOf(workspace)
            and waypoint:GetAttribute("MissionId") == missionId then
            return waypoint.Position
        end
    end
end

local function getTargets(missionId)
    local targets = {}
    local seen = {}
    for _, model in CollectionService:GetTagged(TARGET_TAG) do
        if model:IsDescendantOf(workspace) and model:GetAttribute("MissionId") == missionId then
            local id = model:GetAttribute("MissionTargetId")
            local humanoid = model:IsA("Model") and model:FindFirstChildOfClass("Humanoid")
            if type(id) ~= "string" or id == "" or seen[id] or not humanoid or humanoid.Health <= 0 then
                return nil
            end
            seen[id] = true
            targets[model] = humanoid
        end
    end
    return targets
end

local function availableTargets(missionId)
    if reserved[missionId] or retired[missionId] or not MissionService.getWaypoint(missionId) then
        return nil
    end
    local targets = getTargets(missionId)
    return if targets and next(targets) then targets else nil
end

function MissionService.getTitle(missionId)
    local definition = definitions[missionId]
    return definition and definition.title
end

function MissionService.isAvailable(missionId)
    local definition = definitions[missionId]
    return definition ~= nil and (definition.kind ~= "targets" or availableTargets(missionId) ~= nil)
end

local function openingAim(model, character)
    local head = model:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not head or not head:IsA("BasePart") or not root or not root:IsA("BasePart") then
        return nil
    end
    local direction = root.Position - head.Position
    if direction.Magnitude == 0 or direction.Magnitude > OPENING_RANGE then
        return nil
    end
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = { model }
    params.RespectCanCollide = true
    local hit = workspace:Raycast(head.Position, direction, params)
    return if not hit or hit.Instance:IsDescendantOf(character) then head else nil
end

local function playCue(head, cue)
    local sound = head:FindFirstChild(cue)
    if sound and sound:IsA("Sound") then
        sound:Play()
    end
end

local function openingVolley(assignment)
    while isLive(assignment) do
        local linedUp = {}
        for model in assignment.pending do
            local head = openingAim(model, assignment.character)
            if head then
                linedUp[model] = head
            end
        end
        if next(linedUp) then
            assignment.player:SetAttribute("MissionWarning", "Suspects spotted you. Take cover.")
            for _, head in linedUp do
                playCue(head, "OpeningWarning")
            end
            task.wait(OPENING_DELAY)
            if isLive(assignment) then
                assignment.player:SetAttribute("MissionWarning", nil)
                for model in linedUp do
                    if not isLive(assignment) then
                        break
                    end
                    local target = assignment.pending[model]
                    local head = target and target.Health > 0 and openingAim(model, assignment.character)
                    if head then
                        playCue(head, "OpeningShot")
                        local flash = model:FindFirstChild("OpeningFlash", true)
                        if flash and flash:IsA("ParticleEmitter") then
                            flash:Emit(3)
                        end
                        assignment.humanoid:TakeDamage(OPENING_DAMAGE)
                    end
                end
            end
            return
        end
        task.wait(0.18)
    end
end

function MissionService.getActiveId(player)
    local assignment = assignments[player]
    return assignment and assignment.id
end

function MissionService.start(player, character, missionId)
    local definition = definitions[missionId]
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not definition or player.Parent ~= Players or player.Character ~= character or not humanoid
        or humanoid.Health <= 0 or assignments[player] or player:GetAttribute("DutyStatus") ~= "available"
        or not PlayerStats.isLoaded(player) then
        return false
    end

    local targets = {}
    local total = 0
    if definition.kind == "targets" then
        targets = availableTargets(missionId)
        if not targets then
            return false
        end
        for _ in targets do
            total += 1
        end
    end

    local assignment = {
        player = player,
        character = character,
        humanoid = humanoid,
        id = missionId,
        definition = definition,
        pending = targets,
        remaining = total,
        connections = {},
    }
    assignments[player] = assignment
    if definition.kind == "targets" then
        reserved[missionId] = assignment
        for model, target in targets do
            table.insert(assignment.connections, target.Died:Connect(function()
                retired[missionId] = true
                if not isLive(assignment) or not assignment.pending[model] then
                    return
                end
                assignment.pending[model] = nil
                assignment.remaining -= 1
                player:SetAttribute("MissionRemaining", assignment.remaining)
                if assignment.remaining == 0 then
                    completeAssignment(assignment)
                end
            end))
            table.insert(assignment.connections, model.AncestryChanged:Connect(function()
                if assignments[player] == assignment and assignment.pending[model] and not model:IsDescendantOf(workspace) then
                    retired[missionId] = true
                    local onDuty = isLive(assignment)
                    release(assignment)
                    if onDuty then
                        player:SetAttribute("DutyStatus", "available")
                    end
                end
            end))
        end
    end

    player:SetAttribute("MissionResult", nil)
    player:SetAttribute("MissionTitle", definition.title)
    player:SetAttribute("MissionTotal", total)
    player:SetAttribute("MissionRemaining", total)
    player:SetAttribute("MissionId", missionId)
    player:SetAttribute("DutyStatus", "active")
    if definition.kind == "targets" then
        task.spawn(openingVolley, assignment)
    end
    return true
end

function MissionService.cancel(player)
    local assignment = assignments[player]
    if assignment then
        release(assignment)
        if not retired[assignment.id] then
            for _, target in assignment.pending do
                if target.Health > 0 then
                    target.Health = target.MaxHealth
                end
            end
        end
    end
    player:SetAttribute("MissionResult", nil)
end

function MissionService.complete(player, missionId)
    local assignment = assignments[player]
    return assignment ~= nil and assignment.id == missionId and assignment.definition.kind == "report"
        and completeAssignment(assignment)
end

function MissionService.canDamage(player, targetModel)
    if not targetModel or not CollectionService:HasTag(targetModel, TARGET_TAG) then
        return true
    end
    local assignment = assignments[player]
    return assignment ~= nil and assignment.pending[targetModel] ~= nil and isLive(assignment)
end

Players.PlayerRemoving:Connect(MissionService.cancel)

return MissionService
