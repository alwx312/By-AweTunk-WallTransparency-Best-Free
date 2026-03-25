-- AweTunks Wall Transp - Переливающееся окно (передвигаемое)
-- Красный + Тёмно-синий градиент

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Переменные
local wallTransparency = 0.5
local isEnabled = false
local wallsList = {}
local hue = 0

-- Функция поиска всех стен
local function findWalls()
    local walls = {}
    local parts = workspace:GetDescendants()
    
    for _, part in ipairs(parts) do
        if part:IsA("BasePart") and not part:IsA("Terrain") then
            local isWall = false
            
            if part.Name:lower():match("wall") or part.Name:lower():match("стен") then
                isWall = true
            end
            if not isWall then
                local size = part.Size
                if (size.X > 5 and size.Z < 3) or (size.Z > 5 and size.X < 3) or (size.Y > 3 and size.Y < 10) then
                    isWall = true
                end
            end
            
            if isWall then
                table.insert(walls, part)
            end
        end
    end
    
    return walls
end

-- Обновление прозрачности стен
local function updateWallsTransparency()
    if not isEnabled then return end
    
    for _, wall in ipairs(wallsList) do
        if wall and wall:IsA("BasePart") then
            wall.Transparency = wallTransparency
        end
    end
end

-- Обновление цвета (переливание)
local function updateRainbow()
    hue = (hue + 0.003) % 1
    
    local color1 = Color3.fromHSV(0, 1, 0.9)  -- Красный
    local color2 = Color3.fromHSV(0.6, 1, 0.5) -- Тёмно-синий
    
    local t = (math.sin(tick() * 1.5) + 1) / 2
    local currentColor = color1:Lerp(color2, t)
    
    return currentColor
end

-- Поиск стен каждые 5 секунд
local function refreshWalls()
    wallsList = findWalls()
    updateWallsTransparency()
end

-- Создание GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AweTunksWallTransp"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

-- Главное окно (справа посередине)
local mainFrame = Instance.new("Frame")
mainFrame.Parent = screenGui
mainFrame.Size = UDim2.new(0, 320, 0, 420)
mainFrame.Position = UDim2.new(1, -340, 0.5, -210)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0

-- Скругление окна (умеренное, не слишком круглое)
local mainCorner = Instance.new("UICorner")
mainCorner.Parent = mainFrame
mainCorner.CornerRadius = UDim.new(0, 10)

-- Переливающаяся обводка (внешняя)
local glowFrame = Instance.new("Frame")
glowFrame.Parent = mainFrame
glowFrame.Size = UDim2.new(1, 12, 1, 12)
glowFrame.Position = UDim2.new(0, -6, 0, -6)
glowFrame.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
glowFrame.BackgroundTransparency = 0.6
glowFrame.BorderSizePixel = 0
glowFrame.ZIndex = 0

local glowCorner = Instance.new("UICorner")
glowCorner.Parent = glowFrame
glowCorner.CornerRadius = UDim.new(0, 16)

-- Переливающийся градиент на окне
local windowGradient = Instance.new("UIGradient")
windowGradient.Parent = mainFrame
windowGradient.Rotation = 45
windowGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 0, 0)),
    ColorSequenceKeypoint.new(0.3, Color3.fromRGB(120, 20, 40)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(60, 30, 80)),
    ColorSequenceKeypoint.new(0.7, Color3.fromRGB(40, 20, 100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(30, 0, 70))
})

-- Анимация вращения градиента
local gradientRotation = 0
RunService.Heartbeat:Connect(function(dt)
    gradientRotation = (gradientRotation + 45 * dt) % 360
    windowGradient.Rotation = gradientRotation
    
    local glowColor = updateRainbow()
    glowFrame.BackgroundColor3 = glowColor
    glowFrame.BackgroundTransparency = 0.4 + math.sin(tick() * 2) * 0.1
end)

-- Тень
local shadow = Instance.new("Frame")
shadow.Parent = mainFrame
shadow.Size = UDim2.new(1, 10, 1, 10)
shadow.Position = UDim2.new(0, -5, 0, -5)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.7
shadow.BorderSizePixel = 0
shadow.ZIndex = 0

local shadowCorner = Instance.new("UICorner")
shadowCorner.Parent = shadow
shadowCorner.CornerRadius = UDim.new(0, 15)

-- Заголовок (для перетаскивания)
local titleBar = Instance.new("Frame")
titleBar.Parent = mainFrame
titleBar.Size = UDim2.new(1, 0, 0, 45)
titleBar.Position = UDim2.new(0, 0, 0, 0)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 30, 45)
titleBar.BackgroundTransparency = 0.2
titleBar.BorderSizePixel = 0

local titleCorner = Instance.new("UICorner")
titleCorner.Parent = titleBar
titleCorner.CornerRadius = UDim.new(0, 10)

-- Градиент заголовка
local titleGradient = Instance.new("UIGradient")
titleGradient.Parent = titleBar
titleGradient.Rotation = 90
titleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 0, 0)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 40, 150))
})

local title = Instance.new("TextLabel")
title.Parent = titleBar
title.Size = UDim2.new(0.8, 0, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "AweTunks Wall Transp"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextXAlignment = Enum.TextXAlignment.Left

-- Кнопка закрытия
local closeButton = Instance.new("ImageButton")
closeButton.Parent = titleBar
closeButton.Size = UDim2.new(0, 32, 0, 32)
closeButton.Position = UDim2.new(1, -42, 0.5, -16)
closeButton.BackgroundColor3 = Color3.fromRGB(150, 50, 50)
closeButton.BackgroundTransparency = 0.2
closeButton.BorderSizePixel = 0

local closeCorner = Instance.new("UICorner")
closeCorner.Parent = closeButton
closeCorner.CornerRadius = UDim.new(0, 8)

local closeGradient = Instance.new("UIGradient")
closeGradient.Parent = closeButton
closeGradient.Rotation = 0
closeGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(200, 50, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(100, 30, 100))
})

local closeText = Instance.new("TextLabel")
closeText.Parent = closeButton
closeText.Size = UDim2.new(1, 0, 1, 0)
closeText.BackgroundTransparency = 1
closeText.Text = "✕"
closeText.TextColor3 = Color3.fromRGB(255, 255, 255)
closeText.Font = Enum.Font.GothamBold
closeText.TextSize = 18

closeButton.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

-- ПЕРЕТАСКИВАНИЕ ОКНА
local dragging = false
local dragStart
local startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Кнопка-переключатель (вкл/выкл) с переливанием
local toggleFrame = Instance.new("Frame")
toggleFrame.Parent = mainFrame
toggleFrame.Size = UDim2.new(0.9, 0, 0, 60)
toggleFrame.Position = UDim2.new(0.05, 0, 0, 60)
toggleFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
toggleFrame.BackgroundTransparency = 0.15
toggleFrame.BorderSizePixel = 0

local toggleCorner = Instance.new("UICorner")
toggleCorner.Parent = toggleFrame
toggleCorner.CornerRadius = UDim.new(0, 8)

local toggleGradient = Instance.new("UIGradient")
toggleGradient.Parent = toggleFrame
toggleGradient.Rotation = 30
toggleGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 20, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 20, 100))
})

local toggleText = Instance.new("TextLabel")
toggleText.Parent = toggleFrame
toggleText.Size = UDim2.new(0.5, -10, 1, 0)
toggleText.Position = UDim2.new(0, 15, 0, 0)
toggleText.BackgroundTransparency = 1
toggleText.Text = "🔘 Стены прозрачные"
toggleText.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleText.Font = Enum.Font.GothamBold
toggleText.TextSize = 14
toggleText.TextXAlignment = Enum.TextXAlignment.Left

local toggleButton = Instance.new("ImageButton")
toggleButton.Parent = toggleFrame
toggleButton.Size = UDim2.new(0, 70, 0, 40)
toggleButton.Position = UDim2.new(1, -80, 0.5, -20)
toggleButton.BackgroundColor3 = Color3.fromRGB(100, 100, 120)
toggleButton.BackgroundTransparency = 0.1
toggleButton.BorderSizePixel = 0

local toggleCornerBtn = Instance.new("UICorner")
toggleCornerBtn.Parent = toggleButton
toggleCornerBtn.CornerRadius = UDim.new(0, 8)

local toggleBtnGradient = Instance.new("UIGradient")
toggleBtnGradient.Parent = toggleButton
toggleBtnGradient.Rotation = 0
toggleBtnGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 50, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 40, 120))
})

local toggleKnob = Instance.new("Frame")
toggleKnob.Parent = toggleButton
toggleKnob.Size = UDim2.new(0, 32, 0, 32)
toggleKnob.Position = UDim2.new(0, 4, 0.5, -16)
toggleKnob.BackgroundColor3 = Color3.fromRGB(255, 200, 200)
toggleKnob.BorderSizePixel = 0

local knobCorner = Instance.new("UICorner")
knobCorner.Parent = toggleKnob
knobCorner.CornerRadius = UDim.new(0, 16)

local function updateToggleUI()
    if isEnabled then
        toggleBtnGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 150, 80)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 100, 150))
        })
        toggleKnob.Position = UDim2.new(1, -36, 0.5, -16)
        toggleText.Text = "✅ Стены прозрачные"
    else
        toggleBtnGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 50, 50)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 40, 120))
        })
        toggleKnob.Position = UDim2.new(0, 4, 0.5, -16)
        toggleText.Text = "❌ Стены непрозрачные"
    end
end

toggleButton.MouseButton1Click:Connect(function()
    isEnabled = not isEnabled
    updateToggleUI()
    
    if isEnabled then
        updateWallsTransparency()
        if not refreshConnection then
            refreshConnection = RunService.Heartbeat:Connect(function()
                if isEnabled then
                    updateWallsTransparency()
                end
            end)
        end
    else
        for _, wall in ipairs(wallsList) do
            if wall and wall:IsA("BasePart") then
                wall.Transparency = 0
            end
        end
    end
end)

-- Ползунок прозрачности
local sliderFrame = Instance.new("Frame")
sliderFrame.Parent = mainFrame
sliderFrame.Size = UDim2.new(0.9, 0, 0, 80)
sliderFrame.Position = UDim2.new(0.05, 0, 0, 135)
sliderFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
sliderFrame.BackgroundTransparency = 0.15
sliderFrame.BorderSizePixel = 0

local sliderCorner = Instance.new("UICorner")
sliderCorner.Parent = sliderFrame
sliderCorner.CornerRadius = UDim.new(0, 8)

local sliderGradient = Instance.new("UIGradient")
sliderGradient.Parent = sliderFrame
sliderGradient.Rotation = 30
sliderGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 20, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 20, 100))
})

local sliderLabel = Instance.new("TextLabel")
sliderLabel.Parent = sliderFrame
sliderLabel.Size = UDim2.new(1, -20, 0, 25)
sliderLabel.Position = UDim2.new(0, 10, 0, 5)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Text = "Прозрачность стен"
sliderLabel.TextColor3 = Color3.fromRGB(255, 220, 220)
sliderLabel.Font = Enum.Font.GothamBold
sliderLabel.TextSize = 14
sliderLabel.TextXAlignment = Enum.TextXAlignment.Left

local valueLabel = Instance.new("TextLabel")
valueLabel.Parent = sliderFrame
valueLabel.Size = UDim2.new(0, 60, 0, 25)
valueLabel.Position = UDim2.new(1, -70, 0, 5)
valueLabel.BackgroundTransparency = 1
valueLabel.Text = "50%"
valueLabel.TextColor3 = Color3.fromRGB(255, 150, 150)
valueLabel.Font = Enum.Font.GothamBold
valueLabel.TextSize = 16

local sliderTrack = Instance.new("Frame")
sliderTrack.Parent = sliderFrame
sliderTrack.Size = UDim2.new(0.9, -20, 0, 8)
sliderTrack.Position = UDim2.new(0.05, 0, 0, 50)
sliderTrack.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
sliderTrack.BorderSizePixel = 0

local trackCorner = Instance.new("UICorner")
trackCorner.Parent = sliderTrack
trackCorner.CornerRadius = UDim.new(0, 4)

local sliderFill = Instance.new("Frame")
sliderFill.Parent = sliderTrack
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(200, 80, 120)
sliderFill.BorderSizePixel = 0

local fillCorner = Instance.new("UICorner")
fillCorner.Parent = sliderFill
fillCorner.CornerRadius = UDim.new(0, 4)

local sliderKnob = Instance.new("ImageButton")
sliderKnob.Parent = sliderTrack
sliderKnob.Size = UDim2.new(0, 22, 0, 22)
sliderKnob.Position = UDim2.new(0.5, -11, -0.5, -7)
sliderKnob.BackgroundColor3 = Color3.fromRGB(255, 150, 150)
sliderKnob.BorderSizePixel = 0

local knobCorner2 = Instance.new("UICorner")
knobCorner2.Parent = sliderKnob
knobCorner2.CornerRadius = UDim.new(0, 11)

local knobGradient = Instance.new("UIGradient")
knobGradient.Parent = sliderKnob
knobGradient.Rotation = 45
knobGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 100, 100)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 80, 200))
})

-- Обновление ползунка
local function updateSlider(percent)
    local newPos = math.clamp(percent, 0, 1)
    sliderFill.Size = UDim2.new(newPos, 0, 1, 0)
    sliderKnob.Position = UDim2.new(newPos, -11, -0.5, -7)
    wallTransparency = newPos
    valueLabel.Text = math.floor(wallTransparency * 100) .. "%"
    
    if isEnabled then
        updateWallsTransparency()
    end
end

-- Перетаскивание ползунка
local draggingSlider = false

sliderKnob.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
    end
end)

sliderKnob.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
        local trackPos = sliderTrack.AbsolutePosition.X
        local trackWidth = sliderTrack.AbsoluteSize.X
        local mouseX = input.Position.X
        local percent = (mouseX - trackPos) / trackWidth
        updateSlider(percent)
    end
end)

updateSlider(0.5)

-- Нижняя панель
local infoFrame = Instance.new("Frame")
infoFrame.Parent = mainFrame
infoFrame.Size = UDim2.new(0.9, 0, 0, 55)
infoFrame.Position = UDim2.new(0.05, 0, 1, -65)
infoFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
infoFrame.BackgroundTransparency = 0.15
infoFrame.BorderSizePixel = 0

local infoCorner = Instance.new("UICorner")
infoCorner.Parent = infoFrame
infoCorner.CornerRadius = UDim.new(0, 8)

local infoGradient = Instance.new("UIGradient")
infoGradient.Parent = infoFrame
infoGradient.Rotation = 30
infoGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80, 20, 40)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 20, 100))
})

local infoText = Instance.new("TextLabel")
infoText.Parent = infoFrame
infoText.Size = UDim2.new(0.7, -10, 1, 0)
infoText.Position = UDim2.new(0, 10, 0, 0)
infoText.BackgroundTransparency = 1
infoText.Text = "Найдено стен: 0"
infoText.TextColor3 = Color3.fromRGB(200, 200, 255)
infoText.Font = Enum.Font.Gotham
infoText.TextSize = 12
infoText.TextXAlignment = Enum.TextXAlignment.Left
infoText.TextYAlignment = Enum.TextYAlignment.Center

-- Кнопка обновления
local refreshButton = Instance.new("ImageButton")
refreshButton.Parent = infoFrame
refreshButton.Size = UDim2.new(0, 45, 0, 35)
refreshButton.Position = UDim2.new(1, -55, 0.5, -17.5)
refreshButton.BackgroundColor3 = Color3.fromRGB(100, 100, 120)
refreshButton.BackgroundTransparency = 0.1
refreshButton.BorderSizePixel = 0

local refreshCorner = Instance.new("UICorner")
refreshCorner.Parent = refreshButton
refreshCorner.CornerRadius = UDim.new(0, 8)

local refreshGradient = Instance.new("UIGradient")
refreshGradient.Parent = refreshButton
refreshGradient.Rotation = 0
refreshGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 50, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(80, 40, 120))
})

local refreshText = Instance.new("TextLabel")
refreshText.Parent = refreshButton
refreshText.Size = UDim2.new(1, 0, 1, 0)
refreshText.BackgroundTransparency = 1
refreshText.Text = "🔄"
refreshText.TextColor3 = Color3.fromRGB(255, 255, 255)
refreshText.Font = Enum.Font.GothamBold
refreshText.TextSize = 18

refreshButton.MouseButton1Click:Connect(function()
    refreshWalls()
    infoText.Text = "Найдено стен: " .. #wallsList
end)

-- Анимация появления окна
mainFrame.BackgroundTransparency = 1
mainFrame.Position = UDim2.new(1, -320, 0.5, -210)
mainFrame:TweenSize(UDim2.new(0, 340, 0, 440), "Out", "Back", 0.3, true)
task.wait(0.05)
mainFrame.BackgroundTransparency = 0.05
mainFrame.Size = UDim2.new(0, 320, 0, 420)

-- Обновление информации
infoText.Text = "Найдено стен: " .. #wallsList

-- Запуск
refreshWalls()
updateToggleUI()

-- Анимация кнопок при наведении
local function addHoverEffect(btn)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 3, btn.Size.Y.Scale, btn.Size.Y.Offset + 3),
            BackgroundTransparency = 0
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = btn.Size,
            BackgroundTransparency = 0.1
        }):Play()
    end)
end

addHoverEffect(closeButton)
addHoverEffect(toggleButton)
addHoverEffect(refreshButton)

print("✅ AweTunks Wall Transp загружен! Окно можно перетаскивать за заголовок.")