local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local catalog = require(script.Parent.DialogueCatalog)
local duty = require(script.Parent.Parent.Duty.Duty)
local missions = require(script.Parent.Parent.Missions.MissionService)
local playerStats = require(script.Parent.Parent.PlayerStats.PlayerStats)
local lockerCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LockerCatalog"))
local requiresDuty = require(ReplicatedStorage.Shared.StationAccess)
local equip = require(script.Parent.Parent.GearLocker.Equip)
local event = ReplicatedStorage:WaitForChild("DialogueEvent")
local radio = ReplicatedStorage:WaitForChild("DispatchEvent")

local PROMPT_TAG = "DialoguePrompt"
local SESSION_TIMEOUT = 90
local CHECK_INTERVAL = 0.25
local CHOICE_INTERVAL = 0.18
local sessions = {}
local nextSessionId = 0

local function promptPosition(prompt)
    local anchor = prompt.Parent
    if anchor and anchor:IsA("Attachment") then
        return anchor.WorldPosition
    elseif anchor and anchor:IsA("BasePart") then
        return anchor.Position
    end
end

local function waypointPosition(dialogueId)
    for _, prompt in CollectionService:GetTagged(PROMPT_TAG) do
        if prompt:IsA("ProximityPrompt") and prompt.Enabled and prompt:IsDescendantOf(workspace)
            and prompt:GetAttribute("DialogueId") == dialogueId then
            return promptPosition(prompt)
        end
    end
end

local function nodeWaypoint(node)
    return if node.missionWaypoint then missions.getWaypoint(node.missionWaypoint)
        else node.waypoint and waypointPosition(node.waypoint)
end

local function sendRoute(player, node)
    event:FireClient(player, "route", {
        waypoint = nodeWaypoint(node),
        waypointLabel = node.waypointLabel,
        waypointTrail = node.waypointTrail,
    })
end

local nodeActions = {
    startShift = duty.startShift,
    endShift = duty.endShift,
    completeCheck = duty.completeCheck,
}

for dialogueId, dialogue in catalog do
    assert(dialogue.nodes[dialogue.start], `Missing start node for dialogue {dialogueId}`)
    for nodeId, node in dialogue.nodes do
        assert(type(node.text) == "string" and node.text ~= "", `Missing text in {dialogueId}/{nodeId}`)
        for _, choice in node.choices or {} do
            assert(
                if choice.action then nodeActions[choice.action] else dialogue.nodes[choice.nextNode],
                `Invalid choice in {dialogueId}/{nodeId}`
            )
        end
    end
end

local function canInteract(player, prompt, tolerance)
    if
        player.Parent ~= Players
        or not prompt:IsDescendantOf(workspace)
        or not prompt.Enabled
        or not CollectionService:HasTag(prompt, PROMPT_TAG)
        or (requiresDuty(prompt:GetAttribute("DialogueId")) and not duty.isOnDuty(player))
    then
        return false
    end

    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = humanoid and humanoid.RootPart
    if not root or humanoid.Health <= 0 then
        return false
    end

    local position = promptPosition(prompt)
    if not position then
        return false
    end

    return (root.Position - position).Magnitude <= prompt.MaxActivationDistance + tolerance, position
end

local function close(player, reason)
    local session = sessions[player]
    sessions[player] = nil
    event:FireClient(player, "close", session.id, reason)
end

local function showNode(player, session, nodeId)
    local node = session.dialogue.nodes[nodeId]
    session.node = node
    session.revision += 1
    session.deadline = os.clock() + SESSION_TIMEOUT
    if node.opensLocker then
        session.nextChoiceAt = 0
    end

    local labels = {}
    for index, choice in node.choices or {} do
        labels[index] = choice.label
    end

    event:FireClient(player, "node", {
        id = session.id,
        revision = session.revision,
        speaker = session.dialogue.speaker,
        text = node.text,
        choices = labels,
        focus = session.focus,
        waypoint = nodeWaypoint(node),
        waypointLabel = node.waypointLabel,
        waypointTrail = node.waypointTrail,
        clearWaypoint = nodeId == "ended" or nodeId == "complete",
        opensLocker = node.opensLocker,
        opensArmory = node.opensArmory,
        issuedWeapon = if node.opensArmory then duty.currentWeapon(player, session.character) else nil,
        ownedWeapons = if node.opensArmory then playerStats.getOwnedWeapons(player) else nil,
    })
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
    if sessions[player] then
        return
    end
    local inRange, position = canInteract(player, prompt, 0)
    if not inRange then
        return
    end

    local dialogueId = prompt:GetAttribute("DialogueId")
    local dialogue = type(dialogueId) == "string" and catalog[dialogueId]
    local npc = prompt:FindFirstAncestorOfClass("Model")
    local focus = npc and npc:FindFirstChild("Head")
    if not dialogue or not focus or not focus:IsA("BasePart") then
        return
    end
    if prompt.RequiresLineOfSight then
        local character = player.Character
        local head = character:FindFirstChild("Head")
        local origin = head and head:IsA("BasePart") and head.Position or character:GetPivot().Position
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = { character, npc }
        params.RespectCanCollide = true
        if workspace:Raycast(origin, position - origin, params) then
            return
        end
    end

    nextSessionId += 1
    local session = {
        id = nextSessionId,
        revision = 0,
        character = player.Character,
        prompt = prompt,
        focus = focus,
        dialogue = dialogue,
        nextChoiceAt = 0,
    }
    sessions[player] = session
    showNode(player, session, duty.startNode(player, dialogueId) or dialogue.start)
end)

event.OnServerEvent:Connect(function(player, action, id, revision, index)
    local session = sessions[player]
    if not session or id ~= session.id then
        return
    end
    if action == "cancel" then
        close(player, "cancelled")
        return
    end

    local now = os.clock()
    if action == "collectWeapon" then
        if not session.node.opensArmory or revision ~= session.revision or now < session.nextChoiceAt then
            return
        end
        if now >= session.deadline or player.Character ~= session.character
            or not canInteract(player, session.prompt, 3) then
            close(player, "unavailable")
            return
        end
        session.nextChoiceAt = now + CHOICE_INTERVAL
        session.deadline = now + SESSION_TIMEOUT
        local confirmed, result = duty.collectWeapon(player, session.character, index)
        event:FireClient(player, "weaponCollected", session.id, confirmed, result)
        return
    end
    if action == "equip" then
        if not session.node.opensLocker or revision ~= session.revision or now < session.nextChoiceAt then
            return
        end
        if now >= session.deadline or player.Character ~= session.character
            or not canInteract(player, session.prompt, 3) then
            close(player, "unavailable")
            return
        end
        if type(index) ~= "table" or #index == 0 or #index > #lockerCatalog.tabs then
            return
        end
        local seen = {}
        local pending = {}
        for key, itemId in index do
            local item = type(itemId) == "string" and lockerCatalog.byId[itemId]
            if type(key) ~= "number" or key % 1 ~= 0 or key < 1 or key > #index or not item or seen[item.slot] then
                return
            end
            seen[item.slot] = true
            if session.character:GetAttribute("Locker_" .. item.slot) ~= item.id then
                table.insert(pending, item)
            end
        end
        session.nextChoiceAt = now + CHOICE_INTERVAL
        session.deadline = now + SESSION_TIMEOUT
        local applied = equip(session.character, pending)
        event:FireClient(player, "equipped", session.id, applied, applied and index or nil)
        if applied and duty.finishUniform(player, session.character) then
            sendRoute(player, catalog.dispatch.nodes.armory)
        end
        return
    end
    local choices = session.node.choices
    if
        action ~= "choose"
        or revision ~= session.revision
        or now < session.nextChoiceAt
        or not choices
        or type(index) ~= "number"
        or index < 1
        or index > #choices
        or index % 1 ~= 0
    then
        return
    end

    if player.Character ~= session.character or not canInteract(player, session.prompt, 3) then
        close(player, "unavailable")
        return
    end
    if now >= session.deadline then
        close(player, "timeout")
        return
    end

    session.nextChoiceAt = now + CHOICE_INTERVAL
    local choice = choices[index]
    local nextNode = choice.nextNode
    if choice.action then
        nextNode = nodeActions[choice.action](player, session.character)
    end
    showNode(player, session, nextNode)
end)

radio.OnServerEvent:Connect(function(player, action, offeredMission)
    local character = player.Character
    if action ~= "accept" or not character or type(offeredMission) ~= "string"
        or (offeredMission == "entrance-check" and not waypointPosition("bennett")) then
        return
    end
    if duty.acceptDispatch(player, character, offeredMission) then
        sendRoute(player, if offeredMission == "hideout-clear"
            then { missionWaypoint = offeredMission, waypointLabel = "Hideout" }
            else { waypoint = "bennett", waypointLabel = "Entrance check" })
    end
end)

local elapsed = 0
RunService.Heartbeat:Connect(function(deltaTime)
    elapsed += deltaTime
    if elapsed < CHECK_INTERVAL then
        return
    end
    elapsed = 0

    local now = os.clock()
    for player, session in sessions do
        if now >= session.deadline then
            close(player, "timeout")
        elseif
            player.Character ~= session.character
            or not session.focus:IsDescendantOf(workspace)
            or not canInteract(player, session.prompt, 3)
        then
            close(player, "unavailable")
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    sessions[player] = nil
end)
