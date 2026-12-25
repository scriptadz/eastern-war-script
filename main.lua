-- ============================================================
-- THE EASTERN WAR [REVAMP] — ESP + HITBOX + FASTWALK (PC & MOBILE)
-- ============================================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- === TETAPAN AWAL ===
local Settings = {
    EspEnabled = true,
    EspChams = true,
    EspBox = true,
    EspInfo = true,
    EspTracer = false,
    ShowTeam = false,

    HitboxEnabled = true,
    HitboxPart = "Head",        -- "Head" atau "HumanoidRootPart"
    HitboxSize = 6,             -- 4 / 6 / 8 / 10 / 12
    HitboxTransparency = 0.65,  -- 0.65 (Semi) atau 1.0 (Halimunan)

    FastWalkEnabled = true,
    FastWalkMode = "CFrame",    -- "CFrame" (tahan reset stamina) atau "WalkSpeed"
    FastWalkSpeed = 30          -- 24 / 30 / 40 / 55
}

local ENEMY_COLOR = Color3.fromRGB(255, 60, 60)
local TEAM_COLOR = Color3.fromRGB(65, 165, 255)

-- === BINA MENU GUI (PC + MOBILE TOUCH) ===
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local guiParent = (gethui and gethui())
    or (pcall(function() return CoreGui.Name end) and CoreGui)
    or LocalPlayer:WaitForChild("PlayerGui")

if guiParent:FindFirstChild("EasternWarHub") then
    guiParent.EasternWarHub:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EasternWarHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = guiParent

local function makeDraggable(dragHandle, targetFrame, onTap)
    local dragging = false
    local moved = false
    local dragInput, dragStart, startPos

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = targetFrame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onTap then
                        onTap()
                    end
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then moved = true end
            targetFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local menuW = isMobile and 220 or 245
local menuH = isMobile and 265 or 425

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, menuW, 0, menuH)
MainFrame.Position = isMobile and UDim2.new(0.03, 0, 0.16, 0) or UDim2.new(0.04, 0, 0.22, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Color3.fromRGB(65, 65, 82)
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

-- Butang Terapung [EW]
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "FloatToggle"
FloatBtn.Size = UDim2.new(0, 44, 0, 44)
FloatBtn.Position = UDim2.new(0, 14, 0.5, -22)
FloatBtn.BackgroundColor3 = Color3.fromRGB(32, 32, 44)
FloatBtn.Text = "EW"
FloatBtn.TextColor3 = Color3.fromRGB(90, 200, 255)
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 14
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local FloatStroke = Instance.new("UIStroke")
FloatStroke.Color = Color3.fromRGB(90, 200, 255)
FloatStroke.Thickness = 1.5
FloatStroke.Parent = FloatBtn

makeDraggable(FloatBtn, FloatBtn, function()
    MainFrame.Visible = not MainFrame.Visible
end)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.BackgroundColor3 = Color3.fromRGB(32, 32, 42)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Eastern War Hub"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -30, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

makeDraggable(TopBar, MainFrame)

UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, -16, 1, -42)
Container.Position = UDim2.new(0, 8, 0, 38)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.ScrollBarThickness = isMobile and 4 or 0
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.Parent = MainFrame

local UIList = Instance.new("UIListLayout")
UIList.Padding = UDim.new(0, 6)
UIList.Parent = Container

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Container.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, menuW, 0, 34) or UDim2.new(0, menuW, 0, menuH)
    MinBtn.Text = minimized and "+" or "-"
end)

local function createToggle(labelText, defaultState, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = defaultState and Color3.fromRGB(46, 140, 87) or Color3.fromRGB(45, 45, 58)
    btn.Text = labelText .. ": " .. (defaultState and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local state = defaultState
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Color3.fromRGB(46, 140, 87) or Color3.fromRGB(45, 45, 58)
        btn.Text = labelText .. ": " .. (state and "ON" or "OFF")
        callback(state)
    end)
    return btn
end

local function createOption(initialText, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = Color3.fromRGB(38, 38, 50)
    btn.Text = initialText
    btn.TextColor3 = Color3.fromRGB(215, 215, 230)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() onClick(btn) end)
    return btn
end

local restoreAllHitboxes
local restoreWalkSpeed

-- === MENU BUTTONS ===
createToggle("ESP (Chams + Box)", Settings.EspEnabled, function(v)
    Settings.EspEnabled = v
end)
createToggle("ESP Tracers", Settings.EspTracer, function(v)
    Settings.EspTracer = v
end)
createToggle("Show Teammates", Settings.ShowTeam, function(v)
    Settings.ShowTeam = v
end)

createToggle("Hitbox Expander", Settings.HitboxEnabled, function(v)
    Settings.HitboxEnabled = v
    if not v and restoreAllHitboxes then restoreAllHitboxes() end
end)

local partOpts = {"Head", "HumanoidRootPart"}
local partIdx = 1
createOption("Hitbox Target: " .. Settings.HitboxPart, function(btn)
    if restoreAllHitboxes then restoreAllHitboxes() end
    partIdx = (partIdx % #partOpts) + 1
    Settings.HitboxPart = partOpts[partIdx]
    btn.Text = "Hitbox Target: " .. Settings.HitboxPart
end)

local sizeOpts = {4, 6, 8, 10, 12}
local sizeIdx = 2
createOption("Hitbox Size: " .. Settings.HitboxSize, function(btn)
    sizeIdx = (sizeIdx % #sizeOpts) + 1
    Settings.HitboxSize = sizeOpts[sizeIdx]
    btn.Text = "Hitbox Size: " .. Settings.HitboxSize
end)

local visOpts = {
    { label = "Semi (0.65)", t = 0.65 },
    { label = "Hidden (1.0)", t = 1.0 }
}
local visIdx = 1
createOption("Hitbox Visual: " .. visOpts[visIdx].label, function(btn)
    visIdx = (visIdx % #visOpts) + 1
    Settings.HitboxTransparency = visOpts[visIdx].t
    btn.Text = "Hitbox Visual: " .. visOpts[visIdx].label
end)

createToggle("Fast Walk", Settings.FastWalkEnabled, function(v)
    Settings.FastWalkEnabled = v
    if not v and restoreWalkSpeed then restoreWalkSpeed() end
end)

local modeOpts = {"CFrame", "WalkSpeed"}
local modeIdx = 1
createOption("Speed Mode: " .. Settings.FastWalkMode, function(btn)
    if restoreWalkSpeed then restoreWalkSpeed() end
    modeIdx = (modeIdx % #modeOpts) + 1
    Settings.FastWalkMode = modeOpts[modeIdx]
    btn.Text = "Speed Mode: " .. Settings.FastWalkMode
end)

local spdOpts = {24, 30, 40, 55}
local spdIdx = 2
createOption("Walk Speed: " .. Settings.FastWalkSpeed, function(btn)
    spdIdx = (spdIdx % #spdOpts) + 1
    Settings.FastWalkSpeed = spdOpts[spdIdx]
    btn.Text = "Walk Speed: " .. Settings.FastWalkSpeed
end)

local HintLbl = Instance.new("TextLabel")
HintLbl.Size = UDim2.new(1, 0, 0, 18)
HintLbl.BackgroundTransparency = 1
HintLbl.Text = isMobile and "Tap [EW] to hide/show menu" or "[RightShift / EW] Hide / Show"
HintLbl.TextColor3 = Color3.fromRGB(145, 145, 165)
HintLbl.Font = Enum.Font.Gotham
HintLbl.TextSize = 11
HintLbl.Parent = Container

-- === PENGURUSAN FASTWALK ===
local defaultWalkSpeed = 16
restoreWalkSpeed = function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = defaultWalkSpeed
    end
end

-- === PENGURUSAN ESP & HITBOX ===
local tracked = {} -- [plr] = { hl, bb, bbLabel, box, text, tracer, origPart, origSize, origTrans, origCC, origMassless }
local hasDrawing = (typeof(Drawing) == "table" or typeof(Drawing) == "userdata") and (typeof(Drawing.new) == "function")

local function safeDrawing(kind)
    if not hasDrawing then return nil end
    local ok, obj = pcall(Drawing.new, kind)
    return ok and obj or nil
end

local function isEnemyPlayer(plr)
    if plr == LocalPlayer then return false end
    if LocalPlayer.Team ~= nil and plr.Team ~= nil then
        return plr.Team ~= LocalPlayer.Team
    end
    return true
end

local function restoreEntryHitbox(entry)
    if not entry or not entry.origPart then return end
    local p = entry.origPart
    if p and p.Parent then
        pcall(function()
            p.Size = entry.origSize
            p.Transparency = entry.origTrans
            p.CanCollide = entry.origCC
            p.Massless = entry.origMassless
        end)
    end
    entry.origPart = nil
end

restoreAllHitboxes = function()
    for _, entry in pairs(tracked) do
        restoreEntryHitbox(entry)
    end
end

local function removeTracked(plr)
    local entry = tracked[plr]
    if not entry then return end
    restoreEntryHitbox(entry)
    if entry.hl then pcall(function() entry.hl:Destroy() end) end
    if entry.bb then pcall(function() entry.bb:Destroy() end) end
    if entry.box then pcall(function() entry.box:Remove() end) end
    if entry.text then pcall(function() entry.text:Remove() end) end
    if entry.tracer then pcall(function() entry.tracer:Remove() end) end
    tracked[plr] = nil
end

local function addTracked(plr)
    if plr == LocalPlayer or tracked[plr] then return end

    local hl = Instance.new("Highlight")
    hl.Name = "EW_ESP"
    hl.FillTransparency = 0.65
    hl.OutlineTransparency = 0.05
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Parent = ScreenGui

    local box = safeDrawing("Square")
    if box then
        box.Visible = false
        box.Thickness = 1.5
        box.Filled = false
        box.ZIndex = 2
    end

    local text = safeDrawing("Text")
    if text then
        text.Visible = false
        text.Size = 13
        text.Center = true
        text.Outline = true
        text.Font = 2
        text.ZIndex = 3
    end

    local tracer = safeDrawing("Line")
    if tracer then
        tracer.Visible = false
        tracer.Thickness = 1.2
        tracer.ZIndex = 1
    end

    local bb, bbLabel = nil, nil
    if not text then
        bb = Instance.new("BillboardGui")
        bb.Name = "EW_Info"
        bb.Size = UDim2.new(0, 170, 0, 22)
        bb.StudsOffset = Vector3.new(0, 3.3, 0)
        bb.AlwaysOnTop = true
        bb.Enabled = false
        bb.Parent = ScreenGui

        bbLabel = Instance.new("TextLabel")
        bbLabel.Size = UDim2.new(1, 0, 1, 0)
        bbLabel.BackgroundTransparency = 1
        bbLabel.Font = Enum.Font.GothamBold
        bbLabel.TextSize = 12
        bbLabel.TextStrokeTransparency = 0.2
        bbLabel.Text = ""
        bbLabel.Parent = bb
    end

    tracked[plr] = {
        hl = hl,
        bb = bb,
        bbLabel = bbLabel,
        box = box,
        text = text,
        tracer = tracer
    }
end

for _, plr in ipairs(Players:GetPlayers()) do
    addTracked(plr)
end
Players.PlayerAdded:Connect(addTracked)
Players.PlayerRemoving:Connect(removeTracked)

-- === GELUNG UTAMA (FASTWALK + ESP + HITBOX) ===
local renderConn
renderConn = RunService.RenderStepped:Connect(function(dt)
    if not ScreenGui or not ScreenGui.Parent then
        restoreAllHitboxes()
        restoreWalkSpeed()
        for plr in pairs(tracked) do removeTracked(plr) end
        if renderConn then renderConn:Disconnect() end
        return
    end

    Camera = workspace.CurrentCamera
    if not Camera then return end
    local vp = Camera.ViewportSize

    -- 1) FASTWALK
    local myChar = LocalPlayer.Character
    local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
    local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

    if Settings.FastWalkEnabled and myHum and myHRP and myHum.Health > 0 then
        if Settings.FastWalkMode == "WalkSpeed" then
            myHum.WalkSpeed = Settings.FastWalkSpeed
        else
            -- Mod CFrame: kekal laju walaupun skrip stamina/sprint cuba reset WalkSpeed
            local moveDir = myHum.MoveDirection
            if moveDir.Magnitude > 0.05 then
                local curSpeed = myHum.WalkSpeed
                local extra = math.max(0, Settings.FastWalkSpeed - curSpeed)
                if extra > 0 then
                    local step = Vector3.new(moveDir.X, 0, moveDir.Z)
                    if step.Magnitude > 0.01 then
                        myHRP.CFrame = myHRP.CFrame + (step.Unit * extra * math.min(dt, 0.05))
                    end
                end
            end
        end
    end

    -- 2) ESP + HITBOX
    for plr, entry in pairs(tracked) do
        local char = plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")
        local alive = char ~= nil and hum ~= nil and hum.Health > 0 and hrp ~= nil
        local enemy = isEnemyPlayer(plr)

        -- HITBOX (Musuh sahaja)
        local targetPart = nil
        if Settings.HitboxEnabled and alive and enemy then
            targetPart = (Settings.HitboxPart == "Head") and head or hrp
        end

        if targetPart and targetPart:IsA("BasePart") then
            if entry.origPart ~= targetPart then
                restoreEntryHitbox(entry)
                entry.origPart = targetPart
                entry.origSize = targetPart.Size
                entry.origTrans = targetPart.Transparency
                entry.origCC = targetPart.CanCollide
                entry.origMassless = targetPart.Massless
            end
            local sz = Settings.HitboxSize
            targetPart.Size = Vector3.new(sz, sz, sz)
            targetPart.Transparency = Settings.HitboxTransparency
            targetPart.CanCollide = false
            targetPart.Massless = true
        else
            restoreEntryHitbox(entry)
        end

        -- ESP
        local showEsp = Settings.EspEnabled and alive and (enemy or Settings.ShowTeam)
        local col = enemy and ENEMY_COLOR or TEAM_COLOR

        if entry.hl then
            entry.hl.Adornee = char
            entry.hl.Enabled = showEsp and Settings.EspChams
            if entry.hl.Enabled then
                entry.hl.FillColor = col
                entry.hl.OutlineColor = col
            end
        end

        local tool = char and char:FindFirstChildOfClass("Tool")
        local wpnPart = (tool and (" | " .. tool.Name) or "")
        local dist = (myHRP and hrp) and math.floor((myHRP.Position - hrp.Position).Magnitude) or 0
        local hp = hum and math.floor(hum.Health) or 0
        local infoStr = string.format("%s [%dHP]%s [%dm]", plr.DisplayName or plr.Name, hp, wpnPart, dist)

        if entry.bb and entry.bbLabel then
            if showEsp and Settings.EspInfo and hrp then
                entry.bb.Adornee = hrp
                entry.bb.Enabled = true
                entry.bbLabel.Text = infoStr
                entry.bbLabel.TextColor3 = col
            else
                entry.bb.Enabled = false
            end
        end

        if showEsp and hrp then
            local topWorld = (head and head.Position or hrp.Position) + Vector3.new(0, 1.0, 0)
            local botWorld = hrp.Position - Vector3.new(0, 3.0, 0)
            local topPos, topOn = Camera:WorldToViewportPoint(topWorld)
            local botPos, botOn = Camera:WorldToViewportPoint(botWorld)
            local onScreen = (topOn or botOn) and topPos.Z > 0 and botPos.Z > 0

            if onScreen then
                local h = math.clamp(math.abs(botPos.Y - topPos.Y), 10, vp.Y)
                local w = h * 0.55
                local cx = (topPos.X + botPos.X) * 0.5
                local yTop = math.min(topPos.Y, botPos.Y)

                if entry.box then
                    entry.box.Visible = Settings.EspBox
                    entry.box.Position = Vector2.new(cx - w * 0.5, yTop)
                    entry.box.Size = Vector2.new(w, h)
                    entry.box.Color = col
                end

                if entry.text then
                    entry.text.Visible = Settings.EspInfo
                    entry.text.Text = infoStr
                    entry.text.Position = Vector2.new(cx, yTop - 16)
                    entry.text.Color = col
                end

                if entry.tracer then
                    entry.tracer.Visible = Settings.EspTracer
                    entry.tracer.From = Vector2.new(vp.X * 0.5, vp.Y)
                    entry.tracer.To = Vector2.new(cx, yTop + h)
                    entry.tracer.Color = col
                end
            else
                if entry.box then entry.box.Visible = false end
                if entry.text then entry.text.Visible = false end
                if entry.tracer then entry.tracer.Visible = false end
            end
        else
            if entry.box then entry.box.Visible = false end
            if entry.text then entry.text.Visible = false end
            if entry.tracer then entry.tracer.Visible = false end
        end
    end
end)
