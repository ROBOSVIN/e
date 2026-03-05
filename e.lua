local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = game.Players.LocalPlayer
local Vim = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")

-- [ ОПРЕДЕЛЕНИЕ УСТРОЙСТВА ДЛЯ МАСШТАБА ]
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local scale = isMobile and 0.6 or 0.9

-- [ 1. СИСТЕМА ПОИСКА CELESTIAL ]
local okak = nil
local lastOkak = nil
local function findCelestial()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v.Name == "Floors" and v:IsA("Folder") then
            local target = v:FindFirstChild("Celestial")
            if target then return target.CFrame.Position end
        end
    end
    return nil
end

print("Ищу Celestial...")
while not okak do
    okak = findCelestial()
    if not okak then task.wait(1) end
end
lastOkak = okak
print("Celestial найден:", okak)

-- [ 2. НАСТРОЙКИ ]
local basePos = Vector3.new(100, -15, 0) 
local isEnabled = false
local autoOn = true 
local antiAfkEnabled = true 
local lowGraphics = false
local depthY = -10 
local maxLimitY = -6 
local safeOffset = 5.5
local batchSize = 3 
local farmSpots = {["Secret"] = false, ["Celestial"] = true, ["Divine"] = false}

-- Функция применения низкой графики
local function applyLowGraphics(state)
    if state then
        settings().Rendering.QualityLevel = 1
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1e10
        Lighting.Brightness = 1
        Lighting.OutdoorAmbient = Color3.new(0.5,0.5,0.5)
        workspace.CurrentCamera.FieldOfView = 70
        for _, v in pairs(workspace:GetDescendants()) do
            if v:IsA("Decal") or v:IsA("Texture") then
                v.Transparency = 1
            end
        end
        game.DescendantAdded:Connect(function(obj)
            if lowGraphics and (obj:IsA("Decal") or obj:IsA("Texture")) then
                obj.Transparency = 1
            end
        end)
    else
        settings().Rendering.QualityLevel = 3
        Lighting.GlobalShadows = true
        Lighting.FogEnd = 100000
        Lighting.Brightness = 2
        Lighting.OutdoorAmbient = Color3.new(0.6,0.6,0.6)
        workspace.CurrentCamera.FieldOfView = 70
    end
end

task.spawn(function()
    while true do
        task.wait(2)
        local p = findCelestial()
        if p then okak = p end
    end
end)

-- [ 3. АНТИ-АФК И КАМЕРА ]
local function ultraFixCamera()
    player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam
    player.CameraMinZoomDistance = 0.5
end

player.Idled:Connect(function()
    if antiAfkEnabled then
        Vim:SendKeyEvent(true, Enum.KeyCode.RightBracket, false, game)
        task.wait(0.1)
        Vim:SendKeyEvent(false, Enum.KeyCode.RightBracket, false, game)
    end
end)

local screenGui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui")); screenGui.ResetOnSpawn = false
local watermark = Instance.new("TextLabel", screenGui)
watermark.Size = UDim2.new(0, 400 * scale, 0, 50 * scale)
watermark.Position = UDim2.new(0.5, -200 * scale, 0, 15)
watermark.BackgroundTransparency = 1
watermark.Text = "BY ROBOSVIN_OFF"; watermark.TextColor3 = Color3.fromRGB(255, 255, 255); watermark.Font = Enum.Font.GothamBlack; watermark.TextSize = 35 * scale; watermark.TextStrokeTransparency = 0; watermark.TextStrokeColor3 = Color3.new(0, 0, 0)

local function toggleBot(state)
    isEnabled = state
    if isEnabled then
        ultraFixCamera()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character.HumanoidRootPart.CFrame *= CFrame.new(0, depthY, 0)
        end
    else
        player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
    end
end

player.CharacterAdded:Connect(function(char)
    toggleBot(false)
    if autoOn then task.wait(3.5) toggleBot(true) end
end)

local function makeInstant(obj) if obj:IsA("ProximityPrompt") then obj.HoldDuration = 0 end end
game.DescendantAdded:Connect(makeInstant)
for _, v in pairs(game:GetDescendants()) do makeInstant(v) end

local bv = Instance.new("BodyVelocity")
bv.MaxForce = Vector3.new(9e9, 9e9, 9e9); bv.Velocity = Vector3.zero

RunService.Heartbeat:Connect(function()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if isEnabled and root then
        bv.Parent = root; root.Velocity = Vector3.zero
        for _, v in pairs(char:GetDescendants()) do 
            if v:IsA("BasePart") then 
                v.CanCollide = false 
                if v.Name == "Handle" or v.Parent:IsA("Accessory") then v.Transparency = 0.5 end
            end 
        end
        if tick() % 1 < 0.1 then ultraFixCamera() end
    else
        bv.Parent = nil
    end
end)

-- [ 5. ГУИ С МАСШТАБИРОВАНИЕМ ]
local mainFrame = Instance.new("Frame", screenGui); mainFrame.Size = UDim2.new(0, 200 * scale, 0, 70 * scale); mainFrame.Position = UDim2.new(0.1, 0, 0.1, 0); mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20); mainFrame.Active = true; mainFrame.Draggable = true; Instance.new("UICorner", mainFrame)
local toggleBtn = Instance.new("TextButton", mainFrame); toggleBtn.Size = UDim2.new(0.9, 0, 0, 40 * scale); toggleBtn.Position = UDim2.new(0.05, 0, 0.1, 0); toggleBtn.Text = "START BOT"; toggleBtn.TextSize = 10 * scale; toggleBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 40); toggleBtn.TextColor3 = Color3.new(1,1,1); Instance.new("UICorner", toggleBtn)
local setBtn = Instance.new("TextButton", mainFrame); setBtn.Size = UDim2.new(0, 30 * scale, 0, 30 * scale); setBtn.Position = UDim2.new(1, -35 * scale, 0, 5 * scale); setBtn.Text = "⚙"; setBtn.TextSize = 14 * scale; setBtn.TextColor3 = Color3.new(1,1,1); setBtn.BackgroundTransparency = 1
local setFrame = Instance.new("Frame", screenGui); setFrame.Size = UDim2.new(0, 300 * scale, 0, 390 * scale); setFrame.Position = UDim2.new(0.1, 210 * scale, 0.1, 0); setFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15); setFrame.Visible = false; setFrame.Active = true; setFrame.Draggable = true; Instance.new("UICorner", setFrame)
local setStroke = Instance.new("UIStroke", setFrame); setStroke.Thickness = 2; setStroke.Color = Color3.fromRGB(50, 50, 60)
setBtn.MouseButton1Click:Connect(function() setFrame.Visible = not setFrame.Visible end)

local function createOption(name, y, specialType)
    local fb = Instance.new("TextButton", setFrame); fb.Size = UDim2.new(0.9, 0, 0, 40 * scale); fb.Position = UDim2.new(0.05, 0, 0, y * scale); fb.BackgroundColor3 = Color3.fromRGB(30, 30, 35); fb.TextColor3 = Color3.new(1,1,1); fb.Font = Enum.Font.GothamBold; fb.TextSize = 14 * scale; Instance.new("UICorner", fb)
    if specialType == "Limit" then
        fb.Text = "BRING LIMIT: " .. batchSize; fb.MouseButton1Click:Connect(function() batchSize = batchSize >= 6 and 1 or batchSize + 1; fb.Text = "BRING LIMIT: " .. batchSize end)
    elseif specialType == "Auto" then
        fb.Text = "AUTO ENABLE: " .. (autoOn and "ON" or "OFF"); fb.BackgroundColor3 = autoOn and Color3.fromRGB(40, 100, 60) or Color3.fromRGB(30, 30, 35)
        fb.MouseButton1Click:Connect(function() autoOn = not autoOn; fb.Text = "AUTO ENABLE: " .. (autoOn and "ON" or "OFF"); fb.BackgroundColor3 = autoOn and Color3.fromRGB(40, 100, 60) or Color3.fromRGB(30, 30, 35) end)
    elseif specialType == "AFK" then
        fb.Text = "ANTI-AFK: " .. (antiAfkEnabled and "ON" or "OFF"); fb.BackgroundColor3 = antiAfkEnabled and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(30, 30, 35)
        fb.MouseButton1Click:Connect(function() antiAfkEnabled = not antiAfkEnabled; fb.Text = "ANTI-AFK: " .. (antiAfkEnabled and "ON" or "OFF"); fb.BackgroundColor3 = antiAfkEnabled and Color3.fromRGB(100, 50, 150) or Color3.fromRGB(30, 30, 35) end)
    elseif specialType == "Graphics" then
        fb.Text = "LOW GRAPHICS: " .. (lowGraphics and "ON" or "OFF"); fb.BackgroundColor3 = lowGraphics and Color3.fromRGB(150, 80, 50) or Color3.fromRGB(30, 30, 35)
        fb.MouseButton1Click:Connect(function() lowGraphics = not lowGraphics; applyLowGraphics(lowGraphics); fb.Text = "LOW GRAPHICS: " .. (lowGraphics and "ON" or "OFF"); fb.BackgroundColor3 = lowGraphics and Color3.fromRGB(150, 80, 50) or Color3.fromRGB(30, 30, 35) end)
    else
        fb.Text = "FARM " .. name:upper(); fb.BackgroundColor3 = farmSpots[name] and Color3.fromRGB(50, 80, 150) or Color3.fromRGB(30, 30, 35)
        fb.MouseButton1Click:Connect(function() farmSpots[name] = not farmSpots[name]; fb.BackgroundColor3 = farmSpots[name] and Color3.fromRGB(50, 80, 150) or Color3.fromRGB(30, 30, 35) end)
    end
end
createOption("Limit", 20, "Limit")
createOption("Celestial", 70)
createOption("Divine", 120)
createOption("AutoOn", 170, "Auto")
createOption("AntiAFK", 220, "AFK")
createOption("LowGraphics", 270, "Graphics")
createOption("BY ROBOSVIN_OFF", 320, "BY ROBOSVIN_OFF")

-- [ 6. ЛОГИКА ДВИЖЕНИЯ ]
local function moveTo(targetPos, targetObj)
    local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if not root or not hum or not isEnabled or not targetPos then return false end
    
    while isEnabled and (root.Position - targetPos).Magnitude > 2 do
        if targetObj and not targetObj.Parent then return false end
        local distance = (targetPos - root.Position).Magnitude
        local speed = distance < 8 and 25 or (hum.WalkSpeed + 60)
        
        local finalDest = Vector3.new(targetPos.X, math.min(targetPos.Y, maxLimitY), targetPos.Z)
        root.CFrame = root.CFrame + (finalDest - root.Position).Unit * math.min(speed * RunService.Heartbeat:Wait(), (finalDest - root.Position).Magnitude)
        root.Velocity = Vector3.zero
    end
    task.wait(0.1)
    return true
end

local function getTarget()
    local lb = workspace:FindFirstChild("ActiveLuckyBlocks")
    local br = workspace:FindFirstChild("ActiveBrainrots")
    local function find(n)
        if lb then for _, v in pairs(lb:GetChildren()) do if v.Name:find(n) then return v end end end
        local p = br and br:FindFirstChild(n)
        local c = p and p:GetChildren()
        if c and #c > 0 then for _, item in pairs(c) do if item:IsA("Instance") then return item end end end
        return nil
    end
    if farmSpots["Divine"] then local t = find("Divine") if t then return t end end
    if farmSpots["Celestial"] then local t = find("Celestial") if t then return t end end
    return nil
end

-- УЛУЧШЕННАЯ ФУНКЦИЯ СБОРА ДЛЯ МОБИЛЬНЫХ
local function collectTarget(target)
    if not target then return false end
    
    local pr = target:FindFirstChildWhichIsA("ProximityPrompt", true)
    if pr then
        if isMobile then
            -- Для мобильных: несколько попыток с задержкой
            for i = 1, 3 do
                fireproximityprompt(pr)
                task.wait(0.1)
            end
        else
            fireproximityprompt(pr)
        end
    end
    
    -- Дополнительная эмуляция нажатия для ПК
    if not isMobile then
        Vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.05)
        Vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    end
    
    return true
end

local function startBatch()
    local g = 0
    while isEnabled and g < batchSize do
        local t = getTarget()
        if t and t:IsA("Instance") then
            local p = t:GetPivot().Position
            -- Уменьшаем safeOffset для мобильных
            local mobileOffset = isMobile and 3 or safeOffset
            moveTo(Vector3.new(p.X, p.Y - mobileOffset, p.Z), t)
            task.wait(isMobile and 0.4 or 0.2) -- Больше задержка на мобилке
            
            local s = tick()
            while t.Parent and tick() - s < (isMobile and 1 or 0.6) do
                collectTarget(t)
                task.wait(0.1)
            end
            g = g + 1
            task.wait(0.1)
            if isEnabled and player.Character and player.Character.HumanoidRootPart then 
                player.Character.HumanoidRootPart.CFrame = CFrame.new(p.X, p.Y + depthY, p.Z) 
            end
        else break end
    end
    
    if isEnabled then 
        toggleBtn.Text = "DELIVERING..."
        moveTo(basePos) 
        task.wait(0.5)
    end
end

-- [ 7. ГЛАВНЫЙ ЦИКЛ ]
task.spawn(function()
    while true do
        if isEnabled and okak then
            if lastOkak and (okak - lastOkak).Magnitude > 5 then
                isEnabled = false
                toggleBtn.Text = "ZONE CHANGED - OFF"
                player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Zoom
            else
                toggleBtn.Text = "GOING TO CELESTIAL"
                moveTo(okak + Vector3.new(0, depthY, 0))
                
                if isEnabled and not getTarget() then
                    toggleBtn.Text = "WAITING FOR SPAWN..."
                    while isEnabled and not getTarget() do
                        if (okak - lastOkak).Magnitude > 5 then break end
                        task.wait(isMobile and 1.5 or 1)
                    end
                end
                
                if isEnabled and getTarget() then
                    toggleBtn.Text = "FARMING..."
                    startBatch() 
                    lastOkak = okak 
                end
            end
        else 
            if not isEnabled then toggleBtn.Text = "START BOT" end
        end
        task.wait(0.5)
    end
end)

toggleBtn.MouseButton1Click:Connect(function() 
    if not isEnabled then lastOkak = okak end
    toggleBot(not isEnabled) 
end)
