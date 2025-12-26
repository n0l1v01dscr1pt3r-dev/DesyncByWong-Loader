repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

-- ==================== DESYNC STATE ====================
local DESYNC_ENABLED = false
local MOVE_SPEED = 800  -- Your real movement speed

-- ==================== TOGGLE WITH X KEY ====================
UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.X then
        DESYNC_ENABLED = not DESYNC_ENABLED
        print(DESYNC_ENABLED and "DESYNC ON — YOU ARE A GHOST" or "DESYNC OFF")
    end
end)

-- ==================== LAYER 1: FORCE CLIENT OWNERSHIP ====================
spawn(function()
    while task.wait(0.1) do
        pcall(function()
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part:SetNetworkOwner(player)
                end
            end
        end)
    end
end)

-- ==================== LAYER 2: SPOOF ZERO VELOCITY TO SERVER ====================
spawn(function()
    while task.wait() do
        pcall(function()
            hrp.AssemblyLinearVelocity = Vector3.new(
                math.random(-5,5),
                hrp.AssemblyLinearVelocity.Y,
                math.random(-5,5)
            )
            hrp.AssemblyAngularVelocity = Vector3.new(0,0,0)
        end)
    end
end)

-- ==================== LAYER 3: CLIENT-SIDE MOVEMENT (YOU MOVE FREELY) ====================
spawn(function()
    while task.wait() do
        if DESYNC_ENABLED then
            if humanoid.MoveDirection.Magnitude > 0 then
                hrp.Velocity = humanoid.MoveDirection * MOVE_SPEED
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                hrp.Velocity = Vector3.new(hrp.Velocity.X, 600, hrp.Velocity.Z)  -- Hold space to fly
            end
        end
    end
end)

-- ==================== LAYER 4: BREAK REPLICATION + HIDDEN PROPERTY SPOOF ====================
spawn(function()
    while task.wait(0.05) do
        pcall(function()
            sethiddenproperty(hrp, "NetworkIsSleeping", true)
            hrp.RootPriority = 127
            hrp.CustomPhysicalProperties = PhysicalProperties.new(0,0,0,0,0)
        end)
    end
end)

-- ==================== LAYER 5: ANTI-TP BACK FAILSAFE ====================
local lastRealPos = hrp.Position
RunService.Heartbeat:Connect(function()
    if DESYNC_ENABLED then
        local currentPos = hrp.Position
        local dist = (currentPos - lastRealPos).Magnitude
        if dist > 40 then  -- Server tried to TP/push you back
            hrp.CFrame = CFrame.new(lastRealPos)
        else
            lastRealPos = currentPos
        end
    end
end)

-- ==================== RESPAWN FIX ====================
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = newChar:WaitForChild("Humanoid")
    hrp = newChar:WaitForChild("HumanoidRootPart")
    lastRealPos = hrp.Position
end)

print("ULTIMATE DESYNC SCRIPT LOADED")

