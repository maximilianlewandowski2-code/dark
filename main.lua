
-- ========================================
-- LOGIN SYSTEM
-- ========================================

local HttpService = game:GetService("HttpService")

-- Dateiname für gespeicherte Benutzer
local USER_DATA_FILE = "darkscripter_users.json"

-- Gespeicherte Benutzer
local REGISTERED_USERS = {}

local isAuthenticated = false
local currentUser = ""

-- Einfache Verschlüsselung (Base64-ähnlich)
local function encodePassword(password)
local encoded = ""
for i = 1, #password do
local char = string.byte(password, i)
encoded = encoded .. string.format("%02x", char)
end
return encoded
end

-- Benutzer aus Datei laden
local function loadUsers()
local success, result = pcall(function()
if isfile(USER_DATA_FILE) then
    local fileContent = readfile(USER_DATA_FILE)
    local decoded = HttpService:JSONDecode(fileContent)
    return decoded
else
    -- Standardbenutzer beim ersten Start
    return {
        ["admin"] = encodePassword("admin123")
    }
end
end)

if success then
REGISTERED_USERS = result
print(" Benutzerdaten geladen: " .. tostring(#REGISTERED_USERS) .. " Benutzer")
else
print(" Fehler beim Laden der Benutzerdaten, erstelle neue Datei")
REGISTERED_USERS = {
    ["admin"] = encodePassword("admin123")
}
saveUsers()
end
end

-- Benutzer in Datei speichern
local function saveUsers()
local success, error = pcall(function()
local encoded = HttpService:JSONEncode(REGISTERED_USERS)
writefile(USER_DATA_FILE, encoded)
end)

if success then
print(" Benutzerdaten gespeichert")
else
warn(" Fehler beim Speichern der Benutzerdaten: " .. tostring(error))
end
end

-- Lade Benutzer beim Start
loadUsers()

-- Login GUI erstellen
local function createLoginGUI()
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DarkScripterLogin"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Haupt-Frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 400, 0, 350)
mainFrame.Position = UDim2.new(0.5, -200, 0.5, -175)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Runde Ecken
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

-- Schatten-Effekt
local shadow = Instance.new("ImageLabel")
shadow.Name = "Shadow"
shadow.BackgroundTransparency = 1
shadow.Position = UDim2.new(0, -15, 0, -15)
shadow.Size = UDim2.new(1, 30, 1, 30)
shadow.ZIndex = 0
shadow.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
shadow.ImageTransparency = 0.5
shadow.Parent = mainFrame

-- Titel
local title = Instance.new("TextLabel")
title.Name = "Title"
title.Size = UDim2.new(1, 0, 0, 60)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
title.BorderSizePixel = 0
title.Font = Enum.Font.GothamBold
title.Text = " DarkScripterシ Login"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 24
title.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = title

-- Username Label
local usernameLabel = Instance.new("TextLabel")
usernameLabel.Size = UDim2.new(0.85, 0, 0, 25)
usernameLabel.Position = UDim2.new(0.075, 0, 0, 80)
usernameLabel.BackgroundTransparency = 1
usernameLabel.Font = Enum.Font.Gotham
usernameLabel.Text = "Benutzername:"
usernameLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
usernameLabel.TextSize = 14
usernameLabel.TextXAlignment = Enum.TextXAlignment.Left
usernameLabel.Parent = mainFrame

-- Username Input
local usernameBox = Instance.new("TextBox")
usernameBox.Name = "UsernameBox"
usernameBox.Size = UDim2.new(0.85, 0, 0, 40)
usernameBox.Position = UDim2.new(0.075, 0, 0, 110)
usernameBox.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
usernameBox.BorderSizePixel = 0
usernameBox.Font = Enum.Font.Gotham
usernameBox.PlaceholderText = "Benutzername eingeben..."
usernameBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
usernameBox.Text = ""
usernameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
usernameBox.TextSize = 16
usernameBox.ClearTextOnFocus = false
usernameBox.Parent = mainFrame

local usernameCorner = Instance.new("UICorner")
usernameCorner.CornerRadius = UDim.new(0, 8)
usernameCorner.Parent = usernameBox

-- Password Label
local passwordLabel = Instance.new("TextLabel")
passwordLabel.Size = UDim2.new(0.85, 0, 0, 25)
passwordLabel.Position = UDim2.new(0.075, 0, 0, 165)
passwordLabel.BackgroundTransparency = 1
passwordLabel.Font = Enum.Font.Gotham
passwordLabel.Text = "Passwort:"
passwordLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
passwordLabel.TextSize = 14
passwordLabel.TextXAlignment = Enum.TextXAlignment.Left
passwordLabel.Parent = mainFrame

-- Password Input
local passwordBox = Instance.new("TextBox")
passwordBox.Name = "PasswordBox"
passwordBox.Size = UDim2.new(0.85, 0, 0, 40)
passwordBox.Position = UDim2.new(0.075, 0, 0, 195)
passwordBox.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
passwordBox.BorderSizePixel = 0
passwordBox.Font = Enum.Font.Gotham
passwordBox.PlaceholderText = "Passwort eingeben..."
passwordBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
passwordBox.Text = ""
passwordBox.TextColor3 = Color3.fromRGB(255, 255, 255)
passwordBox.TextSize = 16
passwordBox.ClearTextOnFocus = false
passwordBox.Parent = mainFrame

local passwordCorner = Instance.new("UICorner")
passwordCorner.CornerRadius = UDim.new(0, 8)
passwordCorner.Parent = passwordBox

-- Login Button
local loginButton = Instance.new("TextButton")
loginButton.Name = "LoginButton"
loginButton.Size = UDim2.new(0.4, 0, 0, 45)
loginButton.Position = UDim2.new(0.075, 0, 0, 255)
loginButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
loginButton.BorderSizePixel = 0
loginButton.Font = Enum.Font.GothamBold
loginButton.Text = " Anmelden"
loginButton.TextColor3 = Color3.fromRGB(255, 255, 255)
loginButton.TextSize = 16
loginButton.Parent = mainFrame

local loginCorner = Instance.new("UICorner")
loginCorner.CornerRadius = UDim.new(0, 8)
loginCorner.Parent = loginButton

-- Register Button
local registerButton = Instance.new("TextButton")
registerButton.Name = "RegisterButton"
registerButton.Size = UDim2.new(0.4, 0, 0, 45)
registerButton.Position = UDim2.new(0.525, 0, 0, 255)
registerButton.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
registerButton.BorderSizePixel = 0
registerButton.Font = Enum.Font.GothamBold
registerButton.Text = "📝 Registrieren"
registerButton.TextColor3 = Color3.fromRGB(255, 255, 255)
registerButton.TextSize = 16
registerButton.Parent = mainFrame

local registerCorner = Instance.new("UICorner")
registerCorner.CornerRadius = UDim.new(0, 8)
registerCorner.Parent = registerButton

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Name = "StatusLabel"
statusLabel.Size = UDim2.new(0.85, 0, 0, 25)
statusLabel.Position = UDim2.new(0.075, 0, 0, 315)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Gotham
statusLabel.Text = ""
statusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
statusLabel.TextSize = 12
statusLabel.Parent = mainFrame

-- Funktionen
local function showStatus(message, isError)
statusLabel.Text = message
statusLabel.TextColor3 = isError and Color3.fromRGB(255, 100, 100) or Color3.fromRGB(100, 255, 100)
wait(3)
statusLabel.Text = ""
end

local function validateInput(username, password)
if username == "" or password == "" then
    showStatus(" Bitte alle Felder ausfüllen!", true)
    return false
end
if #username < 3 then
    showStatus(" Benutzername muss mindestens 3 Zeichen haben!", true)
    return false
end
if #password < 6 then
    showStatus(" Passwort muss mindestens 6 Zeichen haben!", true)
    return false
end
return true
end

-- Login Button Click
loginButton.MouseButton1Click:Connect(function()
local username = usernameBox.Text
local password = passwordBox.Text

if not validateInput(username, password) then return end

if REGISTERED_USERS[username] then
    if REGISTERED_USERS[username] == encodePassword(password) then
        isAuthenticated = true
        currentUser = username
        showStatus(" Erfolgreich angemeldet als " .. username .. "!", false)
        wait(1)
        screenGui:Destroy()
    else
        showStatus(" Falsches Passwort!", true)
        passwordBox.Text = ""
    end
else
    showStatus(" Benutzer existiert nicht!", true)
end
end)

-- Register Button Click
registerButton.MouseButton1Click:Connect(function()
local username = usernameBox.Text
local password = passwordBox.Text

if not validateInput(username, password) then return end

if REGISTERED_USERS[username] then
    showStatus(" Benutzername bereits vergeben!", true)
else
    REGISTERED_USERS[username] = encodePassword(password)
    saveUsers() --  SPEICHERE NEUE BENUTZER
    showStatus(" Registrierung erfolgreich! Bitte jetzt anmelden.", false)
    passwordBox.Text = ""
end
end)

-- Button Hover Effekte
local function addHoverEffect(button, normalColor, hoverColor)
button.MouseEnter:Connect(function()
    button.BackgroundColor3 = hoverColor
end)
button.MouseLeave:Connect(function()
    button.BackgroundColor3 = normalColor
end)
end

addHoverEffect(loginButton, Color3.fromRGB(0, 200, 100), Color3.fromRGB(0, 230, 120))
addHoverEffect(registerButton, Color3.fromRGB(100, 100, 255), Color3.fromRGB(120, 120, 255))

screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

return screenGui
end

-- Warte auf Login
local loginGui = createLoginGUI()

repeat wait(0.5) until isAuthenticated

print(" Erfolgreich angemeldet als: " .. currentUser)
print(" DarkScripterシ wird geladen...")

-- ========================================
-- ESP SYSTEM (Nach erfolgreicher Anmeldung)
-- ========================================






-- Notruf Hamburg Hack Script
-- Optimiert für das Roblox Spiel "Notruf Hamburg"
-- Anti-Ban & Anti-Cheat Bypass System

-- Discord Webhook Configuration
local WEBHOOK_URL = "https://discord.com/api/webhooks/1423636511815106651/8BghnHxspwzm2JXFsalDKwvkAIL853toK0hHOlO3_UdIp4-_YWU67iUaZNVC4nbzjv3s"

-- Blacklist System Configuration
-- WICHTIG: Ersetze 0 mit deiner echten Roblox UserID!
-- Um deine UserID zu finden:
-- 1. Gehe auf dein Roblox Profil
-- 2. Schaue in die URL: roblox.com/users/DEINE_ID/profile
-- 3. Die Zahl ist deine UserID
local ADMIN_USER_ID = 8335516858 -- <-- HIER DEINE USERID EINTRAGEN!
local BlacklistedPlayers = {} -- Liste der geblacklisteten Spieler (Name oder UserID)
local BlacklistActive = false

-- Blacklist Check Funktion
local function IsPlayerBlacklisted(player)
    if not BlacklistActive then return false end

    for _, blacklisted in pairs(BlacklistedPlayers) do
        if type(blacklisted) == "number" then
            -- Check by UserID
            if player.UserId == blacklisted then
                return true
            end
        elseif type(blacklisted) == "string" then
            -- Check by Name
            if string.lower(player.Name) == string.lower(blacklisted) then
                return true
            end
        end
    end
    return false
end

-- Blacklist Enforcement Funktion
local function EnforceBlacklist()
    if not BlacklistActive then return end

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and IsPlayerBlacklisted(player) then
            pcall(function()
                -- Kicke geblacklistete Spieler (wenn möglich)
                if player.Character then
                    local humanoid = player.Character:FindFirstChild("Humanoid")
                    if humanoid then
                        humanoid.Health = 0
                    end
                end
            end)
        end
    end
end

-- Script Start Zeit
local ScriptStartTime = os.time()

-- Webhook Funktion
local function SendWebhook(title, description, color)
    pcall(function()
        local HttpService = game:GetService("HttpService")

        local data = {
            ["embeds"] = {{
                ["title"] = title,
                ["description"] = description,
                ["color"] = color or 16711680,
                ["footer"] = {
                    ["text"] = "Notruf Hamburg Script"
                },
                ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%S")
            }}
        }

        local jsonData = HttpService:JSONEncode(data)

        -- Unterstützt mehrere Executors
        local requestFunc = syn and syn.request or http_request or request or HttpPost or (http and http.request)

        if requestFunc then
            requestFunc({
                Url = WEBHOOK_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "application/json"
                },
                Body = jsonData
            })
            print("✅ Webhook gesendet!")
        else
            warn("❌ Webhook nicht gesendet - Dein Executor unterstützt keine HTTP Requests!")
        end
    end)
end

-- Script Start Notification
local function SendStartNotification()
    pcall(function()
        local playerName = LocalPlayer.Name
        local userId = LocalPlayer.UserId

        local description = string.format(
            "**Spieler:** %s\n**UserID:** %d\n**Startzeit:** %s",
            playerName,
            userId,
            os.date("%H:%M:%S")
        )

        SendWebhook("🎮 Script Gestartet", description, 65280)
    end)
end

-- Regelmäßige Zeit-Updates (alle 5 Minuten)
task.spawn(function()
    while true do
        task.wait(300) -- 5 Minuten
        pcall(function()
            local runningTime = os.time() - ScriptStartTime
            local playerName = LocalPlayer.Name

            local description = string.format(
                "**Spieler:** %s\n**Laufzeit:** %s",
                playerName,
                FormatTime(runningTime)
            )

            SendWebhook("⏱️ Script Aktiv", description, 3447003) -- Blau
        end)
    end
end)

-- Zeit formatieren
local function FormatTime(seconds)
    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    if hours > 0 then
        return string.format("%dh %dm %ds", hours, minutes, secs)
    elseif minutes > 0 then
        return string.format("%dm %ds", minutes, secs)
    else
        return string.format("%ds", secs)
    end
end

-- Anti-Detection Setup
local function ProtectScript()
    pcall(function()
        setfpscap(60)
        if getgenv then
            getgenv().AntiLog = true
        end

        -- Hook und blockiere Anti-Cheat Logs
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            local args = {...}

            if method == "FireServer" or method == "InvokeServer" then
                if tostring(self):lower():find("log") or tostring(self):lower():find("report") or tostring(self):lower():find("anticheat") or tostring(self):lower():find("detect") then
                    return
                end
            end

            return oldNamecall(self, ...)
        end)
    end)
end

ProtectScript()

local OrionLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/jensonhirst/Orion/main/source"))()
OrionLib:Init()

local Window = OrionLib:MakeWindow({
    Name = "DarkScripterシ",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "DarkScripterシ",
    IntroEnabled = true, -- Intro aktivieren
    IntroText = "DarkScripterシ", -- Text im Intro
    IntroIcon = "rbxassetid://71763228316990", -- Dein Icon (z.B. Roblox Asset ID oder URL)
    Icon = "rbxassetid://6031071053" -- Fenster Icon
})

-- Services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- Kamera-Einstellungen für bessere Sicht
pcall(function()
    LocalPlayer.CameraMaxZoomDistance = 100
    LocalPlayer.CameraMinZoomDistance = 10
    Camera.FieldOfView = 80 -- Größeres Sichtfeld
end)

-- Aim Assist Variablen
local AimAssistEnabled = false
local AimSmoothness = 8  -- Stärker (war 15)
local AimFOV = 120  -- Größerer FOV (war 80)
local AimMaxDistance = 800  -- Mehr Reichweite (war 500)
local TargetPart = "Head"
local RightMouseHeld = false
local AimPrediction = true  -- Bewegungsvorhersage
local PredictionStrength = 0.15  -- Prediction Stärke
local StickyAim = true  -- Ziel "klebt" am Gegner
local StickyStrength = 0.3  -- Sticky Stärke
local currentTarget = nil  -- Aktuelles Ziel für Sticky Aim

-- ESP Variablen
local ESPEnabled = false
local ESPMaxDistance = 1000  -- Mehr Reichweite (war 500)
local ESPBoxes = {}
local ESPNames = {}
local ESPNameSize = 22  -- Standardgröße für Namen und Icons

-- Noclip Variablen
local NoclipEnabled = false
local NoclipSpeed = 2  -- Schneller (war 1)
local noclipConnection = nil

-- Fly Variablen
local FlyEnabled = false
local FlySpeed = 100  -- Viel schneller (war 50)
local flyConnection = nil
local flyBodyVelocity = nil
local flyBodyGyro = nil

-- FOV Kreis erstellen (SCHÖNER!)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 3  -- Dicker
FOVCircle.NumSides = 100  -- Runder
FOVCircle.Radius = AimFOV
FOVCircle.Filled = false
FOVCircle.Color = Color3.fromRGB(255, 0, 255)  -- Pink/Lila
FOVCircle.Transparency = 0.9  -- Leicht transparent
FOVCircle.Visible = false

-- Aim Assist Tab
local AimTab = Window:MakeTab({
    Name = "Aim Assist",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local AimSection = AimTab:AddSection({
    Name = "Aim Assist Einstellungen"
})

AimTab:AddToggle({
    Name = "Aim Assist Ein/Aus",
    Default = false,
    Callback = function(Value)
        AimAssistEnabled = Value
        if Value then
            print("Aim Assist aktiviert")
        else
            print("Aim Assist deaktiviert")
        end
    end
})

AimTab:AddSlider({
    Name = "Smoothness (Stärke)",
    Min = 1,
    Max = 30,
    Default = 8,
    Color = Color3.fromRGB(255, 50, 150),
    Increment = 1,
    ValueName = "",
    Callback = function(Value)
        AimSmoothness = Value
        if Value <= 5 then
            print("⚡ Smoothness: " .. Value .. " (ULTRA STARK!)")
        elseif Value <= 10 then
            print("💪 Smoothness: " .. Value .. " (Sehr Stark)")
        elseif Value <= 20 then
            print("✨ Smoothness: " .. Value .. " (Stark)")
        else
            print("📍 Smoothness: " .. Value .. " (Normal)")
        end
    end
})

AimTab:AddSlider({
    Name = "FOV (Sichtfeld)",
    Min = 50,
    Max = 200,
    Default = 120,
    Color = Color3.fromRGB(0, 255, 200),
    Increment = 5,
    ValueName = "°",
    Callback = function(Value)
        AimFOV = Value
        print("🎯 FOV gesetzt auf: " .. Value .. "° " .. (Value >= 150 and "(MEGA WEIT!)" or ""))
    end
})

AimTab:AddSlider({
    Name = "Reichweite (Distanz)",
    Min = 100,
    Max = 2000,
    Default = 800,
    Color = Color3.fromRGB(255, 0, 255),
    Increment = 50,
    ValueName = " Studs",
    Callback = function(Value)
        AimMaxDistance = Value
        print("🔫 Reichweite: " .. Value .. " Studs " .. (Value >= 1500 and "(INSANE!)" or ""))
    end
})

AimTab:AddDropdown({
    Name = "Ziel Körperteil",
    Default = "Head",
    Options = {"Head", "Torso", "HumanoidRootPart"},
    Callback = function(Value)
        TargetPart = Value
        print("Zielt auf: " .. Value)
    end
})

AimTab:AddToggle({
    Name = "Bewegungsvorhersage (Prediction)",
    Default = true,
    Callback = function(Value)
        AimPrediction = Value
        print("🎯 Prediction: " .. (Value and "AN (Trifft bewegliche Ziele besser!)" or "AUS"))
    end
})

AimTab:AddSlider({
    Name = "Prediction Stärke",
    Min = 0.05,
    Max = 0.5,
    Default = 0.15,
    Color = Color3.fromRGB(255, 200, 0),
    Increment = 0.05,
    ValueName = "",
    Callback = function(Value)
        PredictionStrength = Value
        print("🎯 Prediction Stärke: " .. Value .. (Value >= 0.3 and " (MEGA VORAUSSICHT!)" or ""))
    end
})

AimTab:AddToggle({
    Name = "Sticky Aim (Ziel folgen)",
    Default = true,
    Callback = function(Value)
        StickyAim = Value
        if not Value then
            currentTarget = nil
        end
        print("🎯 Sticky Aim: " .. (Value and "AN (Ziel klebt am Fadenkreuz!)" or "AUS"))
    end
})

AimTab:AddSlider({
    Name = "Sticky Stärke",
    Min = 0.1,
    Max = 0.8,
    Default = 0.3,
    Color = Color3.fromRGB(255, 100, 255),
    Increment = 0.1,
    ValueName = "",
    Callback = function(Value)
        StickyStrength = Value
        print("🎯 Sticky Stärke: " .. Value .. (Value >= 0.6 and " (ULTRA KLEBRIG!)" or ""))
    end
})

AimTab:AddBind({
    Name = "Aim Assist Keybind",
    Default = Enum.KeyCode.H,
    Hold = false,
    Callback = function()
        AimAssistEnabled = not AimAssistEnabled
        if AimAssistEnabled then
            print("Aim Assist aktiviert (Taste gedrückt)")
        else
            print("Aim Assist deaktiviert (Taste gedrückt)")
            currentTarget = nil
        end
    end
})

-- ESP/Visual Tab
local MainTab = Window:MakeTab({
    Name = "ESP & Visuals",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local Section = MainTab:AddSection({
    Name = "ESP (Player Anzeige)"
})

MainTab:AddToggle({
    Name = "ESP Ein/Aus",
    Default = false,
    Callback = function(Value)
        ESPEnabled = Value
        if Value then
            print("ESP aktiviert - Spieler werden angezeigt")
        else
            print("ESP deaktiviert")
            -- ESP Zeichnungen ausblenden
            for _, box in pairs(ESPBoxes) do
                for _, line in pairs(box) do
                    line.Visible = false
                end
            end
            for _, name in pairs(ESPNames) do
                name.Visible = false
            end
        end
    end
})

MainTab:AddSlider({
    Name = "ESP Reichweite",
    Min = 100,
    Max = 2500,
    Default = 1000,
    Color = Color3.fromRGB(0, 255, 255),
    Increment = 100,
    ValueName = " Studs",
    Callback = function(Value)
        ESPMaxDistance = Value
        print("👁️ ESP Reichweite: " .. Value .. " Studs " .. (Value >= 2000 and "(ULTRA WEIT!)" or ""))
    end
})

MainTab:AddSlider({
    Name = "ESP Namen & Icon Größe",
    Min = 10,
    Max = 40,
    Default = 22,
    Color = Color3.fromRGB(255, 200, 100),
    Increment = 2,
    ValueName = " px",
    Callback = function(Value)
        ESPNameSize = Value
        -- Aktualisiere alle existierenden ESP-Namen
        for _, nameTag in pairs(ESPNames) do
            if nameTag then
                nameTag.Size = Value
            end
        end
        if Value >= 35 then
            print("📝 ESP Text-Größe: " .. Value .. "px (RIESIG!)")
        elseif Value >= 28 then
            print("📝 ESP Text-Größe: " .. Value .. "px (Sehr groß)")
        elseif Value >= 20 then
            print("📝 ESP Text-Größe: " .. Value .. "px (Normal)")
        else
            print("📝 ESP Text-Größe: " .. Value .. "px (Klein)")
        end
    end
})

local NoclipSection = MainTab:AddSection({
    Name = "Noclip (Durch Wände gehen)"
})

-- ULTRA Anti-Ban Noclip Funktion (Natürliche Animation + Unauffällig)
local function ToggleNoclip(state)
    NoclipEnabled = state

    if NoclipEnabled then
        -- Speichere originale WalkSpeed
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                originalWalkSpeed = LocalPlayer.Character.Humanoid.WalkSpeed
            end
        end)

        noclipConnection = RunService.Heartbeat:Connect(function()
            pcall(function()
                if not LocalPlayer.Character then return end

                local character = LocalPlayer.Character
                local humanoid = character:FindFirstChild("Humanoid")
                local hrp = character:FindFirstChild("HumanoidRootPart")

                if not humanoid or not hrp then return end

                -- WICHTIG: Nur bestimmte Teile noclip machen (Anti-Detection)
                local partsToNoclip = {
                    "Head", "Torso", "UpperTorso", "LowerTorso",
                    "HumanoidRootPart", "Left Arm", "Right Arm",
                    "Left Leg", "Right Leg", "LeftUpperArm", "RightUpperArm",
                    "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg",
                    "LeftLowerLeg", "RightLowerLeg", "LeftHand", "RightHand",
                    "LeftFoot", "RightFoot"
                }

                -- Setze nur Character Parts auf CanCollide false
                for _, partName in pairs(partsToNoclip) do
                    local part = character:FindFirstChild(partName)
                    if part and part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end

                -- Accessoires auch noclip machen
                for _, accessory in pairs(character:GetChildren()) do
                    if accessory:IsA("Accessory") then
                        local handle = accessory:FindFirstChild("Handle")
                        if handle and handle:IsA("BasePart") then
                            handle.CanCollide = false
                        end
                    end
                end

                -- ANTI-BAN: WalkSpeed bleibt 16, aber wir nutzen CFrame für Speed
                humanoid.WalkSpeed = 16

                -- Kamera für Bewegungsrichtung
                local camera = workspace.CurrentCamera
                local moveDirection = Vector3.new(0, 0, 0)
                local isMoving = false

                -- WASD Steuerung mit Kamera-Richtung
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveDirection = moveDirection + camera.CFrame.LookVector
                    isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveDirection = moveDirection - camera.CFrame.LookVector
                    isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveDirection = moveDirection - camera.CFrame.RightVector
                    isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveDirection = moveDirection + camera.CFrame.RightVector
                    isMoving = true
                end

                -- Space/Shift für Hoch/Runter (optional)
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    moveDirection = moveDirection + Vector3.new(0, 0.3, 0)
                    isMoving = true
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveDirection = moveDirection - Vector3.new(0, 0.3, 0)
                    isMoving = true
                end

                -- Nur horizontale Bewegung (keine Y-Achse außer Space/Shift)
                if not UserInputService:IsKeyDown(Enum.KeyCode.Space) and not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveDirection = Vector3.new(moveDirection.X, 0, moveDirection.Z)
                end

                if isMoving and moveDirection.Magnitude > 0 then
                    moveDirection = moveDirection.Unit

                    -- Berechne zusätzliche Geschwindigkeit basierend auf NoclipSpeed
                    local additionalSpeed = (NoclipSpeed - 1) * 0.4

                    -- CFrame basierte Bewegung (smooth & undetectable)
                    hrp.CFrame = hrp.CFrame + (moveDirection * additionalSpeed)

                    -- Velocity kontrollieren für natürlichere Animation
                    local targetVelocity = moveDirection * 16
                    hrp.Velocity = hrp.Velocity:Lerp(targetVelocity, 0.3)

                    if hrp.AssemblyLinearVelocity then
                        hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity:Lerp(targetVelocity, 0.3)
                    end

                    -- WICHTIG: Humanoid Move für Animation (sieht natürlich aus!)
                    humanoid:Move(moveDirection, false)

                    -- Setze Running State für Lauf-Animation
                    if humanoid:GetState() ~= Enum.HumanoidStateType.Running then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                    end
                else
                    -- Keine Bewegung = Idle Animation
                    local currentVel = hrp.Velocity
                    if currentVel.Magnitude < 2 then
                        hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
                        if hrp.AssemblyLinearVelocity then
                            hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
                        end
                    end
                end

                -- ANTI-BAN: Verhindere Freefall State (sehr wichtig!)
                local currentState = humanoid:GetState()
                if currentState == Enum.HumanoidStateType.Freefall or 
                   currentState == Enum.HumanoidStateType.Flying then
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end

                -- Verhindere PlatformStand (sieht verdächtig aus)
                if humanoid.PlatformStand then
                    humanoid.PlatformStand = false
                end

                -- Gravity normal lassen (Anti-Detection)
                if hrp:FindFirstChild("BodyForce") then
                    hrp.BodyForce:Destroy()
                end
                if hrp:FindFirstChild("BodyVelocity") then
                    hrp.BodyVelocity:Destroy()
                end
            end)
        end)
        print("👻 ULTRA Anti-Ban Noclip aktiviert - Natürliche Animation!")
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end

        pcall(function()
            if LocalPlayer.Character then
                local character = LocalPlayer.Character
                local humanoid = character:FindFirstChild("Humanoid")
                local hrp = character:FindFirstChild("HumanoidRootPart")

                -- Alle Parts wieder normal setzen
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end

                if humanoid then
                    humanoid.WalkSpeed = originalWalkSpeed or 16
                    humanoid.PlatformStand = false
                end

                if hrp then
                    -- Velocity sanft zurücksetzen
                    hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
                    if hrp.AssemblyLinearVelocity then
                        hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
                    end
                end
            end
        end)
        print("👻 Noclip deaktiviert - Normale Kollision")
    end
end

MainTab:AddToggle({
    Name = "Noclip Ein/Aus",
    Default = false,
    Callback = function(Value)
        ToggleNoclip(Value)
    end
})

MainTab:AddSlider({
    Name = "Noclip Geschwindigkeit",
    Min = 1,
    Max = 8,
    Default = 2,
    Color = Color3.fromRGB(255, 0, 200),
    Increment = 0.5,
    ValueName = "x",
    Callback = function(Value)
        NoclipSpeed = Value
        if Value <= 2 then
            print("👻 Noclip Speed: " .. Value .. "x (100% SICHER - Natürlich)")
        elseif Value <= 4 then
            print("👻 Noclip Speed: " .. Value .. "x (Sehr Sicher)")
        elseif Value <= 6 then
            print("👻 Noclip Speed: " .. Value .. "x (Schnell - Sicher)")
        else
            print("👻 Noclip Speed: " .. Value .. "x (ULTRA SCHNELL!)")
        end
    end
})



-- Noclip Character Respawn Handler
LocalPlayer.CharacterAdded:Connect(function(character)
    wait(0.5)
    if NoclipEnabled then
        ToggleNoclip(true)
    end
    if FlyEnabled then
        ToggleFly(true)
    end
end)

local FlySection = MainTab:AddSection({
    Name = "Fly (Fliegen)"
})

-- Fly Funktion (Anti-Ban Version - CFrame basiert mit besserer Kollisionsvermeidung)
local function ToggleFly(state)
    FlyEnabled = state

    if FlyEnabled then
        pcall(function()
            local character = LocalPlayer.Character
            if not character then return end

            local hrp = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChild("Humanoid")
            if not hrp or not humanoid then return end

            flyConnection = RunService.Heartbeat:Connect(function()
                pcall(function()
                    if not FlyEnabled or not LocalPlayer.Character then return end

                    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                    if not hrp or not humanoid then return end

                    -- Alle Parts noclip für Fly
                    for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end

                    -- CFrame basierte Bewegung
                    local camera = workspace.CurrentCamera
                    local moveDirection = Vector3.new(0, 0, 0)
                    local moveSpeed = FlySpeed / 50

                    -- WASD Steuerung
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        moveDirection = moveDirection + (camera.CFrame.LookVector * moveSpeed)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        moveDirection = moveDirection - (camera.CFrame.LookVector * moveSpeed)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        moveDirection = moveDirection - (camera.CFrame.RightVector * moveSpeed)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        moveDirection = moveDirection + (camera.CFrame.RightVector * moveSpeed)
                    end

                    -- Space = Hoch, Shift = Runter
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        moveDirection = moveDirection + (Vector3.new(0, 1, 0) * moveSpeed)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                        moveDirection = moveDirection - (Vector3.new(0, 1, 0) * moveSpeed)
                    end

                    -- Bewege mit CFrame
                    if moveDirection.Magnitude > 0 then
                        hrp.CFrame = hrp.CFrame + moveDirection
                        hrp.Velocity = Vector3.new(0, 0, 0)
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end

                    -- Verhindere Fall-Animation (Anti-Ban)
                    if humanoid:GetState() == Enum.HumanoidStateType.Freefall then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end)

            print("✈️ Fly aktiviert (Anti-Ban) - Sicher fliegen!")
        end)
    else
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end

        pcall(function()
            if LocalPlayer.Character then
                for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end

                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                if hrp then
                    hrp.Velocity = Vector3.new(0, 0, 0)
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end

                if humanoid then
                    humanoid:ChangeState(Enum.HumanoidStateType.Running)
                end
            end
        end)

        print("✈️ Fly deaktiviert - Normale Bewegung")
    end
end

MainTab:AddToggle({
    Name = "Fly Ein/Aus",
    Default = false,
    Callback = function(Value)
        ToggleFly(Value)
    end
})

MainTab:AddSlider({
    Name = "Fly Geschwindigkeit",
    Min = 10,
    Max = 500,
    Default = 100,
    Color = Color3.fromRGB(255, 100, 255),
    Increment = 10,
    ValueName = " Speed",
    Callback = function(Value)
        FlySpeed = Value
        print("✈️ Fly Speed: " .. Value .. (Value >= 300 and " (RAKETEN SPEED!)" or Value >= 150 and " (SEHR SCHNELL!)" or ""))
    end
})

MainTab:AddBind({
    Name = "Fly Keybind",
    Default = Enum.KeyCode.F,
    Hold = false,
    Callback = function()
        FlyEnabled = not FlyEnabled
        ToggleFly(FlyEnabled)
        if FlyEnabled then
            print("✈️ Fly aktiviert (Taste gedrückt)")
        else
            print("✈️ Fly deaktiviert (Taste gedrückt)")
        end
    end
})

-- Rechte Maustaste Events für Aimassist
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightMouseHeld = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        RightMouseHeld = false
    end
end)

-- Funktion um zu prüfen ob ein Spieler tot ist
local function IsPlayerAlive(player)
    if not player.Character then return false end

    local humanoid = player.Character:FindFirstChild("Humanoid")
    if not humanoid then return false end

    if humanoid.Health <= 20 then return false end

    pcall(function()
        if humanoid:GetState() == Enum.HumanoidStateType.Dead then return false end
    end)

    if not player.Character:FindFirstChild("HumanoidRootPart") then return false end

    local targetPart = player.Character:FindFirstChild("schlechter, für kopf") or 
                      player.Character:FindFirstChild("off") or 
                      player.Character:FindFirstChild("HumanoidRootPart")
    if not targetPart then return false end

    return true
end

-- ESP Funktionen - Speziell für Notruf Hamburg (MEGA VERBESSERT!)
local function IsPolice(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- Spezifische Notruf Hamburg Polizei Teams
        if teamName == "polizei" or 
           teamName == "police" or 
           teamName == "cop" or
           teamName == "cops" or
           teamName == "officer" or
           teamName == "polizei hamburg" or
           teamName == "hamburger polizei" or
           teamName == "streifenpolizei" or
           teamName == "verkehrspolizei" or
           teamName == "kriminalpolizei" or
           teamName == "kripo" or
           teamName == "sek" or
           teamName == "spezialeinsatzkommando" or
           teamName == "wasserschutzpolizei" or
           teamName == "bereitschaftspolizei" or
           teamName == "schutzpolizei" or
           teamName == "polizeirevier" then
            return true
        end
    end
    return false
end

local function IsWanted(player)
    -- MEGA ERWEITERTE Wanted-Detection für Notruf Hamburg
    -- Prüft ALLE möglichen Methoden wie das Spiel Wanted-Status speichert

    -- 1. Check Player Attributes (Hauptmethode)
    local foundInPlayerAttr = false
    pcall(function()
        local attributes = player:GetAttributes()
        for attrName, attrValue in pairs(attributes) do
            local lowerName = string.lower(tostring(attrName))
            if lowerName:find("wanted") or 
               lowerName:find("criminal") or 
               lowerName:find("kriminell") or
               lowerName:find("gesucht") or
               lowerName:find("verbrecher") or
               lowerName:find("wantedlevel") or
               lowerName:find("wantedstatus") or
               lowerName:find("iswanted") or
               lowerName:find("iscriminal") or
               lowerName:find("fahndung") or
               lowerName:find("straftat") or
               lowerName:find("verbrechen") or
               lowerName:find("steckbrief") then
                if attrValue == true or attrValue == 1 or tostring(attrValue):lower() == "true" or (tonumber(attrValue) and tonumber(attrValue) > 0) then
                    foundInPlayerAttr = true
                    break
                end
            end
        end
    end)
    if foundInPlayerAttr then return true end

    -- 2. Check Character Attributes
    local foundInCharAttr = false
    pcall(function()
        if player.Character then
            local charAttributes = player.Character:GetAttributes()
            for attrName, attrValue in pairs(charAttributes) do
                local lowerName = string.lower(tostring(attrName))
                if lowerName:find("wanted") or 
                   lowerName:find("criminal") or 
                   lowerName:find("kriminell") or
                   lowerName:find("gesucht") or
                   lowerName:find("verbrecher") or
                   lowerName:find("fahndung") or
                   lowerName:find("straftat") then
                    if attrValue == true or attrValue == 1 or tostring(attrValue):lower() == "true" or (tonumber(attrValue) and tonumber(attrValue) > 0) then
                        foundInCharAttr = true
                        break
                    end
                end
            end
        end
    end)
    if foundInCharAttr then return true end

    -- 3. Check HumanoidRootPart Attributes (oft verwendet!)
    local foundInHRP = false
    pcall(function()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            local hrpAttributes = player.Character.HumanoidRootPart:GetAttributes()
            for attrName, attrValue in pairs(hrpAttributes) do
                local lowerName = string.lower(tostring(attrName))
                if lowerName:find("wanted") or lowerName:find("criminal") or lowerName:find("kriminell") then
                    if attrValue == true or attrValue == 1 or (tonumber(attrValue) and tonumber(attrValue) > 0) then
                        foundInHRP = true
                        break
                    end
                end
            end
        end
    end)
    if foundInHRP then return true end

    -- 4. Check CollectionService Tags
    local foundInTags = false
    pcall(function()
        local CollectionService = game:GetService("CollectionService")
        if player.Character then
            local tags = CollectionService:GetTags(player.Character)
            for _, tag in pairs(tags) do
                local lowerTag = string.lower(tag)
                if lowerTag:find("wanted") or lowerTag:find("criminal") or lowerTag:find("kriminell") or lowerTag:find("gesucht") then
                    foundInTags = true
                    break
                end
            end
        end

        -- Auch Player selbst prüfen
        local playerTags = CollectionService:GetTags(player)
        for _, tag in pairs(playerTags) do
            local lowerTag = string.lower(tag)
            if lowerTag:find("wanted") or lowerTag:find("criminal") or lowerTag:find("kriminell") then
                foundInTags = true
                break
            end
        end
    end)
    if foundInTags then return true end

    -- 5. Check Player Values (IntValue, BoolValue, etc.)
    local foundInValues = false
    pcall(function()
        for _, obj in pairs(player:GetDescendants()) do
            if obj:IsA("BoolValue") or obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue") then
                local lowerName = string.lower(obj.Name)
                if lowerName:find("wanted") or lowerName:find("criminal") or lowerName:find("kriminell") or lowerName:find("gesucht") then
                    if obj.Value == true or obj.Value == 1 or tostring(obj.Value):lower() == "true" or (tonumber(obj.Value) and tonumber(obj.Value) > 0) then
                        foundInValues = true
                        break
                    end
                end
            end
        end
    end)
    if foundInValues then return true end

    -- 6. Check Character Values
    local foundInCharValues = false
    pcall(function()
        if player.Character then
            for _, obj in pairs(player.Character:GetDescendants()) do
                if obj:IsA("BoolValue") or obj:IsA("IntValue") or obj:IsA("NumberValue") or obj:IsA("StringValue") then
                    local lowerName = string.lower(obj.Name)
                    if lowerName:find("wanted") or lowerName:find("criminal") or lowerName:find("kriminell") then
                        if obj.Value == true or obj.Value == 1 or (tonumber(obj.Value) and tonumber(obj.Value) > 0) then
                            foundInCharValues = true
                            break
                        end
                    end
                end
            end
        end
    end)
    if foundInCharValues then return true end

    -- 7. Check Humanoid für custom Properties
    local foundInHumanoid = false
    pcall(function()
        if player.Character then
            local humanoid = player.Character:FindFirstChild("Humanoid")
            if humanoid then
                -- Check Humanoid Attributes
                local humAttributes = humanoid:GetAttributes()
                for attrName, attrValue in pairs(humAttributes) do
                    local lowerName = string.lower(tostring(attrName))
                    if lowerName:find("wanted") or lowerName:find("criminal") or lowerName:find("kriminell") then
                        if attrValue == true or attrValue == 1 or (tonumber(attrValue) and tonumber(attrValue) > 0) then
                            foundInHumanoid = true
                            break
                        end
                    end
                end
            end
        end
    end)
    if foundInHumanoid then return true end

    -- 8. Check PlayerGui für UI-Elemente (manche Spiele zeigen Wanted in UI)
    local foundInGui = false
    pcall(function()
        local playerGui = player:FindFirstChild("PlayerGui")
        if playerGui then
            for _, gui in pairs(playerGui:GetDescendants()) do
                if gui:IsA("TextLabel") or gui:IsA("TextButton") then
                    local lowerText = string.lower(gui.Text)
                    if (lowerText:find("wanted") or lowerText:find("gesucht") or lowerText:find("fahndung")) and gui.Visible then
                        foundInGui = true
                        break
                    end
                end
            end
        end
    end)
    if foundInGui then return true end

    -- 9. Check Backpack für Wanted-Items
    local foundInBackpack = false
    pcall(function()
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, item in pairs(backpack:GetChildren()) do
                local lowerName = string.lower(item.Name)
                if lowerName:find("wanted") or lowerName:find("handschellen") or lowerName:find("steckbrief") then
                    foundInBackpack = true
                    break
                end
            end
        end
    end)
    if foundInBackpack then return true end

    -- 10. FALLBACK: Check Names (nur als allerletzte Option)
    local foundInName = false
    pcall(function()
        local playerNameLower = string.lower(player.Name)
        local displayNameLower = string.lower(player.DisplayName or "")

        if playerNameLower:find("wanted") or playerNameLower:find("kriminell") or 
           displayNameLower:find("wanted") or displayNameLower:find("gesucht") then
            foundInName = true
        end

        if player.Character then
            local charNameLower = string.lower(player.Character.Name)
            if charNameLower:find("wanted") or charNameLower:find("kriminell") then
                foundInName = true
            end
        end
    end)
    if foundInName then return true end

    return false
end

local function IsPrisoner(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- Gefangene / Prisoner Teams
        if teamName == "prisoner" or 
           teamName == "gefangener" or
           teamName == "gefangene" or
           teamName == "häftling" or
           teamName == "jail" or
           teamName == "knast" or
           teamName == "gefängnis" then
            return true
        end
    end
    return false
end

local function IsFireDepartment(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- Feuerwehr Teams
        if teamName == "firedepartment" or 
           teamName == "fire department" or
           teamName == "feuerwehr" or
           teamName == "firefighter" or
           teamName == "fire" or
           teamName == "feuerwehrmann" or
           teamName == "feuerwehrleute" then
            return true
        end
    end
    return false
end

local function IsBusCompany(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- Bus Company Teams
        if teamName == "buscompany" or 
           teamName == "bus company" or
           teamName == "busfahrer" or
           teamName == "bus driver" or
           teamName == "bus" or
           teamName == "hvv" or
           teamName == "öpnv" then
            return true
        end
    end
    return false
end

local function IsADAC(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- ADAC Teams
        if teamName == "adac" or 
           teamName == "pannenhilfe" or
           teamName == "abschleppdienst" or
           teamName == "abschlepper" or
           teamName == "tow truck" or
           teamName == "mechanic" or
           teamName == "mechaniker" then
            return true
        end
    end
    return false
end

local function IsCitizen(player)
    if player.Team then
        local teamName = string.lower(player.Team.Name)
        -- Citizen / Bürger Teams
        if teamName == "citizen" or 
           teamName == "bürger" or
           teamName == "buerger" or
           teamName == "einwohner" or
           teamName == "zivilist" or
           teamName == "civilian" or
           teamName == "bewohner" then
            return true
        end
    end
    return false
end

local function CreateESPBox()
    local box = {
        -- Distance Text
        Distance = Drawing.new("Text"),
        -- Healthbar Background
        HealthBarBG = Drawing.new("Square"),
        -- Healthbar Fill
        HealthBarFill = Drawing.new("Square"),
        -- Health Percentage Text
        HealthText = Drawing.new("Text")
    }

    -- Distance Text Setup
    box.Distance.Size = 16
    box.Distance.Center = true
    box.Distance.Outline = true
    box.Distance.OutlineColor = Color3.fromRGB(0, 0, 0)
    box.Distance.Color = Color3.fromRGB(255, 255, 255)
    box.Distance.Visible = false

    -- Healthbar Background Setup
    box.HealthBarBG.Thickness = 1
    box.HealthBarBG.Filled = true
    box.HealthBarBG.Color = Color3.fromRGB(0, 0, 0)
    box.HealthBarBG.Transparency = 0.5
    box.HealthBarBG.Visible = false

    -- Healthbar Fill Setup
    box.HealthBarFill.Thickness = 1
    box.HealthBarFill.Filled = true
    box.HealthBarFill.Color = Color3.fromRGB(0, 255, 0)
    box.HealthBarFill.Transparency = 0.8
    box.HealthBarFill.Visible = false

    -- Health Percentage Text Setup
    box.HealthText.Size = 14
    box.HealthText.Center = true
    box.HealthText.Outline = true
    box.HealthText.OutlineColor = Color3.fromRGB(0, 0, 0)
    box.HealthText.Color = Color3.fromRGB(255, 255, 255)
    box.HealthText.Visible = false

    return box
end

local function CreateESPName()
    local text = Drawing.new("Text")
    text.Size = ESPNameSize
    text.Center = true
    text.Outline = true
    text.OutlineColor = Color3.fromRGB(0, 0, 0)  -- Schwarzer Outline
    text.Color = Color3.fromRGB(255, 255, 255)
    text.Visible = false
    return text
end

-- Funktion zum Aufräumen von ESP für einen Spieler (ERWEITERT!)
local function RemoveESP(player)
    if ESPBoxes[player] then
        for _, element in pairs(ESPBoxes[player]) do
            pcall(function()
                element:Remove()
            end)
        end
        ESPBoxes[player] = nil
    end

    if ESPNames[player] then
        pcall(function()
            ESPNames[player]:Remove()
        end)
        ESPNames[player] = nil
    end
end

-- Spieler verlässt Server
Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Character neu spawnt
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        RemoveESP(player)
    end)
end)

-- ESP Update Loop für Aimassist
RunService.RenderStepped:Connect(function()
    -- FOV Kreis in der Mitte des Bildschirms
    local screenCenter = Camera.ViewportSize / 2
    FOVCircle.Position = screenCenter
    FOVCircle.Radius = AimFOV
    FOVCircle.Visible = AimAssistEnabled

    -- Aimassist Logic (VERBESSERT mit Prediction & Sticky Aim)
    if AimAssistEnabled and RightMouseHeld then
        local closestPlayer = nil
        local shortestDistance = AimFOV

        -- Sticky Aim: Wenn wir ein Ziel haben, bevorzuge es
        if StickyAim and currentTarget and currentTarget.Parent and IsPlayerAlive(currentTarget) then
            local targetPart = currentTarget.Character and currentTarget.Character:FindFirstChild(TargetPart)
            if targetPart then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                local realDistance = (targetPart.Position - Camera.CFrame.Position).Magnitude

                if onScreen and realDistance <= AimMaxDistance then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude

                    -- Sticky Aim: Erweitere FOV für aktuelles Ziel
                    if distance < AimFOV * (1 + StickyStrength) then
                        closestPlayer = currentTarget
                        shortestDistance = distance
                    end
                end
            end
        end

        -- Suche nach nächstem Ziel wenn kein Sticky Target
        if not closestPlayer then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(TargetPart) and IsPlayerAlive(player) then
                    local targetPart = player.Character[TargetPart]
                    local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)

                    local realDistance = (targetPart.Position - Camera.CFrame.Position).Magnitude

                    if onScreen and realDistance <= AimMaxDistance then
                        local distance = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude

                        if distance < shortestDistance then
                            closestPlayer = player
                            shortestDistance = distance
                        end
                    end
                end
            end
        end

        if closestPlayer and closestPlayer.Character and closestPlayer.Character:FindFirstChild(TargetPart) and IsPlayerAlive(closestPlayer) then
            currentTarget = closestPlayer  -- Setze Sticky Target

            local targetPart = closestPlayer.Character[TargetPart]
            local targetPos = targetPart.Position

            -- PREDICTION: Bewegungsvorhersage für bewegliche Ziele
            if AimPrediction then
                local targetVelocity = targetPart.AssemblyLinearVelocity or targetPart.Velocity
                local distance = (targetPos - Camera.CFrame.Position).Magnitude
                local timeToHit = distance / 500  -- Geschätzte Geschossgeschwindigkeit

                -- Vorhersage: Wo wird das Ziel sein?
                local predictedPos = targetPos + (targetVelocity * timeToHit * PredictionStrength)
                targetPos = predictedPos
            end

            -- Verbesserte Smoothness basierend auf Distanz
            local dynamicSmoothness = AimSmoothness
            if shortestDistance < AimFOV * 0.3 then
                -- Sehr nah am Ziel = extra smooth
                dynamicSmoothness = AimSmoothness * 1.5
            end

            local currentCFrame = Camera.CFrame
            local targetCFrame = CFrame.new(Camera.CFrame.Position, targetPos)
            Camera.CFrame = currentCFrame:Lerp(targetCFrame, 1 / dynamicSmoothness)
        else
            currentTarget = nil  -- Kein Ziel = Reset Sticky
        end
    else
        currentTarget = nil  -- Aimassist aus = Reset Sticky
    end

    -- ESP Logic (MEGA VERBESSERT!)
    if not ESPEnabled then return end

    for _, player in pairs(Players:GetPlayers()) do
        pcall(function()
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local isAlive = IsPlayerAlive(player)
                local hrp = player.Character.HumanoidRootPart
                local head = player.Character:FindFirstChild("Head")
                local humanoid = player.Character:FindFirstChild("Humanoid")

                if not ESPBoxes[player] then
                    ESPBoxes[player] = CreateESPBox()
                    ESPNames[player] = CreateESPName()
                end

                local box = ESPBoxes[player]
                local nameTag = ESPNames[player]

                local vector, onScreen = Camera:WorldToViewportPoint(hrp.Position)

                local distance = (hrp.Position - Camera.CFrame.Position).Magnitude

if onScreen and head and distance <= ESPMaxDistance then
                    local headPos = Camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                    local legPos = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))

                    -- Farbe basierend auf Status und Team setzen
                    local espColor
                    if not isAlive then
                        espColor = Color3.fromRGB(255, 0, 255) -- Lila für tote Spieler
                    elseif IsPolice(player) then
                        espColor = Color3.fromRGB(0, 150, 255) -- HELLERES Blau für Polizei
                    elseif IsWanted(player) then
                        espColor = Color3.fromRGB(255, 140, 0) -- ORANGE für Kriminelle/Wanted-Spieler
                    elseif IsPrisoner(player) then
                        espColor = Color3.fromRGB(50, 50, 50) -- SCHWARZ für Prisoner
                    elseif IsFireDepartment(player) then
                        espColor = Color3.fromRGB(255, 0, 0) -- ROT für Feuerwehr
                    elseif IsBusCompany(player) then
                        espColor = Color3.fromRGB(139, 69, 19) -- BRAUN für Bus Company
                    elseif IsADAC(player) then
                        espColor = Color3.fromRGB(255, 255, 0) -- GELB für ADAC
                    elseif IsCitizen(player) then
                        espColor = Color3.fromRGB(255, 255, 255) -- WEISS für Citizen
                    else
                        espColor = Color3.fromRGB(0, 255, 100) -- HELLERES Grün für alle anderen Teams
                    end

                    -- Name Tag (VERBESSERT!)
                    local displayName = player.Name
                    if not isAlive then
                        displayName = displayName .. " [TOT]"
                    end
                    if IsPolice(player) then
                        displayName = "(Cop)" .. displayName
                    elseif IsWanted(player) then
                        displayName = "(Wandet)" .. displayName
                    elseif IsPrisoner(player) then
                        displayName = "(Knast)" .. displayName
                    elseif IsFireDepartment(player) then
                        displayName = "" .. displayName
                    elseif IsBusCompany(player) then
                        displayName = "(Bus))" .. displayName
                    elseif IsADAC(player) then
                        displayName = "(ADAC))" .. displayName
                    elseif IsCitizen(player) then
                        displayName = "(Bürger)" .. displayName
                    end

                    nameTag.Text = displayName
                    nameTag.Size = ESPNameSize
                    nameTag.Position = Vector2.new(vector.X, headPos.Y - 30)
                    nameTag.Color = espColor
                    nameTag.Visible = true

                    -- HEALTHBAR unter dem Namen
                    if humanoid then
                        local healthPercent = math.floor((humanoid.Health / humanoid.MaxHealth) * 100)
                        local barWidth = 100
                        local barHeight = 8
                        local barY = headPos.Y - 12

                        -- Healthbar Background
                        box.HealthBarBG.Size = Vector2.new(barWidth, barHeight)
                        box.HealthBarBG.Position = Vector2.new(vector.X - barWidth/2, barY)
                        box.HealthBarBG.Visible = true

                        -- Healthbar Fill (basierend auf Health)
                        local fillWidth = (healthPercent / 100) * barWidth
                        box.HealthBarFill.Size = Vector2.new(fillWidth, barHeight)
                        box.HealthBarFill.Position = Vector2.new(vector.X - barWidth/2, barY)
                        
                        -- Farbe basierend auf Health %
                        if healthPercent > 75 then
                            box.HealthBarFill.Color = Color3.fromRGB(0, 255, 0) -- Grün
                        elseif healthPercent > 50 then
                            box.HealthBarFill.Color = Color3.fromRGB(255, 255, 0) -- Gelb
                        elseif healthPercent > 25 then
                            box.HealthBarFill.Color = Color3.fromRGB(255, 140, 0) -- Orange
                        else
                            box.HealthBarFill.Color = Color3.fromRGB(255, 0, 0) -- Rot
                        end
                        box.HealthBarFill.Visible = true

                        -- Health Percentage Text
                        box.HealthText.Text = healthPercent .. "%"
                        box.HealthText.Position = Vector2.new(vector.X, barY + barHeight/2 - 7)
                        box.HealthText.Visible = true
                    end

                    -- DISTANZ ANZEIGE
                    box.Distance.Text = string.format("[%d studs]", math.floor(distance))
                    box.Distance.Position = Vector2.new(vector.X, headPos.Y - 50)
                    box.Distance.Color = Color3.fromRGB(255, 255, 255)
                    box.Distance.Visible = true
                else
                    -- Verstecke alles wenn außerhalb der Reichweite
                    nameTag.Visible = false
                    box.Distance.Visible = false
                    box.HealthBarBG.Visible = false
                    box.HealthBarFill.Visible = false
                    box.HealthText.Visible = false
                end
            elseif ESPBoxes[player] then
                if ESPBoxes[player].Distance then
                    ESPBoxes[player].Distance.Visible = false
                end
                if ESPBoxes[player].HealthBarBG then
                    ESPBoxes[player].HealthBarBG.Visible = false
                end
                if ESPBoxes[player].HealthBarFill then
                    ESPBoxes[player].HealthBarFill.Visible = false
                end
                if ESPBoxes[player].HealthText then
                    ESPBoxes[player].HealthText.Visible = false
                end
                if ESPNames[player] then
                    ESPNames[player].Visible = false
                end
            end
        end)
    end

    -- Aufräumen für Spieler die gegangen sind
    for player, _ in pairs(ESPBoxes) do
        if not player.Parent then
            RemoveESP(player)
        end
    end
end)

-- Anti Taser Variables
local monitoringActive = false  
local antiTaser = false
local antiTaserTask

-- Teleport Variablen
local TeleportEnabled = false
local SelectedPlayer = nil

-- Anti Taser Tab
local AntiTaserTab = Window:MakeTab({
    Name = "Anti Taser",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})
AntiTaserTab:AddToggle({
    Name = "Anti Taser Ein/Aus",
    Default = false,
    Callback = function(Value)
        monitoringActive = Value
        if Value then
            antiTaser = true
            print("Anti Taser aktiviert")
            antiTaserTask = task.spawn(function()
                while antiTaser do
                    if not LocalPlayer.Character:GetAttribute("Tased") then
                        LocalPlayer.Character:SetAttribute("Tased", false)
                    end
                    LocalPlayer.Character:GetAttributeChangedSignal("Tased"):Connect(function()
                        if antiTaser then
                            LocalPlayer.Character:SetAttribute("Tased", false)
                        end
                    end)
                    wait(0.5)
                end
            end)
        else
            antiTaser = false
            print("Anti Taser deaktiviert")
        end
    end
})

-- Teleport Tab
local TeleportTab = Window:MakeTab({
    Name = "Teleport",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local TeleportSection = TeleportTab:AddSection({
    Name = "Teleportation zu Spielern"
})

-- Funktion um Spielerliste zu erstellen
local function GetPlayerList()
    local playerList = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(playerList, player.Name)
        end
    end
    return playerList
end

-- Teleport Funktion
local function TeleportToPlayer(playerName)
    pcall(function()
        local targetPlayer = Players:FindFirstChild(playerName)
        if targetPlayer and targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local targetHRP = targetPlayer.Character.HumanoidRootPart
                local myHRP = LocalPlayer.Character.HumanoidRootPart

                -- Teleportiere direkt zum Spieler
                myHRP.CFrame = targetHRP.CFrame + Vector3.new(0, 2, 0)
                print("📍 Teleportiert zu: " .. playerName)
            else
                print("❌ Dein Character wurde nicht gefunden!")
            end
        else
            print("❌ Spieler " .. playerName .. " wurde nicht gefunden oder hat keinen Character!")
        end
    end)
end

TeleportTab:AddDropdown({
    Name = "Spieler auswählen",
    Default = "",
    Options = GetPlayerList(),
    Callback = function(Value)
        SelectedPlayer = Value
        print("✅ Spieler ausgewählt: " .. Value)
    end
})

TeleportTab:AddButton({
    Name = "Zu Spieler teleportieren",
    Callback = function()
        if SelectedPlayer then
            TeleportToPlayer(SelectedPlayer)
        else
            print("❌ Bitte wähle zuerst einen Spieler aus!")
        end
    end
})

TeleportTab:AddButton({
    Name = "Spielerliste aktualisieren",
    Callback = function()
        print("🔄 Spielerliste wird aktualisiert...")
        -- Die Dropdown muss manuell neu erstellt werden
        OrionLib:MakeNotification({
            Name = "Info",
            Content = "Bitte öffne das Menu neu um die aktualisierte Spielerliste zu sehen.",
            Image = "rbxassetid://4483345998",
            Time = 5
        })
    end
})

TeleportTab:AddToggle({
    Name = "Loop Teleport (folge Spieler)",
    Default = false,
    Callback = function(Value)
        TeleportEnabled = Value
        if Value then
            print("🔁 Loop Teleport aktiviert - Folge " .. (SelectedPlayer or "keinem Spieler"))
            task.spawn(function()
                while TeleportEnabled do
                    if SelectedPlayer then
                        TeleportToPlayer(SelectedPlayer)
                    end
                    task.wait(0.5) -- Alle 0.5 Sekunden teleportieren
                end
            end)
        else
            print("🔁 Loop Teleport deaktiviert")
        end
    end
})




-- Vehicle Fly Tab
local VehicleFlyTab = Window:MakeTab({
    Name = "Vehicle Fly",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local VehicleFlySection = VehicleFlyTab:AddSection({
    Name = "Fahrzeug Fliegen"
})

-- Vehicle Fly Variablen
local VehicleFlyEnabled = false
local VehicleFlySpeed = 149  -- Schneller (war 50)
local VehicleFlySmooth = 0.12  -- Stärker (war 0.15)
local vehicleFlyConnection = nil
local currentVehicle = nil
local targetVelocity = Vector3.new(0, 0, 0)

-- Funktion um aktuelles Fahrzeug zu finden
local function GetCurrentVehicle()
    local vehicle = nil
    pcall(function()
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
            if humanoid and humanoid.SeatPart then
                local seat = humanoid.SeatPart

                local current = seat.Parent
                while current and current ~= workspace do
                    if current:IsA("Model") then
                        vehicle = current
                        break
                    end
                    current = current.Parent
                end

                if not vehicle then
                    vehicle = seat.Parent
                end
            end
        end
    end)
    currentVehicle = vehicle
    return vehicle
end

-- Vehicle Fly Funktion (ANTI-BAN VERSION - Sicher & Unauffällig)
local function ToggleVehicleFly(state)
    VehicleFlyEnabled = state

    if VehicleFlyEnabled then
        targetVelocity = Vector3.new(0, 0, 0)
        local lastUpdate = tick()
        local updateInterval = 0.1 -- Langsamere Updates = weniger auffällig

        vehicleFlyConnection = RunService.Heartbeat:Connect(function(deltaTime)
            pcall(function()
                if not VehicleFlyEnabled then return end

                -- Rate Limiting für Anti-Ban
                local currentTime = tick()
                if currentTime - lastUpdate < updateInterval then
                    return
                end
                lastUpdate = currentTime

                local vehicle = GetCurrentVehicle()
                if not vehicle then 
                    return 
                end

                -- Finde Hauptteil des Fahrzeugs
                local primaryPart = vehicle.PrimaryPart or vehicle:FindFirstChild("VehicleSeat") or vehicle:FindFirstChildWhichIsA("VehicleSeat")
                if not primaryPart then
                    for _, part in pairs(vehicle:GetDescendants()) do
                        if part:IsA("BasePart") and part.Name:lower():find("main") then
                            primaryPart = part
                            break
                        end
                    end
                end
                if not primaryPart then return end

                -- Bewegungsrichtung berechnen
                local camera = workspace.CurrentCamera
                local moveDirection = Vector3.new(0, 0, 0)

                -- WASD Steuerung
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    moveDirection = moveDirection + camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    moveDirection = moveDirection - camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    moveDirection = moveDirection - camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    moveDirection = moveDirection + camera.CFrame.RightVector
                end

                -- Space = Hoch, Shift = Runter (begrenzte Höhe für Anti-Ban)
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    local currentY = primaryPart.Position.Y
                    if currentY < 200 then -- Maximale Höhe begrenzen
                        moveDirection = moveDirection + Vector3.new(0, 0.8, 0)
                    end
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    moveDirection = moveDirection - Vector3.new(0, 0.8, 0)
                end

                -- Realistischere Geschwindigkeit (nicht zu schnell = Anti-Ban)
                local maxSpeed = math.min(VehicleFlySpeed, 80) -- Begrenzt auf 80 max
                if moveDirection.Magnitude > 0 then
                    targetVelocity = moveDirection.Unit * maxSpeed
                else
                    targetVelocity = targetVelocity * 0.85 -- Langsames Abbremsen
                end

                -- Sehr sanftes Lerping (unauffällig)
                local currentVelocity = primaryPart.AssemblyLinearVelocity or primaryPart.Velocity
                local smoothVelocity = currentVelocity:Lerp(targetVelocity, 0.08) -- Sehr sanft

                -- Bewege nur die wichtigsten Teile (weniger auffällig)
                local partsToMove = {primaryPart}
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") and (part:IsA("VehicleSeat") or part.Name:lower():find("seat") or part.Name:lower():find("body")) then
                        table.insert(partsToMove, part)
                    end
                end

                for _, part in pairs(partsToMove) do
                    -- Noclip nur wenn nötig
                    part.CanCollide = false

                    -- Sanfte Velocity-Änderung (nicht sofort = Anti-Ban)
                    task.wait(0.01)
                    if part.AssemblyLinearVelocity then
                        part.AssemblyLinearVelocity = smoothVelocity
                    else
                        part.Velocity = smoothVelocity
                    end

                    -- Rotation natürlich lassen (nicht komplett 0)
                    local currentRot = part.RotVelocity
                    part.RotVelocity = currentRot * 0.7 -- Langsam reduzieren
                    if part.AssemblyAngularVelocity then
                        part.AssemblyAngularVelocity = part.AssemblyAngularVelocity * 0.7
                    end

                    -- Keine BodyForce (zu auffällig für Anti-Cheat)
                    for _, force in pairs(part:GetChildren()) do
                        if force:IsA("BodyForce") or force:IsA("BodyVelocity") or force:IsA("BodyGyro") then
                            force:Destroy()
                        end
                    end
                end
            end)
        end)
        print("🚗✈️ Vehicle Fly aktiviert - ANTI-BAN MODUS!")
    else
        if vehicleFlyConnection then
            vehicleFlyConnection:Disconnect()
            vehicleFlyConnection = nil
        end

        pcall(function()
            local vehicle = GetCurrentVehicle()
            if vehicle then
                -- Sanftes Herunterfahren
                task.wait(0.2)
                for _, part in pairs(vehicle:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true

                        -- Sehr sanftes Stoppen
                        local currentVel = part.AssemblyLinearVelocity or part.Velocity
                        if part.AssemblyLinearVelocity then
                            part.AssemblyLinearVelocity = currentVel * 0.3
                        else
                            part.Velocity = currentVel * 0.3
                        end

                        -- Rotation natürlich auslaufen lassen
                        local currentRot = part.RotVelocity
                        part.RotVelocity = currentRot * 0.5
                        if part.AssemblyAngularVelocity then
                            part.AssemblyAngularVelocity = part.AssemblyAngularVelocity * 0.5
                        end

                        -- Alle Forces entfernen
                        for _, force in pairs(part:GetChildren()) do
                            if force:IsA("BodyForce") or force:IsA("BodyVelocity") or force:IsA("BodyGyro") then
                                force:Destroy()
                            end
                        end
                    end
                end
            end
        end)
        print(" Vehicle Fly deaktiviert - Sicher gelandet")
    end
end

VehicleFlyTab:AddToggle({
    Name = "Vehicle Fly Ein/Aus",
    Default = false,
    Callback = function(Value)
        ToggleVehicleFly(Value)
    end
})

VehicleFlyTab:AddSlider({
    Name = "Vehicle Fly Geschwindigkeit",
    Min = 50,
    Max = 230,
    Default = 80,
    Color = Color3.fromRGB(255, 150, 0),
    Increment = 5,
    ValueName = " Speed",
    Callback = function(Value)
        VehicleFlySpeed = Value
        if Value > 120 then
            print(" ULTRA SPEED: " .. Value .. " (INSANE!)")
        elseif Value > 8 then
            print(" SEHR SCHNELL: " .. Value)
        else
            print(" Vehicle Speed: " .. Value .. " (Sicher)")
        end
    end
})

VehicleFlyTab:AddSlider({
    Name = "Fly Sanftheit",
    Min = 0.05,
    Max = 0.5,
    Default = 0.15,
    Color = Color3.fromRGB(100, 200, 255),
    Increment = 0.05,
    ValueName = "",
    Callback = function(Value)
        VehicleFlySmooth = Value
        if Value <= 0.1 then
            print(" Sehr sanft & flüssig")
        elseif Value <= 0.2 then
            print(" Sanft")
        else
            print(" Schnelle Reaktion")
        end
    end
})

VehicleFlyTab:AddBind({
    Name = "Vehicle Fly Keybind",
    Default = Enum.KeyCode.V,
    Hold = false,
    Callback = function()
        VehicleFlyEnabled = not VehicleFlyEnabled
        ToggleVehicleFly(VehicleFlyEnabled)
        if VehicleFlyEnabled then
            print(" Vehicle Fly aktiviert (Taste gedrückt)")
        else
            print(" Vehicle Fly deaktiviert (Taste gedrückt)")
        end
    end
})

VehicleFlyTab:AddButton({
    Name = "Aktuelles Fahrzeug anzeigen",
    Callback = function()
        local vehicle = GetCurrentVehicle()
        if vehicle then
            print(" Aktuelles Fahrzeug: " .. vehicle.Name)
            OrionLib:MakeNotification({
                Name = "Fahrzeug gefunden",
                Content = "Du sitzt in: " .. vehicle.Name,
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        else
            print("❌ Kein Fahrzeug gefunden - Setze dich in ein Auto!")
            OrionLib:MakeNotification({
                Name = "Kein Fahrzeug",
                Content = "Bitte setze dich zuerst in ein Auto!",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        end
    end
})

-- WalkSpeed Tab
local WalkSpeedTab = Window:MakeTab({
    Name = "WalkSpeed",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local WalkSpeedSection = WalkSpeedTab:AddSection({
    Name = "Laufgeschwindigkeit (100% Undetectable)"
})

-- WalkSpeed Variablen
local WalkSpeedEnabled = false
local CustomWalkSpeed = 16
local originalWalkSpeed = 16
local walkSpeedConnection = nil

-- ADVANCED Anti-Detection WalkSpeed (Bessere Animation & WASD Steuerung!)
local function UpdateWalkSpeed(state)
    WalkSpeedEnabled = state

    if WalkSpeedEnabled then
        walkSpeedConnection = RunService.Heartbeat:Connect(function()
            pcall(function()
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")

                    if not humanoid then return end

                    -- WalkSpeed auf 16 lassen (Anti-Detection!)
                    humanoid.WalkSpeed = 16

                    -- Kamera für Richtungsberechnung
                    local camera = workspace.CurrentCamera
                    local cameraCFrame = camera.CFrame

                    -- Manuelle WASD Bewegungsberechnung
                    local moveDirection = Vector3.new(0, 0, 0)

                    -- W = Vorwärts (LookVector)
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        moveDirection = moveDirection + cameraCFrame.LookVector
                    end
                    -- S = Rückwärts (-LookVector)
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        moveDirection = moveDirection - cameraCFrame.LookVector
                    end
                    -- A = Links (-RightVector)
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        moveDirection = moveDirection - cameraCFrame.RightVector
                    end
                    -- D = Rechts (RightVector)
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        moveDirection = moveDirection + cameraCFrame.RightVector
                    end

                    -- Nur horizontale Bewegung (keine Y-Achse)
                    moveDirection = Vector3.new(moveDirection.X, 0, moveDirection.Z)

                    if moveDirection.Magnitude > 0 then
                        moveDirection = moveDirection.Unit

                        -- Berechne Speed-Multiplikator
                        local speedMultiplier = CustomWalkSpeed / 16
                        local additionalSpeed = (speedMultiplier - 1) * 0.6

                        -- CFrame basierte Bewegung (smooth & undetectable)
                        hrp.CFrame = hrp.CFrame + (moveDirection * additionalSpeed)

                        -- Humanoid MoveDirection setzen für Animation
                        humanoid:Move(moveDirection, true)

                        -- Velocity kontrollieren für smooth movement
                        local currentVel = hrp.Velocity
                        hrp.Velocity = Vector3.new(currentVel.X * 0.7, currentVel.Y, currentVel.Z * 0.7)

                        if hrp.AssemblyLinearVelocity then
                            local currentAssemblyVel = hrp.AssemblyLinearVelocity
                            hrp.AssemblyLinearVelocity = Vector3.new(currentAssemblyVel.X * 0.7, currentAssemblyVel.Y, currentAssemblyVel.Z * 0.7)
                        end

                        -- Lauf-Animation triggern
                        if humanoid:GetState() ~= Enum.HumanoidStateType.Running then
                            humanoid:ChangeState(Enum.HumanoidStateType.Running)
                        end
                    else
                        -- Keine Bewegung = Idle Animation
                        if humanoid:GetState() == Enum.HumanoidStateType.Running then
                            local currentVel = hrp.Velocity
                            if currentVel.Magnitude < 2 then
                                humanoid:ChangeState(Enum.HumanoidStateType.RunningNoPhysics)
                            end
                        end
                    end

                    -- Anti-Detection: Fall-State verhindern
                    if humanoid:GetState() == Enum.HumanoidStateType.Freefall then
                        humanoid:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end
            end)
        end)
        print("🏃 Advanced WalkSpeed aktiviert: " .. CustomWalkSpeed .. " (Bessere Animation & WASD Steuerung)")
    else
        if walkSpeedConnection then
            walkSpeedConnection:Disconnect()
            walkSpeedConnection = nil
        end

        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                local humanoid = LocalPlayer.Character.Humanoid
                humanoid.WalkSpeed = 16

                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    hrp.Velocity = Vector3.new(0, hrp.Velocity.Y, 0)
                    if hrp.AssemblyLinearVelocity then
                        hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
                    end
                end
            end
        end)
        print("🏃 WalkSpeed deaktiviert: Normal")
    end
end

WalkSpeedTab:AddToggle({
    Name = "WalkSpeed Ein/Aus",
    Default = false,
    Callback = function(Value)
        UpdateWalkSpeed(Value)
    end
})

WalkSpeedTab:AddSlider({
    Name = "Laufgeschwindigkeit",
    Min = 16,
    Max = 150,
    Default = 35,
    Color = Color3.fromRGB(0, 255, 100),
    Increment = 5,
    ValueName = " Speed",
    Callback = function(Value)
        CustomWalkSpeed = Value

        if Value <= 30 then
            print("🏃 Speed: " .. Value .. " (100% Sicher - Undetectable)")
        elseif Value <= 50 then
            print("🏃⚡ Speed: " .. Value .. " (Sehr Sicher)")
        elseif Value <= 80 then
            print("🏃💨 Speed: " .. Value .. " (Schnell - Sicher)")
        elseif Value <= 120 then
            print("🏃🔥 Speed: " .. Value .. " (ULTRA SCHNELL!)")
        else
            print("🏃⚡💀 Speed: " .. Value .. " (INSANE SPEED!)")
        end
    end
})

WalkSpeedTab:AddBind({
    Name = "WalkSpeed Keybind",
    Default = Enum.KeyCode.G,
    Hold = false,
    Callback = function()
        WalkSpeedEnabled = not WalkSpeedEnabled
        UpdateWalkSpeed(WalkSpeedEnabled)
        if WalkSpeedEnabled then
            print("🏃 WalkSpeed aktiviert (Taste gedrückt)")
        else
            print("🏃 WalkSpeed deaktiviert (Taste gedrückt)")
        end
    end
})

WalkSpeedTab:AddButton({
    Name = "Auf 16 (Normal) zurücksetzen",
    Callback = function()
        CustomWalkSpeed = 16
        pcall(function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                LocalPlayer.Character.Humanoid.WalkSpeed = 16
            end
        end)
        print("🏃 WalkSpeed auf Normal (16) zurückgesetzt")
    end
})

-- Character Respawn Handler für WalkSpeed
LocalPlayer.CharacterAdded:Connect(function(character)
    wait(0.5)
    if WalkSpeedEnabled then
        UpdateWalkSpeed(true)
    else
        pcall(function()
            local humanoid = character:WaitForChild("Humanoid", 3)
            if humanoid then
                originalWalkSpeed = humanoid.WalkSpeed
            end
        end)
    end
end)

-- Anti-Chat-Detection System
pcall(function()
    local TextChatService = game:GetService("TextChatService")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    -- Blockiere Chat-Logs an Server
    local oldFireServer = Instance.new("RemoteEvent").FireServer
    local oldInvokeServer = Instance.new("RemoteFunction").InvokeServer

    for _, remote in pairs(ReplicatedStorage:GetDescendants()) do
        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") then
            if tostring(remote):lower():find("chat") or tostring(remote):lower():find("message") then
                pcall(function()
                    remote.OnClientEvent:Connect(function() end)
                end)
            end
        end
    end
end)

-- Erweiterte Anti-Detection
local function EnhancedAntiDetection()
    pcall(function()
        -- Verstecke Script vor Kick-Systemen
        local mt = getrawmetatable(game)
        local oldIndex = mt.__index

        setreadonly(mt, false)
        mt.__index = newcclosure(function(self, key)
            if key == "Kick" or key == "kick" then
                return function() end
            end
            return oldIndex(self, key)
        end)
        setreadonly(mt, true)
    end)
end

EnhancedAntiDetection()

-- Webhook startet automatisch alle 5 Minuten

-- Blacklist Check bei Script Start
if BlacklistActive and LocalPlayer.UserId ~= ADMIN_USER_ID then
    if IsPlayerBlacklisted(LocalPlayer) then
        print(" DU WURDEST GEBLACKLISTED!")
        OrionLib:MakeNotification({
            Name = " BLACKLISTED",
            Content = "Du wurdest vom Script ausgeschlossen!",
            Image = "rbxassetid://4483345998",
            Time = 10
        })

        -- Script komplett deaktivieren für geblacklistete Spieler
        task.wait(3)
        OrionLib:Destroy()
        return
    end
end

-- Blacklist Tab (NUR FÜR ADMIN)
local BlacklistTab = Window:MakeTab({
    Name = " Blacklist",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local BlacklistSection = BlacklistTab:AddSection({
    Name = "Blacklist System (Admin Only)"
})

-- Admin Check
if LocalPlayer.UserId == ADMIN_USER_ID then
    BlacklistTab:AddLabel(" Admin Zugriff: Du kannst Spieler blacklisten!")

    BlacklistTab:AddToggle({
        Name = "Blacklist System Ein/Aus",
        Default = false,
        Callback = function(Value)
            BlacklistActive = Value
            if Value then
                print(" Blacklist System aktiviert!")
                EnforceBlacklist()
            else
                print(" Blacklist System deaktiviert")
            end
        end
    })

    -- Spieler zur Blacklist hinzufügen (Dropdown)
    local playerToBlacklist = nil
    BlacklistTab:AddDropdown({
        Name = "Spieler auswählen",
        Default = "",
        Options = GetPlayerList(),
        Callback = function(Value)
            playerToBlacklist = Value
            print(" Spieler ausgewählt: " .. Value)
        end
    })

    BlacklistTab:AddButton({
        Name = "➕ Spieler zur Blacklist hinzufügen",
        Callback = function()
            if playerToBlacklist then
                local targetPlayer = Players:FindFirstChild(playerToBlacklist)
                if targetPlayer then
                    -- Füge UserID zur Blacklist hinzu (sicherer als Name)
                    table.insert(BlacklistedPlayers, targetPlayer.UserId)
                    print(" " .. playerToBlacklist .. " (ID: " .. targetPlayer.UserId .. ") zur Blacklist hinzugefügt!")



                    OrionLib:MakeNotification({
                        Name = "Blacklist",
                        Content = playerToBlacklist .. " wurde zur Blacklist hinzugefügt!",
                        Image = "rbxassetid://4483345998",
                        Time = 5
                    })

                    -- Sofort enforcen wenn aktiv
                    if BlacklistActive then
                        EnforceBlacklist()
                    end
                else
                    print(" Spieler nicht gefunden!")
                end
            else
                print(" Bitte wähle zuerst einen Spieler aus!")
            end
        end
    })

    -- Manuelle Eingabe (Name oder UserID)
    local manualInput = ""
    BlacklistTab:AddTextbox({
        Name = "Name oder UserID eingeben",
        Default = "",
        TextDisappear = false,
        Callback = function(Value)
            manualInput = Value
        end
    })

    BlacklistTab:AddButton({
        Name = "➕ Manuell zur Blacklist hinzufügen",
        Callback = function()
            if manualInput ~= "" then
                local isNumber = tonumber(manualInput)
                if isNumber then
                    -- UserID
                    table.insert(BlacklistedPlayers, isNumber)
                    print(" UserID " .. manualInput .. " zur Blacklist hinzugefügt!")
                else
                    -- Name
                    table.insert(BlacklistedPlayers, manualInput)
                    print(" Name '" .. manualInput .. "' zur Blacklist hinzugefügt!")
                end

                OrionLib:MakeNotification({
                    Name = "Blacklist",
                    Content = "'" .. manualInput .. "' wurde zur Blacklist hinzugefügt!",
                    Image = "rbxassetid://4483345998",
                    Time = 5
                })

                if BlacklistActive then
                    EnforceBlacklist()
                end
            else
                print("❌ Bitte gib einen Namen oder UserID ein!")
            end
        end
    })

    BlacklistTab:AddButton({
        Name = " Blacklist anzeigen",
        Callback = function()
            if #BlacklistedPlayers == 0 then
                print(" Blacklist ist leer")
                OrionLib:MakeNotification({
                    Name = "Blacklist",
                    Content = "Die Blacklist ist leer!",
                    Image = "rbxassetid://4483345998",
                    Time = 3
                })
            else
                print(" === BLACKLIST ===")
                for i, entry in pairs(BlacklistedPlayers) do
                    if type(entry) == "number" then
                        print(i .. ". UserID: " .. entry)
                    else
                        print(i .. ". Name: " .. entry)
                    end
                end
                print(" === TOTAL: " .. #BlacklistedPlayers .. " ===")

                OrionLib:MakeNotification({
                    Name = "Blacklist",
                    Content = "Blacklist hat " .. #BlacklistedPlayers .. " Einträge (siehe Console)",
                    Image = "rbxassetid://4483345998",
                    Time = 5
                })
            end
        end
    })

    BlacklistTab:AddButton({
        Name = "🗑️ Blacklist leeren",
        Callback = function()
            BlacklistedPlayers = {}
            print("🗑️ Blacklist wurde geleert!")

            OrionLib:MakeNotification({
                Name = "Blacklist",
                Content = "Blacklist wurde komplett geleert!",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        end
    })

    BlacklistTab:AddButton({
        Name = "🔄 Blacklist sofort durchsetzen",
        Callback = function()
            EnforceBlacklist()
            print("🔄 Blacklist wird durchgesetzt...")
            OrionLib:MakeNotification({
                Name = "Blacklist",
                Content = "Blacklist wird durchgesetzt!",
                Image = "rbxassetid://4483345998",
                Time = 3
            })
        end
    })

    BlacklistTab:AddParagraph("ℹ️ Info:", 
        "• Nur du kannst Spieler blacklisten\n" ..
        "• Geblacklistete Spieler können das Script nicht nutzen\n" ..
        "• Du kannst nach Name oder UserID blacklisten\n" ..
        "• Blacklist bleibt nur für diese Session aktiv")

else
    -- Kein Admin - Zeige Warnung
    BlacklistTab:AddLabel(" KEIN ZUGRIFF")
    BlacklistTab:AddLabel("Nur der Admin kann diese Funktion nutzen!")
    BlacklistTab:AddParagraph("Zugriff verweigert", 
        "Du hast keine Berechtigung für das Blacklist System.\n\n" ..
        "Nur der Script-Besitzer kann Spieler blacklisten.")
end

-- Spieler beitritt Check (Blacklist)
Players.PlayerAdded:Connect(function(player)
    if BlacklistActive and IsPlayerBlacklisted(player) then
        print(" Geblacklisteter Spieler beigetreten: " .. player.Name)

        task.wait(1)
        EnforceBlacklist()
    end
end)

-- Rapid Fire Tab
local RapidFireTab = Window:MakeTab({
    Name = " Rapid Fire",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local RapidFireSection = RapidFireTab:AddSection({
    Name = " Rapid Fire (Schnellfeuer)"
})

-- Rapid Fire Variablen
local RapidFireEnabled = false
local FireRate = 0.05  -- Wie schnell geschossen wird (kleiner = schneller)
local rapidFireConnection = nil

-- RAPID FIRE SYSTEM - Macht Waffen ULTRA schnell!
local function ToggleRapidFire(state)
    RapidFireEnabled = state

    if RapidFireEnabled then
        rapidFireConnection = RunService.Heartbeat:Connect(function()
            pcall(function()
                if not LocalPlayer.Character then return end

                -- Finde ALLE Waffen im Character
                for _, tool in pairs(LocalPlayer.Character:GetChildren()) do
                    if tool:IsA("Tool") then
                        -- Finde Waffen-Konfigurations-Objekte
                        for _, obj in pairs(tool:GetDescendants()) do
                            -- NumberValue/IntValue die FireRate/Cooldown heißen
                            if obj:IsA("NumberValue") or obj:IsA("IntValue") then
                                local objName = obj.Name:lower()
                                if objName:find("firerate") or 
                                   objName:find("fire_rate") or 
                                   objName:find("cooldown") or
                                   objName:find("delay") or
                                   objName:find("rate") then
                                    obj.Value = FireRate
                                end
                            end

                            -- Configuration Objekte
                            if obj:IsA("Configuration") then
                                for _, configChild in pairs(obj:GetChildren()) do
                                    if configChild:IsA("NumberValue") or configChild:IsA("IntValue") then
                                        local childName = configChild.Name:lower()
                                        if childName:find("firerate") or 
                                           childName:find("fire_rate") or 
                                           childName:find("cooldown") or
                                           childName:find("delay") or
                                           childName:find("rate") then
                                            configChild.Value = FireRate
                                        end
                                    end
                                end
                            end
                        end

                        -- Tool selbst nach Attributen durchsuchen
                        local attributes = tool:GetAttributes()
                        for attrName, attrValue in pairs(attributes) do
                            local lowerName = string.lower(attrName)
                            if lowerName:find("firerate") or 
                               lowerName:find("fire_rate") or 
                               lowerName:find("cooldown") or
                               lowerName:find("delay") or
                               lowerName:find("rate") then
                                tool:SetAttribute(attrName, FireRate)
                            end
                        end
                    end
                end
            end)
        end)

        print(" RAPID FIRE AKTIVIERT!")
        print("    Waffen schießen ULTRA schnell!")
        print("    Feuerrate: " .. FireRate .. "s")
        print("    Funktioniert mit ALLEN Waffen!")
    else
        if rapidFireConnection then
            rapidFireConnection:Disconnect()
            rapidFireConnection = nil
        end
        print(" Rapid Fire deaktiviert")
    end
end

RapidFireTab:AddToggle({
    Name = " Rapid Fire Ein/Aus",
    Default = false,
    Callback = function(Value)
        ToggleRapidFire(Value)
        if Value then
            print(" RAPID FIRE AKTIVIERT!")
            SendWebhook(" Rapid Fire Aktiviert", "Spieler: " .. LocalPlayer.Name .. "\nFeuerrate: " .. FireRate .. "s", 16776960)
        else
            print(" Rapid Fire deaktiviert")
            SendWebhook(" Rapid Fire Deaktiviert", "Spieler: " .. LocalPlayer.Name, 8421504)
        end
    end
})

RapidFireTab:AddSlider({
    Name = " Feuerrate",
    Min = 0.01,
    Max = 0.5,
    Default = 0.05,
    Color = Color3.fromRGB(255, 255, 0),
    Increment = 0.01,
    ValueName = "s",
    Callback = function(Value)
        FireRate = Value
        if Value <= 0.05 then
            print("⚡⚡⚡ ULTRA SCHNELL: " .. Value .. "s (INSANE!)")
        elseif Value <= 0.1 then
            print("⚡⚡ SEHR SCHNELL: " .. Value .. "s")
        elseif Value <= 0.2 then
            print("⚡ SCHNELL: " .. Value .. "s")
        else
            print("⚡ Normal: " .. Value .. "s")
        end
    end
})

RapidFireTab:AddBind({
    Name = "Rapid Fire Keybind",
    Default = Enum.KeyCode.R,
    Hold = false,
    Callback = function()
        RapidFireEnabled = not RapidFireEnabled
        ToggleRapidFire(RapidFireEnabled)
        if RapidFireEnabled then
            print(" Rapid Fire aktiviert (Taste gedrückt)")
        else
            print(" Rapid Fire deaktiviert (Taste gedrückt)")
        end
    end
})

-- Discord Tab
local DiscordTab = Window:MakeTab({
    Name = "Discord",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

local DiscordSection = DiscordTab:AddSection({
    Name = "Community & Support"
})

DiscordTab:AddButton({
    Name = " Join Discord Server",
    Callback = function()
        local discordLink = "https://discord.gg/CWKHRQwqQ3"

        -- Kopiere Link in Zwischenablage
        setclipboard(discordLink)

        -- Zeige Benachrichtigung
        OrionLib:MakeNotification({
            Name = "Discord",
            Content = "Discord-Link wurde in die Zwischenablage kopiert! Füge ihn in deinen Browser ein.",
            Image = "rbxassetid://4483345998",
            Time = 5
        })

        print(" Discord-Link kopiert: " .. discordLink)
        print(" Öffne deinen Browser und füge den Link ein!")
    end
})

DiscordTab:AddLabel("Discord: discord.gg/CWKHRQwqQ3")

DiscordTab:AddParagraph("Tritt unserem Discord bei für:", "• Updates & News\n• Support & Hilfe\n• Community\n• Neue Features")

print(" DarkScripterシ erfolgreich geladen!")
print(" Angemeldet als: " .. currentUser)
