local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Vide = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Vide"))
local mountScreen = require(script.Parent.Parent.UI.MountScreen)
local UISounds = require(script.Parent.Parent.UI.UISounds)
local Theme = require(script.Parent.Parent.UI.Theme)
local Motion = require(script.Parent.Parent.UI.Motion)
local Responsive = require(script.Parent.Parent.UI.Responsive)
local Button = require(script.Parent.Parent.UI.Components.Button)
local Text = require(script.Parent.Parent.UI.Components.Text)
local Textures = require(script.Parent.Parent.UI.Components.Textures)
local create = Vide.create
local GRAPHEME_DELAY = 0.025
local AUDIBLE_GRAPHEMES_PER_TICK = 3
local SLIDE_DISTANCE = 40

local color = Theme.color
local space = Theme.space

-- Siren wide bar: red/blue edge stripe, textured backdrop, speaker, typed line, then any
-- number of replies that wrap onto extra rows. A single reply is the primary action.
-- The bar slides up and fades in, follows the content height smoothly, and fades out on close.
return function(playerGui, state, choose, cancel)
    return mountScreen(function()
        local visibleGraphemes = Vide.source(-1)
        Vide.effect(function()
            local node = state()
            if not node then
                visibleGraphemes(-1)
                return
            end

            visibleGraphemes(0)
            local typing = task.defer(function()
                local shown, audible = 0, 0
                for first, last in utf8.graphemes(node.text) do
                    if visibleGraphemes() == -1 then
                        return
                    end
                    shown += 1
                    visibleGraphemes(shown)
                    if string.sub(node.text, first, last):find("%S") then
                        audible += 1
                        if audible % AUDIBLE_GRAPHEMES_PER_TICK == 1 then
                            UISounds.play("typewriter")
                        end
                    end
                    task.wait(GRAPHEME_DELAY)
                end
                visibleGraphemes(-1)
            end)
            Vide.cleanup(function()
                if coroutine.status(typing) == "suspended" then
                    task.cancel(typing)
                end
                UISounds.stop("typewriter")
            end)
        end)

        -- Keep rendering the last node while the bar fades out, so it never flashes empty.
        local lastNode = Vide.source(nil)
        Vide.effect(function()
            local node = state()
            if node then
                lastNode(node)
            end
        end)

        local open = Motion.spring(function()
            return state() ~= nil and 1 or 0
        end, Theme.motion.slow)

        -- The panel follows the measured content height instead of AutomaticSize, because
        -- scale-sized decoration (stripe, textures) would otherwise inflate an auto-sized frame.
        local contentHeight = Vide.source(160)
        local panelHeight = Motion.spring(contentHeight, Theme.motion.base)
        local choicesWidth = Vide.source(960)

        local function choiceCount()
            local node = lastNode()
            return node and node.choices and #node.choices or 0
        end

        return create("ScreenGui")({
            Name = "DialogueGui",
            ResetOnSpawn = false,
            DisplayOrder = 10,
            Enabled = function()
                return state() ~= nil or open() > 0.01
            end,
            Responsive.container({
                create("CanvasGroup")({
                    Name = "DialoguePanel",
                    AnchorPoint = Vector2.new(0.5, 1),
                    Position = function()
                        return UDim2.new(0.5, 0, 1, -32 + (1 - open()) * SLIDE_DISTANCE)
                    end,
                    Size = function()
                        return UDim2.new(1, -32, 0, panelHeight())
                    end,
                    GroupTransparency = function()
                        return 1 - math.clamp(open(), 0, 1)
                    end,
                    BackgroundColor3 = color.surface.dialog,
                    BorderSizePixel = 0,
                    create("UISizeConstraint")({ MaxSize = Vector2.new(960, 900) }),
                    create("UIStroke")({
                        Thickness = Theme.stroke,
                        Color = color.border.default,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    }),
                    Textures.backdrop({ halftone = 0.14, speedlines = 0.06, glow = true }),
                    create("Frame")({
                        Name = "Stripe",
                        Size = UDim2.new(0, 12, 1, 0),
                        BackgroundTransparency = 1,
                        ZIndex = 1,
                        create("Frame")({
                            Name = "Red",
                            Size = UDim2.fromScale(1, 0.5),
                            BackgroundColor3 = color.accent.primary,
                            BorderSizePixel = 0,
                        }),
                        create("Frame")({
                            Name = "Blue",
                            Position = UDim2.fromScale(0, 0.5),
                            Size = UDim2.fromScale(1, 0.5),
                            BackgroundColor3 = color.accent.secondary,
                            BorderSizePixel = 0,
                        }),
                    }),
                    create("Frame")({
                        Name = "Content",
                        Position = UDim2.fromOffset(12, 0),
                        Size = UDim2.new(1, -12, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        ZIndex = 1,
                        Responsive.measure(function(size: Vector2)
                            contentHeight(size.Y)
                        end),
                        create("UIPadding")({
                            PaddingTop = UDim.new(0, space.lg + 2),
                            PaddingBottom = UDim.new(0, space.lg + 2),
                            PaddingLeft = UDim.new(0, space.xl),
                            PaddingRight = UDim.new(0, space.xl),
                        }),
                        create("UIListLayout")({
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, space.sm),
                        }),
                        Text("dialogueSpeaker", {
                            name = "Speaker",
                            layoutOrder = 1,
                            wrap = true,
                            text = function()
                                local node = lastNode()
                                return node and node.speaker or ""
                            end,
                        }),
                        create("TextButton")({
                            Name = "DialogueLine",
                            Text = function()
                                local node = lastNode()
                                return node and node.text or ""
                            end,
                            LayoutOrder = 2,
                            Size = UDim2.new(1, 0, 0, 0),
                            AutomaticSize = Enum.AutomaticSize.Y,
                            BackgroundTransparency = 1,
                            AutoButtonColor = false,
                            TextColor3 = color.text.primary,
                            FontFace = Theme.text.dialogueBody.font,
                            TextSize = Theme.text.dialogueBody.size,
                            TextWrapped = true,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            MaxVisibleGraphemes = visibleGraphemes,
                            Activated = function()
                                if visibleGraphemes() ~= -1 then
                                    visibleGraphemes(-1)
                                    UISounds.stop("typewriter")
                                    UISounds.play("activate")
                                end
                            end,
                        }),
                        create("Frame")({
                            Name = "Choices",
                            LayoutOrder = 3,
                            Size = UDim2.new(1, 0, 0, 0),
                            AutomaticSize = Enum.AutomaticSize.Y,
                            BackgroundTransparency = 1,
                            Responsive.measure(function(size: Vector2)
                                if size.X > 0 then
                                    choicesWidth(size.X)
                                end
                            end),
                            create("UIListLayout")({
                                FillDirection = Enum.FillDirection.Horizontal,
                                Wraps = true,
                                SortOrder = Enum.SortOrder.LayoutOrder,
                                VerticalAlignment = Enum.VerticalAlignment.Center,
                                Padding = UDim.new(0, space.md),
                            }),
                            Vide.indexes(function()
                                local node = lastNode()
                                return node and node.choices or {}
                            end, function(label, index)
                                local button = Button({
                                    name = "DialogueButton",
                                    text = label,
                                    layoutOrder = index,
                                    textSize = Theme.text.dialogueChoice.size,
                                    maxWidth = choicesWidth,
                                    variant = function()
                                        return choiceCount() == 1 and "primary" or "secondary"
                                    end,
                                    activated = function()
                                        choose(index)
                                    end,
                                })
                                Vide.cleanup(button)
                                return button
                            end),
                            Button({
                                name = "DialogueCancel",
                                variant = "ghost",
                                layoutOrder = 100,
                                textSize = Theme.text.dialogueCancel.size,
                                maxWidth = choicesWidth,
                                text = function()
                                    return choiceCount() == 0 and "End" or "Leave conversation"
                                end,
                                activated = cancel,
                            }),
                        }),
                    }),
                }),
            }, "Scaled"),
        })
    end, playerGui)
end
