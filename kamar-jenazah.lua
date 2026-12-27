-- ==========================================
-- ADONIS BYPASS
-- ==========================================
print("Adonis Anti-Cheat Bypass activated.")
local getinfo = getinfo or debug.getinfo
local DEBUG = false
local Hooked = {}

local Detected, Kill

setthreadidentity(2)

for i, v in getgc(true) do
    if typeof(v) == "table" then
        local DetectFunc = rawget(v, "Detected")
        local KillFunc = rawget(v, "Kill")

        if typeof(DetectFunc) == "function" and not Detected then
            Detected = DetectFunc
            local Old; Old = hookfunction(Detected, function(Action, Info, NoCrash)
                if Action ~= "_" then
                    if DEBUG then
                        warn(`Adonis AntiCheat flagged\nMethod: {Action}\nInfo: {Info}`)
                    end
                end
                return true
            end)
            table.insert(Hooked, Detected)
        end

        if rawget(v, "Variables") and rawget(v, "Process") and typeof(KillFunc) == "function" and not Kill then
            Kill = KillFunc
            local Old; Old = hookfunction(Kill, function(Info)
                if DEBUG then
                    warn(`Adonis AntiCheat tried to kill (fallback): {Info}`)
                end
            end)
            table.insert(Hooked, Kill)
        end
    end
end

local Old; Old = hookfunction(getrenv().debug.info, newcclosure(function(...)
    local LevelOrFunc, Info = ...
    if Detected and LevelOrFunc == Detected then
        if DEBUG then
            warn(`zins | adonis bypassed`)
        end
        return coroutine.yield(coroutine.running())
    end
    return Old(...)
end))

setthreadidentity(7)
-- ==========================================
-- COOKIES HUB - MORGUE SHIFT
-- ==========================================
local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()

local VERSION = "1.0.0"

-- Services
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")

local DISCORD_LINK = "https://discord.gg/jX9eVnreV"
local BACKGROUND = "rbxassetid://112323741848507"
local thumb = "rbxassetid://106645359777561"

local GAME_PLACE_ID = game.PlaceId
local GAME_NAME = "Unknown"
pcall(function()
    GAME_NAME = MarketplaceService:GetProductInfo(GAME_PLACE_ID).Name
end)

-- ==========================================
-- SESSION STATE
-- ==========================================
local Session = { alive = true }

-- ==========================================
-- HELPER
-- ==========================================
local function Notify(title, content, duration)
    WindUI:Notify({ Title = title, Content = content, Duration = duration or 3 })
end

local function Try(name, fn)
    local ok, err = pcall(fn)
    if not ok then warn("[CookiesHub] Error di " .. name .. ": " .. tostring(err)) end
end

local function CopyText(text, label)
    if typeof(setclipboard) == "function" then
        setclipboard(text)
        Notify(label, "Berhasil disalin!", 3)
    else
        Notify(label, text, 5)
    end
end

local function Rejoin()
    Notify("Rejoin", "Menghubungkan ulang ke server...", 3)
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end

local function ServerHop()
    Notify("Server Hop", "Mencari server lain...", 3)
    local ok, err = pcall(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
        local response = game:HttpGet(url)
        local data = HttpService:JSONDecode(response)
        local servers = {}
        if data and data.data then
            for _, srv in ipairs(data.data) do
                if srv.id ~= game.JobId and srv.playing < srv.maxPlayers then
                    table.insert(servers, srv.id)
                end
            end
        end
        if #servers == 0 then Notify("Server Hop", "Tidak ada server lain.", 4) return end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
        Notify("Server Hop", "Berpindah ke server baru...", 3)
    end)
    if not ok then Notify("Server Hop", "Gagal: " .. tostring(err), 4) end
end

local function getChar()
    return LocalPlayer.Character
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart") or nil
end

local function getHum()
    local c = getChar()
    return c and c:FindFirstChildOfClass("Humanoid") or nil
end

local function getPlayerNames()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(names, p.Name) end
    end
    return names
end

local function getPlayerByName(name)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name == name then return p end
    end
    return nil
end

-- ==========================================
-- INSTANT TELEPORT (anti-detect)
-- ==========================================
local teleportActive = false

local function safeTeleport(targetPos, options)
    options = options or {}

    if teleportActive then
        return false, "Busy"
    end

    local hrp = getHRP()
    if not hrp then
        return false, "No character"
    end

    if (targetPos - hrp.Position).Magnitude < 1 then
        return true
    end

    teleportActive = true

    local hum = getHum()

    -- 1) Pindah ke Physics state (client-side skip anti-cheat)
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        end)
        task.wait() -- 1 frame
    end

    -- 2) Instant CFrame teleport
    local ok = pcall(function()
        hrp.CFrame = CFrame.new(targetPos)
    end)

    -- 3) Reset velocity biar ga mental
    pcall(function()
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end)

    -- 4) Kembalikan state
    if hum then
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end)
    end

    task.wait() -- 1 frame

    teleportActive = false
    return ok
end

-- ==========================================
-- REMOTE BLOCKER (auto-aktif saat load)
-- ==========================================
local BlockedRemotes = {}
local blockedNamecallOld = nil

local function addBlockedRemote(remote)
    if not remote then return end
    BlockedRemotes[remote] = true
end

local function installRemoteBlocker()
    if blockedNamecallOld then return end
    if type(hookmetamethod) ~= "function" then
        warn("[CookiesHub] Executor tidak support hookmetamethod — Remote Blocker gagal")
        return
    end

    blockedNamecallOld = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if BlockedRemotes[self] and (method == "FireServer" or method == "InvokeServer") then
            return nil
        end
        return blockedNamecallOld(self, ...)
    end)
end

local function uninstallRemoteBlocker()
    if blockedNamecallOld then
        pcall(function()
            hookmetamethod(game, "__namecall", blockedNamecallOld)
        end)
        blockedNamecallOld = nil
    end
end

local function autoBlockKnownRemotes()
    local paths = {
        "ReplicatedStorage.Gameplay.JumpscareHandler",
        "ReplicatedStorage.Gameplay.Kill",
    }
    for _, path in ipairs(paths) do
        local current = game
        for part in string.gmatch(path, "[^%.]+") do
            current = current and current:FindFirstChild(part)
            if not current then break end
        end
        if current and (current:IsA("RemoteEvent") or current:IsA("RemoteFunction")) then
            addBlockedRemote(current)
        end
    end
end

installRemoteBlocker()
autoBlockKnownRemotes()

task.spawn(function()
    while task.wait(1) do
        pcall(autoBlockKnownRemotes)
    end
end)

-- ==========================================
-- TEMA & WINDOW
-- ==========================================
WindUI:AddTheme({
    Name = "CookiesMono",
    Primary = Color3.fromHex("#5a8dd6"),
    Slider = Color3.fromHex("#4fc3ff"),
    Text = Color3.fromHex("#e6f0ff"),
    PanelBackground = Color3.fromHex("#0a0d1f"),
})
WindUI:SetTheme("CookiesMono")

local Window = WindUI:CreateWindow({
    Title = "Cookies Hub | v" .. VERSION,
    Author = "Cookies",
    Folder = "CookiesHub",
    Icon = "cookie",
    Size = UDim2.fromOffset(640, 520),
    MinSize = Vector2.new(560, 380),
    MaxSize = Vector2.new(850, 600),
    ToggleKey = Enum.KeyCode.RightShift,
    Theme = "CookiesMono",
    Transparent = true,
    Resizable = true,
    SideBarWidth = 200,
    Background = BACKGROUND,
    BackgroundImageTransparency = 0.4,
    HideSearchBar = true,
    ScrollBarEnabled = false,
    HasOutline = false,
    User = { Enabled = true, Anonymous = false },
})

Window:EditOpenButton({
    Title = "Cookies Hub",
    Icon = "cookie",
    CornerRadius = UDim.new(0, 16),
    StrokeThickness = 2,
    Color = ColorSequence.new(Color3.fromHex("#3B82F6"), Color3.fromHex("#8B5CF6")),
    OnlyMobile = false,
    Enabled = true,
    Draggable = true,
})

-- ==========================================
-- TAB: INFO
-- ==========================================
local InfoTab = Window:Tab({ Title = "Info", Icon = "info" })

Try("Info", function()
    InfoTab:Section({ Title = "Tentang Cookies Hub", Icon = "cookie" })
    InfoTab:Paragraph({
        Title = "Cookies Hub",
        Desc = "Script gratis yang tidak menggunakan key. Instant teleport — anti-detect.",
        Color = Color3.fromHex("#1c1640"),
        Thumbnail = thumb,
        ThumbnailSize = 80,
        ImageSize = 40,
        Locked = false,
        Buttons = { { Icon = "message-circle", Title = "Discord", Callback = function() CopyText(DISCORD_LINK, "Discord") end } },
    })

    InfoTab:Divider()
    InfoTab:Section({ Title = "Informasi Server", Icon = "server" })
    InfoTab:Paragraph({ Title = "Versi Script:", Desc = "Cookies Hub v" .. VERSION, Buttons = { { Icon = "code", Title = "Copy", Callback = function() CopyText("v" .. VERSION, "Versi") end } } })
    InfoTab:Paragraph({ Title = "Nama Game:", Desc = GAME_NAME, Buttons = { { Icon = "copy", Title = "Copy", Callback = function() CopyText(GAME_NAME, "Game") end } } })
    InfoTab:Paragraph({ Title = "Place ID:", Desc = tostring(GAME_PLACE_ID), Buttons = { { Icon = "clipboard", Title = "Copy", Callback = function() CopyText(tostring(GAME_PLACE_ID), "Place ID") end } } })

    local playerCountParagraph = InfoTab:Paragraph({ Title = "Jumlah Pemain:", Desc = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers) })
    task.spawn(function()
        while task.wait(5) do
            pcall(function() playerCountParagraph:SetDesc(tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)) end)
        end
    end)

    InfoTab:Divider()
    InfoTab:Section({ Title = "Aksi Cepat", Icon = "zap" })
    InfoTab:Button({ Title = "Rejoin Server", Icon = "refresh-cw", Callback = function() Rejoin() end })
    InfoTab:Button({ Title = "Server Hop", Icon = "shuffle", Callback = function() ServerHop() end })
end)

-- ==========================================
-- TAB: UTILITY
-- ==========================================
local UtilityTab = Window:Tab({ Title = "Utility", Icon = "wrench" })

-- ---------- Anti-Jumpscare ----------
local antiJumpscareEnabled = false
local jumpscareHooked = false
local jumpscareOrigHooks = {}

local function applyAntiJumpscare()
    local Gameplay = ReplicatedStorage:FindFirstChild("Gameplay")
    local JumpscareHandler = Gameplay and Gameplay:FindFirstChild("JumpscareHandler")

    if JumpscareHandler and not jumpscareHooked then
        if type(getconnections) == "function" and type(hookfunction) == "function" then
            local ok = pcall(function()
                for _, conn in ipairs(getconnections(JumpscareHandler.OnClientEvent)) do
                    if conn.Function then
                        local old
                        old = hookfunction(conn.Function, function(...)
                            if antiJumpscareEnabled then
                                return
                            end
                            return old(...)
                        end)
                        table.insert(jumpscareOrigHooks, { conn = conn, old = old })
                    end
                end
                jumpscareHooked = true
            end)
            if not ok then
                jumpscareHooked = false
            end
        end
    end

    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local JumpscareUi = playerGui and playerGui:FindFirstChild("JumpscareUi")
    if JumpscareUi then
        for _, d in ipairs(JumpscareUi:GetDescendants()) do
            if d:IsA("LocalScript") then
                pcall(function() d.Disabled = true end)
            elseif d:IsA("GuiObject") then
                pcall(function() d.Visible = false end)
            end
        end
        pcall(function() JumpscareUi.Enabled = false end)
    end
end

local function removeAntiJumpscare()
    if type(hookfunction) == "function" then
        for _, entry in ipairs(jumpscareOrigHooks) do
            pcall(function()
                if entry.old and entry.conn and entry.conn.Function then
                    hookfunction(entry.conn.Function, entry.old)
                end
            end)
        end
    end
    jumpscareOrigHooks = {}

    local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
    local gui = playerGui and playerGui:FindFirstChild("JumpscareUi")
    if gui then
        pcall(function() gui.Enabled = true end)
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("LocalScript") then
                pcall(function() d.Disabled = false end)
            elseif d:IsA("GuiObject") then
                pcall(function() d.Visible = true end)
            end
        end
    end
    jumpscareHooked = false
end

UtilityTab:Section({ Title = "Anti-Jumpscare", Icon = "shield-check" })
UtilityTab:Toggle({
    Title = "Anti-Jumpscare",
    Desc = "Blok semua jumpscare (Sundel, Genderuwo, dll)",
    Value = false,
    Callback = function(v)
        antiJumpscareEnabled = v
        if v then
            applyAntiJumpscare()
            Notify("Anti-Jumpscare", "ON", 2)
        else
            removeAntiJumpscare()
            Notify("Anti-Jumpscare", "OFF", 2)
        end
    end,
})

task.spawn(function()
    while task.wait(0.5) do
        if antiJumpscareEnabled then
            local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
            local gui = playerGui and playerGui:FindFirstChild("JumpscareUi")
            if gui and gui.Enabled then
                pcall(function() gui.Enabled = false end)
            end
            if gui then
                for _, d in ipairs(gui:GetDescendants()) do
                    if d:IsA("GuiObject") and d.Visible then
                        pcall(function() d.Visible = false end)
                    end
                end
            end
        end
    end
end)

-- ==========================================
-- FAST HOLD (No Delay ProximityPrompt)
-- ==========================================
local noDelayOn = false
local conn = nil
local originalHold = setmetatable({}, { __mode = "k" }) -- simpan HoldDuration asli per prompt

local function applyNoDelay(prompt)
    if originalHold[prompt] == nil then
        originalHold[prompt] = prompt.HoldDuration
    end
    pcall(function() prompt.HoldDuration = 0 end)
end

local function restorePrompt(prompt)
    local orig = originalHold[prompt]
    if orig ~= nil then
        pcall(function() prompt.HoldDuration = orig end)
    end
end

local function setNoDelay(enabled)
    noDelayOn = enabled

    if conn then
        conn:Disconnect()
        conn = nil
    end

    if enabled then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then applyNoDelay(d) end
        end
        conn = workspace.DescendantAdded:Connect(function(d)
            if d:IsA("ProximityPrompt") then applyNoDelay(d) end
        end)
    else
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("ProximityPrompt") then restorePrompt(d) end
        end
    end
end

-- Toggle di UI
UtilityTab:Section({ Title = "Fast Hold", Icon = "zap" })
UtilityTab:Toggle({
    Title = "Fast Hold",
    Desc = "Semua ProximityPrompt langsung ke-trigger tanpa tahan tombol",
    Value = false,
    Callback = function(v)
        setNoDelay(v)
        Notify("Fast Hold", v and "ON" or "OFF", 2)
    end,
})

-- ---------- Anti-Ghost (cache 0.5s) ----------
local antiGhostEnabled = false
local antiGhostConn = nil
local antiGhostRange = 15
local ghostCache = {}
local ghostCacheAt = 0

local function isPlayerCharacter(model)
    if not model:IsA("Model") then return false end
    if model == LocalPlayer.Character then return false end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character == model then return true end
    end
    return false
end

local function isGhostModel(model)
    if not model or not model:IsA("Model") then return false end
    if model == LocalPlayer.Character then return false end
    if isPlayerCharacter(model) then return false end

    local name = string.lower(model.Name)
    local ghostKeywords = {
        "ghost", "hantu", "sundel", "suster", "buntung", "genderuwo",
        "jumpscare", "kuntilanak", "pocong", "tuyul", "setan",
        "patrol", "monster", "demon", "spirit",
    }
    for _, kw in ipairs(ghostKeywords) do
        if string.find(name, kw, 1, true) then return true end
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if hum and not isPlayerCharacter(model) then
        return true
    end
    return false
end

local function refreshGhostCache()
    if os.clock() - ghostCacheAt < 0.5 then return ghostCache end
    ghostCacheAt = os.clock()
    ghostCache = {}
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") and isGhostModel(d) then
            table.insert(ghostCache, d)
        end
    end
    return ghostCache
end

local function findGhostsNear(pos, range)
    local ghosts = {}
    for _, model in ipairs(refreshGhostCache()) do
        if model.Parent then
            local base = model:FindFirstChild("HumanoidRootPart")
                or model:FindFirstChild("Head")
                or model:FindFirstChildWhichIsA("BasePart")
            if base and (pos - base.Position).Magnitude <= range then
                table.insert(ghosts, model)
            end
        end
    end
    return ghosts
end

local function resetCharTouchCollide()
    local char = getChar()
    if not char then return end
    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.CanTouch = true
            desc.CanCollide = true
        end
    end
end

local function applyAntiGhost(on)
    if antiGhostConn then
        antiGhostConn:Disconnect()
        antiGhostConn = nil
    end

    if not on then
        resetCharTouchCollide()
        return
    end

    antiGhostConn = RunService.Heartbeat:Connect(function()
        if not antiGhostEnabled then return end

        local char = getChar()
        if not char then return end
        local hrp = getHRP()
        if not hrp then return end

        local ghosts = findGhostsNear(hrp.Position, antiGhostRange)
        local near = #ghosts > 0

        for _, desc in ipairs(char:GetDescendants()) do
            if desc:IsA("BasePart") then
                if near then
                    desc.CanTouch = false
                    desc.CanCollide = false
                else
                    desc.CanTouch = true
                    desc.CanCollide = true
                end
            end
        end

        if near then
            local nearest = ghosts[1]
            local ghostBase = nearest:FindFirstChild("HumanoidRootPart") or nearest:FindFirstChildWhichIsA("BasePart")
            if ghostBase then
                local away = (hrp.Position - ghostBase.Position)
                if away.Magnitude < 1 then
                    away = Vector3.new(1, 0, 0)
                end
                away = away.Unit * 30
                pcall(function()
                    hrp.CFrame = hrp.CFrame + Vector3.new(away.X, 0, away.Z)
                end)
            end

            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health <= 0 then
                pcall(function()
                    hum.Health = hum.MaxHealth
                end)
            end
        end
    end)
end

UtilityTab:Section({ Title = "Anti-Ghost", Icon = "shield" })
UtilityTab:Toggle({
    Title = "Anti-Ghost",
    Desc = "Blok kill hantu + teleport menjauh + freeze touch/collide",
    Value = false,
    Callback = function(v)
        antiGhostEnabled = v
        applyAntiGhost(v)
        Notify("Anti-Ghost", v and "ON" or "OFF", 2)
    end,
})
UtilityTab:Slider({
    Title = "Anti-Ghost Range",
    Step = 1,
    Value = { Min = 5, Max = 50, Default = 15 },
    Callback = function(v)
        antiGhostRange = v
    end,
})

-- ---------- Speed Hack Anti-Detect ----------
local speedValue = 16
local speedEnabled = false
local speedBypass = true
local origIndexHook = nil

local function setRealWalkSpeed(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local ok = pcall(rawset, hum, "WalkSpeed", v)
    if ok then return end
    pcall(function() hum.WalkSpeed = v end)
end

local function installSpeedHook()
    if origIndexHook then return end
    if type(hookmetamethod) ~= "function" then
        Notify("Speed Bypass", "Executor tidak support hookmetamethod!", 3)
        return
    end

    origIndexHook = hookmetamethod(game, "__index", function(self, key)
        if key == "WalkSpeed" and typeof(self) == "Instance"
            and self:IsA("Humanoid")
            and LocalPlayer.Character
            and self.Parent == LocalPlayer.Character
            and speedEnabled and speedBypass then

            local callerInfo = (type(debug) == "table" and debug.info) and debug.info(2, "s") or nil
            local callerSource = callerInfo and callerInfo.source or ""

            local isOwnScript = callerSource:find("Cookies", 1, true)
                or callerSource:find("Morgue", 1, true)
                or callerSource:find("=%[C%]", 1)

            if isOwnScript then
                return speedValue
            else
                return 16
            end
        end
        return origIndexHook(self, key)
    end)
end

local function removeSpeedHook()
    if origIndexHook then
        pcall(function()
            hookmetamethod(game, "__index", origIndexHook)
        end)
        origIndexHook = nil
    end
end

local function ApplySpeed()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if speedEnabled then
        installSpeedHook()
        setRealWalkSpeed(speedValue)
    else
        setRealWalkSpeed(16)
        removeSpeedHook()
    end
end

UtilityTab:Section({ Title = "Speed Hack", Icon = "rabbit" })
UtilityTab:Toggle({
    Title = "Speed Hack",
    Desc = "WalkSpeed > 16, game lihat tetap 16 (anti-detect)",
    Value = false,
    Callback = function(v)
        speedEnabled = v
        ApplySpeed()
        Notify("Speed", v and "Speed Hack: ON (anti-detect)" or "Speed Hack: OFF", 2)
    end,
})
UtilityTab:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = { Min = 16, Max = 200, Default = 16 },
    Callback = function(v)
        speedValue = v
        if speedEnabled then setRealWalkSpeed(speedValue) end
    end,
})

LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid")
    task.wait(0.5)
    if speedEnabled then ApplySpeed() end
end)

-- ---------- No Clip ----------
local noclipEnabled = false

local function noclipReset()
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
end

local noclipConn = RunService.Stepped:Connect(function()
    if not noclipEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.CanCollide then
            part.CanCollide = false
        end
    end
end)

UtilityTab:Section({ Title = "No Clip", Icon = "ghost" })
UtilityTab:Toggle({
    Title = "No Clip",
    Desc = "Tembus semua part / collider",
    Value = false,
    Callback = function(v)
        noclipEnabled = v
        if not v then
            noclipReset()
        end
        Notify("No Clip", v and "ON" or "OFF", 2)
    end,
})

-- ==========================================
-- TAB: ESP
-- ==========================================
local EspTab = Window:Tab({ Title = "ESP", Icon = "eye" })

-- ---------- ESP Player ----------
local playerEspEnabled = false
local playerEspData = {}
local playerEspConnections = {}
local playerEspUpdateConn = nil

local function clearPlayerESP()
    for player, data in pairs(playerEspData) do
        pcall(function() if data.highlight then data.highlight:Destroy() end end)
        pcall(function() if data.billboard then data.billboard:Destroy() end end)
    end
    playerEspData = {}

    for _, conn in ipairs(playerEspConnections) do
        pcall(function() conn:Disconnect() end)
    end
    playerEspConnections = {}

    if playerEspUpdateConn then
        pcall(function() playerEspUpdateConn:Disconnect() end)
        playerEspUpdateConn = nil
    end
end

local function applyPlayerESP(player)
    if not playerEspEnabled then return end
    if player == LocalPlayer then return end
    if playerEspData[player] then return end
    local char = player.Character
    if not char then return end

    local head = char:FindFirstChild("Head")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not head or not hrp then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "CookiesESP_Player"
    highlight.FillColor = Color3.fromRGB(0, 255, 255)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.35
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = char
    highlight.Parent = char

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CookiesESP_PlayerLabel"
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = head
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(0, 255, 255)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    label.Text = player.Name
    label.Parent = billboard

    playerEspData[player] = {
        highlight = highlight,
        billboard = billboard,
        label = label,
        root = hrp,
        char = char,
    }
end

local function refreshPlayerESP()
    if not playerEspEnabled then
        clearPlayerESP()
        return
    end
    for player, data in pairs(playerEspData) do
        if not player or not player.Parent
            or not data.char or not data.char.Parent
            or not data.root or not data.root.Parent then
            pcall(function() data.highlight:Destroy() end)
            pcall(function() data.billboard:Destroy() end)
            playerEspData[player] = nil
        end
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and not playerEspData[player] then
            applyPlayerESP(player)
        end
    end
end

local function StartPlayerESP()
    playerEspEnabled = true

    for _, player in ipairs(Players:GetPlayers()) do
        applyPlayerESP(player)
    end

    local conn1 = Players.PlayerAdded:Connect(function(player)
        if not playerEspEnabled then return end
        player.CharacterAdded:Connect(function()
            if not playerEspEnabled then return end
            task.wait(1)
            if playerEspEnabled then
                applyPlayerESP(player)
            end
        end)
        task.wait(0.5)
        if playerEspEnabled then
            applyPlayerESP(player)
        end
    end)
    table.insert(playerEspConnections, conn1)

    local conn2 = Players.PlayerRemoving:Connect(function(player)
        local data = playerEspData[player]
        if data then
            pcall(function() data.highlight:Destroy() end)
            pcall(function() data.billboard:Destroy() end)
            playerEspData[player] = nil
        end
    end)
    table.insert(playerEspConnections, conn2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local c = player.CharacterAdded:Connect(function()
                if not playerEspEnabled then return end
                task.wait(1)
                if playerEspEnabled then
                    applyPlayerESP(player)
                end
            end)
            table.insert(playerEspConnections, c)
        end
    end

    playerEspUpdateConn = RunService.RenderStepped:Connect(function()
        if not playerEspEnabled then return end
        local hrp = getHRP()
        if not hrp then return end
        for player, data in pairs(playerEspData) do
            if data.root and data.label and data.root.Parent then
                local dist = math.floor((hrp.Position - data.root.Position).Magnitude)
                data.label.Text = player.Name .. " [" .. dist .. "m]"
            end
        end
    end)

    task.spawn(function()
        while playerEspEnabled do
            task.wait(1)
            if not playerEspEnabled then break end
            pcall(refreshPlayerESP)
        end
    end)

    Notify("ESP Player", "ON", 2)
end

local function StopPlayerESP()
    playerEspEnabled = false
    clearPlayerESP()
    Notify("ESP Player", "OFF", 2)
end

EspTab:Section({ Title = "ESP Player", Icon = "user" })
EspTab:Toggle({
    Title = "ESP Player",
    Desc = "Highlight semua player + nama + jarak",
    Value = false,
    Callback = function(v)
        if v then StartPlayerESP() else StopPlayerESP() end
    end,
})

-- ---------- ESP Candy Cane ----------
local candyEspEnabled = false
local candyEspHighlights = {}
local candyEspConn = nil

local function clearCandyESP()
    for part, data in pairs(candyEspHighlights) do
        pcall(function() if data.highlight then data.highlight:Destroy() end end)
        pcall(function() if data.billboard then data.billboard:Destroy() end end)
    end
    candyEspHighlights = {}
    if candyEspConn then
        candyEspConn:Disconnect()
        candyEspConn = nil
    end
end

local function applyCandyESP(part)
    if not candyEspEnabled then return end
    if not part or not part:IsA("BasePart") then return end
    if candyEspHighlights[part] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "CookiesESP_Candy"
    highlight.FillColor = Color3.fromRGB(255, 100, 100)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.25
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = part
    highlight.Parent = part

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CookiesESP_CandyLabel"
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = part
    billboard.Parent = part

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "🍬 Candy Cane"
    label.TextColor3 = Color3.fromRGB(255, 100, 100)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = billboard

    candyEspHighlights[part] = {
        highlight = highlight,
        billboard = billboard,
        label = label,
        part = part,
    }
end

local function scanCandyESP()
    if not candyEspEnabled then return end

    for part, data in pairs(candyEspHighlights) do
        if not part or not part.Parent then
            pcall(function() data.highlight:Destroy() end)
            pcall(function() data.billboard:Destroy() end)
            candyEspHighlights[part] = nil
        end
    end

    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "CandyCane" and d:IsA("BasePart") then
            applyCandyESP(d)
        end
    end

    if type(getnilinstances) == "function" then
        pcall(function()
            for _, v in next, getnilinstances() do
                if v.ClassName == "MeshPart" and v.Name == "CandyCane" then
                    applyCandyESP(v)
                end
            end
        end)
    end
end

local function StartCandyESP()
    candyEspEnabled = true
    scanCandyESP()

    candyEspConn = workspace.DescendantAdded:Connect(function(desc)
        if not candyEspEnabled then return end
        if desc.Name == "CandyCane" and desc:IsA("BasePart") then
            task.wait(0.1)
            applyCandyESP(desc)
        end
    end)

    task.spawn(function()
        while candyEspEnabled do
            task.wait(1)
            if not candyEspEnabled then break end
            pcall(scanCandyESP)
        end
    end)

    Notify("ESP Candy Cane", "ON", 2)
end

local function StopCandyESP()
    candyEspEnabled = false
    clearCandyESP()
    Notify("ESP Candy Cane", "OFF", 2)
end

EspTab:Section({ Title = "ESP Candy Cane", Icon = "candy" })
EspTab:Toggle({
    Title = "ESP Candy Cane",
    Desc = "Highlight semua CandyCane (workspace + nil instances)",
    Value = false,
    Callback = function(v)
        if v then StartCandyESP() else StopCandyESP() end
    end,
})

-- ---------- ESP Gingerbread ----------
local gingerEspEnabled = false
local gingerEspHighlights = {}
local gingerEspConn = nil

local function clearGingerESP()
    for model, data in pairs(gingerEspHighlights) do
        pcall(function() if data.highlight then data.highlight:Destroy() end end)
        pcall(function() if data.billboard then data.billboard:Destroy() end end)
    end
    gingerEspHighlights = {}
    if gingerEspConn then
        gingerEspConn:Disconnect()
        gingerEspConn = nil
    end
end

local function getGingerbreadFolder()
    return workspace:FindFirstChild("Christmas")
        and workspace.Christmas:FindFirstChild("SantaQuest")
        and workspace.Christmas.SantaQuest:FindFirstChild("Gingerbread")
end

local function applyGingerESP(target)
    if not gingerEspEnabled then return end
    if not target then return end
    if gingerEspHighlights[target] then return end

    local base = target:IsA("BasePart") and target
        or target:IsA("Model") and (target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart"))
        or nil
    if not base then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "CookiesESP_Ginger"
    highlight.FillColor = Color3.fromRGB(255, 180, 100)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.25
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = target
    highlight.Parent = target

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "CookiesESP_GingerLabel"
    billboard.Size = UDim2.new(0, 200, 0, 40)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Adornee = base
    billboard.Parent = base

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "🍪 " .. target.Name
    label.TextColor3 = Color3.fromRGB(255, 180, 100)
    label.TextStrokeTransparency = 0
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 13
    label.Parent = billboard

    gingerEspHighlights[target] = {
        highlight = highlight,
        billboard = billboard,
        label = label,
        part = base,
    }
end

local function scanGingerESP()
    if not gingerEspEnabled then return end

    for model, data in pairs(gingerEspHighlights) do
        if not model or not model.Parent then
            pcall(function() data.highlight:Destroy() end)
            pcall(function() data.billboard:Destroy() end)
            gingerEspHighlights[model] = nil
        end
    end

    local folder = getGingerbreadFolder()
    if not folder then return end

    for _, d in ipairs(folder:GetDescendants()) do
        if d.Name == "Gingerbread" or string.find(string.lower(d.Name), "ginger") then
            if d:IsA("Model") or d:IsA("BasePart") then
                applyGingerESP(d)
            end
        end
    end
end

local function StartGingerESP()
    gingerEspEnabled = true
    scanGingerESP()

    gingerEspConn = workspace.DescendantAdded:Connect(function(desc)
        if not gingerEspEnabled then return end
        if string.find(string.lower(desc.Name), "ginger") then
            task.wait(0.1)
            local parent = desc.Parent
            while parent and parent ~= workspace do
                if parent.Name == "Gingerbread" then
                    applyGingerESP(desc)
                    break
                end
                parent = parent.Parent
            end
        end
    end)

    task.spawn(function()
        while gingerEspEnabled do
            task.wait(1)
            if not gingerEspEnabled then break end
            pcall(scanGingerESP)
        end
    end)

    Notify("ESP Gingerbread", "ON", 2)
end

local function StopGingerESP()
    gingerEspEnabled = false
    clearGingerESP()
    Notify("ESP Gingerbread", "OFF", 2)
end

EspTab:Section({ Title = "ESP Gingerbread", Icon = "cookie" })
EspTab:Toggle({
    Title = "ESP Gingerbread",
    Desc = "Highlight semua Gingerbread di Christmas.SantaQuest",
    Value = false,
    Callback = function(v)
        if v then StartGingerESP() else StopGingerESP() end
    end,
})

-- ==========================================
-- TAB: TELEPORT
-- ==========================================
local TeleportTab = Window:Tab({ Title = "Teleport", Icon = "map-pin" })

local function getSpawnPart()
    local sl = workspace:FindFirstChildOfClass("SpawnLocation")
    if sl then return sl end

    local sp = workspace:FindFirstChild("Spawn")
    if sp then
        if sp:IsA("BasePart") then return sp end
        if sp:IsA("Model") then
            return sp.PrimaryPart or sp:FindFirstChildWhichIsA("BasePart", true)
        end
    end

    local spawns = workspace:FindFirstChild("Spawns")
    if spawns then
        return spawns:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end

local function teleportToPartSafe(part, label)
    if not part then
        Notify(label or "Teleport", "Target tidak ditemukan!", 3)
        return false
    end
    local base = part
    if part:IsA("Model") then
        base = part.PrimaryPart or part:FindFirstChildWhichIsA("BasePart")
    end
    if not base or not base:IsA("BasePart") then
        Notify(label or "Teleport", "Target bukan BasePart!", 3)
        return false
    end
    if teleportActive then
        Notify(label or "Teleport", "Teleport sedang berjalan!", 2)
        return false
    end

    Notify(label or "Teleport", "Instant teleport...", 2)
    local ok = safeTeleport(base.Position + Vector3.new(0, 5, 0))

    if ok then
        Notify(label or "Teleport", "Sampai!", 2)
    else
        Notify(label or "Teleport", "Gagal", 2)
    end
    return ok
end

TeleportTab:Section({ Title = "Teleport to Spawn", Icon = "map-pin" })
TeleportTab:Button({
    Title = "Instant Teleport ke Spawn",
    Desc = "Teleport instan ke SpawnLocation (anti-detect)",
    Icon = "move",
    Callback = function()
        local spawnPart = getSpawnPart()
        if not spawnPart then
            Notify("Spawn", "Spawn tidak ditemukan!", 3)
            return
        end
        teleportToPartSafe(spawnPart, "Spawn")
    end,
})

-- ---------- Instant Teleport to Player ----------
local selectedTweenPlayer = getPlayerNames()[1] or ""
local tweenPlayerDropdown = nil

TeleportTab:Section({ Title = "Teleport to Player", Icon = "users" })

do
    local names = getPlayerNames()
    if #names == 0 then names = { "(No player)" } end
    tweenPlayerDropdown = TeleportTab:Dropdown({
        Title = "Pilih Player",
        Values = names,
        Value = selectedTweenPlayer ~= "" and selectedTweenPlayer or names[1],
        Flag = "tweenPlayer",
        Callback = function(v)
            if type(v) == "table" then v = v[1] end
            selectedTweenPlayer = v
        end,
    })
end

local function refreshTweenPlayerDropdown()
    if not tweenPlayerDropdown then return end
    local names = getPlayerNames()
    if #names == 0 then names = { "(No player)" } end
    pcall(function()
        tweenPlayerDropdown:Refresh(names, true)
    end)
    if not table.find(names, selectedTweenPlayer) then
        selectedTweenPlayer = names[1]
    end
end

TeleportTab:Button({
    Title = "Instant Teleport ke Player",
    Desc = "Teleport instan ke posisi player terpilih (anti-detect)",
    Icon = "move",
    Callback = function()
        local targetPlayer = getPlayerByName(selectedTweenPlayer)
        if not targetPlayer then
            Notify("Teleport Player", "Player tidak ditemukan!", 3)
            return
        end
        local targetHRP = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not targetHRP then
            Notify("Teleport Player", "Target belum spawn!", 2)
            return
        end
        teleportToPartSafe(targetHRP, "Player " .. targetPlayer.Name)
    end,
})

TeleportTab:Button({
    Title = "Refresh Player List",
    Desc = "Update daftar player di dropdown",
    Icon = "refresh-cw",
    Callback = function()
        refreshTweenPlayerDropdown()
        Notify("Teleport Player", "Player list di-refresh!", 2)
    end,
})

Players.PlayerAdded:Connect(function()
    task.wait(1)
    refreshTweenPlayerDropdown()
end)
Players.PlayerRemoving:Connect(function()
    task.wait(0.5)
    refreshTweenPlayerDropdown()
end)

-- ---------- Instant Teleport ke Lokasi ----------
local MAP_LOCATIONS = {
    { name = "Ruang Otopsi",      pos = Vector3.new(82.1, 4.78, -56.5) },
    { name = "Ruang Sterilisasi", pos = Vector3.new(88.84, 4.78, -28.1) },
    { name = "Ruang Kremasi",     pos = Vector3.new(33.8, 4.78, -57.62) },
    { name = "Ruang Jenazah",     pos = Vector3.new(20.51, 4.78, -33.77) },
    { name = "Ruang Penyimpanan", pos = Vector3.new(86.34, 22.37, -23.9) },
    { name = "Ruang Pengawetan",  pos = Vector3.new(42.35, 20.91, -27.01) },
    { name = "Ruang Elektrikal",  pos = Vector3.new(25.77, 17.65, -55.56) },
    { name = "Ruang Duka",        pos = Vector3.new(56.35, 17.75, -44.3) },
}

TeleportTab:Section({ Title = "Instant Teleport Lokasi", Icon = "map" })

for _, loc in ipairs(MAP_LOCATIONS) do
    TeleportTab:Button({
        Title = loc.name,
        Desc = "Instant teleport ke " .. loc.name,
        Icon = "map-pin",
        Callback = function()
            if teleportActive then
                Notify("Lokasi", "Teleport sedang berjalan!", 2)
                return
            end
            local targetPos = loc.pos + Vector3.new(0, 3, 0)
            Notify("Lokasi", "Instant teleport ke " .. loc.name .. "...", 2)
            local ok = safeTeleport(targetPos)
            if ok then
                Notify("Lokasi", "Sampai di " .. loc.name .. "!", 2)
            end
        end,
    })
end

-- ---------- Teleport ke Santa & Penerima ----------
local function getChristmasFolder()
    return workspace:FindFirstChild("Christmas")
        and workspace.Christmas:FindFirstChild("SantaQuest")
end

local function getSantaModel()
    local sq = getChristmasFolder()
    return sq and sq:FindFirstChild("Santa") or nil
end

local function getPenerimaModel()
    local sq = getChristmasFolder()
    if not sq then return nil end
    for _, child in ipairs(sq:GetChildren()) do
        if child.Name:match("^Penerima_%d+$") then
            return child
        end
    end
    return nil
end

TeleportTab:Section({ Title = "Teleport Event (Santa Quest)", Icon = "gift" })

TeleportTab:Button({
    Title = "Instant Teleport ke Santa",
    Desc = "Teleport instan ke workspace.Christmas.SantaQuest.Santa",
    Icon = "gift",
    Callback = function()
        local santa = getSantaModel()
        if not santa then
            Notify("Santa", "Santa tidak ditemukan!", 3)
            return
        end
        teleportToPartSafe(santa, "Santa")
    end,
})

TeleportTab:Button({
    Title = "Instant Teleport ke Penerima",
    Desc = "Teleport instan ke Penerima_* (nomor auto-detect)",
    Icon = "package",
    Callback = function()
        local penerima = getPenerimaModel()
        if not penerima then
            Notify("Penerima", "Penerima tidak ditemukan!", 3)
            return
        end
        teleportToPartSafe(penerima, "Penerima")
    end,
})

TeleportTab:Button({
    Title = "Refresh Penerima (auto-detect ulang)",
    Desc = "Scan ulang Penerima_* kalau nomor berubah",
    Icon = "refresh-cw",
    Callback = function()
        local p = getPenerimaModel()
        if p then
            Notify("Penerima", "Ketemu: " .. p.Name, 2)
        else
            Notify("Penerima", "Tidak ketemu Penerima_*", 2)
        end
    end,
})

-- ---------- Instant Teleport ke Gingerbread & Candy Cane ----------
local function getNearestGingerbread()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge
    local folder = getGingerbreadFolder()
    if not folder then return nil end
    for _, d in ipairs(folder:GetDescendants()) do
        if string.find(string.lower(d.Name), "ginger") then
            local base = d:IsA("BasePart") and d
                or d:IsA("Model") and (d.PrimaryPart or d:FindFirstChildWhichIsA("BasePart"))
                or nil
            if base then
                local dist = (hrp.Position - base.Position).Magnitude
                if dist < bestDist then
                    best = base
                    bestDist = dist
                end
            end
        end
    end
    return best
end

local function getNearestCandyCane()
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, math.huge

    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "CandyCane" and d:IsA("BasePart") then
            local dist = (hrp.Position - d.Position).Magnitude
            if dist < bestDist then
                best = d
                bestDist = dist
            end
        end
    end

    if type(getnilinstances) == "function" then
        pcall(function()
            for _, v in next, getnilinstances() do
                if v.ClassName == "MeshPart" and v.Name == "CandyCane" then
                    local dist = (hrp.Position - v.Position).Magnitude
                    if dist < bestDist then
                        best = v
                        bestDist = dist
                    end
                end
            end
        end)
    end

    return best
end

TeleportTab:Section({ Title = "Instant Teleport Event", Icon = "sparkles" })

TeleportTab:Button({
    Title = "Instant Teleport ke Gingerbread",
    Desc = "Instant teleport ke Gingerbread terdekat",
    Icon = "cookie",
    Callback = function()
        local part = getNearestGingerbread()
        if part then
            teleportToPartSafe(part, "Gingerbread")
        else
            Notify("Gingerbread", "Gingerbread tidak ditemukan!", 3)
        end
    end,
})

TeleportTab:Button({
    Title = "Instant Teleport ke Candy Cane",
    Desc = "Instant teleport ke Candy Cane terdekat",
    Icon = "candy",
    Callback = function()
        local part = getNearestCandyCane()
        if part then
            teleportToPartSafe(part, "Candy Cane")
        else
            Notify("Candy Cane", "CandyCane tidak ditemukan!", 3)
        end
    end,
})

-- ==========================================
-- UNLOAD HANDLER
-- ==========================================
local function UnloadScript()
    if _G.MORGUE_SHIFT_Unloaded then return end
    _G.MORGUE_SHIFT_Unloaded = true

    Session.alive = false
    teleportActive = false

    antiJumpscareEnabled = false
    if removeAntiJumpscare then removeAntiJumpscare() end

    antiGhostEnabled = false
    if antiGhostConn then antiGhostConn:Disconnect() antiGhostConn = nil end
    resetCharTouchCollide()
    ghostCache = {}
    ghostCacheAt = 0

    if playerEspEnabled and StopPlayerESP then StopPlayerESP() end
    if candyEspEnabled and StopCandyESP then StopCandyESP() end
    if gingerEspEnabled and StopGingerESP then StopGingerESP() end

    speedEnabled = false
    ApplySpeed()
    removeSpeedHook()

    noclipEnabled = false
    noclipReset()

    BlockedRemotes = {}
    uninstallRemoteBlocker()

    pcall(function() Window:Destroy() end)

    _G.MORGUE_SHIFT_Unload = nil
    _G.MORGUE_SHIFT_Unloaded = nil
end

_G.MORGUE_SHIFT_Unload = UnloadScript

-- ==========================================
-- START
-- ==========================================
InfoTab:Select()
Notify("Cookies", "Morgue Shift v" .. VERSION .., 5)