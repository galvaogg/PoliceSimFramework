--!strict
-- Motion.spring(goal, period?, from?): a smooth, critically damped (no overshoot) animated
-- value. goal may be a plain value or a function over Vide sources; works with numbers,
-- Color3, UDim2 and Vector2. Pass `from` to animate in from that value on creation.
-- Vide steps springs by itself on Heartbeat, so nothing else needs to be connected.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local Theme = require(script.Parent.Theme)

local Motion = {}

function Motion.spring(goal: any, period: number?, from: any?): () -> any
    local value = Vide.spring(function()
        return Vide.read(goal)
    end, period or Theme.motion.base, 1)
    if from ~= nil then
        value(from)
    end
    return value
end

return Motion
