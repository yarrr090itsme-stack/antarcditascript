-- ANTARTIDA GUI
-- Tip Script: LocalScript

local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer

-- Active connections, toggle states & ESP storage
local ActiveConnections = {}
local ToggleStates = {}
local ESP_Objects = {}

-- Custom Values
local CustomWalkSpeed = 32
local CustomJumpPower = 100

local DefaultWalkSpeed = 16
local DefaultJumpPower = 50

-- Fly Settings
local FlySpeed = 50
local FlyNoclip = true
local FlyActive = false

-- Spinbot Settings
local SpinSpeed = 50

-- AutoClicker Settings
local AutoClickerDelay = 0.05 -- Seconds between clicks
local AutoClickerKeybind = Enum.KeyCode.E -- Default bind key
local AutoClickerActive = false

-- Create Main ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntartidaGUI"
ScreenGui.ResetOnSpawn = false

-- Prevent Duplicates
if CoreGui:FindFirstChild("AntartidaGUI") then
    CoreGui.AntartidaGUI:Destroy()
end

local success = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not success then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Main Frame
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 450, 0, 450)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -225)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 1
MainFrame.BorderColor3 = Color3.fromRGB(50, 50, 50)
MainFrame.Parent = ScreenGui

-- Top Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(12, 12, 12)
TopBar.BorderSizePixel = 1
TopBar.BorderColor3 = Color3.fromRGB(40, 40, 40)
TopBar.Parent = MainFrame

-- Title
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Size = UDim2.new(1, -15, 1, 0)
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "ANTARTIDA GUI"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 240)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.SourceSansBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

-- Container Frame
local Container = Instance.new("ScrollingFrame")
Container.Name = "Container"
Container.Size = UDim2.new(1, -20, 1, -85)
Container.Position = UDim2.new(0, 10, 0, 45)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.ScrollBarThickness = 4
Container.ScrollBarImageColor3 = Color3.fromRGB(60, 60, 60)
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Parent = Container
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 8)

UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Container.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
end)

-- Bottom Bar
local BottomBar = Instance.new("Frame")
BottomBar.Name = "BottomBar"
BottomBar.Size = UDim2.new(1, -20, 0, 30)
BottomBar.Position = UDim2.new(0, 10, 1, -35)
BottomBar.BackgroundTransparency = 1
BottomBar.Parent = MainFrame

-- Dragging Logic
local dragging = false
local dragInput, dragStart, startPos

local function update(input)
    local delta = input.Position - dragStart
    MainFrame.Position = UDim2.new(
        startPos.X.Scale, startPos.X.Offset + delta.X,
        startPos.Y.Scale, startPos.Y.Offset + delta.Y
    )
end

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TopBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

local dragConnection = UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)
table.insert(ActiveConnections, dragConnection)

-- Toggle Menu visibility via Right Alt
local toggleKeyConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.RightAlt then
        MainFrame.Visible = not MainFrame.Visible
    end
end)
table.insert(ActiveConnections, toggleKeyConnection)

-- UI Toggle Creator
local function CreateToggle(name, description, callback)
    ToggleStates[name] = false

    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = name .. "_Toggle"
    ToggleFrame.Size = UDim2.new(1, -5, 0, 50)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    ToggleFrame.BorderSizePixel = 1
    ToggleFrame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    ToggleFrame.Parent = Container

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -70, 0, 22)
    NameLabel.Position = UDim2.new(0, 10, 0, 5)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    NameLabel.TextSize = 13
    NameLabel.Font = Enum.Font.SourceSansBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = ToggleFrame

    local DescLabel = Instance.new("TextLabel")
    DescLabel.Size = UDim2.new(1, -70, 0, 18)
    DescLabel.Position = UDim2.new(0, 10, 0, 25)
    DescLabel.BackgroundTransparency = 1
    DescLabel.Text = description
    DescLabel.TextColor3 = Color3.fromRGB(130, 130, 130)
    DescLabel.TextSize = 11
    DescLabel.Font = Enum.Font.SourceSans
    DescLabel.TextXAlignment = Enum.TextXAlignment.Left
    DescLabel.Parent = ToggleFrame

    local SwitchButton = Instance.new("TextButton")
    SwitchButton.Size = UDim2.new(0, 45, 0, 24)
    SwitchButton.Position = UDim2.new(1, -55, 0.5, -12)
    SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    SwitchButton.BorderSizePixel = 1
    SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
    SwitchButton.Text = "OFF"
    SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    SwitchButton.Font = Enum.Font.SourceSansBold
    SwitchButton.TextSize = 11
    SwitchButton.Parent = ToggleFrame

    local function SetState(state)
        ToggleStates[name] = state
        if state then
            SwitchButton.BackgroundColor3 = Color3.fromRGB(50, 90, 50)
            SwitchButton.BorderColor3 = Color3.fromRGB(70, 140, 70)
            SwitchButton.Text = "ON"
            SwitchButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
            SwitchButton.Text = "OFF"
            SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        task.spawn(function()
            callback(ToggleStates[name])
        end)
    end

    SwitchButton.MouseButton1Click:Connect(function()
        SetState(not ToggleStates[name])
    end)

    return function(overrideState)
        if overrideState ~= nil then
            SetState(overrideState)
        end
        return ToggleStates[name]
    end
end

-- UI Value Toggle Creator
local function CreateValueToggle(name, description, defaultValue, onToggleCallback, onValueChangeCallback)
    ToggleStates[name] = false

    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = name .. "_Toggle"
    ToggleFrame.Size = UDim2.new(1, -5, 0, 50)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    ToggleFrame.BorderSizePixel = 1
    ToggleFrame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    ToggleFrame.Parent = Container

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -120, 0, 22)
    NameLabel.Position = UDim2.new(0, 10, 0, 5)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    NameLabel.TextSize = 13
    NameLabel.Font = Enum.Font.SourceSansBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = ToggleFrame

    local DescLabel = Instance.new("TextLabel")
    DescLabel.Size = UDim2.new(1, -120, 0, 18)
    DescLabel.Position = UDim2.new(0, 10, 0, 25)
    DescLabel.BackgroundTransparency = 1
    DescLabel.Text = description
    DescLabel.TextColor3 = Color3.fromRGB(130, 130, 130)
    DescLabel.TextSize = 11
    DescLabel.Font = Enum.Font.SourceSans
    DescLabel.TextXAlignment = Enum.TextXAlignment.Left
    DescLabel.Parent = ToggleFrame

    local InputBox = Instance.new("TextBox")
    InputBox.Size = UDim2.new(0, 45, 0, 24)
    InputBox.Position = UDim2.new(1, -105, 0.5, -12)
    InputBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    InputBox.BorderSizePixel = 1
    InputBox.BorderColor3 = Color3.fromRGB(60, 60, 60)
    InputBox.Text = tostring(defaultValue)
    InputBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    InputBox.Font = Enum.Font.SourceSansBold
    InputBox.TextSize = 11
    InputBox.ClearTextOnFocus = false
    InputBox.Parent = ToggleFrame

    local SwitchButton = Instance.new("TextButton")
    SwitchButton.Size = UDim2.new(0, 45, 0, 24)
    SwitchButton.Position = UDim2.new(1, -55, 0.5, -12)
    SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    SwitchButton.BorderSizePixel = 1
    SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
    SwitchButton.Text = "OFF"
    SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    SwitchButton.Font = Enum.Font.SourceSansBold
    SwitchButton.TextSize = 11
    SwitchButton.Parent = ToggleFrame

    local function SetState(state)
        ToggleStates[name] = state
        if state then
            SwitchButton.BackgroundColor3 = Color3.fromRGB(50, 90, 50)
            SwitchButton.BorderColor3 = Color3.fromRGB(70, 140, 70)
            SwitchButton.Text = "ON"
            SwitchButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
            SwitchButton.Text = "OFF"
            SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        task.spawn(function()
            onToggleCallback(ToggleStates[name])
        end)
    end

    InputBox.FocusLost:Connect(function()
        local num = tonumber(InputBox.Text)
        if num then
            onValueChangeCallback(num)
            if ToggleStates[name] then
                onToggleCallback(true)
            end
        else
            InputBox.Text = tostring(defaultValue)
        end
    end)

    SwitchButton.MouseButton1Click:Connect(function()
        SetState(not ToggleStates[name])
    end)

    return function(overrideState)
        if overrideState ~= nil then
            SetState(overrideState)
        end
        return ToggleStates[name]
    end
end

-- Create Standard Buttons
local function CreateButton(name, parent, callback)
    local Button = Instance.new("TextButton")
    Button.Name = name .. "_Button"
    Button.Size = UDim2.new(1, 0, 1, 0)
    Button.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    Button.BorderSizePixel = 1
    Button.BorderColor3 = Color3.fromRGB(60, 60, 60)
    Button.Text = name
    Button.TextColor3 = Color3.fromRGB(200, 200, 200)
    Button.Font = Enum.Font.SourceSansBold
    Button.TextSize = 12
    Button.Parent = parent

    Button.MouseButton1Click:Connect(callback)
    return Button
end

-- ========================================================
-- AUTOCLICKER LOGIC
-- ========================================================

local autoClickerThread

local function ToggleAutoClicker(enabled)
    AutoClickerActive = enabled
    if enabled then
        autoClickerThread = task.spawn(function()
            while AutoClickerActive do
                local mousePos = UserInputService:GetMouseLocation()
                VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 0)
                task.wait(0.01)
                VirtualInputManager:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 0)
                task.wait(AutoClickerDelay)
            end
        end)
    else
        AutoClickerActive = false
        if autoClickerThread then
            task.cancel(autoClickerThread)
            autoClickerThread = nil
        end
    end
end

-- Keybind selector UI
local autoClickerToggleFunc

local function CreateAutoClickerUI()
    local name = "AutoClicker"
    ToggleStates[name] = false

    local ToggleFrame = Instance.new("Frame")
    ToggleFrame.Name = name .. "_Toggle"
    ToggleFrame.Size = UDim2.new(1, -5, 0, 50)
    ToggleFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
    ToggleFrame.BorderSizePixel = 1
    ToggleFrame.BorderColor3 = Color3.fromRGB(40, 40, 40)
    ToggleFrame.Parent = Container

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -175, 0, 22)
    NameLabel.Position = UDim2.new(0, 10, 0, 5)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = name
    NameLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
    NameLabel.TextSize = 13
    NameLabel.Font = Enum.Font.SourceSansBold
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.Parent = ToggleFrame

    local DescLabel = Instance.new("TextLabel")
    DescLabel.Size = UDim2.new(1, -175, 0, 18)
    DescLabel.Position = UDim2.new(0, 10, 0, 25)
    DescLabel.BackgroundTransparency = 1
    DescLabel.Text = "Auto clicker with custom bind"
    DescLabel.TextColor3 = Color3.fromRGB(130, 130, 130)
    DescLabel.TextSize = 11
    DescLabel.Font = Enum.Font.SourceSans
    DescLabel.TextXAlignment = Enum.TextXAlignment.Left
    DescLabel.Parent = ToggleFrame

    -- Keybind Button
    local BindButton = Instance.new("TextButton")
    BindButton.Size = UDim2.new(0, 50, 0, 24)
    BindButton.Position = UDim2.new(1, -160, 0.5, -12)
    BindButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    BindButton.BorderSizePixel = 1
    BindButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
    BindButton.Text = "[" .. AutoClickerKeybind.Name .. "]"
    BindButton.TextColor3 = Color3.fromRGB(220, 220, 220)
    BindButton.Font = Enum.Font.SourceSansBold
    BindButton.TextSize = 11
    BindButton.Parent = ToggleFrame

    -- Speed/Delay Input Box
    local InputBox = Instance.new("TextBox")
    InputBox.Size = UDim2.new(0, 45, 0, 24)
    InputBox.Position = UDim2.new(1, -105, 0.5, -12)
    InputBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    InputBox.BorderSizePixel = 1
    InputBox.BorderColor3 = Color3.fromRGB(60, 60, 60)
    InputBox.Text = tostring(AutoClickerDelay)
    InputBox.TextColor3 = Color3.fromRGB(220, 220, 220)
    InputBox.Font = Enum.Font.SourceSansBold
    InputBox.TextSize = 11
    InputBox.ClearTextOnFocus = false
    InputBox.Parent = ToggleFrame

    -- Toggle ON/OFF Button
    local SwitchButton = Instance.new("TextButton")
    SwitchButton.Size = UDim2.new(0, 45, 0, 24)
    SwitchButton.Position = UDim2.new(1, -55, 0.5, -12)
    SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    SwitchButton.BorderSizePixel = 1
    SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
    SwitchButton.Text = "OFF"
    SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
    SwitchButton.Font = Enum.Font.SourceSansBold
    SwitchButton.TextSize = 11
    SwitchButton.Parent = ToggleFrame

    local function SetState(state)
        ToggleStates[name] = state
        if state then
            SwitchButton.BackgroundColor3 = Color3.fromRGB(50, 90, 50)
            SwitchButton.BorderColor3 = Color3.fromRGB(70, 140, 70)
            SwitchButton.Text = "ON"
            SwitchButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            SwitchButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
            SwitchButton.BorderColor3 = Color3.fromRGB(60, 60, 60)
            SwitchButton.Text = "OFF"
            SwitchButton.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        ToggleAutoClicker(ToggleStates[name])
    end

    -- Rebind Logic
    local listeningForBind = false
    BindButton.MouseButton1Click:Connect(function()
        listeningForBind = true
        BindButton.Text = "[...]"
        BindButton.TextColor3 = Color3.fromRGB(255, 200, 0)
    end)

    local bindConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if listeningForBind and input.UserInputType == Enum.UserInputType.Keyboard then
            AutoClickerKeybind = input.KeyCode
            BindButton.Text = "[" .. AutoClickerKeybind.Name .. "]"
            BindButton.TextColor3 = Color3.fromRGB(220, 220, 220)
            listeningForBind = false
        elseif not gameProcessed and input.KeyCode == AutoClickerKeybind then
            SetState(not ToggleStates[name])
        end
    end)
    table.insert(ActiveConnections, bindConnection)

    InputBox.FocusLost:Connect(function()
        local num = tonumber(InputBox.Text)
        if num and num > 0 then
            AutoClickerDelay = num
        else
            InputBox.Text = tostring(AutoClickerDelay)
        end
    end)

    SwitchButton.MouseButton1Click:Connect(function()
        SetState(not ToggleStates[name])
    end)
end

-- ========================================================
-- SPINBOT LOGIC
-- ========================================================

local spinAngularVelocity
local spinAttachment

local function ToggleSpinbot(enabled)
    local character = LocalPlayer.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if enabled then
        if root and humanoid then
            humanoid.AutoRotate = false

            spinAttachment = Instance.new("Attachment")
            spinAttachment.Name = "SpinbotAttachment"
            spinAttachment.Parent = root

            spinAngularVelocity = Instance.new("AngularVelocity")
            spinAngularVelocity.Name = "SpinbotVelocity"
            spinAngularVelocity.Attachment0 = spinAttachment
            spinAngularVelocity.MaxTorque = math.huge
            spinAngularVelocity.AngularVelocity = Vector3.new(0, SpinSpeed, 0)
            spinAngularVelocity.Parent = root
        end
    else
        if spinAngularVelocity then spinAngularVelocity:Destroy() spinAngularVelocity = nil end
        if spinAttachment then spinAttachment:Destroy() spinAttachment = nil end
        if humanoid then
            humanoid.AutoRotate = true
        end
    end
end

-- ========================================================
-- FLY & NOCLIP LOGIC
-- ========================================================

local flyConnection
local noclipConnection
local bg, bv

local function ToggleFly(enabled)
    FlyActive = enabled
    local character = LocalPlayer.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid then return end

    if enabled then
        humanoid.PlatformStand = true

        bg = Instance.new("BodyGyro")
        bg.P = 9e4
        bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)
        bg.cframe = root.CFrame
        bg.Parent = root

        bv = Instance.new("BodyVelocity")
        bv.velocity = Vector3.new(0, 0.1, 0)
        bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
        bv.Parent = root

        flyConnection = RunService.RenderStepped:Connect(function()
            if not FlyActive or not root or not humanoid then return end

            local camera = workspace.CurrentCamera
            local moveDir = Vector3.new()

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end

            bg.cframe = camera.CFrame
            bv.velocity = moveDir * FlySpeed
        end)

        noclipConnection = RunService.Stepped:Connect(function()
            if FlyActive and FlyNoclip and LocalPlayer.Character then
                for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if flyConnection then flyConnection:Disconnect() flyConnection = nil end
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
        if bg then bg:Destroy() bg = nil end
        if bv then bv:Destroy() bv = nil end
        
        if humanoid then
            humanoid.PlatformStand = false
        end
    end
end

-- ========================================================
-- ESP LOGIC
-- ========================================================

local function RemovePlayerESP(player)
    if ESP_Objects[player] then
        if ESP_Objects[player].Highlight then ESP_Objects[player].Highlight:Destroy() end
        if ESP_Objects[player].Billboard then ESP_Objects[player].Billboard:Destroy() end
        ESP_Objects[player] = nil
    end
end

local function ClearAllESP()
    for player, _ in pairs(ESP_Objects) do
        RemovePlayerESP(player)
    end
end

local function CreatePlayerESP(player)
    if player == LocalPlayer then return end
    RemovePlayerESP(player)

    local character = player.Character
    if not character then return end
    local head = character:FindFirstChild("Head")
    if not head then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "ANTARTIDA_ESP_Highlight"
    highlight.FillColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = character
    highlight.Parent = character

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ANTARTIDA_ESP_Billboard"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 30)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.SourceSansBold
    label.TextSize = 14
    label.Text = player.DisplayName .. " | 0studs | 100HP"
    label.Parent = billboard

    billboard.Parent = character

    ESP_Objects[player] = {
        Highlight = highlight,
        Billboard = billboard,
        Label = label
    }
end

local espUpdateConnection

local function ToggleESP(enabled)
    if enabled then
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                if player.Character then CreatePlayerESP(player) end
                player.CharacterAdded:Connect(function()
                    task.wait(0.2)
                    if ToggleStates["Player ESP"] then CreatePlayerESP(player) end
                end)
            end
        end

        local playerAddedConn = Players.PlayerAdded:Connect(function(player)
            player.CharacterAdded:Connect(function()
                task.wait(0.2)
                if ToggleStates["Player ESP"] then CreatePlayerESP(player) end
            end)
        end)
        table.insert(ActiveConnections, playerAddedConn)

        espUpdateConnection = RunService.RenderStepped:Connect(function()
            local localChar = LocalPlayer.Character
            local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")

            for player, espData in pairs(ESP_Objects) do
                if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") then
                    local targetRoot = player.Character.HumanoidRootPart
                    local humanoid = player.Character.Humanoid

                    local distance = localRoot and math.floor((localRoot.Position - targetRoot.Position).Magnitude) or 0
                    local health = math.floor(humanoid.Health)

                    espData.Label.Text = string.format("%s | %dstuds | %dHP", player.DisplayName, distance, health)
                else
                    RemovePlayerESP(player)
                end
            end
        end)
    else
        if espUpdateConnection then
            espUpdateConnection:Disconnect()
            espUpdateConnection = nil
        end
        ClearAllESP()
    end
end

-- ========================================================
-- WALKSPEED & JUMPPOWER LOGIC
-- ========================================================

local speedLoopConnection
local function ToggleSpeed(enabled)
    if enabled then
        speedLoopConnection = RunService.Stepped:Connect(function()
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.WalkSpeed = CustomWalkSpeed
                end
            end
        end)
    else
        if speedLoopConnection then
            speedLoopConnection:Disconnect()
            speedLoopConnection = nil
        end
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.WalkSpeed = DefaultWalkSpeed
            end
        end
    end
end

local jumpLoopConnection
local function ToggleJump(enabled)
    if enabled then
        jumpLoopConnection = RunService.Stepped:Connect(function()
            local character = LocalPlayer.Character
            if character then
                local humanoid = character:FindFirstChildOfClass("Humanoid")
                if humanoid then
                    humanoid.UseJumpPower = true
                    humanoid.JumpPower = CustomJumpPower
                end
            end
        end)
    else
        if jumpLoopConnection then
            jumpLoopConnection:Disconnect()
            jumpLoopConnection = nil
        end
        local character = LocalPlayer.Character
        if character then
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.JumpPower = DefaultJumpPower
            end
        end
    end
end

-- ========================================================
-- POPULATE MENU UI
-- ========================================================

-- Test Feature
CreateToggle("Test Feature", "Enable or disable test functionality", function(state)
    if state then
        print("[ANTARTIDA] Test Feature ACTIVATED")
    else
        print("[ANTARTIDA] Test Feature DEACTIVATED")
    end
end)

-- AutoClicker (with Keybind & Speed Input)
CreateAutoClickerUI()

-- Spinbot
CreateValueToggle("Spinbot", "Rotate player rapidly without affecting camera", SpinSpeed, function(state)
    ToggleSpinbot(state)
end, function(value)
    SpinSpeed = value
    if ToggleStates["Spinbot"] then
        ToggleSpinbot(true)
    end
end)

-- Fly
CreateValueToggle("Fly Speed", "Toggle fly and edit movement speed", FlySpeed, function(state)
    ToggleFly(state)
end, function(value)
    FlySpeed = value
end)

CreateToggle("Fly NoClip", "Toggle wall noclip during fly mode", function(state)
    FlyNoclip = state
end)

-- Player ESP
CreateToggle("Player ESP", "Show white highlight, distance and HP through walls", function(state)
    ToggleESP(state)
end)

-- WalkSpeed
CreateValueToggle("WalkSpeed", "Modify your character's movement speed", CustomWalkSpeed, function(state)
    ToggleSpeed(state)
end, function(value)
    CustomWalkSpeed = value
end)

-- JumpPower
CreateValueToggle("JumpPower", "Modify your character's jump height", CustomJumpPower, function(state)
    ToggleJump(state)
end, function(value)
    CustomJumpPower = value
end)

-- Destroy GUI Button
CreateButton("DestroyGUI", BottomBar, function()
    ToggleAutoClicker(false)
    ToggleSpinbot(false)
    ToggleFly(false)
    ToggleESP(false)
    ToggleSpeed(false)
    ToggleJump(false)

    for name, _ in pairs(ToggleStates) do
        ToggleStates[name] = false
    end

    for _, conn in ipairs(ActiveConnections) do
        if conn and conn.Connected then
            conn:Disconnect()
        end
    end
    table.clear(ActiveConnections)

    ScreenGui:Destroy()
    print("[ANTARTIDA] GUI and all features disabled successfully.")
end)
