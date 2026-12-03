--!strict
-- Player HUD: the interface that is always on screen. Profile card with rank at the top left,
-- cash at the top right. PlayerHud(parent, makeData) where makeData runs inside the Vide root
-- (see src/client/PlayerHud/PlayerHudData.luau).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local mountScreen = require(script.Parent.Parent.MountScreen)
local Motion = require(script.Parent.Parent.Motion)
local Responsive = require(script.Parent.Parent.Responsive)
local Theme = require(script.Parent.Parent.Theme)
local CashPlate = require(script.Parent.Parent.Components.CashPlate)
local ProfileCard = require(script.Parent.Parent.Components.ProfileCard)
local create = Vide.create

local MARGIN = 48
local SLIDE = 80

export type Data = {
    name: string,
    userId: number,
    cash: () -> number,
    onDuty: () -> boolean,
    standing: () -> { rank: { name: string }, next: { name: string }?, xpIntoRank: number, xpForNext: number, progress: number },
}

local function formatNumber(value: number): string
    local grouped = tostring(math.round(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
    return if grouped:sub(1, 1) == "," then grouped:sub(2) else grouped
end

return function(parent: Instance, makeData: () -> Data)
    return mountScreen(function()
        local data = makeData()

        local avatar = Vide.source("")
        local alive = true
        Vide.cleanup(function()
            alive = false
        end)
        task.spawn(function()
            local ok, image = pcall(
                Players.GetUserThumbnailAsync,
                Players,
                data.userId,
                Enum.ThumbnailType.HeadShot,
                Enum.ThumbnailSize.Size150x150
            )
            if ok and alive then
                avatar(image)
            end
        end)

        -- Both groups slide in from their screen edge once, then stay put.
        local slide = Motion.spring(0, Theme.motion.slow, 1)

        return create("ScreenGui")({
            Name = "PlayerHudGui",
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 4,
            Responsive.container({
                create("Frame")({
                    Name = "Profile",
                    Position = function()
                        return UDim2.fromOffset(MARGIN - SLIDE * slide(), MARGIN)
                    end,
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    ProfileCard({
                        name = data.name,
                        avatar = avatar,
                        onDuty = data.onDuty,
                        rank = function()
                            return data.standing().rank.name
                        end,
                        xpText = function()
                            local standing = data.standing()
                            if not standing.next then
                                return "MAX RANK"
                            end
                            return `{formatNumber(standing.xpIntoRank)} / {formatNumber(standing.xpForNext)} XP`
                        end,
                        progress = function()
                            return data.standing().progress
                        end,
                    }),
                }),
                create("Frame")({
                    Name = "Cash",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = function()
                        return UDim2.new(1, -MARGIN + SLIDE * slide(), 0, MARGIN)
                    end,
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    CashPlate({ cash = data.cash }),
                }),
            }),
        })
    end, parent)
end
