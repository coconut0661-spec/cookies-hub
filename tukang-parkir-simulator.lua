-- ==========================================
-- COOKIES HUB - TUKANG PARKIR SIMULATOR
-- UI: Cookies UI Library V2
-- ==========================================

if _G.TUKANGPARKIR_Unload then
    pcall(_G.TUKANGPARKIR_Unload)
end

-- Services
local Players          = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local TeleportService  = game:GetService("TeleportService")
local HttpService      = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting         = game:GetService("Lighting")
local VirtualUser      = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

-- Load UI
local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/coconut0661-spec/cookies-hub/main/library/Cookies-libraryV2.lua"))()

local VERSION = "1.0.0"
local DISCORD_LINK = "https://discord.gg/jX9eVnreV"
local GAME_PLACE_ID = game.PlaceId
local GAME_NAME = "Unknown"
pcall(function()
    GAME_NAME = MarketplaceService:GetProductInfo(GAME_PLACE_ID).Name
end)

-- Game Objects
local LiveParkir = Workspace:WaitForChild("LiveParkir")
local Parkir = ReplicatedStorage:WaitForChild("Parkir")
local MalakRemote = Parkir:WaitForChild("MalakRemote")
local GarageRemote = Parkir:WaitForChild("GarageRemote")
local PangkatRemote = Parkir:WaitForChild("PangkatRemote")
local Config = require(Parkir:WaitForChild("Config"))
local Pangkat = require(Parkir:WaitForChild("Pangkat"))
local PesananMini = require(Parkir:WaitForChild("PesananMini"))

-- State
local State = {
    AutoCollect = false,
    AutoAmbush = false,
    AutoNegotiate = false,
    AutoChase = false,
    AutoBuyUpgrades = false,
    AutoBestTongkat = false,
    AutoErrands = false,
}

local NegoMode = "safe"
local NEGO_THRESHOLDS = { edge = 0.3, safe = 0.85, max = 0.7 }
local ambushActive, ambushId, ambushStart
local negoId
local chaseActive, chaseId
local buyBusy = false

local function Notify(title, content, duration)
    pcall(function()
        lib:MakeNotify({ Title = title or "Hub", Description = content or "", Delay = duration or 3 })
    end)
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
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end

local function ServerHop()
    Notify("Server Hop", "Mencari server lain...", 3)
    local ok = pcall(function()
        local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId)
        local data = HttpService:JSONDecode(game:HttpGet(url))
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
    if not ok then Notify("Server Hop", "Gagal", 4) end
end

-- Timing / Ambush
local function optimalHit(payload, startTime)
    local period = payload.period
    local offset = payload.offset or 0
    local zone = payload.zone
    local v22 = (zone / 2 - offset) % 1 * period
    local v23 = (1 - zone / 2 - offset) % 1 * period
    local v24 = os.clock() - startTime
    local function nextOccur(p5)
        local v26 = v24 - v24 % period + p5
        if not (v26 < v24) then return v26 end
        return v26 + period
    end
    return math.min(nextOccur(v22), nextOccur(v23))
end

-- Ambil mood ke-i dengan aman: hanya angka yang dipakai, selain itu nil
local function moodAt(moods, i)
    if type(moods) == "table" then return moods[i] end
    if type(moods) == "number" then return moods end
    return nil
end

local function pickStep(steps, moods)
    local threshold = NEGO_THRESHOLDS[NegoMode] or 0.85
    local best = 1
    if NegoMode == "edge" then
        local lowestMood = math.huge
        for i = 1, #steps do
            local m = moodAt(moods, i)
            if type(m) == "number" and m < lowestMood then lowestMood = m; best = i end
        end
    elseif NegoMode == "safe" then
        local highestMood = -1
        for i = 1, #steps do
            local m = moodAt(moods, i)
            if type(m) == "number" and m > highestMood then highestMood = m; best = i end
        end
    else
        local bestValue = -1
        for i = 1, #steps do
            local m = moodAt(moods, i)
            if type(m) == "number" and m >= threshold then
                local val = steps[i] or 0
                if val > bestValue then bestValue = val; best = i end
            end
        end
    end
    return best
end

-- Event Handlers
local function handleAmbush(payload)
    if not State.AutoAmbush then return end
    ambushId = payload.id
    ambushStart = os.clock()
    ambushActive = true
    local delayTime = optimalHit(payload, ambushStart) - (os.clock() - ambushStart)
    task.delay(math.max(delayTime, 0), function()
        if not (ambushActive and ambushId == payload.id) then return end
        ambushActive = false
        MalakRemote:FireServer("SergapHit", { id = payload.id, elapsed = os.clock() - ambushStart })
    end)
end

local function handleNego(payload)
    if not State.AutoNegotiate then return end
    negoId = payload.id
    local stepIndex = pickStep(payload.steps, payload.moods)
    local stepValue = payload.steps[stepIndex]
    task.delay(0.15, function()
        if negoId ~= payload.id then return end
        MalakRemote:FireServer("NegoPick", { id = payload.id, value = stepValue })
    end)
end

local function handleChase(payload)
    if not State.AutoChase then return end
    chaseId = payload.id
    chaseActive = true
    task.spawn(function()
        while true do
            if not (chaseActive and chaseId == payload.id and State.AutoChase) then return end
            MalakRemote:FireServer("Teriak", { id = chaseId })
            task.wait(Config.TeriakCooldown or 0.28)
        end
    end)
end

MalakRemote.OnClientEvent:Connect(function(action, payload)
    if action == "Sergap" then handleAmbush(payload)
    elseif action == "Nego" then handleNego(payload)
    elseif action == "Kabur" then handleChase(payload)
    elseif action == "BeliHasil" and typeof(payload) == "table" then buyBusy = false end
end)

-- Malak Collect
local function getMalakTargets()
    local list = {}
    for _, child in ipairs(LiveParkir:GetChildren()) do
        if child:GetAttribute("Kind") ~= nil
            and child:GetAttribute("Palak") == true
            and (child:GetAttribute("BaseId") == nil or child:GetAttribute("BaseId") == LocalPlayer:GetAttribute("BaseId"))
            and child.PrimaryPart then
            local prompt = nil
            for _, d in ipairs(child:GetDescendants()) do
                if d:IsA("ProximityPrompt") and d.ActionText:find("MALAK") and d.MaxActivationDistance > 0 then
                    prompt = d
                    break
                end
            end
            if prompt then table.insert(list, { model = child, prompt = prompt }) end
        end
    end
    return list
end

local function nearestTarget(pos)
    local best, dist = nil, math.huge
    for _, v in ipairs(getMalakTargets()) do
        local d = (v.model.PrimaryPart.Position - pos).Magnitude
        if d < dist then best = v; dist = d end
    end
    return best, dist
end

-- Auto Upgrades
local function evaluateUpgrade(upgrade, money, zoneUnlocked)
    local level = LocalPlayer:GetAttribute("Up_" .. upgrade.Id) or 0
    local _, maxLevel = Config.UpgradeById(upgrade.Id)
    if not (upgrade.Khusus or (maxLevel or 1) <= zoneUnlocked) then return "locked" end
    local cost = upgrade.Costs[level + 1]
    if not cost then return "max" end
    if not upgrade.PerZona then return cost <= money and "go" or "kurang" end
    if zoneUnlocked < level + 1 then return "capped" end
    return cost <= money and "go" or "kurang"
end

local function tryBuyUpgrades()
    if buyBusy then return end
    local dompet = LocalPlayer:FindFirstChild("Dompet")
    local rupiah = dompet and dompet:FindFirstChild("Rupiah")
    local money = rupiah and rupiah.Value or 0
    local zoneUnlocked = LocalPlayer:GetAttribute("ZoneUnlocked") or 1
    local bestUpgrade, bestCost = nil, math.huge
    for _, list in pairs(Config.UpgradesByZone) do
        for _, upgrade in ipairs(list) do
            if evaluateUpgrade(upgrade, money, zoneUnlocked) == "go" then
                local level = LocalPlayer:GetAttribute("Up_" .. upgrade.Id) or 0
                local cost = upgrade.Costs[level + 1]
                if cost < bestCost then bestUpgrade = upgrade; bestCost = cost end
            end
        end
    end
    if not bestUpgrade then return end
    buyBusy = true
    MalakRemote:FireServer("Beli", { id = bestUpgrade.Id })
    task.wait(0.4)
end

-- Auto Best Tongkat
local function tryBestTongkat()
    local pangkat = LocalPlayer:GetAttribute("Pangkat") or 0
    local isVip = LocalPlayer:GetAttribute("Pass_VIP") == true
    local tongkatEks = LocalPlayer:GetAttribute("TongkatEks")
    local current = LocalPlayer:GetAttribute("TongkatPick") or 1
    local bestId, bestLv = current, -1
    for _, id in ipairs(Pangkat.URUT) do
        if Pangkat.isOpen(id, pangkat, isVip, tongkatEks) then
            local lv = Pangkat.tongkatLv(id)
            if lv > bestLv then bestId = id; bestLv = lv end
        end
    end
    if bestId ~= current then PangkatRemote:FireServer("Pakai", bestId) end
end

-- Auto Errands
local ERRAND_PROMPTS = { PesananPrompt = true, AksiBayu = true, AksiTogar = true, AksiLala = true, AksiRio = true }

local function getPromptPos(prompt)
    local parent = prompt.Parent
    if parent and parent:IsA("BasePart") then return parent.Position
    elseif parent and parent:IsA("Attachment") then return parent.WorldPosition end
    return nil
end

local function nearestErrand(pos)
    local best, dist = nil, math.huge
    for _, d in ipairs(Workspace:GetDescendants()) do
        if d:IsA("ProximityPrompt") and d.Enabled and ERRAND_PROMPTS[d.Name] then
            local p = getPromptPos(d)
            if p then
                local mag = (p - pos).Magnitude
                if mag <= 150 and mag < dist then best = d; dist = mag end
            end
        end
    end
    return best
end

local activeErrandPrompt = nil

-- Main Loops
task.spawn(function()
    while true do
        if State.AutoCollect then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 and not LocalPlayer:GetAttribute("Malak") then
                local target, dist = nearestTarget(root.Position)
                if target then
                    hum:MoveTo(target.model.PrimaryPart.Position)
                    if dist <= target.prompt.MaxActivationDistance - 1 then
                        fireproximityprompt(target.prompt)
                        task.wait(0.4)
                    end
                end
            end
        end
        task.wait(0.2)
    end
end)

task.spawn(function()
    while true do
        if State.AutoBuyUpgrades or State.AutoBestTongkat then
            pcall(function()
                if State.AutoBuyUpgrades then tryBuyUpgrades() end
                if State.AutoBestTongkat then tryBestTongkat() end
            end)
        end
        task.wait(1.5)
    end
end)

RunService.Heartbeat:Connect(function()
    if not State.AutoErrands then activeErrandPrompt = nil; return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return end
    if activeErrandPrompt then
        if activeErrandPrompt.Parent and activeErrandPrompt.Enabled then
            local p = getPromptPos(activeErrandPrompt)
            if p and (p - root.Position).Magnitude <= 6 then
                pcall(function() fireproximityprompt(activeErrandPrompt) end)
                activeErrandPrompt = nil
            end
        else activeErrandPrompt = nil end
    end
    if not activeErrandPrompt then
        local prompt = nearestErrand(root.Position)
        local p = prompt and getPromptPos(prompt)
        if p then hum:MoveTo(p); activeErrandPrompt = prompt end
    end
end)

-- Hook PesananMini.buka
local originalBuka = PesananMini.buka
PesananMini.buka = function(p17, p18)
    local handle = originalBuka(p17, p18)
    if State.AutoErrands then
        task.delay(0.35, function()
            if handle and not handle.done and not handle.closed then
                handle.finish("PERFECT!", 0.2, true)
            end
        end)
    end
    return handle
end

-- ==========================================
-- UI (Cookies UI Library V2)
-- ==========================================
local Window = lib:Window({
    Title = "COOKIES HUB",
    ConfigId = "TukangParkir",
})

-- ==========================================
-- TAB: INFO (tanpa section)
-- ==========================================
local InfoTab = Window:AddTab({ Name = "Info", Icon = "lucide:info" })

InfoTab:AddParagraph({ Title = "Cookies Hub", Content = "Script gratis yang tidak menggunakan key." })
InfoTab:AddButton({ Title = "Copy Link Discord", Callback = function() CopyText(DISCORD_LINK, "Discord") end })

InfoTab:AddParagraph({ Title = "Versi Script", Content = "Cookies Hub v" .. VERSION })
InfoTab:AddParagraph({ Title = "Nama Game", Content = GAME_NAME })
InfoTab:AddParagraph({ Title = "Place ID", Content = tostring(GAME_PLACE_ID) })
InfoTab:AddButton({
    Title = "Cek Jumlah Pemain",
    Callback = function()
        Notify("Pemain", #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " pemain", 4)
    end,
})

InfoTab:AddButton({ Title = "Rejoin Server", Callback = Rejoin })
InfoTab:AddButton({ Title = "Server Hop", Callback = ServerHop })


-- ==========================================
-- TAB: AUTO MALAK
-- ==========================================
local MalakTab = Window:AddTab({ Name = "Auto Malak", Icon = "sword" })

MalakTab:AddToggle({
    Title = "Auto Collect",
    Default = false,
    Callback = function(v)
        State.AutoCollect = v
        Notify("Auto Collect", v and "ON" or "OFF", 2)
    end,
})

MalakTab:AddToggle({
    Title = "Auto Ambush",
    Default = false,
    Callback = function(v)
        State.AutoAmbush = v
        Notify("Auto Ambush", v and "ON" or "OFF", 2)
    end,
})

MalakTab:AddToggle({
    Title = "Auto Negotiate",
    Default = false,
    Callback = function(v)
        State.AutoNegotiate = v
        Notify("Auto Negotiate", v and "ON" or "OFF", 2)
    end,
})

MalakTab:AddToggle({
    Title = "Auto Chase",
    Default = false,
    Callback = function(v)
        State.AutoChase = v
        Notify("Auto Chase", v and "ON" or "OFF", 2)
    end,
})

MalakTab:AddDropdown({
    Title = "Nego Mode",
    Options = { "edge", "safe", "max" },
    Default = "safe",
    Callback = function(v)
        NegoMode = v
        Notify("Nego Mode", "Set ke: " .. string.upper(v), 2)
    end,
})

-- ==========================================
-- TAB: AUTO HELP
-- ==========================================
local HelpTab = Window:AddTab({ Name = "Auto Help", Icon = "star" })

HelpTab:AddToggle({
    Title = "Auto Help",
    Default = false,
    Callback = function(v)
        State.AutoErrands = v
        Notify("Auto Help", v and "ON" or "OFF", 2)
    end,
})

-- ==========================================
-- TAB: AUTO UPGRADE
-- ==========================================
local UpgradeTab = Window:AddTab({ Name = "Auto Upgrade", Icon = "stat" })

UpgradeTab:AddToggle({
    Title = "Auto Buy Upgrades",
    Default = false,
    Callback = function(v)
        State.AutoBuyUpgrades = v
        Notify("Auto Buy", v and "ON" or "OFF", 2)
    end,
})

UpgradeTab:AddToggle({
    Title = "Auto Best Tongkat",
    Default = false,
    Callback = function(v)
        State.AutoBestTongkat = v
        Notify("Auto Tongkat", v and "ON" or "OFF", 2)
    end,
})

-- Config (save/load/reset) dikelola otomatis oleh library: tab "Config" dibuat di Init()
lib:Init()

-- ==========================================
-- UNLOAD
-- ==========================================
local function UnloadScript()
    if _G.TUKANGPARKIR_Unloaded then return end
    _G.TUKANGPARKIR_Unloaded = true
    State.AutoCollect = false
    State.AutoAmbush = false
    State.AutoNegotiate = false
    State.AutoChase = false
    State.AutoBuyUpgrades = false
    State.AutoBestTongkat = false
    State.AutoErrands = false
    pcall(function() lib:Cleanup() end)
    _G.TUKANGPARKIR_Unload = nil
    _G.TUKANGPARKIR_Unloaded = nil
end

_G.TUKANGPARKIR_Unload = UnloadScript

Notify("Cookies Hub", "Tukang Parkir Simulator v" .. VERSION .. " loaded", 4)
