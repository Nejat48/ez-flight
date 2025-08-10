local scriptSource = [[
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Initial flying state and speed
local flying = false
local speed = 50

local bodyPosition
local bodyGyro

local function toggleFly()
    flying = not flying
    if flying then
        bodyPosition = Instance.new("BodyPosition")
        bodyPosition.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyPosition.P = 1250
        bodyPosition.D = 100
        bodyPosition.Parent = humanoidRootPart

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bodyGyro.P = 3000
        bodyGyro.D = 100
        bodyGyro.Parent = humanoidRootPart
    else
        if bodyPosition then bodyPosition:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.E then
        toggleFly()
    end
end)

RunService.RenderStepped:Connect(function()
    if flying then
        local hrp = humanoidRootPart
        local lookVector = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
        if lookVector.Magnitude > 0 then
            lookVector = lookVector.Unit
        else
            lookVector = Vector3.new(0, 0, -1)
        end
        local rightVector = Vector3.new(hrp.CFrame.RightVector.X, 0, hrp.CFrame.RightVector.Z)
        if rightVector.Magnitude > 0 then
            rightVector = rightVector.Unit
        else
            rightVector = Vector3.new(1, 0, 0)
        end

        local moveDirection = Vector3.new()

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + lookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - lookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - rightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + rightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
            moveDirection = moveDirection - Vector3.new(0, 1, 0)
        end

        if moveDirection.Magnitude > 0 then
            moveDirection = moveDirection.Unit
            bodyPosition.Position = hrp.Position + moveDirection * speed
            bodyGyro.CFrame = CFrame.new(hrp.Position, hrp.Position + Vector3.new(lookVector.X, 0, lookVector.Z))
        else
            bodyPosition.Position = hrp.Position
        end
    end
end)

-- Create GUI
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlySpeedGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 100)
frame.Position = UDim2.new(0.5, -110, 0.8, 0)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.BorderSizePixel = 0
frame.Parent = screenGui

frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundTransparency = 1
title.Text = "Fly Speed Control"
title.Font = Enum.Font.SourceSansBold
title.TextSize = 20
title.TextColor3 = Color3.new(1, 1, 1)
title.Parent = frame

local speedLabel = Instance.new("TextLabel")
speedLabel.Position = UDim2.new(0, 10, 0, 35)
speedLabel.Size = UDim2.new(0, 100, 0, 20)
speedLabel.Text = "Speed: " .. tostring(speed)
speedLabel.TextColor3 = Color3.new(1, 1, 1)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.SourceSans
speedLabel.TextSize = 18
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = frame

local sliderBar = Instance.new("Frame")
sliderBar.Position = UDim2.new(0, 10, 0, 65)
sliderBar.Size = UDim2.new(1, -20, 0, 10)
sliderBar.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
sliderBar.Parent = frame

local sliderHandle = Instance.new("Frame")
sliderHandle.Size = UDim2.new(speed / 200, 0, 1, 0)
sliderHandle.BackgroundColor3 = Color3.fromRGB(170, 170, 170)
sliderHandle.Parent = sliderBar

-- Fix: Separate dragging state for slider and frame
local draggingSlider = false

local function updateSpeed(inputPosX)
    local barAbsolutePos = sliderBar.AbsolutePosition.X
    local barSize = sliderBar.AbsoluteSize.X

    local relativeX = math.clamp(inputPosX - barAbsolutePos, 0, barSize)
    local newSpeed = math.floor((relativeX / barSize) * 200)  -- max speed 200

    if newSpeed < 1 then newSpeed = 1 end
    speed = newSpeed
    speedLabel.Text = "Speed: " .. speed
    sliderHandle.Size = UDim2.new(speed / 200, 0, 1, 0)
end

sliderHandle.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
        frame.Draggable = false  -- disable dragging frame when slider dragged
    end
end)

sliderHandle.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = false
        frame.Draggable = true   -- re-enable dragging frame after
    end
end)

sliderBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = true
        frame.Draggable = false  -- disable dragging when dragging slider bar
        updateSpeed(input.Position.X)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
        updateSpeed(input.Position.X)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingSlider = false
        frame.Draggable = true   -- re-enable dragging frame after mouse button up
    end
end)
]]

loadstring(scriptSource)()
