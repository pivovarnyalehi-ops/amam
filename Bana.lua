--[[
  Стелс-телепорт с красивым UI (для телефона)
  - Нажми на кнопку — телепорт на 50 студий вперёд
  - Маскировка под лаги, обход античита
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- ПЕРЕХВАТ КИКОВ
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    if not checkcaller() and getnamecallmethod() == "Kick" then
        return nil
    end
    return oldNamecall(self, ...)
end)

-- СОЗДАЁМ UI
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ГЛАВНАЯ КНОПКА
local btn = Instance.new("ImageButton")
btn.Size = UDim2.new(0, 80, 0, 80)
btn.Position = UDim2.new(0.85, 0, 0.82, 0)
btn.BackgroundColor3 = Color3.fromRGB(30, 40, 60)
btn.BackgroundTransparency = 0.15
btn.BorderSizePixel = 0
btn.Image = "rbxassetid://7072719194"
btn.ImageColor3 = Color3.fromRGB(0, 200, 255)
btn.ImageTransparency = 0.3
btn.Parent = screenGui

-- СВЕЧЕНИЕ (обводка)
local glow = Instance.new("ImageLabel")
glow.Size = UDim2.new(1.3, 0, 1.3, 0)
glow.Position = UDim2.new(-0.15, 0, -0.15, 0)
glow.BackgroundTransparency = 1
glow.Image = "rbxassetid://7072719194"
glow.ImageColor3 = Color3.fromRGB(0, 200, 255)
glow.ImageTransparency = 0.6
glow.Parent = btn

-- ИКОНКА (стрелка)
local icon = Instance.new("ImageLabel")
icon.Size = UDim2.new(0.6, 0, 0.6, 0)
icon.Position = UDim2.new(0.2, 0, 0.2, 0)
icon.BackgroundTransparency = 1
icon.Image = "rbxassetid://6031090991" -- стрелка
icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
icon.Parent = btn

-- ТЕКСТ ПОД КНОПКОЙ
local label = Instance.new("TextLabel")
label.Size = UDim2.new(0, 100, 0, 25)
label.Position = UDim2.new(0.85, -10, 0.82, 80)
label.BackgroundTransparency = 1
label.Text = "ВПЕРЁД"
label.TextColor3 = Color3.fromRGB(200, 220, 255)
label.TextScaled = true
label.Font = Enum.Font.GothamSemibold
label.TextStrokeTransparency = 0.5
label.Parent = screenGui

-- АНИМАЦИЯ НАЖАТИЯ
local function animateButton()
    TweenService:Create(btn, TweenInfo.new(0.1), {
        Size = UDim2.new(0, 70, 0, 70)
    }):Play()
    task.wait(0.1)
    TweenService:Create(btn, TweenInfo.new(0.1), {
        Size = UDim2.new(0, 80, 0, 80)
    }):Play()
end

-- СКРЫТЫЙ ТЕЛЕПОРТ (с маскировкой)
local function stealthTeleport()
    local camera = workspace.CurrentCamera
    if not camera then return end
    
    local targetPos = camera.CFrame.Position + camera.CFrame.LookVector * 50
    local startPos = rootPart.Position
    
    -- Отключаем коллизии
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
    
    -- Пошаговое движение (маскировка)
    local steps = 25
    for i = 1, steps do
        local progress = i / steps
        local newPos = startPos + (targetPos - startPos) * progress
        rootPart.CFrame = CFrame.new(newPos)
        task.wait(0.008) -- 8мс задержка (как лаги)
    end
    
    -- Фиксация позиции
    rootPart.CFrame = CFrame.new(targetPos)
    
    -- Включаем коллизии
    task.wait(0.05)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
end

-- ОБРАБОТЧИК КАСАНИЙ
btn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or 
       input.UserInputType == Enum.UserInputType.MouseButton1 then
        animateButton()
        stealthTeleport()
    end
end)

-- СБРОС ПРИ РЕСПАВНЕ
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    rootPart = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    screenGui.Parent = player:WaitForChild("PlayerGui")
end)
