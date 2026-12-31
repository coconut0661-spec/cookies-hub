local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/coconut0661-spec/cookies-hub/main/library/Cookies-libraryV2.lua"))()
local VERSION = "1.0.1"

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

local DISCORD_LINK = "https://discord.gg/jX9eVnreV"
local GAME_PLACE_ID = game.PlaceId
local GAME_NAME = "Unknown"
pcall(function()
    GAME_NAME = MarketplaceService:GetProductInfo(GAME_PLACE_ID).Name
end)

-- ==========================================
-- HELPER
-- ==========================================
local function Notify(title, content, duration)
    pcall(function()
        Library:MakeNotify({ Title = title or "Hub", Description = content or "", Delay = duration or 3 })
    end)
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

-- ==========================================
-- WINDOW
-- ==========================================
local Window = Library:Window({
    Title = "Cookies Hub | v" .. VERSION,
    ConfigId = "RhythmSystem",
    OnClose = function() if _G.RHYTHMSYSTEM_Unload then _G.RHYTHMSYSTEM_Unload() end end,
})

-- ==========================================
-- TAB: INFO
-- ==========================================
local InfoTab = Window:AddTab({ Name = "Info", Icon = "lucide:info" })

InfoTab:AddParagraph({ Title = "Cookies Hub", Content = "Script gratis yang tidak menggunakan key." })
InfoTab:AddButton({ Title = "Copy Link Discord", Callback = function() CopyText(DISCORD_LINK, "Discord") end })

InfoTab:AddParagraph({ Title = "Versi Script", Content = "Cookies Hub v" .. VERSION })
InfoTab:AddParagraph({ Title = "Nama Game", Content = GAME_NAME })
InfoTab:AddParagraph({ Title = "Place ID", Content = tostring(GAME_PLACE_ID) })
local playerCountParagraph = InfoTab:AddParagraph({
    Title = "Jumlah Pemain",
    Content = tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers),
})

task.spawn(function()
    while true do
        task.wait(5)
        pcall(function()
            playerCountParagraph:SetContent(
                tostring(#Players:GetPlayers()) .. " / " .. tostring(Players.MaxPlayers)
            )
        end)
    end
end)

InfoTab:AddButton({ Title = "Rejoin Server", Callback = Rejoin })
InfoTab:AddButton({ Title = "Server Hop", Callback = ServerHop })

-- ==========================================
-- LOGIKA RHYTHM SYSTEM
-- ==========================================
local RE = ReplicatedStorage:WaitForChild("RemoteEvents", 8)
local MODS = ReplicatedStorage:WaitForChild("Modules", 8)

if not (RE and MODS) then
    local WarnTab = Window:AddTab({ Name = "Rhythm System", Icon = "alert" })
    WarnTab:AddParagraph({
        Title = "Game Tidak Didukung",
        Content = "Fitur ini hanya berfungsi di game Rhythm System. Silakan join game tersebut terlebih dahulu.",
    })
    Library:Init()
    Notify("Cookies Hub", "v" .. VERSION .. " loaded (Rhythm System Offline)", 4)
    return
end

local SA = require(MODS:WaitForChild("SongConfigAdapter"))
local MM = require(MODS:WaitForChild("ModeManager"))
local VIM = VirtualInputManager

local S = {
    Autoplay = false,
    Mode = "Completely Perfect",
    Perfect = 100,
    GreatChance = 0,
    GoodChance = 0,
    MissChance = 0,
    WrongChance = 0,
    Offset = 0,
    SongLoop = false,
    Instrument = "Bass",
    SongPick = "Unplayed first",
    Song = "",
    FreePlay = false,
    FPRate = 25,
    SpeedOn = false,
    WalkSpeed = 40,
    Noclip = false,
    AntiAFK = true,
    No3D = false,
}

local stats = {
    hits = 0,
    perfect = 0,
    great = 0,
    good = 0,
    miss = 0,
    wrong = 0,
    skipped = 0,
    judged = 0,
    total = 0,
    songs = 0,
    inSong = false,
    combos = 0,
    comboNotes = 0,
}

local function myRoot() local c = LocalPlayer.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function myHum() local c = LocalPlayer.Character return c and c:FindFirstChildOfClass("Humanoid") end
local function side(f, ...)
    local args, res, done = table.pack(...), nil, false
    task.spawn(function() pcall(setthreadidentity, 2) res = table.pack(pcall(f, table.unpack(args, 1, args.n))) done = true end)
    local t = os.clock() while not done and os.clock() - t < 2 do task.wait() end
    if res and res[1] then return table.unpack(res, 2, res.n) end
end

local SONGS = side(SA.GetAllSongs) or {}
local CA = {}
pcall(function() CA = HttpService:JSONDecode(ReplicatedStorage:WaitForChild("ChartAvailability", 10).Value) end)
local function chartReady(id, instr)
    local c = CA[id]
    if c == true then return false end
    if type(c) == "table" then for _, m in ipairs(c.missing or {}) do if m == instr then return false end end end
    return true
end
local function canPlay(s, instr) local a = s.instrumentAvailability return (type(a) ~= "table" or a[instr] ~= false) and chartReady(s.songId, instr) end
local function realSong(s) local n = (s.songId or ""):lower() return (s.duration or 0) >= 30 and not n:find("test") and not n:find("tes ") end
local SONGNAMES = {}
for _, s in ipairs(SONGS) do if realSong(s) then SONGNAMES[#SONGNAMES + 1] = s.songId end end
table.sort(SONGNAMES)
if S.Song == "" then S.Song = SONGNAMES[1] or "" end
local INSTRUMENTS = {"Bass", "GuitarRhythm", "GuitarLead", "Drum", "Keyboard", "Piano"}

-- Engine Autoplay
local press, release
local function findEngine()
    if press or not getgc then return end
    for _, f in ipairs(getgc()) do
        if type(f) == "function" and islclosure(f) then
            local s = debug.info(f, "s")
            if s and s:find("RhythmEngineClient") then
                local n = debug.info(f, "n")
                if n == "pressLane" then press = f elseif n == "releaseLane" then release = f end
            end
        end
    end
end
findEngine()
local NOTES_UP, CLOCK_UP = 6, 9
local lastFind = 0
local function engine()
    if not press and os.clock() - lastFind > 3 then lastFind = os.clock() findEngine() end
    if not press then return end
    local notes, clock = debug.getupvalue(press, NOTES_UP), debug.getupvalue(press, CLOCK_UP)
    if type(notes) == "table" and #notes > 0 and type(notes[1]) == "table" and notes[1].Time and type(clock) == "function" then return notes, clock end
end
local function hit(lane, tap) task.spawn(function() pcall(setthreadidentity, 2) pcall(press, lane) if tap then pcall(release, lane) end end) end
local function letGo(lane) task.spawn(function() pcall(setthreadidentity, 2) pcall(release, lane) end) end

-- Stages
local inSong, lastEnd, busyStage = false, 0, {}
RE.SongSessionStatusUpdate.OnClientEvent:Connect(function(on)
    if inSong and not on then lastEnd = os.clock() end
    inSong = on == true
    stats.inSong = inSong
end)
local function stages()
    local t = {}
    for _, f in ipairs(workspace.Map:GetChildren()) do
        local n = f.Name:match("^STAGE (%d+)$")
        if n then t[#t + 1] = {f = f, n = tonumber(n), id = "STAGE" .. n} end
    end
    table.sort(t, function(a, b) return a.n > b.n end)
    return t
end
local function promptFor(stage, instr)
    local i = stage.f:FindFirstChild("Instruments") and stage.f.Instruments:FindFirstChild(instr)
    return i and i:FindFirstChildWhichIsA("ProximityPrompt", true)
end
local function equipped() return LocalPlayer:GetAttribute("EquippedInstrumentType"), LocalPlayer:GetAttribute("VoteKickStageId") end
local function equipOn(stage, instr)
    local pp = promptFor(stage, instr)
    if not (pp and pp.Enabled and myRoot()) then return false end
    if equipped() then RE.PutBackInstrument:FireServer() task.wait(1) end
    LocalPlayer.Character:PivotTo(pp.Parent:GetPivot() * CFrame.new(0, 0, -4))
    task.wait(0.6)
    if fireproximityprompt then fireproximityprompt(pp) else pp:InputHoldBegin() task.wait(pp.HoldDuration + 0.1) pp:InputHoldEnd() end
    local t = os.clock() while os.clock() - t < 3 and equipped() ~= instr do task.wait(0.1) end
    return equipped() == instr
end
local function equipAnywhere(instr)
    for _, st in ipairs(stages()) do
        if (busyStage[st.id] or 0) < os.clock() and equipOn(st, instr) then return st end
    end
end

-- ==========================================
-- TAB 1: PLAY
-- ==========================================
local PlayTab = Window:AddTab({ Name = "Play", Icon = "gamepad" })

local AutoPlaySection = PlayTab:AddSection("Auto Play", false, "lucide:music")

local playStatus = AutoPlaySection:AddParagraph({
    Title = "Status",
    Content = "Auto Play: OFF | Song Loop: OFF\nBelum ada aktivitas",
})

AutoPlaySection:AddToggle({
    Title = "Auto Play",
    Default = S.Autoplay,
    Callback = function(v)
        S.Autoplay = v
        if v and not press then Notify("Rhythm", "Engine tidak terdeteksi, gunakan executor lain", 4) end
    end,
})

AutoPlaySection:AddDropdown({
    Title = "Mode",
    Options = { "Completely Perfect", "Combination Hits" },
    Default = S.Mode,
    Callback = function(v)
        S.Mode = v
        if v == "Combination Hits" then
            Notify("Rhythm", "Combination mode — pattern Perfect/Great/Good", 3)
        else
            comboQueue = {}
            comboActive = false
            Notify("Rhythm", "Completely Perfect mode", 3)
        end
    end,
})

AutoPlaySection:AddSlider({
    Title = "Perfect Hits (%)",
    Min = 50, Max = 100, Step = 1, Default = S.Perfect,
    Callback = function(v) S.Perfect = v end,
})

AutoPlaySection:AddSlider({
    Title = "Great Chance (%)",
    Min = 0, Max = 100, Step = 1, Default = S.GreatChance,
    Callback = function(v) S.GreatChance = v end,
})

AutoPlaySection:AddSlider({
    Title = "Good Chance (%)",
    Min = 0, Max = 100, Step = 1, Default = S.GoodChance,
    Callback = function(v) S.GoodChance = v end,
})

AutoPlaySection:AddSlider({
    Title = "Miss Chance (%)",
    Min = 0, Max = 100, Step = 1, Default = S.MissChance,
    Callback = function(v) S.MissChance = v end,
})

AutoPlaySection:AddSlider({
    Title = "Wrong Chance (%)",
    Min = 0, Max = 100, Step = 1, Default = S.WrongChance,
    Callback = function(v) S.WrongChance = v end,
})

AutoPlaySection:AddSlider({
    Title = "Timing Offset (ms)",
    Min = -60, Max = 60, Step = 2, Default = S.Offset,
    Callback = function(v) S.Offset = v end,
})

local function pickSong(instr)
    local list = {}
    for _, s in ipairs(SONGS) do if realSong(s) and canPlay(s, instr) then list[#list + 1] = s end end
    table.sort(list, function(a, b) return (a.duration or 0) < (b.duration or 0) end)
    if #list == 0 then return end
    if S.SongPick == "Chosen song" then
        for _, s in ipairs(list) do if s.songId == S.Song then return s end end
    end
    if S.SongPick == "Random" then return list[math.random(#list)] end
    if S.SongPick == "Unplayed first" then
        local ok, best = pcall(HttpService.JSONDecode, HttpService, LocalPlayer:GetAttribute("SongBestStars") or "[]")
        if ok and type(best) == "table" then
            for _, s in ipairs(list) do if not best[s.songId] then return s end end
        end
    end
    return list[math.random(math.min(5, #list))]
end

local songsDone = 0

-- Stuck checker
task.spawn(function()
    local stuckSince
    while task.wait(1) do
        if not (S.SongLoop and inSong) then
            stuckSince = nil
        else
            if engine() then
                stuckSince = nil
            else
                stuckSince = stuckSince or os.clock()
                if os.clock() - stuckSince > 12 then
                    stuckSince = nil
                    local r = RE:FindFirstChild("StopMySong")
                    if r then r:FireServer() end
                end
            end
        end
    end
end)

-- Main loop
task.spawn(function()
    while task.wait(2) do
        if not S.SongLoop or inSong or engine() or os.clock() - lastEnd < 6 then continue end
        side(MM.SetMode, MM.Rhythm)
        local instr, stageId = equipped()
        if not instr then
            local st = equipAnywhere(S.Instrument)
            if not st then Notify("Song loop", "No free stage has a " .. S.Instrument .. " right now. Retrying…", 4) task.wait(8) continue end
            instr, stageId = equipped()
        end
        local s = pickSong(instr)
        if not s then Notify("Song loop", "No song has a " .. tostring(instr) .. " chart yet.", 4) task.wait(8) continue end
        RE.SelectSong:FireServer(side(SA.GetRawKey, s.songId) or s.songId, false)
        local t = os.clock() while os.clock() - t < 25 and not inSong do task.wait(0.2) end
        if inSong then
            songsDone += 1
            stats.songs = songsDone
            Notify("Song loop", "Playing " .. s.songId .. " on " .. tostring(stageId) .. ".", 3)
        else
            busyStage[stageId or ""] = os.clock() + 90
            RE.PutBackInstrument:FireServer()
        end
    end
end)

local AutoSongLoopSection = PlayTab:AddSection("Auto Song Loop", false, "lucide:guitar")

AutoSongLoopSection:AddToggle({
    Title = "Auto Song Loop",
    Default = S.SongLoop,
    Callback = function(v) S.SongLoop = v end,
})

AutoSongLoopSection:AddDropdown({
    Title = "Instrument", Options = INSTRUMENTS, Default = S.Instrument,
    Callback = function(v) S.Instrument = v end,
})

AutoSongLoopSection:AddDropdown({
    Title = "Song Pick", Options = {"Unplayed first", "Shortest", "Random", "Chosen song"}, Default = S.SongPick,
    Callback = function(v) S.SongPick = v end,
})

AutoSongLoopSection:AddDropdown({
    Title = "Chosen Song", Options = SONGNAMES, Default = S.Song,
    Callback = function(v) S.Song = v end,
})

local FreePlaySection = PlayTab:AddSection("Free Play", false, "lucide:sparkle")

local FPKEYS = {Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Q, Enum.KeyCode.W, Enum.KeyCode.E, Enum.KeyCode.R}
local fpIdx, fpSent = 0, 0

task.spawn(function()
    while task.wait() do
        if S.FreePlay and not S.SongLoop and not inSong and not engine() and not UserInputService:GetFocusedTextBox() then
            if not equipped() then
                if not equipAnywhere(S.Instrument) then task.wait(5) end
            else
                if not MM.IsFreePlay() then side(MM.SetMode, MM.FreePlay) end
                fpIdx = fpIdx % #FPKEYS + 1
                local k = FPKEYS[fpIdx]
                VIM:SendKeyEvent(true, k, false, game)
                task.wait(0.5 / math.max(S.FPRate, 1))
                VIM:SendKeyEvent(false, k, false, game)
                fpSent += 1
                task.wait(0.5 / math.max(S.FPRate, 1))
            end
        else
            task.wait(0.3)
        end
    end
end)

FreePlaySection:AddToggle({
    Title = "Free play hits farm",
    Default = S.FreePlay,
    Callback = function(v) S.FreePlay = v end,
})

FreePlaySection:AddSlider({
    Title = "Hits per second",
    Min = 5, Max = 40, Step = 1, Default = S.FPRate,
    Callback = function(v) S.FPRate = v end,
})

-- ==========================================
-- TAB 3: TELEPORT
-- ==========================================
local TpTab = Window:AddTab({ Name = "Teleport", Icon = "gps" })
for _, st in ipairs(stages()) do
    TpTab:AddButton({
        Title = "Stage " .. st.n,
        Callback = function()
            local p = st.f:FindFirstChild("StageZone") or st.f:FindFirstChildWhichIsA("BasePart", true)
            if p and myRoot() then LocalPlayer.Character:PivotTo(p.CFrame + Vector3.new(0, 4, 0)) end
        end,
    })
end
for _, instr in ipairs(INSTRUMENTS) do
    TpTab:AddButton({
        Title = "Take " .. instr,
        Callback = function()
            task.spawn(function()
                if not equipAnywhere(instr) then Notify("Instruments", "Every " .. instr .. " is taken right now.", 4) end
            end)
        end,
    })
end
TpTab:AddButton({ Title = "Put instrument back", Callback = function() RE.PutBackInstrument:FireServer() end })
TpTab:AddButton({
    Title = "Studio hub",
    Callback = function()
        local m = workspace:FindFirstChild("STUDIO HUB (PRESS E)")
        if m and myRoot() then LocalPlayer.Character:PivotTo(m:GetPivot() * CFrame.new(0, 0, -5)) end
    end,
})

-- ==========================================
-- TAB 4: UTILITY
-- ==========================================
local UtilityTab = Window:AddTab({ Name = "Utility", Icon = "settings" })

local PlayerSection = UtilityTab:AddSection("Player", true, "lucide:user")
PlayerSection:AddToggle({ Title = "Walk speed", Default = S.SpeedOn, Callback = function(v) S.SpeedOn = v end })
PlayerSection:AddSlider({ Title = "Speed", Min = 16, Max = 200, Step = 2, Default = S.WalkSpeed, Callback = function(v) S.WalkSpeed = v end })
PlayerSection:AddToggle({ Title = "Noclip", Default = S.Noclip, Callback = function(v) S.Noclip = v end })

-- Fly
local flyActive, flySpeed = false, 50
local flyGyro, flyVelocity, renderConn, inputBeganConn, inputEndedConn, diedConn
local flyKeys = { W = false, A = false, S = false, D = false, Up = false, Down = false }

local function StopFly()
    flyActive = false
    if renderConn then renderConn:Disconnect() end
    if inputBeganConn then inputBeganConn:Disconnect() end
    if inputEndedConn then inputEndedConn:Disconnect() end
    if diedConn then diedConn:Disconnect() end
    if flyGyro then flyGyro:Destroy() end
    if flyVelocity then flyVelocity:Destroy() end
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildWhichIsA("Humanoid")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hum then hum.PlatformStand = false; hum.AutoRotate = true end
        if hrp then hrp.AssemblyLinearVelocity = Vector3.zero; hrp.AssemblyAngularVelocity = Vector3.zero end
    end
end

local function StartFly()
    if flyActive then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not char or not hum or not hrp then return end
    flyActive = true; hum.PlatformStand = true; hum.AutoRotate = false
    flyGyro = Instance.new("BodyGyro", hrp)
    flyGyro.P = 90000; flyGyro.D = 1000
    flyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9); flyGyro.CFrame = hrp.CFrame
    flyVelocity = Instance.new("BodyVelocity", hrp)
    flyVelocity.P = 1500; flyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9); flyVelocity.Velocity = Vector3.zero
    inputBeganConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyKeys.W = true
        elseif k == Enum.KeyCode.A then flyKeys.A = true
        elseif k == Enum.KeyCode.S then flyKeys.S = true
        elseif k == Enum.KeyCode.D then flyKeys.D = true
        elseif k == Enum.KeyCode.Space then flyKeys.Up = true
        elseif k == Enum.KeyCode.LeftControl then flyKeys.Down = true end
    end)
    inputEndedConn = UserInputService.InputEnded:Connect(function(input)
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyKeys.W = false
        elseif k == Enum.KeyCode.A then flyKeys.A = false
        elseif k == Enum.KeyCode.S then flyKeys.S = false
        elseif k == Enum.KeyCode.D then flyKeys.D = false
        elseif k == Enum.KeyCode.Space then flyKeys.Up = false
        elseif k == Enum.KeyCode.LeftControl then flyKeys.Down = false end
    end)
    diedConn = hum.Died:Connect(StopFly)
    renderConn = RunService.RenderStepped:Connect(function()
        if not flyActive then return end
        local cam = workspace.CurrentCamera
        local fwd, right = cam.CFrame.LookVector, cam.CFrame.RightVector
        local mv = Vector3.zero
        if flyKeys.W then mv += fwd end
        if flyKeys.S then mv -= fwd end
        if flyKeys.A then mv -= right end
        if flyKeys.D then mv += right end
        if hum.Jump or flyKeys.Up then mv += Vector3.new(0, 1, 0) end
        if flyKeys.Down then mv -= Vector3.new(0, 1, 0) end
        flyVelocity.Velocity = mv.Magnitude > 0.05 and mv.Unit * flySpeed or Vector3.zero
        flyGyro.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + fwd, cam.CFrame.UpVector)
    end)
    Notify("Fly", "Enabled", 2)
end

local FlySection = UtilityTab:AddSection("Fly", false, "lucide:plane")
FlySection:AddToggle({ Title = "Fly", Default = false, Callback = function(v) if v then StartFly() else StopFly() end end })
FlySection:AddSlider({
    Title = "Fly Speed",
    Min = 10, Max = 300, Step = 5, Default = 50,
    Callback = function(v) flySpeed = v end,
})

local AFKSection = UtilityTab:AddSection("Anti AFK & Anti Staff", true, "lucide:Shield")
AFKSection:AddToggle({
    Title = "Anti-AFK", Default = S.AntiAFK,
    Callback = function(v) S.AntiAFK = v end,
})

-- Anti Staff
local staffKeywords = { "admin", "mod", "owner", "creator", "dev", "staff", "manager", "helper" }
local antiStaffEnabled, antiStaffConn = false, nil
local function CheckStaff()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local n = (p.Name .. p.DisplayName):lower()
            for _, k in ipairs(staffKeywords) do if n:find(k) then return true, p.Name, k end end
        end
    end
    return false
end
AFKSection:AddToggle({
    Title = "Anti-Staff",
    Default = false,
    Callback = function(v)
        antiStaffEnabled = v
        if v then
            if not antiStaffConn then
                antiStaffConn = RunService.Heartbeat:Connect(function()
                    if antiStaffEnabled then
                        local found, name, keyword = CheckStaff()
                        if found then
                            antiStaffEnabled = false
                            Notify("STAFF", name .. " [" .. keyword .. "] - Hopping...", 5)
                            task.wait(1); TeleportService:Teleport(game.PlaceId, LocalPlayer)
                        end
                    end
                end)
            end
        else
            if antiStaffConn then antiStaffConn:Disconnect(); antiStaffConn = nil end
        end
    end,
})

RunService.Heartbeat:Connect(function()
    local h = myHum() if not h then return end
    if S.SpeedOn then h.WalkSpeed = S.WalkSpeed end
end)
RunService.Stepped:Connect(function()
    if not S.Noclip then return end
    local c = LocalPlayer.Character
    if c then for _, p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end end end
end)

local r3d
task.spawn(function()
    while task.wait(1) do
        if S.No3D ~= r3d then
            r3d = S.No3D
            pcall(RunService.Set3dRenderingEnabled, RunService, not r3d)
        end
    end
end)

-- Anti Lag
local antiLagConn = nil
local function ApplyAntiLag()
    local Terrain = workspace:FindFirstChildWhichIsA("Terrain")
    if Terrain then
        Terrain.WaterWaveSize = 0
        Terrain.WaterWaveSpeed = 0
        Terrain.WaterReflectance = 0
        Terrain.WaterTransparency = 1
    end
    Lighting.GlobalShadows = false
    Lighting.FogEnd = 9e9
    Lighting.FogStart = 9e9
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    for _, v in pairs(workspace:GetDescendants()) do
        pcall(function()
            if v:IsA("BasePart") then v.CastShadow = false v.Material = Enum.Material.Plastic v.Reflectance = 0
            elseif v:IsA("Decal") or v:IsA("Texture") then v.Transparency = 1
            elseif v:IsA("ParticleEmitter") or v:IsA("Trail") then v.Enabled = false
            elseif v:IsA("Sparkles") or v:IsA("Smoke") or v:IsA("Fire") then v.Enabled = false end
        end)
    end
    for _, v in ipairs(Lighting:GetDescendants()) do pcall(function() if v:IsA("PostEffect") then v.Enabled = false end end) end
    if antiLagConn then antiLagConn:Disconnect() end
    antiLagConn = workspace.DescendantAdded:Connect(function(child)
        task.spawn(function()
            pcall(function()
                if child:IsA("ForceField") or child:IsA("Sparkles") or child:IsA("Smoke") or child:IsA("Fire") or child:IsA("Beam") then
                    RunService.Heartbeat:Wait()
                    child:Destroy()
                elseif child:IsA("BasePart") then
                    child.CastShadow = false
                    child.Material = Enum.Material.Plastic
                end
            end)
        end)
    end)
end

local function ResetAntiLag()
    if antiLagConn then antiLagConn:Disconnect() antiLagConn = nil end
    pcall(function() Lighting.GlobalShadows = true end)
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level08 end)
end

local LagSection = UtilityTab:AddSection("Boost FPS & Rendering", true, "lucide:zap")
LagSection:AddToggle({
    Title = "Anti Lag",
    Default = false,
    Callback = function(v)
        if v then ApplyAntiLag() else ResetAntiLag() end
    end,
})

LagSection:AddToggle({
    Title = "Turn off 3D rendering", Default = S.No3D,
    Callback = function(v) S.No3D = v end,
})

-- ==========================================
-- CORE LOOPS
-- ==========================================
local holding, played = {}, 0

-- Combo state
local comboQueue = {}
local comboActive = false

-- Plan untuk tiap note
local function planFor(n)
    -- Combination Hits: pattern Perfect → Great → Good berurutan
    if S.Mode == "Combination Hits" then
        if comboActive and #comboQueue > 0 then
            local tier = table.remove(comboQueue, 1)
            if #comboQueue == 0 then comboActive = false end
            if tier == "perfect" then
                if S.Perfect >= 100 then return 0, "perfect" end
                local maxOffset = (100 - S.Perfect) * 0.00035
                return (math.random() * 2 - 1) * maxOffset, "perfect"
            elseif tier == "great" then
                local sign = math.random() < 0.5 and -1 or 1
                return sign * (0.04 + math.random() * 0.03), "great"
            elseif tier == "good" then
                local sign = math.random() < 0.5 and -1 or 1
                return sign * (0.07 + math.random() * 0.07), "good"
            end
        end
        if not comboActive then
            local len = math.random(3, 5)
            local tiers = { "perfect", "great", "good" }
            comboQueue = {}
            for i = 1, len do
                comboQueue[#comboQueue + 1] = tiers[((i - 1) % 3) + 1]
            end
            comboActive = true
            stats.combos += 1
            stats.comboNotes += len
            local first = table.remove(comboQueue, 1)
            if #comboQueue == 0 then comboActive = false end
            if first == "perfect" then
                if S.Perfect >= 100 then return 0, "perfect" end
                local maxOffset = (100 - S.Perfect) * 0.00035
                return (math.random() * 2 - 1) * maxOffset, "perfect"
            elseif first == "great" then
                local sign = math.random() < 0.5 and -1 or 1
                return sign * (0.04 + math.random() * 0.03), "great"
            else
                local sign = math.random() < 0.5 and -1 or 1
                return sign * (0.07 + math.random() * 0.07), "good"
            end
        end
    end

    -- Completely Perfect: roll normal
    if S.WrongChance > 0 and math.random() * 100 < S.WrongChance then
        return false, "wrong"
    end
    if S.MissChance > 0 and math.random() * 100 < S.MissChance then
        return 0.2 + math.random() * 0.1, "miss"
    end
    if S.GoodChance > 0 and math.random() * 100 < S.GoodChance then
        local sign = math.random() < 0.5 and -1 or 1
        local offset = sign * (0.07 + math.random() * 0.07)
        return offset, "good"
    end
    if S.GreatChance > 0 and math.random() * 100 < S.GreatChance then
        local sign = math.random() < 0.5 and -1 or 1
        local offset = sign * (0.04 + math.random() * 0.03)
        return offset, "great"
    end
    if S.Perfect >= 100 then return 0, "perfect" end
    local maxOffset = (100 - S.Perfect) * 0.00035
    return (math.random() * 2 - 1) * maxOffset, "perfect"
end

RunService.Heartbeat:Connect(function()
    if not (S.Autoplay or S.SongLoop) then return end
    local notes, clock = engine()
    if not notes then table.clear(holding) return end
    local now = clock() - (S.Offset / 1000)

    for lane, n in pairs(holding) do
        if now >= n.Time + (n.Duration or 0) then
            holding[lane] = nil
            letGo(lane)
        end
    end

    for _, n in ipairs(notes) do
        if n.Time > now + 0.3 then break end
        if not (n._judged or n._holding or n._hidden) and not holding[n.Lane] then
            if n._plan == nil then
                local offset, kind = planFor(n)
                n._plan = offset
                n._planKind = kind
            end
            local off = n._plan
            if off ~= false then
                local hitTime = n.Time + off
                if now >= hitTime - 0.025 and now <= hitTime + 0.09 then
                    local isHold = (n.Duration or 0) > 0.05
                    hit(n.Lane, not isHold)
                    if isHold then holding[n.Lane] = n end
                    played += 1
                    stats.hits += 1
                    if n._planKind == "perfect" then
                        stats.perfect += 1
                    elseif n._planKind == "great" then
                        stats.great += 1
                    elseif n._planKind == "good" then
                        stats.good += 1
                    elseif n._planKind == "miss" then
                        stats.miss += 1
                    end
                    n._judged = true
                elseif now > hitTime + 0.09 then
                    n._judged = true
                    stats.skipped += 1
                end
            else
                n._judged = true
                stats.wrong += 1
            end
        end
    end
end)

-- Update stats
task.spawn(function()
    while task.wait(0.5) do
        pcall(function()
            local lines = {}
            table.insert(lines, string.format("Auto Play: %s | Song Loop: %s", S.Autoplay and "ON" or "OFF", S.SongLoop and "ON" or "OFF"))
            table.insert(lines, string.format("Mode: %s", S.Mode))
            table.insert(lines, string.format("Status: %s", inSong and "Playing" or (engine() and "Standby" or "Waiting for engine")))
            table.insert(lines, string.format("Songs: %d | Judged: %d | Total: %d", stats.songs, stats.judged, stats.total))
            table.insert(lines, string.format("Hits: %d | Perfect: %d | Great: %d | Good: %d | Miss: %d | Wrong: %d | Skipped: %d",
                stats.hits, stats.perfect, stats.great, stats.good, stats.miss, stats.wrong, stats.skipped))
            table.insert(lines, string.format("Combination: %s | Combos: %d | Combo Notes: %d",
                S.Mode == "Combination Hits" and "ON" or "OFF", stats.combos, stats.comboNotes))
            table.insert(lines, string.format("Chances: Perfect %d%% | Great %d%% | Good %d%% | Miss %d%% | Wrong %d%%",
                S.Perfect, S.GreatChance, S.GoodChance, S.MissChance, S.WrongChance))
            playStatus:SetContent(table.concat(lines, "\n"))
        end)
    end
end)

LocalPlayer.Idled:Connect(function()
    if not S.AntiAFK then return end
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- Unload
_G.RHYTHMSYSTEM_Unload = function()
    S.Autoplay, S.SongLoop, S.FreePlay = false, false, false
    S.SpeedOn, S.Noclip = false, false
    if S.No3D then pcall(RunService.Set3dRenderingEnabled, RunService, true) end
    S.No3D = false
    pcall(ResetAntiLag)
    pcall(function() Library:Cleanup() end)
    _G.RHYTHMSYSTEM_Unload = nil
end

Library:Init()
Notify("Cookies Hub", "v" .. VERSION .. " + Rhythm System Loaded", 4)