-- Dtex Hub Galaxy V1 (DEV TOOL - Roblox Studio)
-- Put in StarterGui

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

-- STATES
local guiEnabled = false
local noclip = false
local speedOn = false
local jumpOn = false
local espOn = false

local defaultSpeed = 16
local defaultJump = 50

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "DtexHubGalaxyV1"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

-- main toggle button (circle)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 60, 0, 60)
toggleBtn.Position = UDim2.new(0, 20, 0.5, -30)
toggleBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
toggleBtn.Text = ""
toggleBtn.Parent = gui
toggleBtn.AutoButtonColor = true

local corner1 = Instance.new("UICorner", toggleBtn)
corner1.CornerRadius = UDim.new(1, 0)

local stroke1 = Instance.new("UIStroke", toggleBtn)
stroke1.Color = Color3.fromRGB(120, 0, 255)
stroke1.Thickness = 2

-- main frame
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 260, 0, 320)
frame.Position = UDim2.new(0.5, -130, 0.5, -160)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.Visible = false
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke2 = Instance.new("UIStroke", frame)
stroke2.Color = Color3.fromRGB(140, 0, 255)
stroke2.Thickness = 2

-- title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundTransparency = 1
title.Text = "DTEX HUB GALAXY V1"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

-- button creator
local function createBtn(txt, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9, 0, 0, 35)
    b.Position = UDim2.new(0.05, 0, 0, y)
    b.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Text = txt
    b.Font = Enum.Font.Gotham
    b.TextSize = 13
    b.Parent = frame

    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
    return b
end

local btnSpeed = createBtn("Speed: OFF", 40)
local btnJump  = createBtn("Jump: OFF", 85)
local btnNoclip = createBtn("Noclip: OFF", 130)
local btnESP   = createBtn("Player Info: OFF", 175)

-- toggle GUI
toggleBtn.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- SPEED
btnSpeed.MouseButton1Click:Connect(function()
    speedOn = not speedOn
    btnSpeed.Text = "Speed: " .. (speedOn and "ON" or "OFF")
    hum.WalkSpeed = speedOn and 28 or defaultSpeed
end)

-- JUMP
btnJump.MouseButton1Click:Connect(function()
    jumpOn = not jumpOn
    btnJump.Text = "Jump: " .. (jumpOn and "ON" or "OFF")
    hum.JumpPower = jumpOn and 120 or defaultJump
end)

-- NOCLIP (local only)
RunService.Stepped:Connect(function()
    if noclip and char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then
                v.CanCollide = false
            end
        end
    end
end)

btnNoclip.MouseButton1Click:Connect(function()
    noclip = not noclip
    btnNoclip.Text = "Noclip: " .. (noclip and "ON" or "OFF")
end)

-- PLAYER OVERHEAD INFO (Name + HP%)
local function makeBillboard(plr, character)
    local head = character:FindFirstChild("Head")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not head or not humanoid then return end

    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 120, 0, 40)
    bb.StudsOffset = Vector3.new(0, 2.5, 0)
    bb.AlwaysOnTop = true
    bb.Parent = head

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1,0,1,0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.fromRGB(255,255,255)
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 12
    txt.Parent = bb

    RunService.RenderStepped:Connect(function()
        if character and humanoid then
            local hp = math.floor((humanoid.Health / humanoid.MaxHealth) * 100)
            txt.Text = plr.Name .. " | " .. hp .. "%"
        end
    end)
end

local function setupPlayer(plr)
    if plr.Character then
        makeBillboard(plr, plr.Character)
    end
    plr.CharacterAdded:Connect(function(c)
        task.wait(1)
        makeBillboard(plr, c)
    end)
end

for _, p in pairs(Players:GetPlayers()) do
    if p ~= lp then
        setupPlayer(p)
    end
end

Players.PlayerAdded:Connect(function(p)
    if p ~= lp then
        setupPlayer(p)
    end
end)

-- highlight toggle (team debug style)
local function setHighlight(state)
    for _, p in pairs(Players:GetPlayers()) do
        if p.Character then
            local h = p.Character:FindFirstChild("DtexHighlight")
            if state then
                if not h then
                    local hl = Instance.new("Highlight")
                    hl.Name = "DtexHighlight"
                    hl.FillColor = Color3.fromRGB(0,255,0)
                    hl.OutlineColor = Color3.fromRGB(0,255,0)
                    hl.Parent = p.Character
                end
            else
                if h then h:Destroy() end
            end
        end
    end
end

btnESP.MouseButton1Click:Connect(function()
    espOn = not espOn
    btnESP.Text = "Player Info: " .. (espOn and "ON" or "OFF")
    setHighlight(espOn)
end)

-- reset handling
lp.CharacterAdded:Connect(function(c)
    char = c
    hum = c:WaitForChild("Humanoid")

    speedOn = false
    jumpOn = false
    noclip = false

    hum.WalkSpeed = defaultSpeed
    hum.JumpPower = defaultJump
end)
