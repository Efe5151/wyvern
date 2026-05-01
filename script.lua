--[[
    wyvernHub
    Özellikler: Silent Aim, ESP (Team Check), Bhop, SkinChanger, Speed, Jump, Keybinds
    Kısayol: Sağ Shift (Menü Aç/Kapat)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- --- ARAYÜZ AYARLARI ---
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local Layout = Instance.new("UIListLayout")

ScreenGui.Name = "wyvernUltimate"
ScreenGui.Parent = game.CoreGui

MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Size = UDim2.new(0, 240, 0, 420)
MainFrame.Position = UDim2.new(0.5, -120, 0.3, -100)
MainFrame.Active = true
MainFrame.Draggable = true

Instance.new("UICorner", MainFrame)
local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(255, 0, 100) -- Neon Pembe/Kırmızı Tema
Stroke.Thickness = 2

Title.Parent = MainFrame
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Title.Text = "wyvern Ultimate"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Font = Enum.Font.GothamBold
Instance.new("UICorner", Title)

Layout.Parent = MainFrame
Layout.Padding = UDim.new(0, 5)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local Spacer = Instance.new("Frame", MainFrame); Spacer.Size = UDim2.new(0, 1, 0, 45); Spacer.BackgroundTransparency = 1

-- --- DEĞİŞKENLER ---
local _Settings = {
    SilentAim = false,
    AimKey = Enum.KeyCode.E, -- Aimbot aktif etme tuşu
    TeamCheck = false,
    ESP = false,
    Bhop = false,
    WalkSpeed = 22,
    JumpPower = 50
}

-- --- MENÜ AÇMA/KAPAMA ---
UserInputService.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- --- BUTON VE AYAR FONKSİYONU ---
local function AddToggle(name, prop)
    local btn = Instance.new("TextButton", MainFrame)
    btn.Size = UDim2.new(0, 210, 0, 35)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
    btn.Text = name .. ": OFF"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.Gotham
    Instance.new("UICorner", btn)

    btn.MouseButton1Click:Connect(function()
        _Settings[prop] = not _Settings[prop]
        btn.Text = name .. (_Settings[prop] and ": ON" or ": OFF")
        btn.TextColor3 = _Settings[prop] and Color3.fromRGB(0, 255, 150) or Color3.new(1, 1, 1)
    end)
end

-- --- ÖZELLİKLERİ EKLE ---
AddToggle("Silent Aim", "SilentAim")
AddToggle("Team Check", "TeamCheck")
AddToggle("ESP", "ESP")
AddToggle("Bunny Hop", "Bhop")

-- Hız ve Zıplama İçin Basit Artırıcılar
AddToggle("Super Speed (80)", "SpeedMod")
AddToggle("Mega Jump (120)", "JumpMod")

-- --- CORE MANTIK ---

-- ESP & Team Check Sistemi
RunService.Heartbeat:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local isTeammate = (p.Team == LocalPlayer.Team)
            local hasESP = p.Character:FindFirstChild("wyvernESP")
            
            if _Settings.ESP then
                if _Settings.TeamCheck and isTeammate then
                    if hasESP then hasESP:Destroy() end
                else
                    if not hasESP then
                        local hl = Instance.new("Highlight", p.Character)
                        hl.Name = "wyvernESP"
                        hl.FillColor = isTeammate and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
                    end
                end
            elseif hasESP then
                hasESP:Destroy()
            end
        end
    end
    
    -- Speed & Jump
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        LocalPlayer.Character.Humanoid.WalkSpeed = _Settings.SpeedMod and 80 or 16
        LocalPlayer.Character.Humanoid.JumpPower = _Settings.JumpMod and 120 or 50
    end
end)

-- Silent Aim (Tuş Atamalı & Team Checkli)
local mt = getrawmetatable(game)
local old = mt.__index
setreadonly(mt, false)

mt.__index = newcclosure(function(t, k)
    if _Settings.SilentAim and t == Mouse and k == "Hit" then
        if UserInputService:IsKeyDown(_Settings.AimKey) then -- Belirlenen tuşa basılıyorsa (E tuşu)
            local target = nil
            local dist = 2000
            for _, v in pairs(Players:GetPlayers()) do
                if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Head") then
                    if not (_Settings.TeamCheck and v.Team == LocalPlayer.Team) then
                        local d = (v.Character.Head.Position - LocalPlayer.Character.Head.Position).Magnitude
                        if d < dist then dist = d target = v.Character.Head end
                    end
                end
            end
            if target then return target.CFrame end
        end
    end
    return old(t, k)
end)
setreadonly(mt, true)

-- Bhop
RunService.RenderStepped:Connect(function()
    if _Settings.Bhop and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.Jump = true
        end
    end
end)

print("wyvern Ultimate Hub Loaded! Press [E] for Silent Aim, [Right Shift] for Menu.")
