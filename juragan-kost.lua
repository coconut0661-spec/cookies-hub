local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/coconut0661-spec/cookies-hub/main/library/Cookies-libraryV2.lua"))()

local VERSION = "1.0.0"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")

local DISCORD_LINK = "https://discord.gg/jX9eVnreV"
local GAME_PLACE_ID = game.PlaceId
local GAME_NAME = "Unknown"
pcall(function()
    GAME_NAME = MarketplaceService:GetProductInfo(GAME_PLACE_ID).Name
end)

local env = (getgenv and getgenv()) or _G
if env.KostAuto and env.KostAuto.stop then pcall(env.KostAuto.stop) end

local Request = ReplicatedStorage:WaitForChild("KostRequest", 10)
local Changed = ReplicatedStorage:WaitForChild("KostChanged", 10)
assert(Request and Changed, "remote Kost tidak ada (salah game/versi)")

-- ==========================================
-- HELPER
-- ==========================================
local function Notify(title, content, duration)
    Library:MakeNotify({ Title = title, Description = content, Delay = duration or 3 })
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
    local ok, err = pcall(function()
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
    if not ok then Notify("Server Hop", "Gagal: " .. tostring(err), 4) end
end

-- ==========================================
-- KONSTANTA & DATA
-- ==========================================
local ITEMS = { "Kasur", "Lemari", "Meja", "Pendingin", "Mandi", "Interior", "Eksterior" }
local function T(id, en) return { id = id, en = en } end

local CATEGORIES = {
    { "bangun", T("Bangun kamar", "Build rooms"), "Bangun" },
    { "fasilitas", T("Beli fasilitas", "Buy facilities"), "Fasilitas" },
    { "petak", T("Upgrade petak", "Upgrade plot"), "Petak" },
}

local FACILITIES = { "CCTV", "Wifi", "Dapur", "Jemuran", "KamarMandi", "Lift" }
local LOT_FIELDS = { "Parking", "Garden", "Laundry" }
local REPAIR_FIRST, REPAIR_LIMIT, CALL_TIMEOUT = 3, 15, 10
local BACKOFF, BUY_BACKOFF = { 0.4, 1.5, 5, 15 }, { 1, 3, 300 }
local DATA_FILE, CONFIG_FILE = "KostAutoData.json", "KostAutoConfig.json"
local OLD_DATA_FILES = { "KostAuto3.json", "KostAuto4.json" }
local CITY_CODES = { Malang = "MLG", Palembang = "PLB", Jakarta = "JKT", Semarang = "SMG", Surabaya = "SBY" }
local FOREIGN_CODES = { BDG = true }

local data = {
    flags = {},
    upgradeItems = {},
    opts = { reserve = 500000, target = 3, room = 0, move = 2, repairWait = REPAIR_FIRST, gap = 0.08,
        antiAfk = true, autoUpgrade = false, lang = "id" },
    spotsRel = {},
    prices = {},
    codes = {},
    stories = { ["saya belum pernah ngekost. yang lama enak kok."] = true },
}
for _, key in ipairs({ "Maling", "Tur", "Perbaikan", "Sewa", "Pelamar", "PindahMasuk", "Nongkrong",
    "Paket", "Sampah", "Bersih", "Bangun", "Fasilitas", "Petak" }) do
    data.flags[key] = false
end

for key, price in pairs({
    ["petak:Parking@2"] = 5000000, ["petak:Parking@3"] = 12000000, ["petak:Garden@2"] = 18998000,
    ["petak:Laundry@2"] = 10000000, ["fas:Lift"] = 18000000,
    ["Kasur@1"] = 200000, ["Lemari@0"] = 150000, ["Lemari@1"] = 700000, ["Meja@0"] = 150000, ["Meja@1"] = 700000,
    ["Pendingin@0"] = 200000, ["Pendingin@1"] = 1800000, ["Mandi@0"] = 900000, ["Mandi@1"] = 3500000,
    ["Interior@0"] = 300000, ["Interior@1"] = 1500000, ["Eksterior@0"] = 800000, ["Eksterior@1"] = 3000000,
}) do data.prices[key] = price end

local running, paused, catching = true, false, false
local state = { rooms = {}, lots = {}, facilities = {}, works = {}, ready = false, version = -1 }
local connections, fails, jobs, repeats = {}, {}, {}, {}
local pending, moveQueue, joined = nil, {}, {}
local repairing = nil
local dirty, wake = true, false
local statusText = T("Menunggu data: lakukan 1 aksi di game", "Waiting for data: do 1 action in the game")
local session = { done = 0, income = 0, cash = nil }

-- Status per fitur (untuk UI tab Main)
local featureStatus = {
    Maling = "OFF", Tur = "OFF", Perbaikan = "OFF", Sewa = "OFF", Pelamar = "OFF",
    PindahMasuk = "OFF", Nongkrong = "OFF", Paket = "OFF", Sampah = "OFF", Bersih = "OFF",
    Bangun = "OFF", Fasilitas = "OFF", Petak = "OFF",
}
local function setFeatureStatus(key, text)
    featureStatus[key] = text
end

-- Status pelamar detail
local pelamarState = {
    phase = "idle",
    phaseText = "Menunggu data...",
    applicantName = nil,
    applicantJob = nil,
    applicantCity = nil,
    applicantNumber = nil,
    answers = {},
    marks = nil,
    reasons = nil,
    unsure = nil,
    verdict = nil,
    lastResult = nil,
}

local function L(id, en)
    if data.opts.lang == "en" then return en end
    return id
end

local function tr(value)
    if type(value) == "table" and value.id then return L(value.id, value.en) end
    return tostring(value)
end

local GAME_WORDS = {
    Kasur = T("Kasur", "Bed"), Lemari = T("Lemari", "Wardrobe"), Meja = T("Meja", "Desk"),
    Pendingin = T("Pendingin", "Cooler"), Mandi = T("Mandi", "Bath"), Interior = T("Interior", "Interior"),
    Eksterior = T("Eksterior", "Exterior"), Dapur = T("Dapur", "Kitchen"), Jemuran = T("Jemuran", "Drying area"),
    KamarMandi = T("Kamar mandi", "Bathroom"), Lift = T("Lift", "Elevator"), Parking = T("Parkir", "Parking"),
    Garden = T("Taman", "Garden"), Laundry = T("Laundry", "Laundry"),
    ["Korslet"] = T("Korslet", "Short circuit"), ["Pipa bocor"] = T("Pipa bocor", "Leaking pipe"),
    ["Lampu putus"] = T("Lampu putus", "Burnt-out bulb"), ["Kunci macet"] = T("Kunci macet", "Jammed lock"),
    ["Dipan copot"] = T("Dipan copot", "Broken bed frame"), ["Ada kecoa"] = T("Ada kecoa", "Cockroaches"),
    ["Selebgram"] = T("Selebgram", "Influencer"), ["Guru Les"] = T("Guru Les", "Tutor"),
    ["Pegawai Kantor"] = T("Pegawai Kantor", "Office worker"), ["Anak Sultan"] = T("Anak Sultan", "Rich kid"),
    ["Penjual Online"] = T("Penjual Online", "Online seller"), ["Perawat"] = T("Perawat", "Nurse"),
    ["Dokter Muda"] = T("Dokter Muda", "Junior doctor"), ["Kurir Malam"] = T("Kurir Malam", "Night courier"),
}
local function word(value)
    return GAME_WORDS[value] or T(tostring(value), tostring(value))
end

local MONTH_EN = { Januari = "January", Februari = "February", Maret = "March", April = "April", Mei = "May",
    Juni = "June", Juli = "July", Agustus = "August", September = "September", Oktober = "October",
    November = "November", Desember = "December" }
local function dateText(value)
    if data.opts.lang ~= "en" then return tostring(value) end
    return (tostring(value):gsub("%a+", MONTH_EN))
end

local holdUntil = 0
local function status(text)
    if os.clock() >= holdUntil and statusText.id ~= text.id then statusText, dirty = text, true end
end
local function note(text)
    statusText, holdUntil, dirty = text, os.clock() + 4, true
end

local autoload = false
local defaults = { flags = table.clone(data.flags), opts = table.clone(data.opts) }

local function readJson(file)
    if not (readfile and isfile) then return nil end
    local ok, saved = pcall(function()
        if not isfile(file) then return nil end
        return HttpService:JSONDecode(readfile(file))
    end)
    if ok and type(saved) == "table" then return saved end
    return nil, not ok
end

local function writeJson(file, value)
    if not writefile then return false end
    return (pcall(function() writefile(file, HttpService:JSONEncode(value)) end))
end

local dataBlocked = false
local function save()
    if dataBlocked then return end
    writeJson(DATA_FILE, { prices = data.prices, codes = data.codes, stories = data.stories, spotsRel = data.spotsRel })
    writeJson(CONFIG_FILE, { autoload = true, flags = data.flags, opts = data.opts, upgradeItems = data.upgradeItems })
end
local function writeConfig()
    return writeJson(CONFIG_FILE, { autoload = autoload, flags = data.flags, opts = data.opts, upgradeItems = data.upgradeItems })
end

local function applyConfig(config)
    for k in pairs(data.flags) do
        if type(config.flags) == "table" and type(config.flags[k]) == "boolean" then data.flags[k] = config.flags[k] end
    end
    for k, v in pairs(data.opts) do
        if type(config.opts) == "table" and type(config.opts[k]) == type(v) then data.opts[k] = config.opts[k] end
    end
    table.clear(data.upgradeItems)
    if type(config.upgradeItems) == "table" then
        for k, v in pairs(config.upgradeItems) do data.upgradeItems[k] = v end
    end
    if data.opts.lang ~= "en" then data.opts.lang = "id" end
end

local function resetConfig()
    for k, v in pairs(defaults.flags) do data.flags[k] = v end
    for k, v in pairs(defaults.opts) do data.opts[k] = v end
    table.clear(data.upgradeItems)
end

local function load()
    local learned, broken = readJson(DATA_FILE)
    if broken and writefile then
        dataBlocked = not pcall(function() writefile(DATA_FILE .. ".rusak", readfile(DATA_FILE)) end)
    end
    local sources = {}
    if learned then
        sources = { learned }
    else
        for _, file in ipairs(OLD_DATA_FILES) do
            local old = readJson(file)
            if old then table.insert(sources, old) end
        end
    end
    for _, saved in ipairs(sources) do
        for _, key in ipairs({ "spotsRel", "prices", "codes", "stories" }) do
            if type(saved[key]) == "table" then
                for k, v in pairs(saved[key]) do data[key][k] = v end
            end
        end
    end
    local config = readJson(CONFIG_FILE)
    if config and config.autoload == true then
        autoload = true
        applyConfig(config)
    end
end
load()
if data.opts.lang ~= "en" then data.opts.lang = "id" end

local function sortedIds()
    local ids = {}
    for id in pairs(state.rooms) do table.insert(ids, id) end
    table.sort(ids)
    return ids
end
local function tenantOf(id)
    local room = state.rooms[id]
    return room and room.Tenant
end

local catchThief

local function merge(push)
    if type(push) ~= "table" or type(push.Errands) ~= "table" then return end
    if type(push.Version) == "number" then
        if push.Version < state.version then return end
        state.version = push.Version
    end
    state.ready = true
    state.errands, state.trash, state.works = push.Errands, push.Trash or {}, push.Works or {}
    state.level, state.reputation = push.Level, push.Reputation
    state.waiting, state.thief, state.groups = push.Waiting, push.Thief, push.Groups or {}
    if type(push.Lots) == "table" then
        for _, lot in pairs(push.Lots) do
            if type(lot) == "table" and lot.Id ~= nil then
                local known = state.lots[lot.Id] or {}
                for k, v in pairs(lot) do known[k] = v end
                state.lots[lot.Id] = known
            end
        end
    end
    if type(push.Facilities) == "table" then
        for k, v in pairs(push.Facilities) do state.facilities[k] = v end
    end
    if type(push.Cash) == "number" then
        if session.cash and push.Cash > session.cash then session.income = session.income + push.Cash - session.cash end
        session.cash, state.cash = push.Cash, push.Cash
    end
    for _, room in pairs(push.Rooms or {}) do
        if type(room) == "table" and room.Id then
            local known = state.rooms[room.Id]
            if known and known.Items then
                local items = {}
                for k, v in pairs(known.Items) do items[k] = v end
                for k, v in pairs(room.Items or {}) do items[k] = v end
                room.Items = items
            end
            state.rooms[room.Id] = room
            if room.Tenant and room.Tenant.New then moveQueue[room.Id] = true end
        end
    end
    if not state.waiting then pending = nil end
    local live = {}
    for _, group in pairs(state.groups) do live[group.Id] = true end
    for id in pairs(joined) do
        if not live[id] then joined[id] = nil end
    end
    dirty, wake = true, true
    if state.thief and catchThief then catchThief() end
end

local MONTHS = { Januari = 1, Februari = 2, Maret = 3, April = 4, Mei = 5, Juni = 6, Juli = 7,
    Agustus = 8, September = 9, Oktober = 10, November = 11, Desember = 12 }

local function dayNumber(text)
    local d, m, y = tostring(text):match("^(%d+) (%a+) (%d+)$")
    return d and MONTHS[m] and (tonumber(y) * 10000 + MONTHS[m] * 100 + tonumber(d))
end

local function judge(applicant, answers)
    local marks, reasons, unsure = {}, {}, {}
    local function mark(key, why)
        if not marks[key] then marks[key] = true table.insert(reasons, why) end
    end
    local card = type(applicant) == "table" and applicant.Card
    if type(card) ~= "table" or type(card.Photo) ~= "table" or type(applicant.Look) ~= "table" then
        return marks, reasons, { T("data kartu tidak lengkap", "incomplete card data") }
    end
    local function checkAsset(value, good, bad, key, why)
        value = tostring(value)
        if value == good then return end
        if value:sub(-#bad) == bad then mark(key, why) else table.insert(unsure, T(why.id .. " tidak dikenal: " .. value, why.en .. " unknown: " .. value)) end
    end
    checkAsset(card.Title, "ktp_dasar", "_typo", "Judul", T("Judul kartu salah", "Wrong card title"))
    checkAsset(card.Emblem, "lambang_asli", "_palsu", "Lambang", T("Lambang palsu", "Fake emblem"))
    checkAsset(card.UV, "ktp_uv_asli", "_palsu", "UV", T("Sinar UV palsu", "Fake UV mark"))

    local expiry, today = dayNumber(card.Expiry), dayNumber(applicant.Today)
    if not expiry or not today then
        table.insert(unsure, T("tanggal tidak terbaca", "unreadable date"))
    elseif expiry < today then
        mark("Berlaku", T("Kartu kedaluwarsa", "Card expired"))
    end
    for _, key in ipairs({ "User", "Face", "Skin", "Hair", "HairColor", "Glasses" }) do
        if card.Photo[key] ~= applicant.Look[key] then mark("Foto", T("Foto tidak cocok", "Photo does not match")) end
    end

    local prefix = tostring(card.Number):match("^(%u+)%-")
    local expected = CITY_CODES[card.City] or data.codes[card.City]
    if not prefix then
        table.insert(unsure, T("nomor kartu aneh", "odd card number"))
    elseif expected then
        if prefix ~= expected then mark("Kode", T("Kode nomor tidak cocok asal", "Number code does not match city")) end
    else
        local taken = FOREIGN_CODES[prefix]
        for _, code in pairs(CITY_CODES) do taken = taken or code == prefix end
        for _, code in pairs(data.codes) do taken = taken or code == prefix end
        if taken then
            mark("Kode", T("Kode nomor milik kota lain", "Number code belongs to another city"))
        else
            table.insert(unsure, T("kode kota " .. tostring(card.City) .. " belum diketahui", "city code for " .. tostring(card.City) .. " not known yet"))
        end
    end

    local move = answers and answers.Move
    if type(move) == "string" and data.stories[move:lower()] then mark("Cerita", T("Cerita tidak masuk akal", "Story does not make sense")) end
    return marks, reasons, unsure
end

local nextSlot = 0
local function invoke(action, payload, urgent)
    if not urgent then
        while catching and running do task.wait() end
        local now = os.clock()
        local at = math.max(now, nextSlot)
        nextSlot = at + data.opts.gap
        if at > now then task.wait(at - now) end
    end
    if not running then return nil, T("dihentikan", "stopped") end
    local done, ok, result, push = false, false, nil, nil
    task.spawn(function()
        ok, result, push = pcall(function() return Request:InvokeServer(action, payload) end)
        if ok and running then merge(push) end
        done = true
    end)
    local deadline = os.clock() + CALL_TIMEOUT
    while not done do
        if os.clock() > deadline then return nil, T("server tidak membalas", "server did not reply") end
        task.wait()
    end
    if not ok then return nil, result end
    return result
end

local function describe(value, lang)
    if type(value) ~= "table" then return tostring(value) end
    if value.id and value.en then return value[lang or data.opts.lang] end
    local parts = {}
    for k, v in pairs(value) do
        if type(v) ~= "table" then table.insert(parts, tostring(k) .. "=" .. tostring(v)) end
    end
    return table.concat(parts, ", ")
end

local MOVE_NAMES = { T("Diam", "Stay"), T("Teleport", "Teleport"), T("Tween", "Glide") }
local TWEEN_SPEED = 120
local warned = {}

local function rootPart()
    local character = LocalPlayer.Character
    return character and character:FindFirstChild("HumanoidRootPart")
end

local function sane(p)
    return p and p.X == p.X and p.Y == p.Y and p.Z == p.Z
        and math.abs(p.X) < 1e5 and math.abs(p.Y) < 1e5 and math.abs(p.Z) < 1e5
end

local sessionSpots = {}
local plot = { model = nil, base = nil, scannedAt = -10 }
local ESTATE_NAME = "Estate"

local function isMine(value)
    if value == LocalPlayer or value == LocalPlayer.UserId then return true end
    return value == LocalPlayer.Name or value == tostring(LocalPlayer.UserId)
end

local function ownerMarked(inst)
    for _, value in pairs(inst:GetAttributes()) do
        if isMine(value) then return true end
    end
    if inst:IsA("ValueBase") then return false end
    for _, child in ipairs(inst:GetChildren()) do
        if child:IsA("ValueBase") and isMine(child.Value) then return true end
    end
    return inst.Name:find(LocalPlayer.Name, 1, true) ~= nil or inst.Name:find(tostring(LocalPlayer.UserId), 1, true) ~= nil
end

local function partsOf(model)
    local parts = {}
    for _, part in ipairs(model:GetDescendants()) do
        if part:IsA("BasePart") then table.insert(parts, part) end
    end
    return parts
end

local function signature(part)
    return string.format("%s|%.1f|%.1f|%.1f", part.Name, part.Size.X, part.Size.Y, part.Size.Z)
end

local function pickBase(parts)
    local count = {}
    for _, part in ipairs(parts) do
        local key = signature(part)
        count[key] = (count[key] or 0) + 1
    end
    local best, bestArea
    for _, part in ipairs(parts) do
        local area = part.Size.X * part.Size.Z
        if part.Anchored and count[signature(part)] == 1 and (not best or area > bestArea) then best, bestArea = part, area end
    end
    return best
end

local function textMarked(inst)
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton")) then return false end
    local display = LocalPlayer.DisplayName
    return inst.Text:find(LocalPlayer.Name, 1, true) ~= nil or (#display >= 4 and inst.Text:find(display, 1, true) ~= nil)
end

local function usePlot(model)
    plot.model, plot.base = model, pickBase(partsOf(model))
    return plot
end

local function findPlot()
    if plot.model and plot.model.Parent then return plot end
    if os.clock() - plot.scannedAt < 5 then return nil end
    plot.scannedAt, plot.model, plot.base = os.clock(), nil, nil
    local estate = workspace:FindFirstChild(ESTATE_NAME)
    if not estate then return nil end
    local match, matches = nil, 0
    for _, model in ipairs(estate:GetChildren()) do
        if model:IsA("Model") then
            local marked = ownerMarked(model)
            if not marked then
                for _, inst in ipairs(model:GetDescendants()) do
                    if ownerMarked(inst) or textMarked(inst) then marked = true break end
                end
            end
            if marked then match, matches = model, matches + 1 end
        end
    end
    if matches ~= 1 then return nil end
    return usePlot(match)
end

local function claimHere()
    local root, estate = rootPart(), workspace:FindFirstChild(ESTATE_NAME)
    if not (root and estate) then return nil end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LocalPlayer.Character }
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -50, 0), params)
    local node = hit and hit.Instance
    while node and node.Parent ~= estate do node = node.Parent end
    if not node then return nil end
    plot.model, plot.base = nil, nil
    plot.scannedAt = -10
    return usePlot(node)
end

local function valid(values)
    return type(values) == "table" and #values == 12
end

local function anchorFor(saved)
    local found = findPlot()
    if not found then return nil end
    if found.base and found.base.Parent and signature(found.base) == saved then return found.base end
    local match, matches = nil, 0
    for _, part in ipairs(partsOf(found.model)) do
        if signature(part) == saved then match, matches = part, matches + 1 end
    end
    return matches == 1 and match or nil
end

local function hasSpot(id)
    return sessionSpots[tostring(id)] ~= nil or data.spotsRel[tostring(id)] ~= nil
end

local function locate(id)
    local key = tostring(id)
    if valid(sessionSpots[key]) then return CFrame.new(table.unpack(sessionSpots[key])).Position end
    local spot = data.spotsRel[key]
    if type(spot) ~= "table" or not valid(spot.rel) then return nil end
    local base = anchorFor(spot.base)
    return base and base.CFrame:ToWorldSpace(CFrame.new(table.unpack(spot.rel))).Position
end

local function saveSpot(id)
    local root = rootPart()
    if not root then return false end
    local key = tostring(id)
    plot.scannedAt = -10
    local found = findPlot() or claimHere()
    if found and found.base then
        data.spotsRel[key] = { base = signature(found.base), rel = { found.base.CFrame:ToObjectSpace(root.CFrame):GetComponents() } }
        sessionSpots[key] = nil
        save()
    else
        sessionSpots[key] = { root.CFrame:GetComponents() }
        data.spotsRel[key] = nil
        save()
    end
    warned[id] = nil
    return true, found ~= nil and found.base ~= nil
end

local function moveTo(pos, instant)
    local root = rootPart()
    if data.opts.move == 1 or not root or not sane(pos) then return end
    local goal = pos
    if (goal - root.Position).Magnitude < 8 then return end
    local target = CFrame.new(goal)
    if data.opts.move == 2 or instant then
        root.CFrame = target
        task.wait(0.05)
        return
    end
    local seconds = math.clamp((goal - root.Position).Magnitude / TWEEN_SPEED, 0.05, 6)
    local tween = TweenService:Create(root, TweenInfo.new(seconds, Enum.EasingStyle.Linear), { CFrame = target })
    tween:Play()
    local finish = os.clock() + seconds
    while os.clock() < finish do
        if catching or not running then tween:Cancel() return end
        task.wait()
    end
end

local function goTo(id)
    while catching and running do task.wait() end
    local pos = locate(id)
    if pos then
        moveTo(pos)
    elseif data.opts.move ~= 1 and not warned[id] then
        warned[id] = true
        note(T("Posisi kamar " .. id .. " belum disimpan", "Room " .. id .. " position is not saved"), false)
    end
end

local function ready(key)
    local f = fails[key]
    if not f then return true end
    if os.clock() >= f.at then return true end
    return f.buy and f.n >= 3 and f.cash ~= nil and (state.cash or 0) > f.cash * 1.25
end

local function fail(key, label, reply, buy)
    local table_ = buy and BUY_BACKOFF or BACKOFF
    local entry = fails[key] or { n = 0 }
    entry.n = entry.n + 1
    entry.buy, entry.cash = buy, state.cash
    entry.at = os.clock() + table_[math.min(entry.n, #table_)]
    fails[key] = entry
    note(T(label.id .. " ditunda: " .. describe(reply, "id"), label.en .. " delayed: " .. describe(reply, "en")), false)
end

catchThief = function()
    if catching or paused or not running or not data.flags.Maling or not state.thief or not ready("catch") then
        if data.flags.Maling then setFeatureStatus("Maling", "Menunggu maling") end
        return
    end
    catching = true
    setFeatureStatus("Maling", "MENANGKAP MALING!")
    task.spawn(function()
        local ok, err = pcall(function()
            status(T("MALING! menangkap", "THIEF! catching"))
            local reply
            for try = 1, 5 do
                reply = invoke("Catch", nil, true)
                if not state.thief or (type(reply) == "table" and reply.Reward) then
                    fails.catch = nil
                    session.done = session.done + 1
                    local bonus = type(reply) == "table" and reply.Reward and (" +" .. reply.Reward) or ""
                    note(T("Maling tertangkap" .. bonus, "Thief caught" .. bonus))
                    setFeatureStatus("Maling", "Maling tertangkap" .. bonus)
                    return
                end
                if try == 2 then
                    local pos = type(state.thief) == "table" and locate(state.thief.Room)
                    if pos then moveTo(pos, true) end
                end
                task.wait(0.15)
                if paused or not running then return end
            end
            fail("catch", T("Tangkap maling", "Catch thief"), reply)
            setFeatureStatus("Maling", "Gagal, coba lagi")
        end)
        if not ok then fail("catch", T("Tangkap maling", "Catch thief"), err) end
        catching, wake = false, true
    end)
end

local function sortedLots()
    local lots = {}
    for _, lot in pairs(state.lots) do table.insert(lots, lot) end
    table.sort(lots, function(a, b) return a.Id < b.Id end)
    return lots
end

local function lotLevel(id, field)
    for _, lot in pairs(state.lots) do
        if lot.Id == id then return lot[field] end
    end
end

local function purchases(cat)
    local out = {}
    if cat == "bangun" then
        if not next(state.works) then
            for _, lot in ipairs(sortedLots()) do
                table.insert(out, { key = "open" .. lot.Id, label = T("Bangun kamar", "Build room"), action = "Open",
                    payload = { Lot = lot.Id }, priceKey = "open",
                    done = function(reply) return type(reply) == "table" and reply.Room ~= nil end })
            end
        end
    elseif cat == "fasilitas" then
        for _, name in ipairs(FACILITIES) do
            if state.facilities[name] ~= true then
                table.insert(out, { key = "fas:" .. name, label = T("Beli fasilitas " .. word(name).id, "Buy facility " .. word(name).en), action = "Facility",
                    payload = { Key = name }, priceKey = "fas:" .. name,
                    done = function() return state.facilities[name] == true end })
            end
        end
    else
        for _, lot in ipairs(sortedLots()) do
            for _, field in ipairs(LOT_FIELDS) do
                local id, level = lot.Id, lot[field]
                if type(level) == "number" then
                    table.insert(out, { key = "petak:" .. field .. id .. "@" .. level, level = level, action = field,
                        label = T("Upgrade " .. word(field).id .. " petak " .. id, "Upgrade " .. word(field).en .. " plot " .. id), payload = { Lot = id },
                        priceKey = "petak:" .. field .. "@" .. level,
                        done = function() return (lotLevel(id, field) or 0) > level end })
                end
            end
        end
        table.sort(out, function(a, b)
            if a.level ~= b.level then return a.level < b.level end
            return a.key < b.key
        end)
    end
    return out
end

local function affordable(priceKey)
    return state.cash ~= nil and state.cash - (data.prices[priceKey] or 0) >= data.opts.reserve
end

local function buy(item)
    local cash = state.cash
    local reply = invoke(item.action, item.payload)
    if not item.done(reply) then return false, reply end
    if cash and state.cash and cash > state.cash then
        data.prices[item.priceKey] = cash - state.cash
        save()
    end
    note(T(item.label.id .. " berhasil", item.label.en .. " done"))
    return true
end

local function upgrade(id, item)
    local room = state.rooms[id]
    local level = room and room.Items and room.Items[item]
    if not level then return false end
    local cash = state.cash
    local reply = invoke("Upgrade", { Item = item, Room = id })
    local after = state.rooms[id] and state.rooms[id].Items and state.rooms[id].Items[item]
    if not after or after <= level then return false, reply end
    if cash and state.cash and cash > state.cash then
        data.prices[item .. "@" .. level] = cash - state.cash
        save()
    end
    note(T("Upgrade " .. word(item).id .. " kamar " .. id .. " ke level " .. after,
        "Upgraded " .. word(item).en .. " in room " .. id .. " to level " .. after))
    return true
end

local function startRepair(id)
    if not hasSpot(id) then
        setFeatureStatus("Perbaikan", "Kamar " .. id .. " belum ada posisi")
        note(T("Posisi kamar " .. id .. " belum disimpan", "Room " .. id .. " position is not saved"), false)
        return false, T("no spot", "no spot")
    end
    goTo(id)
    local started = os.clock()
    local begin = invoke("RepairStart", { Room = id })
    if type(begin) ~= "table" or not begin.Key then return false, begin end
    repairing = { id = id, started = started, nextTry = started + data.opts.repairWait, tries = 0 }
    return true
end

local function finishRepair()
    local job = repairing
    goTo(job.id)
    local reply = invoke("Repair", nil)
    job.tries = job.tries + 1
    local tenant = tenantOf(job.id)
    if (type(reply) == "table" and reply.Room) or not (tenant and tenant.Broken) then
        local took = os.clock() - job.started
        data.opts.repairWait = job.tries > 1 and math.min(12, took) or math.max(REPAIR_FIRST, data.opts.repairWait - 0.25)
        save()
        repairing = nil
        note(T("Perbaikan kamar " .. job.id .. " selesai", "Room " .. job.id .. " repaired"))
        return true
    end
    if os.clock() - job.started > REPAIR_LIMIT then
        repairing = nil
        return false, reply
    end
    job.nextTry = os.clock() + 0.35
    return "wait"
end

local function collect(id)
    goTo(id)
    local bill = invoke("Collect", { Room = id })
    if type(bill) ~= "table" or not bill.Payment then return false, bill end
    local paid
    local finish = os.clock() + 4
    repeat
        paid = invoke("Pay", { Neat = true })
        if type(paid) == "table" and paid.Received then
            note(T("Sewa kamar " .. id .. " +" .. tostring(paid.Received), "Room " .. id .. " rent +" .. tostring(paid.Received)))
            return true
        end
        task.wait(0.2)
    until os.clock() > finish or not running
    return false, paid
end

local function decide(accept)
    local current = pending
    if not current or current.sent then return end
    current.sent = true

    pelamarState.phase = "deciding"
    pelamarState.phaseText = accept and "Menerima pelamar..." or "Menolak pelamar..."
    pelamarState.verdict = accept and "accept" or "reject"

    local marks = judge(current.applicant, current.answers)
    local result = invoke("Decide", { Accept = accept, Marks = marks })
    if type(result) ~= "table" or result.Correct == nil then
        current.sent = false
        pelamarState.phase = "judging"
        pelamarState.phaseText = "Server belum balas, coba lagi..."
        return false, result
    end

    local card = current.applicant.Card
    local storyFlag = false
    for _, row in pairs(result.Rows or {}) do
        if tostring(row.Text):find("Cerita", 1, true) then storyFlag = true end
    end
    if storyFlag and current.answers.Move then data.stories[current.answers.Move:lower()] = true end
    local prefix = tostring(card.Number):match("^(%u+)%-")
    if result.Correct and accept and prefix and not marks.Kode and card.City then
        data.codes[card.City] = prefix
    end
    save()

    local name = tostring(card.Name)
    note(T((accept and "Terima " or "Tolak ") .. name .. (result.Correct and " (benar)" or " (SALAH)"),
        (accept and "Accepted " or "Rejected ") .. name .. (result.Correct and " (correct)" or " (WRONG)")), result.Correct)

    pelamarState.lastResult = {
        name = name,
        accept = accept,
        correct = result.Correct,
        time = os.clock(),
    }
    pelamarState.phase = "done"
    pelamarState.phaseText = (accept and "Diterima: " or "Ditolak: ") .. name
        .. (result.Correct and " (benar)" or " (SALAH)")

    if accept and result.Room then moveQueue[result.Room] = true end
    if result.Correct == false and data.flags.Pelamar then
        data.flags.Pelamar = false
        status(T("Keputusan salah: Pelamar otomatis dimatikan", "Wrong decision: auto applicants turned off"))
    end

    task.delay(3, function()
        if pelamarState.phase == "done" then
            pelamarState.phase = "idle"
            pelamarState.phaseText = "Menunggu pelamar berikutnya"
            pelamarState.applicantName = nil
            pelamarState.applicantJob = nil
            pelamarState.applicantCity = nil
            pelamarState.applicantNumber = nil
            pelamarState.answers = {}
            pelamarState.marks = nil
            pelamarState.reasons = nil
            pelamarState.unsure = nil
            pelamarState.verdict = nil
        end
    end)

    pending = nil
    return true
end

local function callApplicant()
    pelamarState.phase = "calling"
    pelamarState.phaseText = "Memanggil pelamar (Next)..."
    local reply = invoke("Next", nil)
    if type(reply) ~= "table" or type(reply.Applicant) ~= "table" or type(reply.Applicant.Card) ~= "table" then
        pelamarState.phase = "idle"
        pelamarState.phaseText = "Gagal panggil pelamar"
        return false, reply
    end
    local card = reply.Applicant.Card
    pelamarState.applicantName = tostring(card.Name or "?")
    pelamarState.applicantJob = card.Job
    pelamarState.applicantCity = card.City
    pelamarState.applicantNumber = card.Number

    local current = { applicant = reply.Applicant, answers = {} }
    pending = current

    for _, key in ipairs({ "Work", "Move" }) do
        if pending ~= current then
            pelamarState.phase = "idle"
            return true
        end
        pelamarState.phase = "asking"
        pelamarState.phaseText = "Menanyakan " .. key .. "..."
        local answer = invoke("Ask", { Key = key })
        if type(answer) == "table" then
            current.answers[key] = answer.Answer
            pelamarState.answers[key] = answer.Answer
        else
            pelamarState.phase = "idle"
            pelamarState.phaseText = "Gagal tanya " .. key
            pending = nil
            return false, answer
        end
    end

    pelamarState.phase = "judging"
    pelamarState.phaseText = "Menganalisis kartu..."
    dirty = true
    return true
end

local function judgePending()
    local marks, reasons, unsure = judge(pending.applicant, pending.answers)
    pelamarState.marks = marks
    pelamarState.reasons = reasons
    pelamarState.unsure = unsure
    if next(marks) then
        pelamarState.verdict = "reject"
        return false, reasons, unsure
    end
    if #unsure > 0 then
        pelamarState.verdict = nil
        return nil, reasons, unsure
    end
    pelamarState.verdict = "accept"
    return true, reasons, unsure
end

local function plan()
    local list = {}
    if not state.ready then return list end
    local flags = data.flags
    local function add(key, label, run, isBuy)
        table.insert(list, { key = key, label = label, run = run, buy = isBuy })
    end
    local function call(action, payload, done)
        return function()
            local result = invoke(action, payload)
            if done(result) then return true end
            return false, result
        end
    end
    local ids = sortedIds()
    local free = repairing == nil

    if repairing then
    local tenant = tenantOf(repairing.id)
    if not (tenant and tenant.Broken) then
        repairing, free = nil, true
    elseif os.clock() >= repairing.nextTry then
        setFeatureStatus("Perbaikan", "Menyelesaikan perbaikan kamar " .. repairing.id)
        add("repair" .. repairing.id, T("Selesaikan perbaikan kamar " .. repairing.id, "Finish repair, room " .. repairing.id), finishRepair)
    end
end

    -- TUR
local tour = state.errands.Tour
if flags.Tur then
    if not tour then
        setFeatureStatus("Tur", "Tidak ada data tur")
    elseif tour.Stage ~= "Ask" then
        setFeatureStatus("Tur", "Menunggu (stage: " .. tostring(tour.Stage) .. ")")
    elseif not free then
        setFeatureStatus("Tur", "Tunggu perbaikan selesai")
    else
        add("tour" .. tostring(tour.Room), T("Layani tur", "Serve tour"), function()
            setFeatureStatus("Tur", "Melayani tur kamar " .. tostring(tour.Room))
            if tour.Room then goTo(tour.Room) end
            local r = invoke("Errand", { Do = "Tour" })
            local now = state.errands.Tour
            if not (now and now.Stage == "Ask") then
                note(T("Tur dilayani", "Tour served"))
                setFeatureStatus("Tur", "Selesai")
                return true
            end
            setFeatureStatus("Tur", "Gagal, coba lagi")
            return false, r
        end)
    end
end

    -- SEWA
    if free then
        local anyDue = false
        for _, id in ipairs(ids) do
            local tenant = tenantOf(id)
            if tenant and tenant.Due and (flags.Sewa or (flags.PindahMasuk and tenant.New)) then
                anyDue = true
                add("collect" .. id, T("Tagih kamar " .. id, "Collect room " .. id), function()
                    setFeatureStatus("Sewa", "Menagih kamar " .. id)
                    return collect(id)
                end)
            end
        end
        if flags.Sewa and not anyDue then setFeatureStatus("Sewa", "Tidak ada yang jatuh tempo") end
    elseif flags.Sewa then
        setFeatureStatus("Sewa", "Menunggu perbaikan selesai")
    end

    -- PELAMAR
if flags.Pelamar and state.waiting then
    if not pending then
        setFeatureStatus("Pelamar", "Memanggil pelamar...")
        add("next", T("Panggil pelamar", "Call applicant"), callApplicant)
    elseif not pending.sent then
        setFeatureStatus("Pelamar", "Menganalisis kartu...")
        local accept, reasons, unsure = judgePending()
        -- Kalau unsure, coba paksa TOLAK (lebih aman) atau TERIMA (kalau berani)
        if accept == nil then
            setFeatureStatus("Pelamar", "Ragu, coba tolak (unsure " .. #(unsure or {}) .. ")")
            accept = false  -- fallback: tolak kalau ragu
        end
        add("decide", accept and T("Terima pelamar", "Accept applicant") or T("Tolak pelamar", "Reject applicant"),
            function()
                setFeatureStatus("Pelamar", accept and "Menerima pelamar..." or "Menolak pelamar...")
                return decide(accept)
            end)
    end
elseif flags.Pelamar then
    setFeatureStatus("Pelamar", "Menunggu pelamar")
    if pelamarState.phase ~= "done" and pelamarState.phase ~= "skipped" then
        pelamarState.phase = "idle"
        pelamarState.phaseText = "Menunggu pelamar"
    end
end

    -- PINDAH MASUK
    if free and flags.PindahMasuk then
        local anyMove = false
        for _, id in ipairs(ids) do
            local tenant = tenantOf(id)
            if fails["move" .. id] and fails["move" .. id].n >= 4 then moveQueue[id] = nil end
            if moveQueue[id] and tenant and not tenant.Due then
                anyMove = true
                add("move" .. id, T("Pindah masuk kamar " .. id, "Move in, room " .. id), function()
                    setFeatureStatus("PindahMasuk", "Pindah masuk kamar " .. id)
                    goTo(id)
                    local r = invoke("MoveIn", { Room = id })
                    if type(r) ~= "table" then return false, r end
                    moveQueue[id] = nil
                    setFeatureStatus("PindahMasuk", "Selesai kamar " .. id)
                    return true
                end)
            end
        end
        if not anyMove then setFeatureStatus("PindahMasuk", "Tidak ada yang pindah") end
    elseif flags.PindahMasuk then
        setFeatureStatus("PindahMasuk", "Menunggu giliran")
    end

    -- NONGKRONG
    if flags.Nongkrong then
        local anyGroup = false
        for _, group in pairs(state.groups) do
            if not joined[group.Id] then
                anyGroup = true
                add("join" .. group.Id, T("Gabung nongkrong", "Join hangout"), call("Join", { Group = group.Id }, function(r)
                    joined[group.Id] = r == true or nil
                    setFeatureStatus("Nongkrong", r == true and ("Bergabung grup " .. tostring(group.Id)) or "Gagal gabung")
                    return r == true
                end))
            end
        end
        if not anyGroup then setFeatureStatus("Nongkrong", "Menunggu grup") end
    end

    -- PAKET / SAMPAH / BERSIH
    if free then
        local errands = state.errands
        local carry, bins, packages = errands.Carry, errands.Bins or {}, errands.Packages or {}
        if flags.Paket then
            if carry and carry.Kind == "Package" then
                setFeatureStatus("Paket", "Mengantar paket")
                add("deliver", T("Antar paket", "Deliver package"), call("Errand", { Do = "Deliver" }, function()
                    setFeatureStatus("Paket", "Paket terkirim")
                    return not state.errands.Carry
                end))
            elseif not carry and packages[1] then
                local id = packages[1].Id
                setFeatureStatus("Paket", "Mengambil paket " .. tostring(id))
                add("take" .. id, T("Ambil paket", "Take package"), call("Errand", { Do = "Take", Id = id }, function()
                    setFeatureStatus("Paket", "Paket diambil")
                    return state.errands.Carry ~= nil
                end))
            else
                setFeatureStatus("Paket", "Tidak ada paket")
            end
        end
        if flags.Sampah then
            if carry and carry.Kind == "Trash" and (#bins == 0 or (carry.Count or 1) >= 2) then
                setFeatureStatus("Sampah", "Membuang sampah")
                add("dump", T("Buang sampah", "Dump trash"), call("Errand", { Do = "Dump", Id = 1 }, function()
                    setFeatureStatus("Sampah", "Sampah dibuang")
                    return not state.errands.Carry
                end))
            elseif bins[1] and (not carry or carry.Kind == "Trash") then
                local id, before = bins[1], carry and carry.Count or 0
                setFeatureStatus("Sampah", "Mengangkat tong " .. tostring(id))
                add("bin" .. id, T("Angkat tong " .. id, "Lift bin " .. id), call("Errand", { Do = "Bin", Id = id }, function()
                    local now = state.errands.Carry
                    setFeatureStatus("Sampah", "Tong diangkat")
                    return (now and (now.Count or 1) > before) or not table.find(state.errands.Bins or {}, id)
                end))
            else
                setFeatureStatus("Sampah", "Tidak ada sampah")
            end
        end
        if flags.Bersih and state.trash[1] then
            local slot = state.trash[1]
            setFeatureStatus("Bersih", "Membersihkan slot " .. tostring(slot))
            add("clean" .. slot, T("Bersihkan slot " .. slot, "Clean spot " .. slot), call("Clean", { Slot = slot }, function()
                setFeatureStatus("Bersih", "Slot " .. tostring(slot) .. " bersih")
                return not table.find(state.trash, slot)
            end))
        elseif flags.Bersih then
            setFeatureStatus("Bersih", "Tidak ada kotoran")
        end
    end

    -- BANGUN / FASILITAS / PETAK
    for _, category in ipairs(CATEGORIES) do
        local cat, flag = category[1], category[3]
        if flags[flag] then
            local anyItem = false
            for _, item in ipairs(purchases(cat)) do
                if ready(item.key) and affordable(item.priceKey) then
                    anyItem = true
                    add(item.key, item.label, function()
                        setFeatureStatus(flag, "Membeli: " .. tr(item.label))
                        return buy(item)
                    end, true)
                    break
                end
            end
            if not anyItem then setFeatureStatus(flag, "Menunggu uang / syarat") end
        end
    end

    -- AUTO UPGRADE
    if data.opts.autoUpgrade and state.cash then
        local best
        for _, id in ipairs(ids) do
            local items = state.rooms[id].Items
            if items and (data.opts.room == 0 or data.opts.room == id) then
                for _, item in ipairs(ITEMS) do
                    local level = items[item]
                    if data.upgradeItems[item] and level and level < data.opts.target and affordable(item .. "@" .. level)
                        and ready("upg" .. id .. item .. level) and (not best or level < best.level) then
                        best = { id = id, item = item, level = level }
                    end
                end
            end
        end
        if best then
            add("upg" .. best.id .. best.item .. best.level, T("Upgrade " .. word(best.item).id .. " kamar " .. best.id, "Upgrade " .. word(best.item).en .. " room " .. best.id),
                function()
                    setFeatureStatus("Upgrade", "Upgrade " .. word(best.item).id .. " kamar " .. best.id)
                    return upgrade(best.id, best.item)
                end, true)
        end
    end

    return list
end

local function attempt(step)
    local ok, success, reply = pcall(step.run)
    if ok and success == "wait" then return end
    if ok and success then
        fails[step.key] = nil
        session.done = session.done + 1
        local r = repeats[step.key]
        if not r or os.clock() - r.since > 2 then r = { since = os.clock(), n = 0 } repeats[step.key] = r end
        r.n = r.n + 1
        if r.n > 8 and not step.key:find("^repair") then fail(step.key, step.label, T("berulang", "repeating")) end
        return
    end
    fail(step.key, step.label, (not ok and success) or reply or T("ditolak", "rejected"), step.buy)
end

local function tick()
    if not running or catching then return false end
    local job = table.remove(jobs, 1)
    if job then
        local ok, err = pcall(job)
        if not ok then status(T("Error: " .. tostring(err), "Error: " .. tostring(err))) end
        return true
    end
    if paused then return false end
    if state.thief then
        catchThief()
        if catching then return false end
    end
    for _, step in ipairs(plan()) do
        if ready(step.key) then
            status(step.label)
            attempt(step)
            return true
        end
    end
    if state.ready then status(T("Menunggu pekerjaan", "Waiting for work")) end
    return false
end

-- ==========================================
-- WINDOW
-- ==========================================
local Window = Library:Window({
    Title = "Cookies Hub | v" .. VERSION,
    Footer = DISCORD_LINK,
    ConfigId = "juragan_kost",
})

-- ==========================================
-- TAB: INFO
-- ==========================================
local InfoTab = Window:AddTab({ Name = "Info", Icon = "lucide:info" })

local statsParagraph = InfoTab:AddParagraph({ Title = "Stats", Content = "Cash: - | Income: - | Done: 0" })

InfoTab:AddParagraph({ Title = "Cookies Hub", Content = "Script gratis yang tidak menggunakan key." })
InfoTab:AddButton({
    Title = "Copy Link Discord",
    Icon = "discord",
    Callback = function() CopyText(DISCORD_LINK, "Discord") end,
})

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

InfoTab:AddButton({ Title = "Rejoin Server", Icon = "lucide:refresh-cw", Callback = Rejoin })
InfoTab:AddButton({ Title = "Server Hop", Icon = "lucide:shuffle", Callback = ServerHop })

-- ==========================================
-- TAB: MAIN
-- ==========================================
local FiturTab = Window:AddTab({ Name = "Main", Icon = "lucide:home" })

local FiturSec = FiturTab:AddSection("Main", true, "lucide:user")

local function makeFeatureToggle(title, key)
    return FiturSec:AddToggle({
        Title = title,
        Default = data.flags[key],
        Callback = function(v)
            data.flags[key] = v
            save()
            if not v then
                setFeatureStatus(key, "OFF")
            else
                setFeatureStatus(key, "Aktif — menunggu giliran")
            end
        end,
    })
end

makeFeatureToggle(tr(T("Tangkap maling", "Catch thief")), "Maling")
makeFeatureToggle(tr(T("Layani tur", "Serve tours")), "Tur")
makeFeatureToggle(tr(T("Perbaiki kamar", "Repair rooms")), "Perbaikan")
makeFeatureToggle(tr(T("Tagih sewa", "Collect rent")), "Sewa")
makeFeatureToggle(tr(T("Pindah masuk", "Move in")), "PindahMasuk")
makeFeatureToggle(tr(T("Gabung nongkrong", "Join hangouts")), "Nongkrong")
makeFeatureToggle(tr(T("Antar paket", "Deliver packages")), "Paket")
makeFeatureToggle(tr(T("Buang sampah", "Take out trash")), "Sampah")
makeFeatureToggle(tr(T("Bersihkan kotoran", "Clean messes")), "Bersih")
makeFeatureToggle(tr(T("Bangun kamar", "Build rooms")), "Bangun")
makeFeatureToggle(tr(T("Beli fasilitas", "Buy facilities")), "Fasilitas")
makeFeatureToggle(tr(T("Upgrade petak utama", "Upgrade main plot")), "Petak")

local mainStatusPara = FiturSec:AddParagraph({
    Title = "Status Fitur",
    Content = "Belum ada aktivitas",
})

-- ==========================================
-- TAB: PELAMAR
-- ==========================================
local PelamarTab = Window:AddTab({ Name = "Pelamar", Icon = "lucide:user-check" })

local PelamarSec = PelamarTab:AddSection("Pelamar", true, "lucide:user-check")

PelamarSec:AddToggle({
    Title = "Terima / tolak otomatis",
    Default = data.flags.Pelamar,
    Callback = function(v)
        data.flags.Pelamar = v
        save()
        if not v then
            setFeatureStatus("Pelamar", "OFF")
        else
            setFeatureStatus("Pelamar", "Aktif — menunggu pelamar")
        end
    end,
})

local pelamarStatus = PelamarSec:AddParagraph({
    Title = "Status Pelamar",
    Content = "Menunggu data...",
})

local pelamarInfo = PelamarSec:AddParagraph({
    Title = "Info Pelamar",
    Content = "-",
})

-- ==========================================
-- TAB: KAMAR
-- ==========================================
local KamarTab = Window:AddTab({ Name = "Kamar", Icon = "lucide:door-open" })

local KamarSec = KamarTab:AddSection("Set kosan", true, "lucide:home")

KamarSec:AddDropdown({
    Title = "Cara ke kamar",
    Options = { tr(MOVE_NAMES[1]), tr(MOVE_NAMES[2]), tr(MOVE_NAMES[3]) },
    Default = tr(MOVE_NAMES[data.opts.move]),
    Callback = function(v)
        for i, m in ipairs(MOVE_NAMES) do
            if tr(m) == v then data.opts.move = i break end
        end
        save()
    end,
})

local plotPara = KamarSec:AddParagraph({ Title = "Kost", Content = "Belum dipilih" })

local roomRows = {}
local function destroyRoomRows()
    for _, row in ipairs(roomRows) do
        if row.frame then pcall(function() row.frame:Destroy() end) end
    end
    table.clear(roomRows)
end

function rebuildRoomRows()
    destroyRoomRows()
    plotPara:SetContent(findPlot() and ("Kost: " .. plot.model.Name)
        or "Kost belum terdeteksi: berdiri di kost lalu tunggu / lakukan aksi")

    local ids = sortedIds()
    if #ids == 0 then
        local p = KamarSec:AddParagraph({ Title = "Kamar", Content = "Belum ada data kamar. Lakukan 1 aksi di game." })
        table.insert(roomRows, { frame = p._frame })
        return
    end

    for _, id in ipairs(ids) do
        local tenant = tenantOf(id)
        local about = "Kosong"
        if tenant then
            about = tostring(tenant.Name)
            if tenant.Due then about = about .. " | jatuh tempo" end
            if tenant.Broken then about = about .. " | " .. tr(word(tenant.Broken)) end
        end
        local spotInfo = data.spotsRel[tostring(id)] and " (ikut kost)"
            or (hasSpot(id) and " (sesi ini)" or " (belum disimpan)")

        local para = KamarSec:AddParagraph({
            Title = "Kamar " .. id .. spotInfo,
            Content = about,
        })
        table.insert(roomRows, { frame = para._frame })

        local saveBtn = KamarSec:AddButton({
            Title = "Simpan posisi kamar " .. id,
            Callback = function()
                local ok, follows = saveSpot(id)
                note(not ok and T("Karakter tidak ada", "No character")
                    or follows and T("Kamar " .. id .. " disimpan, ikut pindah kalau kost pindah", "Room " .. id .. " saved, follows your plot")
                    or T("Kamar " .. id .. " disimpan untuk sesi ini saja", "Room " .. id .. " saved for this session only"), ok)
                Notify("Kamar " .. id, ok and (follows and "Disimpan (ikut kost)" or "Disimpan (sesi ini)")
                    or "Gagal: karakter tidak ada", 3)
                task.defer(rebuildRoomRows)
            end,
        })
        table.insert(roomRows, { frame = saveBtn })

        local goBtn = KamarSec:AddButton({
            Title = "Pergi ke kamar " .. id,
            Callback = function()
                if not hasSpot(id) then
                    Notify("Kamar " .. id, "Posisi belum disimpan", 3)
                    return
                end
                table.insert(jobs, function() goTo(id) end)
                Notify("Kamar " .. id, "Berangkat...", 2)
            end,
        })
        table.insert(roomRows, { frame = goBtn })
    end
end

rebuildRoomRows()

local lastRoomSig = ""
task.spawn(function()
    while running do
        task.wait(3)
        pcall(function()
            local ids = sortedIds()
            local sig = table.concat(ids, ",")
            for _, id in ipairs(ids) do
                local t = tenantOf(id)
                if t then
                    sig = sig .. "|" .. tostring(t.Name) .. tostring(t.Due) .. tostring(t.Broken)
                end
            end
            if sig ~= lastRoomSig then
                lastRoomSig = sig
                rebuildRoomRows()
            end
        end)
        pcall(function()
            plotPara:SetContent(findPlot() and ("Kost: " .. plot.model.Name)
                or "Kost belum terdeteksi: berdiri di kost lalu tunggu / lakukan aksi")
        end)
    end
end)

-- ==========================================
-- TAB: BANGUN
-- ==========================================
local BangunTab = Window:AddTab({ Name = "Bangun", Icon = "lucide:hammer" })

local BangunSec = BangunTab:AddSection("Bangun & Fasilitas", true, "lucide:hammer")

BangunSec:AddSlider({
    Title = "Sisakan uang (+upgrade)",
    Min = 0, Max = 5000000, Step = 100000, Default = data.opts.reserve,
    Callback = function(v)
        data.opts.reserve = v
        save()
    end,
})

BangunSec:AddToggle({
    Title = tr(T("Bangun kamar", "Build rooms")),
    Default = data.flags.Bangun,
    Callback = function(v)
        data.flags.Bangun = v
        save()
        if not v then setFeatureStatus("Bangun", "OFF") else setFeatureStatus("Bangun", "Aktif — menunggu giliran") end
    end,
})

BangunSec:AddToggle({
    Title = tr(T("Beli fasilitas", "Buy facilities")),
    Default = data.flags.Fasilitas,
    Callback = function(v)
        data.flags.Fasilitas = v
        save()
        if not v then setFeatureStatus("Fasilitas", "OFF") else setFeatureStatus("Fasilitas", "Aktif — menunggu giliran") end
    end,
})

BangunSec:AddToggle({
    Title = tr(T("Upgrade petak utama", "Upgrade main plot")),
    Default = data.flags.Petak,
    Callback = function(v)
        data.flags.Petak = v
        save()
        if not v then setFeatureStatus("Petak", "OFF") else setFeatureStatus("Petak", "Aktif — menunggu giliran") end
    end,
})

-- ==========================================
-- TAB: UPGRADE
-- ==========================================
local UpgradeTab = Window:AddTab({ Name = "Upgrade", Icon = "lucide:trending-up" })

local UpgradeSec = UpgradeTab:AddSection("Upgrade Otomatis", true, "lucide:trending-up")

UpgradeSec:AddToggle({
    Title = "Upgrade otomatis (item yang dicentang)",
    Default = data.opts.autoUpgrade,
    Callback = function(v)
        data.opts.autoUpgrade = v
        save()
    end,
})

UpgradeSec:AddSlider({
    Title = "Target level",
    Min = 1, Max = 10, Step = 1, Default = data.opts.target,
    Callback = function(v)
        data.opts.target = v
        save()
    end,
})

UpgradeSec:AddDropdown({
    Title = "Kamar",
    Options = { "Semua" },
    Default = "Semua",
    Callback = function(v)
        if v == "Semua" then data.opts.room = 0
        else data.opts.room = tonumber(v) or 0 end
        save()
    end,
})

for _, item in ipairs(ITEMS) do
    UpgradeSec:AddToggle({
        Title = tr(word(item)) .. " (Upgrade)",
        Default = data.upgradeItems[item] == true,
        Callback = function(v)
            data.upgradeItems[item] = v or nil
            save()
        end,
    })
end

-- ==========================================
-- TAB: UTILITY
-- ==========================================
local UtilityTab = Window:AddTab({ Name = "Utility", Icon = "lucide:wrench" })

-- Speed
local speedValue, speedEnabled = 16, false
local function ApplySpeed()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildWhichIsA("Humanoid")
    if hum then hum.WalkSpeed = speedEnabled and speedValue or 16 end
end

local SpeedSection = UtilityTab:AddSection("Speed Hack", true, "lucide:zap")
SpeedSection:AddToggle({
    Title = "Speed Hack",
    Default = false,
    Callback = function(v) speedEnabled = v; ApplySpeed(); Notify("Speed", v and "ON" or "OFF", 2) end,
})
SpeedSection:AddSlider({
    Title = "WalkSpeed",
    Min = 16, Max = 200, Step = 1, Default = 16,
    Callback = function(v) speedValue = v; if speedEnabled then ApplySpeed() end end,
})
LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid"); task.wait(0.5)
    if speedEnabled then ApplySpeed() end
end)

-- No Clip
local noclipActive = false
local NoclipSection = UtilityTab:AddSection("No Clip", false, "lucide:ghost")
NoclipSection:AddToggle({
    Title = "No Clip",
    Default = false,
    Callback = function(v) noclipActive = v end,
})
table.insert(connections, RunService.Stepped:Connect(function()
    if noclipActive then
        local char = LocalPlayer.Character
        if char then
            for _, v in pairs(char:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end
end))

-- Fly
local flyActive = false
local flySpeed = 50
local flyGyro, flyVelocity
local renderConnection, inputBeganConnection, inputEndedConnection, diedConnection
local flyKeys = { W = false, A = false, S = false, D = false, Up = false, Down = false }

local function ResetFlyKeys() for key in pairs(flyKeys) do flyKeys[key] = false end end
local function DisconnectFlyConnections()
    if renderConnection then renderConnection:Disconnect() renderConnection = nil end
    if inputBeganConnection then inputBeganConnection:Disconnect() inputBeganConnection = nil end
    if inputEndedConnection then inputEndedConnection:Disconnect() inputEndedConnection = nil end
    if diedConnection then diedConnection:Disconnect() diedConnection = nil end
end

local function StopFly()
    flyActive = false
    DisconnectFlyConnections()
    ResetFlyKeys()
    if flyGyro then flyGyro:Destroy() flyGyro = nil end
    if flyVelocity then flyVelocity:Destroy() flyVelocity = nil end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if humanoid then humanoid.PlatformStand = false humanoid.AutoRotate = true end
    if root then root.AssemblyLinearVelocity = Vector3.zero root.AssemblyAngularVelocity = Vector3.zero end
end

local function StartFly()
    if flyActive then return end
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildWhichIsA("Humanoid")
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not character or not humanoid or not root then return end
    DisconnectFlyConnections()
    ResetFlyKeys()
    flyActive = true
    humanoid.PlatformStand = true
    humanoid.AutoRotate = false
    flyGyro = Instance.new("BodyGyro")
    flyGyro.Name = "ClientAntiGravTorque"
    flyGyro.P = 90000
    flyGyro.D = 1000
    flyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyGyro.CFrame = root.CFrame
    flyGyro.Parent = root
    flyVelocity = Instance.new("BodyVelocity")
    flyVelocity.Name = "ClientMoveForce"
    flyVelocity.P = 1500
    flyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyVelocity.Velocity = Vector3.zero
    flyVelocity.Parent = root
    inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gp)
        if gp or not flyActive then return end
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyKeys.W = true
        elseif k == Enum.KeyCode.A then flyKeys.A = true
        elseif k == Enum.KeyCode.S then flyKeys.S = true
        elseif k == Enum.KeyCode.D then flyKeys.D = true
        elseif k == Enum.KeyCode.Space or k == Enum.KeyCode.E then flyKeys.Up = true
        elseif k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.RightControl or k == Enum.KeyCode.C or k == Enum.KeyCode.Q then flyKeys.Down = true end
    end)
    inputEndedConnection = UserInputService.InputEnded:Connect(function(input)
        local k = input.KeyCode
        if k == Enum.KeyCode.W then flyKeys.W = false
        elseif k == Enum.KeyCode.A then flyKeys.A = false
        elseif k == Enum.KeyCode.S then flyKeys.S = false
        elseif k == Enum.KeyCode.D then flyKeys.D = false
        elseif k == Enum.KeyCode.Space or k == Enum.KeyCode.E then flyKeys.Up = false
        elseif k == Enum.KeyCode.LeftControl or k == Enum.KeyCode.RightControl or k == Enum.KeyCode.C or k == Enum.KeyCode.Q then flyKeys.Down = false end
    end)
    diedConnection = humanoid.Died:Connect(function() StopFly() end)
    renderConnection = RunService.RenderStepped:Connect(function()
        if not flyActive then return end
        if not character.Parent or humanoid.Health <= 0 then StopFly() return end
        local camera = workspace.CurrentCamera
        if not camera or not flyGyro or not flyVelocity then return end
        local fwd = camera.CFrame.LookVector
        local right = camera.CFrame.RightVector
        local mv = Vector3.zero
        local kb = flyKeys.W or flyKeys.A or flyKeys.S or flyKeys.D
        if kb then
            if flyKeys.W then mv += fwd end
            if flyKeys.S then mv -= fwd end
            if flyKeys.A then mv -= right end
            if flyKeys.D then mv += right end
        else
            local md = humanoid.MoveDirection
            if md.Magnitude > 0.05 then
                local f = Vector3.new(fwd.X, 0, fwd.Z)
                local r = Vector3.new(right.X, 0, right.Z)
                if f.Magnitude > 0.001 then f = f.Unit end
                if r.Magnitude > 0.001 then r = r.Unit end
                mv += fwd * md:Dot(f) + right * md:Dot(r)
            end
        end
        if flyKeys.Up then mv += Vector3.new(0, 1, 0) end
        if flyKeys.Down then mv -= Vector3.new(0, 1, 0) end
        flyVelocity.Velocity = mv.Magnitude > 0.05 and mv.Unit * flySpeed or Vector3.zero
        flyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + fwd, camera.CFrame.UpVector)
    end)
    Notify("Fly", "Enabled", 2)
end

local FlySection = UtilityTab:AddSection("Fly", false, "lucide:plane")
FlySection:AddToggle({
    Title = "Fly",
    Default = false,
    Callback = function(v) if v then StartFly() else StopFly() end end,
})
FlySection:AddSlider({
    Title = "Fly Speed",
    Min = 10, Max = 300, Step = 5, Default = 50,
    Callback = function(v) flySpeed = v end,
})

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

local AntiLagSection = UtilityTab:AddSection("Anti Lag", false, "lucide:zap")
AntiLagSection:AddToggle({
    Title = "Anti Lag",
    Default = false,
    Callback = function(v)
        if v then ApplyAntiLag(); Notify("Anti Lag", "ON", 2)
        else ResetAntiLag(); Notify("Anti Lag", "OFF", 2) end
    end,
})

-- Anti AFK
local antiAFKConn = nil
local AntiAFKSection = UtilityTab:AddSection("Anti AFK", false, "lucide:clock")
AntiAFKSection:AddToggle({
    Title = "Anti-AFK",
    Default = false,
    Callback = function(v)
        if v then
            if not antiAFKConn then
                antiAFKConn = LocalPlayer.Idled:Connect(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end
        else
            if antiAFKConn then antiAFKConn:Disconnect() antiAFKConn = nil end
        end
    end,
})

-- Anti Staff
local staffKeywords = { "admin", "mod", "owner", "creator", "dev", "staff", "manager", "helper" }
local antiStaffEnabled, antiStaffConn = false, nil
local function CheckStaff()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local n = (p.Name .. " " .. p.DisplayName):lower()
            for _, k in ipairs(staffKeywords) do
                if n:find("%f[%w]" .. k .. "%f[%W]") then return true, p.Name, k end
            end
        end
    end
    return false
end

local AntiStaffSection = UtilityTab:AddSection("Anti Staff", false, "lucide:shield")
AntiStaffSection:AddToggle({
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
                            task.wait(1)
                            TeleportService:Teleport(game.PlaceId, LocalPlayer)
                        end
                    end
                end)
            end
        else
            if antiStaffConn then antiStaffConn:Disconnect() antiStaffConn = nil end
        end
    end,
})

-- ==========================================
-- START LOOP
-- ==========================================
-- Loop UI umum (0.5s)
task.spawn(function()
    while running do
        task.wait(0.5)

        -- Stats
        pcall(function()
            local cash = state.cash and ("Rp " .. tostring(math.floor(state.cash))) or "-"
            local inc = "Rp " .. tostring(math.floor(session.income or 0))
            statsParagraph:SetContent(string.format(
                "Cash: %s | Income: %s | Done: %d\nLevel: %s | Rep: %s | Waiting: %s | Rooms: %d",
                cash, inc, session.done,
                tostring(state.level or "-"), tostring(state.reputation or "-"),
                tostring(state.waiting), #sortedIds()
            ))
        end)

        -- Status per fitur (Main)
        pcall(function()
            local lines = {}
            local order = {
                "Maling", "Tur", "Perbaikan", "Sewa", "Pelamar",
                "PindahMasuk", "Nongkrong", "Paket", "Sampah", "Bersih",
                "Bangun", "Fasilitas", "Petak",
            }
            for _, key in ipairs(order) do
                local flagOn = data.flags[key]
                local st = featureStatus[key] or "idle"
                local prefix = flagOn and "[ON]" or "[--]"
                table.insert(lines, string.format("%s %s: %s", prefix, key, st))
            end
            mainStatusPara:SetContent(table.concat(lines, "\n"))
        end)

        -- Info pelamar detail
        pcall(function()
            local lines = {}
            if pelamarState.applicantName then
                table.insert(lines, "Nama: " .. pelamarState.applicantName)
                if pelamarState.applicantJob then
                    table.insert(lines, "Kerja: " .. tostring(pelamarState.applicantJob))
                end
                if pelamarState.applicantCity then
                    table.insert(lines, "Kota: " .. tostring(pelamarState.applicantCity))
                end
                if pelamarState.applicantNumber then
                    table.insert(lines, "No. Kartu: " .. tostring(pelamarState.applicantNumber))
                end
            end
            if pelamarState.answers.Work then
                table.insert(lines, "Jawaban Kerja: " .. tostring(pelamarState.answers.Work))
            end
            if pelamarState.answers.Move then
                table.insert(lines, "Jawaban Pindah: " .. tostring(pelamarState.answers.Move))
            end
            if pelamarState.verdict then
                local v = pelamarState.verdict == "accept" and "TERIMA"
                    or pelamarState.verdict == "reject" and "TOLAK"
                    or "CEK MANUAL"
                table.insert(lines, "Saran: " .. v)
            end
            if pelamarState.reasons and #pelamarState.reasons > 0 then
                table.insert(lines, "Alasan tolak:")
                for _, why in ipairs(pelamarState.reasons) do
                    table.insert(lines, "  - " .. tostring(why.id or why))
                end
            end
            if pelamarState.unsure and #pelamarState.unsure > 0 then
                table.insert(lines, "Ragu:")
                for _, why in ipairs(pelamarState.unsure) do
                    table.insert(lines, "  ? " .. tostring(why.id or why))
                end
            end
            if #lines == 0 then lines = { "-" } end
            pelamarInfo:SetContent(table.concat(lines, "\n"))
        end)
    end
end)


task.spawn(function()
    while running do
        task.wait(0.5)

        if flags_placeholder then end

        local active = data.flags.Pelamar
        local waiting = state.waiting

        -- Update status pelamar
        if active and waiting then
            if pending then
                if pending.sent then
                    -- sudah di-decide, tunggu server
                    if pelamarState.phase ~= "done" then
                        pelamarState.phase = "deciding"
                        pelamarState.phaseText = "Menunggu hasil dari server..."
                    end
                else
                    -- pending ada tapi belum di-sent — plan() harus decide
                    if pelamarState.phase == "idle" or pelamarState.phase == "done" then
                        pelamarState.phase = "judging"
                        pelamarState.phaseText = "Menganalisis kartu..."
                    end
                    -- paksa tick jalan biar decide dipanggil
                    wake = true
                end
            else
                -- tidak ada pending — harus callApplicant
                if pelamarState.phase == "idle" or pelamarState.phase == "done" or pelamarState.phase == "skipped" then
                    pelamarState.phase = "calling"
                    pelamarState.phaseText = "Memanggil pelamar (Next)..."
                end
                -- paksa tick jalan biar callApplicant dipanggil
                wake = true
            end
        elseif active and not waiting then
            if pelamarState.phase ~= "done" then
                pelamarState.phase = "idle"
                pelamarState.phaseText = "Menunggu pelamar"
            end
        elseif not active then
            pelamarState.phase = "idle"
            pelamarState.phaseText = "OFF"
        end

        -- Update status paragraph
        pcall(function()
            pelamarStatus:SetContent(pelamarState.phaseText)
        end)

        -- Update status fitur di tab Main
        if active then
            if waiting then
                if pending then
                    setFeatureStatus("Pelamar", "Pelamar ada — " .. pelamarState.phaseText)
                else
                    setFeatureStatus("Pelamar", "Pelamar ada — memanggil...")
                end
            else
                setFeatureStatus("Pelamar", "Menunggu pelamar")
            end
        else
            setFeatureStatus("Pelamar", "OFF")
        end
    end
end)

table.insert(connections, Changed.OnClientEvent:Connect(merge))

env.KostAuto = {
    stop = function()
        running = false
        catching = false
        if antiLagConn then antiLagConn:Disconnect() end
        if antiAFKConn then antiAFKConn:Disconnect() end
        if antiStaffConn then antiStaffConn:Disconnect() end
        pcall(StopFly)
        save()
        for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        pcall(function() Library:Cleanup() end)
    end,
    state = state, data = data, merge = merge, judge = judge, plan = plan,
    featureStatus = featureStatus, pelamarState = pelamarState,
}

-- ==========================================
-- WAJIB: INIT
-- ==========================================
Library:Init()

Notify("Cookies Hub", "juragan_kost v" .. VERSION .. " loaded", 4)