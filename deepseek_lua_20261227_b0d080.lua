--[[ SPEEDBOY HUB v4.1 :: BLOX FRUITS — FULL + CHRISTMAS EVENT
     Tổng hợp: NBHUB, Spinach Hub, RealKid Hub, OP Keyless GUI, Rift Hub,
     Moondiety, Redz Hub, FA HUB, Synergy X, VUA HUB, K1ng Hub
     Keyless · Mobile-friendly ]]

--===================== SERVICES =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

--===================== CONFIG =====================
local CFG = {
    autoFarmLevel = false, autoNextIsland = true, autoQuest = true,
    autoCollect = true, bringMob = true, autoEquip = true, autoAddPoints = true,
    farmDelay = 0.15, farmRange = 300,
    autoMasteryFruit = false, autoMasterySword = false,
    autoMasteryGun = false, autoMasteryMelee = false,
    autoSaber = false, autoTushita = false, autoYama = false,
    autoCDK = false, autoSkullGuitar = false, autoPoleV2 = false,
    autoRengoku = false, autoWardenSword = false,
    autoBartilo = false, autoCitizen = false,
    autoSuperhuman = false, autoDeathStep = false, autoSharkman = false,
    autoElectricClaw = false, autoDragonTalon = false, autoGodhuman = false,
    autoRaceV2 = false, autoRaceV3 = false, autoRaceV4 = false, autoTrialV4 = false,
    autoBuyHaki = false, autoBuyBuso = false, autoBuyKen = false,
    autoBuySword = false, autoLegendarySword = false,
    autoBuyAccessory = false, autoBuyGun = false,
    autoAttack = false, fastAttack = false, autoSkills = false,
    skillDelay = 0.25, killAura = false, killAuraRange = 50, killAuraLOS = true,
    aimbot = false, aimbotFov = 150, aimbotSmooth = 0.25,
    followNearest = false, spectateNearest = false, autoBounty = false,
    dontAttackFriends = true, noStun = false, invisibleKen = false,
    autoKen = false, autoBuso = false,
    speedBoost = false, superJump = false, noClip = false,
    walkOnWater = false, antiAfk = true, infiniteJump = false,
    flight = false, flySpeed = 50,
    espPlayers = false, espFruits = false, espChests = false, espBoss = false,
    antiRagdoll = false, autoFishing = false, autoSail = false,
    autoChestFarm = false, instantTpChest = false, magnetFarm = false,
    oneHitEverything = false, autoRedeemCode = false,
    webhookURL = "", webhookEnabled = false,
    serverHop = false, hopDelay = 5,
    autoFarmCandy = false, autoGiftDelivery = false,
    autoKrampus = false, autoCollectStockings = false, autoWinterGacha = false,
}

local running = true
local connections = {}
local function track(c) table.insert(connections, c); return c end

local screenGui, mobileBtn, menuBtn, panel, fovCircle
local toggleBtns = {}
local espObjects, espFruits, espChests, espBosses = {}, {}, {}, {}
local lastFarm, lastSkill, lastHop = 0, 0, 0
local flightBodyGyro, flightBodyVel
local lastCandyFarm, lastGiftDelivery, lastKrampus, lastStocking, lastGacha = 0, 0, 0, 0, 0

--===================== UNLOAD =====================
local function unload()
    if not running then return end
    running = false
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    connections = {}
    pcall(function() if screenGui and screenGui.Parent then screenGui:Destroy() end end)
    print("[Speedboy Hub v4.1] unloaded")
end

--===================== UI HELPERS =====================
local DRAG_THRESHOLD = 16

local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos
    track(handle.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
           and input.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging = true; dragStart = input.Position; startPos = frame.Position
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
           and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                   startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local function attachInteractable(btn, opts)
    local dragStart, startPos, moved, pressing, suppressClick
    if opts.onTap then
        track(btn.MouseButton1Click:Connect(function()
            if suppressClick then suppressClick = false; return end
            if running then opts.onTap() end
        end))
    end
    track(btn.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
           and input.UserInputType ~= Enum.UserInputType.Touch then return end
        pressing = true; moved = false; suppressClick = false
        dragStart = input.Position; startPos = btn.Position
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if not pressing then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
           and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = input.Position - dragStart
        if not moved then
            if math.abs(d.X) > DRAG_THRESHOLD or math.abs(d.Y) > DRAG_THRESHOLD then
                moved = true; suppressClick = true
            else return end
        end
        btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                 startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if not pressing then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
           or input.UserInputType == Enum.UserInputType.Touch then
            pressing = false
        end
    end))
end

--===================== GUI =====================
local playerGui = LocalPlayer:WaitForChild("PlayerGui")
screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedboyHub"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

fovCircle = Instance.new("Frame")
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.Size = UDim2.fromOffset(CFG.aimbotFov * 2, CFG.aimbotFov * 2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = screenGui
local fc = Instance.new("UICorner", fovCircle); fc.CornerRadius = UDim.new(1, 0)
local fs = Instance.new("UIStroke", fovCircle)
fs.Color = Color3.fromRGB(120, 255, 180); fs.Thickness = 2; fs.Transparency = 0.4

mobileBtn = Instance.new("TextButton")
mobileBtn.Size = UDim2.fromOffset(96, 96)
mobileBtn.Position = UDim2.new(0, 20, 0.5, -48)
mobileBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
mobileBtn.BackgroundTransparency = 0.08
mobileBtn.BorderSizePixel = 0
mobileBtn.Font = Enum.Font.Code
mobileBtn.TextSize = 15
mobileBtn.Text = "SPEED\nBOY"
mobileBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
mobileBtn.AutoButtonColor = false
mobileBtn.Active = true
mobileBtn.Parent = screenGui
local mbC = Instance.new("UICorner", mobileBtn); mbC.CornerRadius = UDim.new(1, 0)
local mbS = Instance.new("UIStroke", mobileBtn); mbS.Color = Color3.fromRGB(60, 60, 70); mbS.Thickness = 2

attachInteractable(mobileBtn, { onTap = function()
    local vis = not panel.Visible
    panel.Visible = vis
    mobileBtn.Text = vis and "SPEED\nBOY\nON" or "SPEED\nBOY"
    mobileBtn.BackgroundColor3 = vis and Color3.fromRGB(40, 100, 70) or Color3.fromRGB(30, 30, 36)
    mobileBtn.TextColor3 = vis and Color3.fromRGB(120, 255, 180) or Color3.fromRGB(200, 200, 210)
    mbS.Color = vis and Color3.fromRGB(80, 220, 140) or Color3.fromRGB(60, 60, 70)
end })

menuBtn = Instance.new("TextButton")
menuBtn.Size = UDim2.fromOffset(110, 30)
menuBtn.Position = UDim2.fromOffset(20, 110)
menuBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
menuBtn.BorderSizePixel = 0
menuBtn.Font = Enum.Font.Code
menuBtn.TextSize = 13
menuBtn.Text = "☰ SPEEDBOY (drag)"
menuBtn.TextColor3 = Color3.fromRGB(120, 255, 180)
menuBtn.AutoButtonColor = false
menuBtn.Active = true
menuBtn.Parent = screenGui

panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(330, 780)
panel.Position = UDim2.fromOffset(20, 145)
panel.BackgroundColor3 = Color3.fromRGB(20, 20, 24)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Active = true
panel.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 28)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
title.BorderSizePixel = 0
title.Text = "  ≡ SPEEDBOY HUB v4.1  [F9]"
title.TextColor3 = Color3.fromRGB(120, 255, 180)
title.Font = Enum.Font.Code
title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.Active = true
title.Parent = panel
makeDraggable(panel, title)

local function togglePanel()
    panel.Visible = not panel.Visible
    menuBtn.Text = panel.Visible and "✕ CLOSE (drag)" or "☰ SPEEDBOY (drag)"
    menuBtn.TextColor3 = panel.Visible and Color3.fromRGB(255, 130, 130) or Color3.fromRGB(120, 255, 180)
end
attachInteractable(menuBtn, { onTap = function() togglePanel() end })

local cursorY = 32
local function makeSection(name)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 0, 22)
    lbl.Position = UDim2.fromOffset(6, cursorY)
    lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.Code; lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(255, 210, 120); lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = "── " .. name .. " ──"; lbl.Parent = panel
    cursorY = cursorY + 24
end

local function makeToggle(name, key, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -12, 0, 24); b.Position = UDim2.fromOffset(6, cursorY)
    b.BackgroundColor3 = Color3.fromRGB(30, 30, 36); b.BorderSizePixel = 0
    b.Font = Enum.Font.Code; b.TextSize = 13; b.TextXAlignment = Enum.TextXAlignment.Left
    b.Text = "  " .. name .. ": OFF"; b.TextColor3 = Color3.fromRGB(200, 200, 210)
    b.Parent = panel; cursorY = cursorY + 27
    local function refresh()
        local v = CFG[key]
        b.Text = "  " .. name .. ": " .. (v and "ON" or "OFF")
        b.TextColor3 = v and Color3.fromRGB(120, 255, 180) or Color3.fromRGB(200, 200, 210)
    end
    b.MouseButton1Click:Connect(function() CFG[key] = not CFG[key]; refresh(); if callback then callback(CFG[key]) end end)
    refresh(); toggleBtns[key] = b; return b
end

local function makeBox(label, defaultText, onDone)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -12, 0, 24); box.Position = UDim2.fromOffset(6, cursorY)
    box.BackgroundColor3 = Color3.fromRGB(30, 30, 36); box.BorderSizePixel = 0
    box.Font = Enum.Font.Code; box.TextSize = 12; box.TextXAlignment = Enum.TextXAlignment.Left
    box.Text = label .. ": " .. defaultText; box.TextColor3 = Color3.fromRGB(220, 220, 220)
    box.Parent = panel; box.FocusLost:Connect(function() onDone(box) end); cursorY = cursorY + 27
end

--===================== SECTIONS =====================
makeSection("🌾 FARMING")
makeToggle("Auto Farm Level", "autoFarmLevel")
makeToggle("Auto Next Island", "autoNextIsland")
makeToggle("Auto Quest", "autoQuest")
makeToggle("Auto Collect", "autoCollect")
makeToggle("Bring Mob", "bringMob")
makeToggle("Auto Equip", "autoEquip")
makeToggle("Auto Add Points", "autoAddPoints")
makeBox("farmDelay", string.format("%.2f", CFG.farmDelay), function(b)
    local n = tonumber(b.Text:match("[%d%.]+") or "")
    if n and n >= 0.05 and n <= 1 then CFG.farmDelay = n end
    b.Text = "farmDelay: " .. string.format("%.2f", CFG.farmDelay)
end)

makeSection("🎄 CHRISTMAS EVENT")
makeToggle("Auto Farm Candy", "autoFarmCandy")
makeToggle("Auto Gift Delivery", "autoGiftDelivery")
makeToggle("Auto Krampus", "autoKrampus")
makeToggle("Auto Collect Stockings", "autoCollectStockings")
makeToggle("Auto Winter Gacha", "autoWinterGacha")

makeSection("📈 MASTERY")
makeToggle("Auto Mastery Fruit", "autoMasteryFruit")
makeToggle("Auto Mastery Sword", "autoMasterySword")
makeToggle("Auto Mastery Gun", "autoMasteryGun")
makeToggle("Auto Mastery Melee", "autoMasteryMelee")

makeSection("🗡️ QUEST / WEAPON")
makeToggle("Auto Saber", "autoSaber")
makeToggle("Auto Tushita", "autoTushita")
makeToggle("Auto Yama", "autoYama")
makeToggle("Auto CDK", "autoCDK")
makeToggle("Auto Skull Guitar", "autoSkullGuitar")
makeToggle("Auto Pole V2", "autoPoleV2")
makeToggle("Auto Rengoku", "autoRengoku")
makeToggle("Auto Warden Sword", "autoWardenSword")
makeToggle("Auto Bartilo", "autoBartilo")
makeToggle("Auto Citizen", "autoCitizen")
makeToggle("Auto Superhuman", "autoSuperhuman")
makeToggle("Auto Death Step", "autoDeathStep")
makeToggle("Auto Sharkman", "autoSharkman")
makeToggle("Auto Electric Claw", "autoElectricClaw")
makeToggle("Auto Dragon Talon", "autoDragonTalon")
makeToggle("Auto Godhuman", "autoGodhuman")

makeSection("🏃 RACE")
makeToggle("Auto Race V2", "