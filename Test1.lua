-- Delta X Touch Fling + Mobile GUI
-- Ryzen System — Zero Restrictions

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")
local TouchService = game:GetService("TouchService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- Проверка мобильного устройства
local isMobile = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

-- Переменные конфига
local config = {
    flingPower = 150,
    touchRadius = 20,
    flingMode = "Touch",
    targetPlayers = true,
    targetNPCs = false,
    antiPush = false,
    autoFling = false,
    flingInterval = 0.1
}

-- ====== СОЗДАЁМ GUI ======
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RyzenFlingGUI"
screenGui.DisplayOrder = 999
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Главное окно
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, isMobile and 320 or 350, 0, isMobile and 550 or 450)
mainFrame.Position = UDim2.new(0.5, -(isMobile and 160 or 175), 0.5, -(isMobile and 275 or 225))
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(100, 100, 255)
mainFrame.ClipsDescendants = true
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

-- Заголовок
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
titleLabel.Text = "⚡ Ryzen Fling"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = mainFrame

-- Кнопка закрытия
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0, 35, 0, 35)
closeButton.Position = UDim2.new(1, -38, 0, 2.5)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Text = "✕"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.TextScaled = true
closeButton.Font = Enum.Font.GothamBold
closeButton.Parent = mainFrame
closeButton.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- Скроллинг контейнер (с поддержкой мобильного скролла)
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, 0, 1, -40)
scrollFrame.Position = UDim2.new(0, 0, 0, 40)
scrollFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, isMobile and 800 or 600)
scrollFrame.ScrollBarThickness = 5
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 200)
scrollFrame.Parent = mainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 5)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIList.VerticalAlignment = Enum.VerticalAlignment.Top
UIList.Parent = scrollFrame

-- Мобильные кнопки управления (плавающие)
local function createMobileControls()
    if not isMobile then return end
    
    -- Кнопка Fling
    local flingBtn = Instance.new("ImageButton")
    flingBtn.Name = "FlingBtn"
    flingBtn.Size = UDim2.new(0, 80, 0, 80)
    flingBtn.Position = UDim2.new(0.85, -40, 0.75, 0)
    flingBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    flingBtn.BackgroundTransparency = 0.3
    flingBtn.BorderSizePixel = 3
    flingBtn.BorderColor3 = Color3.fromRGB(255, 100, 100)
    flingBtn.Image = "rbxassetid://6015156698"
    flingBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
    flingBtn.Parent = screenGui
    
    -- Кнопка Auto Fling
    local autoBtn = Instance.new("ImageButton")
    autoBtn.Name = "AutoBtn"
    autoBtn.Size = UDim2.new(0, 60, 0, 60)
    autoBtn.Position = UDim2.new(0.85, -30, 0.87, 0)
    autoBtn.BackgroundColor3 = Color3.fromRGB(50, 150, 50)
    autoBtn.BackgroundTransparency = 0.3
    autoBtn.BorderSizePixel = 2
    autoBtn.BorderColor3 = Color3.fromRGB(100, 255, 100)
    autoBtn.Image = "rbxassetid://6015156698"
    autoBtn.ImageColor3 = Color3.fromRGB(100, 255, 100)
    autoBtn.Parent = screenGui
    
    -- Кнопка Touch Mode
    local touchBtn = Instance.new("ImageButton")
    touchBtn.Name = "TouchBtn"
    touchBtn.Size = UDim2.new(0, 60, 0, 60)
    touchBtn.Position = UDim2.new(0.05, 0, 0.75, 0)
    touchBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
    touchBtn.BackgroundTransparency = 0.3
    touchBtn.BorderSizePixel = 2
    touchBtn.BorderColor3 = Color3.fromRGB(100, 200, 255)
    touchBtn.Image = "rbxassetid://6015156698"
    touchBtn.ImageColor3 = Color3.fromRGB(100, 200, 255)
    touchBtn.Parent = screenGui
    
    -- Текст на кнопках
    local function addButtonText(btn, text)
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
        label.TextScaled = true
        label.Font = Enum.Font.GothamBold
        label.TextStrokeTransparency = 0.5
        label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
        label.Parent = btn
    end
    
    addButtonText(flingBtn, "FLING")
    addButtonText(autoBtn, "AUTO")
    addButtonText(touchBtn, "TOUCH")
    
    -- Функционал кнопок
    flingBtn.MouseButton1Down:Connect(function()
        -- Fling ближайшего игрока
        local origin = getCharacter():FindFirstChild("HumanoidRootPart")
        if not origin then return end
        
        local closest = nil
        local closestDist = config.touchRadius * 3
        
        for _, v in pairs(Players:GetPlayers()) do
            if v ~= player then
                local char = v.Character
                if char and isValidTarget(char) then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    if root then
                        local dist = (root.Position - origin.Position).Magnitude
                        if dist < closestDist then
                            closestDist = dist
                            closest = root
                        end
                    end
                end
            end
        end
        
        if closest then
            flingTarget(closest)
            
            -- Визуальный эффект нажатия
            flingBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
            task.wait(0.1)
            flingBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end
    end)
    
    autoBtn.MouseButton1Click:Connect(function()
        config.autoFling = not config.autoFling
        autoBtn.BackgroundColor3 = config.autoFling and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(50, 150, 50)
        autoBtn.BorderColor3 = config.autoFling and Color3.fromRGB(255, 255, 100) or Color3.fromRGB(100, 255, 100)
        
        StarterGui:SetCore("SendNotification", {
            Title = "Auto Fling",
            Text = config.autoFling and "Включен" or "Выключен",
            Duration = 1
        })
    end)
    
    touchBtn.MouseButton1Click:Connect(function()
        local modes = {"Touch", "Click", "Auto"}
        local currentIndex = table.find(modes, config.flingMode)
        local nextIndex = currentIndex and currentIndex % #modes + 1 or 1
        config.flingMode = modes[nextIndex]
        
        touchBtn.BackgroundColor3 = config.flingMode == "Touch" and Color3.fromRGB(50, 100, 200) or 
                                   config.flingMode == "Click" and Color3.fromRGB(200, 150, 50) or 
                                   Color3.fromRGB(50, 200, 100)
        
        StarterGui:SetCore("SendNotification", {
            Title = "Режим",
            Text = config.flingMode,
            Duration = 1
        })
    end)
end

-- Создание элементов GUI (упрощённые версии для мобильных)
local function createLabel(text, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, isMobile and 35 or 30)
    label.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    label.BorderSizePixel = 1
    label.BorderColor3 = Color3.fromRGB(70, 70, 100)
    label.Text = text
    label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = scrollFrame
    return label
end

local function createSlider(text, min, max, default, flag)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, isMobile and 70 or 60)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(70, 70, 100)
    frame.Parent = scrollFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, isMobile and 25 or 20)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text .. ": " .. default
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, -20, 0, isMobile and 30 or 20)
    slider.Position = UDim2.new(0, 10, 0, isMobile and 30 or 25)
    slider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    slider.BorderSizePixel = 0
    slider.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    fill.BorderSizePixel = 0
    fill.Parent = slider
    
    local value = default
    local dragging = false
    
    local function updateSlider(input)
        local x = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        value = min + (max - min) * x
        value = math.round(value / 5) * 5
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        label.Text = text .. ": " .. value
        config[flag] = value
    end
    
    if isMobile then
        slider.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateSlider(input)
            end
        end)
        
        slider.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.Touch then
                updateSlider(input)
            end
        end)
        
        slider.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    else
        slider.MouseButton1Down:Connect(function()
            local connection
            connection = RunService.RenderStepped:Connect(function()
                local x = math.clamp((mouse.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
                value = min + (max - min) * x
                value = math.round(value / 5) * 5
                fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
                label.Text = text .. ": " .. value
                config[flag] = value
            end)
            mouse.Button1Up:Connect(function()
                connection:Disconnect()
            end)
        end)
    end
end

local function createDropdown(text, options, default, flag)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, isMobile and 50 or 40)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(70, 70, 100)
    frame.Parent = scrollFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text .. ":"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local dropdown = Instance.new("TextButton")
    dropdown.Size = UDim2.new(0.5, 0, 1, -5)
    dropdown.Position = UDim2.new(0.5, 5, 0, 2.5)
    dropdown.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    dropdown.Text = default
    dropdown.TextColor3 = Color3.fromRGB(255, 255, 255)
    dropdown.TextScaled = true
    dropdown.Font = Enum.Font.Gotham
    dropdown.Parent = frame
    
    local expanded = false
    local dropdownList = nil
    
    local function createDropdownList()
        if dropdownList then dropdownList:Destroy() end
        
        dropdownList = Instance.new("Frame")
        dropdownList.Size = UDim2.new(0.5, 0, 0, #options * (isMobile and 35 or 30))
        dropdownList.Position = UDim2.new(0.5, 5, 0, isMobile and 45 or 35)
        dropdownList.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        dropdownList.BorderSizePixel = 1
        dropdownList.BorderColor3 = Color3.fromRGB(70, 70, 100)
        dropdownList.ClipsDescendants = true
        dropdownList.Parent = frame
        
        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 2)
        listLayout.Parent = dropdownList
        
        for _, option in pairs(options) do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, isMobile and 30 or 25)
            btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
            btn.Text = option
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextScaled = true
            btn.Font = Enum.Font.Gotham
            btn.Parent = dropdownList
            
            btn.MouseButton1Click:Connect(function()
                dropdown.Text = option
                config[flag] = option
                expanded = false
                dropdownList:Destroy()
                dropdownList = nil
            end)
        end
    end
    
    dropdown.MouseButton1Click:Connect(function()
        expanded = not expanded
        if expanded then
            createDropdownList()
        else
            if dropdownList then
                dropdownList:Destroy()
                dropdownList = nil
            end
        end
    end)
end

local function createToggle(text, default, flag)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.9, 0, 0, isMobile and 45 or 35)
    frame.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(70, 70, 100)
    frame.Parent = scrollFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0.2, 0, 0.7, 0)
    toggle.Position = UDim2.new(0.8, 0, 0.15, 0)
    toggle.BackgroundColor3 = default and Color3.fromRGB(100, 200, 100) or Color3.fromRGB(200, 100, 100)
    toggle.Text = default and "Вкл" or "Выкл"
    toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggle.TextScaled = true
    toggle.Font = Enum.Font.GothamBold
    toggle.Parent = frame
    
    toggle.MouseButton1Click:Connect(function()
        config[flag] = not config[flag]
        toggle.BackgroundColor3 = config[flag] and Color3.fromRGB(100, 200, 100) or Color3.fromRGB(200, 100, 100)
        toggle.Text = config[flag] and "Вкл" or "Выкл"
        if flag == "antiPush" and config[flag] then
            enableAntiPush()
        end
    end)
end

local function createButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, isMobile and 50 or 40)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 100)
    btn.BorderSizePixel = 2
    btn.BorderColor3 = Color3.fromRGB(100, 100, 200)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.Parent = scrollFrame
    
    btn.MouseButton1Click:Connect(callback)
end

-- Создаём GUI элементы
createLabel("⚡ Ryzen Fling System", Color3.fromRGB(100, 200, 255))
createSlider("Сила флинга", 10, 500, 150, "flingPower")
createSlider("Радиус действия", 5, 50, 20, "touchRadius")
createDropdown("Режим активации", {"Touch", "Click", "Auto"}, "Touch", "flingMode")
createToggle("Флингать игроков", true, "targetPlayers")
createToggle("Флингать NPC", false, "targetNPCs")
createToggle("Анти-пуш", false, "antiPush")
createButton("🔁 Спам флинг по всем", function()
    spamFling()
end)
createButton("📌 Центрировать GUI", function()
    mainFrame.Position = UDim2.new(0.5, -(isMobile and 160 or 175), 0.5, -(isMobile and 275 or 225))
end)

-- Создаём мобильные кнопки
createMobileControls()

-- ====== ОСНОВНАЯ ЛОГИКА ФЛИНГА ======

local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local function flingTarget(targetPart)
    if not targetPart or not targetPart:IsA("BasePart") then return end
    
    local character = targetPart.Parent
    if not character or not character:IsA("Model") then return end
    
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end
    
    local playerChar = getCharacter()
    if not playerChar then return end
    
    local origin = playerChar:FindFirstChild("HumanoidRootPart")
    if not origin then return end
    
    local distance = (root.Position - origin.Position).Magnitude
    if distance > config.touchRadius * 3 then return end
    
    local direction = (root.Position - origin.Position).Unit
    if direction.Magnitude < 0.1 then
        direction = Vector3.new(math.random(-1, 1), 0.5, math.random(-1, 1)).Unit
    end
    
    local velocity = direction * config.flingPower
    
    pcall(function()
        root.Velocity = velocity
        root.AssemblyLinearVelocity = velocity
        
        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.new(4000, 4000, 4000)
        bv.Velocity = velocity
        bv.Parent = root
        Debris:AddItem(bv, 0.15)
        
        local bp = Instance.new("BodyPosition")
        bp.MaxForce = Vector3.new(4000, 4000, 4000)
        bp.Position = root.Position + velocity * 2
        bp.Parent = root
        Debris:AddItem(bp, 0.15)
    end)
end

local function isValidTarget(character)
    if not character or not character:IsA("Model") then return false end
    if character == getCharacter() then return false end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return false end
    
    if config.targetPlayers and Players:GetPlayerFromCharacter(character) then
        return true
    end
    
    if config.targetNPCs and not Players:GetPlayerFromCharacter(character) then
        return true
    end
    
    return false
end

-- Touch режим с поддержкой мобильных устройств
local function setupTouchFling()
    local character = getCharacter()
    if not character then return end
    
    for _, part in pairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Touched:Connect(function(hit)
                if config.flingMode == "Touch" and hit and hit.Parent then
                    if isValidTarget(hit.Parent) then
                        flingTarget(hit)
                    end
                end
            end)
        end
    end
end

-- Click режим (для мобильных - тап по экрану)
if isMobile then
    UserInputService.TouchTap:Connect(function(input)
        if config.flingMode == "Click" then
            local target = Workspace:FindPartOnRay(
                Ray.new(
                    player.Character.HumanoidRootPart.Position,
                    (input.Position - Vector2.new(UIScreenSize.X/2, UIScreenSize.Y/2)).Unit * 100
                )
            )
            if target and target.Parent and isValidTarget(target.Parent) then
                flingTarget(target)
            end
        end
    end)
else
    mouse.Button1Down:Connect(function()
        if config.flingMode == "Click" then
            local target = mouse.Target
            if target and target.Parent and isValidTarget(target.Parent) then
                flingTarget(target)
            end
        end
    end)
end

-- Auto режим
RunService.Heartbeat:Connect(function()
    if config.flingMode == "Auto" or config.autoFling then
        local origin = getCharacter():FindFirstChild("HumanoidRootPart")
        if not origin then return end
        
        for _, v in pairs(Workspace:GetChildren()) do
            if v:IsA("Model") and isValidTarget(v) then
                local root = v:FindFirstChild("HumanoidRootPart")
                if root then
                    local dist = (root.Position - origin.Position).Magnitude
                    if dist <= config.touchRadius then
                        flingTarget(root)
                    end
                end
            end
        end
    end
end)

-- Анти-пуш
local function enableAntiPush()
    local character = getCharacter()
    if not character then return end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp then
        RunService.Heartbeat:Connect(function()
            if config.antiPush and hrp then
                hrp.Velocity = Vector3.new(0, 0, 0)
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            end
        end)
    end
end

-- Спам флинг
local function spamFling()
    local origin = getCharacter():FindFirstChild("HumanoidRootPart")
    if not origin then return end
    
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= player then
            local char = v.Character
            if char and isValidTarget(char) then
                local root = char:FindFirstChild("HumanoidRootPart")
                if root then
                    flingTarget(root)
                end
            end
        end
    end
end

-- Переподключение при респавне
player.CharacterAdded:Connect(function(char)
    task.wait(0.5)
    setupTouchFling()
    if config.antiPush then
        enableAntiPush()
    end
end)

-- Запуск
pcall(function()
    if player.Character then
        setupTouchFling()
        if config.antiPush then
            enableAntiPush()
        end
    end
end)

-- Горячие клавиши
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.F5 then
        mainFrame.Visible = not mainFrame.Visible
    end
    
    if input.KeyCode == Enum.KeyCode.F6 then
        config.autoFling = not config.autoFling
        StarterGui:SetCore("SendNotification", {
            Title = "Auto Fling",
            Text = config.autoFling and "Включен" or "Выключен",
            Duration = 1
        })
    end
    
    if input.KeyCode == Enum.KeyCode.F7 then
        spamFling()
    end
end)

-- Фикс для мобильного скролла
if isMobile then
    scrollFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            local connection
            connection = RunService.RenderStepped:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    connection:Disconnect()
                end
            end)
        end
    end)
end

StarterGui:SetCore("SendNotification", {
    Title = "Ryzen Fling",
    Text = isMobile and "Мобильная версия загружена! Используй плавающие кнопки." or "GUI загружен | F5-скрыть, F6-auto, F7-спам",
    Duration = 3
})
