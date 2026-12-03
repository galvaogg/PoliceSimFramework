local SoundService = game:GetService("SoundService")

local interfaceTick = "rbxasset://sounds/volume_slider.ogg"
local cues = {
    focus = { asset = interfaceTick, volume = 0.08, speed = 1.65, cooldown = 0.10 },
    activate = { asset = interfaceTick, volume = 0.19, speed = 1.15 },
    open = { asset = interfaceTick, volume = 0.16, speed = 1.35 },
    close = { asset = interfaceTick, volume = 0.13, speed = 0.90 },
    typewriter = { asset = interfaceTick, volume = 0.10, speed = 1.45 },
}

local group = Instance.new("SoundGroup")
group.Name = "UISFX"
group.Parent = SoundService
script.Destroying:Once(function()
    group:Destroy()
end)

local sounds = {}
local lastPlayed = {}
for name, cue in cues do
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = cue.asset
    sound.Volume = cue.volume
    sound.PlaybackSpeed = cue.speed
    sound.SoundGroup = group
    sound.Parent = group
    sounds[name] = sound
end

local UISounds = {}

function UISounds.play(name)
    local cue = assert(cues[name], `Unknown UI sound cue: {name}`)
    local sound = sounds[name]
    if not sound.IsLoaded then
        return
    end

    local now = os.clock()
    if cue.cooldown and lastPlayed[name] and now - lastPlayed[name] < cue.cooldown then
        return
    end

    lastPlayed[name] = now
    sound.TimePosition = 0
    sound:Play()
end

function UISounds.stop(name)
    assert(sounds[name], `Unknown UI sound cue: {name}`):Stop()
end

return UISounds
