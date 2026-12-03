--!strict
-- Police ranks (patentes). `xp` is the total experience needed to reach the rank.
-- Shared contract: the server decides XP, the client only displays it.

export type Rank = { name: string, xp: number }
export type Standing = {
    index: number,
    rank: Rank,
    next: Rank?,
    xpIntoRank: number,
    xpForNext: number,
    progress: number, -- 0..1 toward the next rank, 1 at max rank
}

local RankCatalog = {}

RankCatalog.ranks = {
    { name = "Recruit", xp = 0 },
    { name = "Officer", xp = 1000 },
    { name = "Senior Officer", xp = 2500 },
    { name = "Sergeant", xp = 5000 },
    { name = "Lieutenant", xp = 9000 },
    { name = "Captain", xp = 15000 },
} :: { Rank }

function RankCatalog.standing(xp: number): Standing
    local ranks = RankCatalog.ranks
    xp = math.max(0, xp)

    local index = 1
    for i, rank in ranks do
        if xp >= rank.xp then
            index = i
        end
    end

    local rank = ranks[index]
    local next = ranks[index + 1]
    if not next then
        return { index = index, rank = rank, next = nil, xpIntoRank = xp - rank.xp, xpForNext = 0, progress = 1 }
    end

    local span = next.xp - rank.xp
    local into = xp - rank.xp
    return { index = index, rank = rank, next = next, xpIntoRank = into, xpForNext = span, progress = into / span }
end

return RankCatalog
