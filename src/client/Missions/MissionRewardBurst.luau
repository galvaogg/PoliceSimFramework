local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local UI = script.Parent.Parent.UI
local RewardTiming = require(UI.RewardTiming)
local Theme = require(UI.Theme)
local create = Vide.create

return function(cash, xp, dismiss)
    local running = Vide.source(0)
    local started = os.clock()
    local reduced = GuiService.ReducedMotionEnabled
    local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local frame = RunService.RenderStepped:Connect(function()
        local elapsed = os.clock() - started
        if elapsed >= RewardTiming.xpArrival + 0.18 then
            dismiss()
        else
            running(elapsed)
        end
    end)
    Vide.cleanup(frame)

    local function amount(name, read, format, y, size, tint, glow, targetPanel, targetName, flightAt, arrival)
        local start = Vector2.new(0.5, y)
        local function flight()
            return math.clamp((running() - flightAt) / (arrival - flightAt), 0, 1)
        end
        local function position()
            local progress = flight()
            local hud = playerGui and playerGui:FindFirstChild("PlayerHudGui")
            local scaled = hud and hud:FindFirstChild("Scaled")
            local panel = scaled and scaled:FindFirstChild(targetPanel)
            local target = panel and panel:FindFirstChild(targetName, true)
            if reduced or progress == 0 or not target or not target:IsA("GuiObject") then
                return UDim2.fromScale(start.X, start.Y)
            end
            local endpoint = (target.AbsolutePosition + target.AbsoluteSize * 0.5) / workspace.CurrentCamera.ViewportSize
            local eased = TweenService:GetValue(progress, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
            local point = start:Lerp(endpoint, eased) + Vector2.new(0, -0.065 * math.sin(math.pi * eased))
            return UDim2.fromScale(point.X, point.Y)
        end

        return create("CanvasGroup")({
            Name = name,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = position,
            Size = UDim2.new(0.87, 0, 0, size + 32),
            BackgroundTransparency = 1,
            GroupTransparency = function()
                return math.max(1 - math.clamp(running() * 9, 0, 1), math.clamp((flight() - 0.78) / 0.22, 0, 1))
            end,
            create("UISizeConstraint")({ MaxSize = Vector2.new(420, size + 32) }),
            create("UIScale")({
                Scale = function()
                    if reduced then
                        return 1
                    end
                    local pop = TweenService:GetValue(math.clamp(running() / 0.38, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    return (0.74 + 0.26 * pop) * (1 - 0.58 * flight())
                end,
            }),
            if reduced then nil else create("ImageLabel")({
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(0.96, 1),
                Image = Theme.textures.light,
                ImageColor3 = glow,
                ImageTransparency = 0.34,
            }),
            create("TextLabel")({
                Name = "Amount",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = function()
                    local count = if reduced then 1 else math.clamp((running() - 0.04) / 0.59, 0, 1)
                    return format:format(math.round((read() or 0) * count))
                end,
                TextScaled = true,
                FontFace = Theme.fonts.bold,
                TextColor3 = tint,
                ZIndex = 2,
                create("UITextSizeConstraint")({ MaxTextSize = size }),
                create("UIStroke")({
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                    Color = Theme.color.surface.dialog,
                    Thickness = 3,
                }),
            }),
        })
    end

    return create("Frame")({
        Name = "MissionRewardBurst",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        amount("CashAward", cash, "+$%d", 0.32, 90, Theme.color.feedback.success, Theme.color.accent.primary,
            "Cash", "Amount", RewardTiming.cashFlight, RewardTiming.cashArrival),
        amount("XpAward", xp, "+%d XP", 0.43, 64, Theme.color.text.primary, Theme.color.accent.secondary,
            "Profile", "Progress", RewardTiming.xpFlight, RewardTiming.xpArrival),
    })
end
