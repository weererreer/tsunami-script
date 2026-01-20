local player = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local playerGui = player:WaitForChild("PlayerGui")

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "InmuneV7"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 160)
frame.Position = UDim2.new(0.5, -140, 0.5, -80)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "INMUNE OLAS V7 - INFINITO"
title.TextColor3 = Color3.fromRGB(255, 0, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = frame

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0.85, 0, 0, 50)
btn.Position = UDim2.new(0.075, 0, 0.3, 0)
btn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
btn.Text = "ACTIVAR V7"
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.TextScaled = true
btn.Font = Enum.Font.GothamBold
btn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 10)
btnCorner.Parent = btn

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, 0, 0, 30)
status.Position = UDim2.new(0, 0, 0.8, 0)
status.BackgroundTransparency = 1
status.Text = "OFF - Vulnerable"
status.TextColor3 = Color3.fromRGB(255, 100, 100)
status.TextScaled = true
status.Parent = frame

-- Variables
local active = false
local connections = {}

local function destroyWaveEnemies(char)
    for _, obj in pairs(workspace:GetDescendants()) do
        local name = obj.Name:lower()
        if (obj:IsA("Model") and obj:FindFirstChild("Humanoid") and obj ~= char) or
           name:find("enemy") or name:find("mob") or name:find("wave") or name:find("zombie") or name:find("boss") then
            local root = obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if root then
                local dist = (char.HumanoidRootPart.Position - root.Position).Magnitude
                if dist < 40 then  -- Rango grande para matar ola entera
                    obj:Destroy()
                end
            end
        end
    end
end

local function toggleInmune()
    active = not active
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return end

    if active then
        -- GODMODE TRIPLE
        connections.health1 = RunService.Heartbeat:Connect(function()
            hum.MaxHealth = math.huge
            hum.Health = math.huge
        end)
        connections.health2 = hum.HealthChanged:Connect(function()
            hum.Health = math.huge
        end)

        -- NOCLIP + SMALL HITBOX
        connections.noclip = RunService.Stepped:Connect(function()
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                    part.Size = Vector3.new(0.01, 0.01, 0.01)  -- Hitbox casi invisible
                end
            end
        end)

        -- DESTROY OLA ENTERA (kill aura masivo)
        connections.destroy = RunService.Heartbeat:Connect(function()
            destroyWaveEnemies(char)
        end)

        -- HOOK REMOTES DE DAÑO/KILL/WAVE + KICK/BAN
        local mt = getrawmetatable(game)
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            local args = {...}
            local name = tostring(self):lower()
            if method == "FireServer" and (name:find("damage") or name:find("kill") or name:find("hurt") or name:find("wave") or name:find("hit") or name:find("touch")) then
                return
            end
            if method == "Kick" or method == "Ban" then return end
            if self == hum and method == "TakeDamage" then return end
            return old(self, ...)
        end)
        setreadonly(mt, true)
        connections.hook = true  -- Marca para no desconectar mal

        btn.Text = "DESACTIVAR V7"
        btn.BackgroundColor3 = Color3.fromRGB(60, 255, 60)
        status.Text = "ON - Todo destruido/inmune"
        status.TextColor3 = Color3.fromRGB(60, 255, 60)
        game.StarterGui:SetCore("SendNotification", {
            Title = "V7 ACTIVADO",
            Text = "Olas destruidas + daño bloqueado (sobrevive infinito)",
            Duration = 6
        })
        print("V7 ON - Mata olas enteras + bloquea todo daño")
    else
        for _, conn in pairs(connections) do
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            end
        end
        connections = {}
        setreadonly(mt, false)
        mt.__namecall = old  -- Restaura hook
        setreadonly(mt, true)

        btn.Text = "ACTIVAR V7"
        btn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
        status.Text = "OFF"
        status.TextColor3 = Color3.fromRGB(255, 100, 100)
        game.StarterGui:SetCore("SendNotification", {Title = "V7 OFF", Duration = 3})
    end
end

btn.MouseButton1Click:Connect(toggleInmune)

-- Re-aplica al respawn
player.CharacterAdded:Connect(function()
    if active then
        wait(2)
        toggleInmune()
        toggleInmune()
    end
end)

print("GUI V7 cargada - activa ANTES de ola 2 y mata olas infinitas")
