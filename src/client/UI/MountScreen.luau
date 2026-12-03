--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))

return function(render: () -> ScreenGui, parent: Instance): () -> ()
    local unmount, gui = Vide.root(render)
    gui.Parent = parent

    local mounted = true
    return function()
        if mounted then
            mounted = false
            unmount()
            gui:Destroy()
        end
    end
end
