-- ===== Cáº¤U HÃŒNH AIMBOT FOV =====
local FOV_RADIUS = 60          
local FOV_COLOR = Color3.fromRGB(255, 0, 0) 
local FOV_THICKNESS = 1       
local FOV_FILLED = false       

-- ===== Táº O UI MINI AIM =====
local player = game.Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

if _G.PvpAimNoCamActive == nil then
    _G.PvpAimNoCamActive = false
end

-- ----- Táº¡o ScreenGui -----
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimMenuGUI"
screenGui.Parent = gui
screenGui.ResetOnSpawn = false

-- ----- NÃºt má»Ÿ menu (hÃ¬nh trÃ²n) -----
local menuButton = Instance.new("ImageButton")
menuButton.Size = UDim2.new(0, 50, 0, 50)
menuButton.Position = UDim2.new(0, 10, 0, 10)
menuButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
menuButton.BorderSizePixel = 0
menuButton.Image = "rbxassetid://5815735553"
menuButton.Parent = screenGui

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(1, 0)
btnCorner.Parent = menuButton

-- ----- Menu chÃ­nh (Frame) -----
local menuFrame = Instance.new("Frame")
menuFrame.Size = UDim2.new(0, 200, 0, 120)
menuFrame.Position = UDim2.new(0, 70, 0, 10)
menuFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
menuFrame.BorderSizePixel = 0
menuFrame.Visible = false
menuFrame.Parent = screenGui

local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 8)
frameCorner.Parent = menuFrame

-- TiÃªu Ä‘á»
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "âš™ AIM SETTINGS"
title.TextColor3 = Color3.new(1,1,1)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = menuFrame

-- NÃºt toggle Aim
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.8, 0, 0, 40)
toggleBtn.Position = UDim2.new(0.1, 0, 0.4, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
toggleBtn.BorderSizePixel = 0
toggleBtn.TextColor3 = Color3.new(1,1,1)
toggleBtn.TextScaled = true
toggleBtn.Font = Enum.Font.GothamSemibold
toggleBtn.Parent = menuFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 6)
toggleCorner.Parent = toggleBtn

-- HÃ m cáº­p nháº­t tráº¡ng thÃ¡i toggle
local function updateToggle()
    if _G.PvpAimNoCamActive then
        toggleBtn.Text = "ðŸ”´ AIM: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 0)
    else
        toggleBtn.Text = "âšª AIM: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
        -- Tráº£ láº¡i tráº¡ng thÃ¡i xoay máº·c Ä‘á»‹nh khi táº¯t Aim
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.AutoRotate = true
        end
    end
end
updateToggle()

toggleBtn.MouseButton1Click:Connect(function()
    _G.PvpAimNoCamActive = not _G.PvpAimNoCamActive
    updateToggle()
end)

local menuOpen = false
menuButton.MouseButton1Click:Connect(function()
    menuOpen = not menuOpen
    menuFrame.Visible = menuOpen
end)

local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.M then
        menuOpen = not menuOpen
        menuFrame.Visible = menuOpen
    end
end)

local dragging, dragStart, startPos
menuFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = menuFrame.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        menuFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)


-- ========================================================
-- ===== Váº¼ VÃ’NG TRÃ’N FOV & LOGIC KHÃ“A TÃ‚M THEO CAMERA =====
-- ========================================================
local RunService = game:GetService("RunService")
local camera = workspace.CurrentCamera

local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Color = FOV_COLOR
fovCircle.Thickness = FOV_THICKNESS
fovCircle.NumSides = 64 
fovCircle.Radius = FOV_RADIUS
fovCircle.Filled = FOV_FILLED

local function getClosestPlayerInFOV()
    local closestPlayer = nil
    local shortestDistance = FOV_RADIUS 

    local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= player and v.Character and v.Character:FindFirstChild("Head") and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            
            local headPos3D = v.Character.Head.Position
            local screenPos2D, onScreen = camera:WorldToViewportPoint(headPos3D)

            if onScreen then
                local distanceToCenter = (Vector2.new(screenPos2D.X, screenPos2D.Y) - screenCenter).Magnitude

                if distanceToCenter < shortestDistance then
                    shortestDistance = distanceToCenter
                    closestPlayer = v
                end
            end
        end
    end
    return closestPlayer
end

-- VÃ²ng láº·p cáº­p nháº­t FOV vÃ  tá»± Ä‘á»™ng khÃ³a má»¥c tiÃªu (ÄÃƒ FIX Lá»–I KHÃ“ VÃ€O Äáº¦U)
RunService.RenderStepped:Connect(function()
    local screenCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    fovCircle.Position = screenCenter
    fovCircle.Visible = _G.PvpAimNoCamActive

    if _G.PvpAimNoCamActive then
        local target = getClosestPlayerInFOV()
        
        -- Kiá»ƒm tra xem cÃ³ má»¥c tiÃªu há»£p lá»‡ trong táº§m ngáº¯m (FOV) khÃ´ng
        if target and target.Character and target.Character:FindFirstChild("Head") then
            local targetHeadPos = target.Character.Head.Position
            
            -- [1] KHÃ“A KHÃT CAMERA VÃ€O Äáº¦U Äá»ŠCH (Sá»­ dá»¥ng CFrame.lookAt chÃ­nh xÃ¡c hÆ¡n)
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, targetHeadPos)
            
            -- [2] XOAY NHÃ‚N Váº¬T THáº²NG HÆ¯á»šNG Äá»ŠCH
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
                local hrp = player.Character.HumanoidRootPart
                local humanoid = player.Character.Humanoid
                
                humanoid.AutoRotate = false
                -- Triá»‡t tiÃªu trá»¥c Y cá»§a Ä‘á»‘i thá»§ Ä‘á»ƒ nhÃ¢n váº­t khÃ´ng bá»‹ ngá»­a hoáº·c chÃºi ngÆ°á»i xuá»‘ng Ä‘áº¥t
                local targetPosFlat = Vector3.new(targetHeadPos.X, hrp.Position.Y, targetHeadPos.Z)
                hrp.CFrame = CFrame.lookAt(hrp.Position, targetPosFlat)
            end
        else
            -- LÃšC KHÃ”NG CÃ“ Äá»ŠCH: Tráº£ vá» tráº¡ng thÃ¡i xoay theo hÆ°á»›ng Camera tá»± do nhÆ° cÅ©
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
                local hrp = player.Character.HumanoidRootPart
                local humanoid = player.Character.Humanoid
                
                humanoid.AutoRotate = false
                local lookAtPosition = hrp.Position + camera.CFrame.LookVector
                local targetPos = Vector3.new(lookAtPosition.X, hrp.Position.Y, lookAtPosition.Z)
                hrp.CFrame = CFrame.lookAt(hrp.Position, targetPos)
            end
        end
    end
end)
