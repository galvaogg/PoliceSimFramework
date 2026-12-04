local ContentProvider = game:GetService("ContentProvider")
local SoundService = game:GetService("SoundService")

local interfaceTick = "rbxasset://sounds/volume_slider.ogg"
local rewardPing = "rbxasset://sounds/electronicpingshort.wav"
local cues = {
    focus = { asset = interfaceTick, volume = 0.08, speed = 1.65, cooldown = 0.10 },
    activate = { asset = interfaceTick, volume = 0.19, speed = 1.15 },
    open = { asset = interfaceTick, volume = 0.16, speed = 1.35 },
    close = { asset = interfaceTick, volume = 0.13, speed = 0.90 },
    typewriter = { asset = interfaceTick, volume = 0.10, speed = 1.45 },
    dispatch = { asset = interfaceTick, volume = 0.24, speed = 0.75 },
    reject = { asset = "rbxasset://sounds/switch.wav", volume = 0.29, speed = 0.71 },
    rewardBass = { asset = "rbxasset://sounds/bass.wav", volume = 0.45, speed = 1.11 },
    rewardLow = { asset = rewardPing, volume = 0.76, speed = 0.86 },
    rewardMid = { asset = rewardPing, volume = 0.68, speed = 1.08 },
    rewardHigh = { asset = rewardPing, volume = 0.78, speed = 1.30 },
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

task.spawn(function()
    ContentProvider:PreloadAsync({ sounds.rewardBass, sounds.rewardLow, sounds.rewardMid, sounds.rewardHigh })
end)

local UISounds = {}
local radioVoice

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

function UISounds.playDispatch()
    UISounds.play("dispatch")
    if not radioVoice then
        local voice = Instance.new("AudioTextToSpeech")
        voice.Name = "DispatchVoice"
        voice.VoiceId = "4"
        voice.AutoLocalize = false
        voice.Text = "Dispatch to patrol. New call incoming. Check your radio."
        voice.Volume = 0.55
        voice.Parent = group

        local output = Instance.new("AudioDeviceOutput")
        output.Parent = group
        local wire = Instance.new("Wire")
        wire.SourceInstance = voice
        wire.TargetInstance = output
        wire.Parent = group
        radioVoice = voice
    end
    radioVoice.TimePosition = 0
    radioVoice:Play()
end

function UISounds.playMissionReward()
    task.spawn(function()
        local deadline = os.clock() + 0.9
        while not sounds.rewardLow.IsLoaded and os.clock() < deadline do
            task.wait()
        end
        if not sounds.rewardLow.IsLoaded then
            UISounds.play(if sounds.rewardBass.IsLoaded then "rewardBass" else "activate")
            return
        end
        UISounds.play("rewardBass")
        UISounds.play("rewardLow")
        task.delay(0.12, UISounds.play, "rewardMid")
        task.delay(0.24, UISounds.play, "rewardHigh")
    end)
end

return UISounds
