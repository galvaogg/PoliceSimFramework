local CollectionService = game:GetService("CollectionService")
local Theme = require(script.Parent.Parent.UI.Theme)

local UP = Vector3.yAxis
local HORIZONTAL = Vector3.new(1, 0, 1)
local RIG_TAG = "LockerGuideRig"
local RED = ColorSequence.new(Theme.color.accent.primary)
local BLUE = ColorSequence.new(Theme.color.accent.secondary)

local function findBeam(parent, name)
    local beam = parent:FindFirstChild(name)
    return if beam and beam:IsA("Beam") and beam.Attachment0 and beam.Attachment1 then beam else nil
end

local function frame(position, axis)
    local right = axis.Unit
    local back = right:Cross(UP).Unit
    return CFrame.fromMatrix(position, right, back:Cross(right), back)
end

local function curve(beam, start, pull, approach, target, offset)
    beam.Attachment0.WorldCFrame = frame(start + offset, pull - start)
    beam.Attachment1.WorldCFrame = frame(target + offset * 0.25, target - approach)
    beam.CurveSize0 = (pull - start).Magnitude
    beam.CurveSize1 = (target - approach).Magnitude
    beam.Enabled = true
end

return function()
    local rig = CollectionService:GetTagged(RIG_TAG)[1]
    local lanes = rig and rig:FindFirstChild("Lanes")
    local markers = rig and rig:FindFirstChild("Chevrons")
    local redLane = lanes and findBeam(lanes, "Red")
    local blueLane = lanes and findBeam(lanes, "Blue")
    if not (rig and rig:IsDescendantOf(workspace) and redLane and blueLane and markers) then
        return
    end

    redLane.Color = RED
    blueLane.Color = BLUE
    local chevrons = {}
    for _, marker in markers:GetChildren() do
        local red = findBeam(marker, "Red")
        local blue = findBeam(marker, "Blue")
        if red and blue and red.Attachment1 == blue.Attachment1 then
            red.Color = RED
            blue.Color = BLUE
            table.insert(chevrons, { red = red, blue = blue })
        end
    end

    local phase = 0
    local position
    return function(origin, destination, deltaTime, blend)
        if not origin then
            position = nil
            redLane.Enabled = false
            blueLane.Enabled = false
            for _, arrow in chevrons do
                arrow.red.Enabled = false
                arrow.blue.Enabled = false
            end
            return
        end

        position = if position then position:Lerp(origin, blend) else origin
        local flat = (destination - position) * HORIZONTAL
        local range = flat.Magnitude
        local direction = if range > 0.001 then flat.Unit else Vector3.zAxis
        local side = UP:Cross(direction)
        local start = position + direction * math.min(2.2, range * 0.25) - UP * 1.75
        local target = destination - UP * 1.35
        local span = target - start
        local bow = -side * math.clamp(range * 0.16, 0.6, 6)
        local pull = start + span * 0.31 + bow
        local approach = start + span * 0.69 + bow * 0.7
        curve(redLane, start, pull, approach, target, side * 0.17)
        curve(blueLane, start, pull, approach, target, -side * 0.17)

        phase = (phase + deltaTime * math.clamp(11 / math.max(range, 1), 0.17, 1.5)) % 1
        local count = math.min(#chevrons, math.max(2, math.floor(range / 3.2)))
        for index, arrow in chevrons do
            local active = index <= count
            if active then
                local t = (phase + (index - 1) / count) % 1
                local u = 1 - t
                local point = start * u ^ 3 + pull * (3 * u * u * t) + approach * (3 * u * t * t) + target * t ^ 3
                local heading = (
                    (pull - start) * (u * u)
                    + (approach - pull) * (2 * u * t)
                    + (target - approach) * (t * t)
                ).Unit
                local wing = UP:Cross(heading) * 0.65
                local tip = point + UP * 0.18 + heading * 0.42
                local tail = point + UP * 0.18 - heading * 0.37
                local fade = 1 - math.min(t / 0.13, u / 0.13, 1)
                arrow.red.Attachment0.WorldPosition = tail + wing
                arrow.blue.Attachment0.WorldPosition = tail - wing
                arrow.red.Attachment1.WorldPosition = tip
                arrow.red.LocalTransparencyModifier = fade
                arrow.blue.LocalTransparencyModifier = fade
            end
            arrow.red.Enabled = active
            arrow.blue.Enabled = active
        end
    end
end
