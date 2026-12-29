
--// NEBULA TEST PANEL
--// Roblox Studio - LocalScript
--// Place inside StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local settings = {
    FOV = 120,
    Smoothness = 5,
    TeamCheck = true,
    WallCheck = false,
    ESP = true,
    Chams = true
}

local gui = Instance.new("ScreenGui")
gui.Name = "NebulaTestPanel"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Main window
local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(520, 390)
main.Position = UDim2.new(0.5, -260, 0.5, -195)
main.BackgroundColor3 = Color3.fromRGB(16, 17, 25)
main.BorderSizePixel = 0
main.Parent = gui

Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = Color3.fromRGB(130, 85, 255)
stroke.Thickness = 1.5

-- Header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 55)
header.BackgroundColor3 = Color3.fromRGB(24, 25, 37)
header.BorderSizePixel = 0
header.Parent = main

Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 1, 0)
title.Position = UDim2.fromOffset(18, 0)
title.BackgroundTransparency = 1
title.Text = "NEBULA  |  TEST PANEL"
title.TextColor3 = Color3.fromRGB(190, 160, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

-- Close button
local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(35, 35)
close.Position = UDim2.new(1, -45, 0, 10)
close.Text = "×"
close.TextSize = 24
close.Font = Enum.Font.GothamBold
close.TextColor3 = Color3.new(1, 1, 1)
close.BackgroundColor3 = Color3.fromRGB(170, 55, 75)
close.Parent = header
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

-- Dragging
local dragging = false
local dragStart, startPos

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

game:GetService("UserInputService").InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Content
local content = Instance.new("Frame")
content.Position = UDim2.fromOffset(15, 70)
content.Size = UDim2.new(1, -30, 1, -85)
content.BackgroundTransparency = 1
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 10)
layout.Parent = content

local function makeLabel(text)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 25)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 200, 215)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = content
    return label
end

local function makeSlider(name, min, max, default, callback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 55)
    row.BackgroundColor3 = Color3.fromRGB(27, 28, 41)
    row.Parent = content
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -20, 0, 25)
    label.Position = UDim2.fromOffset(10, 3)
    label.BackgroundTransparency = 1
    label.Text = name .. ": " .. default
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.Gotham
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local slider = Instance.new("TextButton")
    slider.Size = UDim2.new(1, -20, 0, 8)
    slider.Position = UDim2.fromOffset(10, 35)
    slider.Text = ""
    slider.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
    slider.Parent = row
    Instance.new("UICorner", slider).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(145, 100, 255)
    fill.Parent = slider
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function update(x)
        local percent = math.clamp(
            (x - slider.AbsolutePosition.X) / slider.AbsoluteSize.X,
            0, 1
        )
        local value = math.floor(min + (max-min)*percent)
        fill.Size = UDim2.fromScale(percent, 1)
        label.Text = name .. ": " .. value
        callback(value)
    end

    slider.MouseButton1Down:Connect(function()
        update(game:GetService("UserInputService"):GetMouseLocation().X)
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            and game:GetService("UserInputService"):IsMouseButtonPressed(
                Enum.UserInputType.MouseButton1
            ) then
            if slider.Parent then
                local mouse = game:GetService("UserInputService"):GetMouseLocation()
                if mouse.Y >= slider.AbsolutePosition.Y - 15
                    and mouse.Y <= slider.AbsolutePosition.Y + 25 then
                    update(mouse.X)
                end
            end
        end
    end)
end

local function makeToggle(name, key)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 36)
    button.BackgroundColor3 = Color3.fromRGB(27, 28, 41)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.Gotham
    button.TextSize = 13
    button.Parent = content
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)

    local function refresh()
        button.Text = name .. "     " ..
            (settings[key] and "ON" or "OFF")
        button.BackgroundColor3 = settings[key]
            and Color3.fromRGB(76, 48, 125)
            or Color3.fromRGB(27, 28, 41)
    end

    refresh()

    button.MouseButton1Click:Connect(function()
        settings[key] = not settings[key]
        refresh()
    end)
end

makeLabel("VISUAL SETTINGS")

makeSlider("FOV", 30, 300, settings.FOV, function(v)
    settings.FOV = v
end)

makeSlider("Smoothness", 1, 20, settings.Smoothness, function(v)
    settings.Smoothness = v
end)

makeToggle("Team Check", "TeamCheck")
makeToggle("Wall Check", "WallCheck")
makeToggle("NPC ESP", "ESP")
makeToggle("NPC Chams", "Chams")

-- FOV visual circle
local circle = Instance.new("Frame")
circle.AnchorPoint = Vector2.new(0.5, 0.5)
circle.BackgroundTransparency = 1
circle.BorderSizePixel = 0
circle.Parent = gui

local circleStroke = Instance.new("UIStroke")
circleStroke.Color = Color3.fromRGB(160, 110, 255)
circleStroke.Thickness = 1.5
circleStroke.Parent = circle

Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

-- NPC visual testing
local highlights = {}

local function isNPC(model)
    return model:IsA("Model")
        and model:FindFirstChildOfClass("Humanoid")
        and not Players:GetPlayerFromCharacter(model)
end

local function updateVisuals()
    for _, model in ipairs(workspace:GetDescendants()) do
        if isNPC(model) then
            local highlight = highlights[model]

            if settings.ESP or settings.Chams then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Adornee = model
                    highlight.FillColor = Color3.fromRGB(145, 90, 255)
                    highlight.OutlineColor = Color3.fromRGB(210, 185, 255)
                    highlight.Parent = gui
                    highlights[model] = highlight
                end

                highlight.Enabled = settings.ESP or settings.Chams
                highlight.FillTransparency = settings.Chams and 0.5 or 1
                highlight.OutlineTransparency = settings.ESP and 0 or 1
            elseif highlight then
                highlight:Destroy()
                highlights[model] = nil
            end
        end
    end

    for model, highlight in pairs(highlights) do
        if not model.Parent then
            highlight:Destroy()
            highlights[model] = nil
        end
    end
end

RunService.RenderStepped:Connect(function()
    if not gui.Parent then return end

    local viewport = camera.ViewportSize
    circle.Size = UDim2.fromOffset(settings.FOV * 2, settings.FOV * 2)
    circle.Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2)
end)

task.spawn(function()
    while gui.Parent do
        updateVisuals()
        task.wait(0.5)
    end
end)

print("NEBULA TEST PANEL LOADED")
