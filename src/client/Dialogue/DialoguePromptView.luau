local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local packages = ReplicatedStorage:WaitForChild("Packages")
local Trove = require(packages:WaitForChild("Trove"))
local Vide = require(packages:WaitForChild("Vide"))
local create = Vide.create
local Theme = require(script.Parent.Parent.UI.Theme)
local Text = require(script.Parent.Parent.UI.Components.Text)
local requiresDuty = require(ReplicatedStorage.Shared.StationAccess)

local PROMPT_TAG = "DialoguePrompt"
local REST_ANGLE = 45
local CENTER = Vector2.new(0.5, 0.5)
local CENTER_POSITION = UDim2.fromScale(0.5, 0.5)
local glyphSize = UDim2.fromOffset(Theme.space.xl, Theme.space.xl)

local function makeRing()
    local size = Theme.space.xxl + Theme.space.md
    local arm = Theme.space.md
    local corners = {}
    for _, x in { 0, 1 } do
        for _, y in { 0, 1 } do
            local tint = if x == y then Theme.color.accent.primary else Theme.color.accent.secondary
            table.insert(
                corners,
                create("Frame")({
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(x, y),
                    Position = UDim2.fromScale(x, y),
                    Size = UDim2.fromOffset(arm, arm),
                    create("Frame")({
                        BorderSizePixel = 0,
                        BackgroundColor3 = tint,
                        AnchorPoint = Vector2.new(x, y),
                        Position = UDim2.fromScale(x, y),
                        Size = UDim2.fromOffset(arm, Theme.stroke),
                    }),
                    create("Frame")({
                        BorderSizePixel = 0,
                        BackgroundColor3 = tint,
                        AnchorPoint = Vector2.new(x, y),
                        Position = UDim2.fromScale(x, y),
                        Size = UDim2.fromOffset(Theme.stroke, arm),
                    }),
                })
            )
        end
    end

    return create("Frame")({
        Name = "HoldRing",
        BackgroundTransparency = 1,
        AnchorPoint = CENTER,
        Position = CENTER_POSITION,
        Rotation = REST_ANGLE,
        Size = UDim2.fromOffset(size, size),
        corners,
    })
end

local function makeGlyph(prompt, inputType)
    if inputType == Enum.ProximityPromptInputType.Gamepad then
        local image = UserInputService:GetImageForKeyCode(prompt.GamepadKeyCode)
        if image ~= "" then
            return create("ImageLabel")({
                Name = "GamepadGlyph",
                BackgroundTransparency = 1,
                AnchorPoint = CENTER,
                Position = CENTER_POSITION,
                Size = glyphSize,
                Image = image,
                ScaleType = Enum.ScaleType.Fit,
            })
        end
    elseif inputType == Enum.ProximityPromptInputType.Touch then
        return create("Frame")({
            Name = "TouchGlyph",
            BackgroundTransparency = 1,
            AnchorPoint = CENTER,
            Position = CENTER_POSITION,
            Size = UDim2.fromOffset(Theme.space.lg, Theme.space.lg),
            create("UIStroke")({ Color = Theme.color.text.primary, Thickness = Theme.stroke }),
            create("Frame")({
                BorderSizePixel = 0,
                BackgroundColor3 = Theme.color.text.primary,
                AnchorPoint = CENTER,
                Position = CENTER_POSITION,
                Size = UDim2.fromOffset(Theme.space.xs, Theme.space.xs),
            }),
        })
    end

    local key = if inputType == Enum.ProximityPromptInputType.Gamepad
        then prompt.GamepadKeyCode
        else prompt.KeyboardKeyCode
    local label = UserInputService:GetStringForKeyCode(key)
    return Text("button", {
        name = "KeyGlyph",
        text = if label ~= "" then label else key.Name:gsub("^Button", ""),
        size = UDim2.fromScale(1, 1),
        align = Enum.TextXAlignment.Center,
    })
end

return function(playerGui, dialogueState)
    local trove = Trove.new()
    local active = {}
    local player = Players.LocalPlayer
    local onDuty = Vide.source(player:GetAttribute("DutyStatus") ~= nil)
    trove:Connect(player:GetAttributeChangedSignal("DutyStatus"), function()
        onDuty(player:GetAttribute("DutyStatus") ~= nil)
    end)

    trove:Connect(ProximityPromptService.PromptShown, function(prompt, inputType)
        if prompt.Style ~= Enum.ProximityPromptStyle.Custom or not prompt:HasTag(PROMPT_TAG) then
            return
        end

        if active[prompt] then
            trove:Remove(active[prompt])
        end
        local scope = trove:Extend()
        active[prompt] = scope

        local ring = makeRing()
        local glyph = makeGlyph(prompt, inputType)
        glyph.ZIndex = 2
        local fill = create("Frame")({
            Name = "HoldFill",
            BorderSizePixel = 0,
            BackgroundColor3 = Theme.color.accent.secondary,
            BackgroundTransparency = 0.35,
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 0),
        })
        local scale = create("UIScale")({ Scale = 1 })
        local target = create("TextButton")({
            Name = "PromptTarget",
            Text = "",
            BorderSizePixel = 0,
            AnchorPoint = CENTER,
            Position = CENTER_POSITION,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Selectable = false,
            scale,
            create("Frame")({
                Name = "Keycap",
                BorderSizePixel = 0,
                BackgroundColor3 = Theme.color.surface.dialog,
                AnchorPoint = CENTER,
                Position = CENTER_POSITION,
                Size = UDim2.fromOffset(Theme.space.xxl, Theme.space.xxl),
                create("UIStroke")({ Color = Theme.color.border.default, Thickness = Theme.stroke }),
                fill,
                glyph,
            }),
            ring,
        })
        local size = Theme.space.huge + Theme.space.lg
        local unmount, gui = Vide.root(function()
            return create("BillboardGui")({
                Name = "DialogueProximityPrompt",
                Adornee = prompt.Parent,
                Size = UDim2.fromOffset(size, size),
                SizeOffset = Vector2.new(prompt.UIOffset.X / size, -prompt.UIOffset.Y / size),
                AlwaysOnTop = true,
                Active = true,
                LightInfluence = 0,
                Enabled = function()
                    return dialogueState() == nil and (not requiresDuty(prompt:GetAttribute("DialogueId")) or onDuty())
                end,
                target,
            })
        end)

        local pointer
        local function releasePointer()
            if pointer then
                pointer = nil
                prompt:InputHoldEnd()
            end
        end

        local progress = scope:Add(Instance.new("NumberValue"))
        scope:Connect(progress.Changed, function(value)
            ring.Rotation = REST_ANGLE + value * 360
            fill.Size = UDim2.fromScale(1, value)
        end)

        local progressTween
        local scaleTween
        local function setHolding(holding)
            if progressTween then
                progressTween:Cancel()
                progressTween:Destroy()
                progressTween = nil
            end
            progress.Value = 0
            if holding then
                progressTween = TweenService:Create(
                    progress,
                    TweenInfo.new(prompt.HoldDuration, Enum.EasingStyle.Linear),
                    { Value = 1 }
                )
                progressTween:Play()
            end
            if scaleTween then
                scaleTween:Cancel()
                scaleTween:Destroy()
            end
            scaleTween = TweenService:Create(
                scale,
                TweenInfo.new(Theme.motion.fast, Enum.EasingStyle.Quad),
                { Scale = if holding then 1.18 else 1 }
            )
            scaleTween:Play()
        end

        scope:Connect(prompt.PromptButtonHoldBegan, function(player)
            if player == Players.LocalPlayer and gui.Enabled and prompt.HoldDuration > 0 then
                setHolding(true)
            end
        end)
        scope:Connect(prompt.PromptButtonHoldEnded, function(player)
            if player == Players.LocalPlayer then
                setHolding(false)
            end
        end)
        scope:Connect(target.InputBegan, function(input)
            local isPointer = input.UserInputType == Enum.UserInputType.Touch
                or (input.UserInputType == Enum.UserInputType.MouseButton1 and prompt.ClickablePrompt)
            if isPointer and not pointer then
                pointer = input
                prompt:InputHoldBegin()
            end
        end)
        scope:Connect(UserInputService.InputEnded, function(input)
            if input == pointer then
                releasePointer()
            end
        end)
        scope:Connect(UserInputService.WindowFocusReleased, releasePointer)
        scope:Connect(gui:GetPropertyChangedSignal("Enabled"), function()
            if not gui.Enabled then
                releasePointer()
                setHolding(false)
            end
        end)
        scope:Add(function()
            active[prompt] = nil
            releasePointer()
            if progressTween then
                progressTween:Destroy()
            end
            if scaleTween then
                scaleTween:Destroy()
            end
            unmount()
            gui:Destroy()
        end)
        gui.Parent = playerGui
    end)

    trove:Connect(ProximityPromptService.PromptHidden, function(prompt)
        if active[prompt] then
            trove:Remove(active[prompt])
        end
    end)

    return function()
        trove:Destroy()
    end
end
