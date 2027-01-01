local Players          = game:GetService("Players")
local CoreGui          = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local HttpService      = game:GetService("HttpService")
local TextService      = game:GetService("TextService")
local GuiService       = game:GetService("GuiService")
local RunService       = game:GetService("RunService")
local u2, v2, rgb = UDim2.new, Vector2.new, Color3.fromRGB
local colors = {
    primary    = rgb(74, 158, 255),
    success    = rgb(34, 197, 94),
    danger     = rgb(220, 50, 50),
    bg1        = rgb(6, 10, 30),
    bg2        = rgb(11, 18, 46),
    bg3        = rgb(20, 32, 76),
    bg4        = rgb(32, 50, 108),
    text       = rgb(236, 246, 255),
    textDim    = rgb(170, 200, 238),
    textDimmer = rgb(116, 148, 196),
    border     = rgb(44, 78, 150),
    reset      = rgb(60, 120, 230),
}
local isMobile    = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local WINDOW_SIZE = isMobile and v2(420, 280) or v2(560, 360)
local MIN_SIZE    = isMobile and v2(380, 250) or v2(440, 300)
local MAX_SIZE    = isMobile and v2(800, 600) or v2(1100, 760)
local SIDEBAR_W, HEADER_H, TOPBAR_H, SECTION_H = 120, 34, 28, 30
local PANEL_T, SECTION_T = 0.1, 0.3
local FONT = { title = 15, header = 12, normal = 11, small = 10 }
local BOLD, MEDIUM, REGULAR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham
local LEFT = Enum.TextXAlignment.Left
local TEXT_DEFAULTS = { BorderSizePixel = 0, BackgroundTransparency = 1, Font = BOLD, TextSize = FONT.small, TextColor3 = colors.text }
local DEFAULTS = {
    Frame          = { BorderSizePixel = 0 },
    ScrollingFrame = { BorderSizePixel = 0, BackgroundTransparency = 1, ScrollBarThickness = 0, CanvasSize = u2(0, 0, 0, 0) },
    ImageLabel     = { BorderSizePixel = 0, BackgroundTransparency = 1 },
    ImageButton    = { BorderSizePixel = 0, AutoButtonColor = false },
    TextLabel      = { TextXAlignment = LEFT },
    TextButton     = { Text = "", AutoButtonColor = false },
    TextBox        = { Text = "", TextXAlignment = LEFT, ClearTextOnFocus = false, PlaceholderColor3 = colors.textDimmer },
}
for class, props in pairs(DEFAULTS) do
    if class:find("^Text") then
        for k, v in pairs(TEXT_DEFAULTS) do props[k] = v end
    end
end
-- Setiap elemen yang memakai warna dari `colors` dicatat di sini, supaya bisa diwarnai ulang saat ganti tema.
local themed = {}
-- Fungsi yang dipanggil tiap tick tema Rainbow untuk mewarnai elemen yang warnanya berubah saat state berubah (mis. toggle ON).
local accentRefreshers = {}
local function colorKeyOf(value)
    for key, c in pairs(colors) do
        if c == value then return key end
    end
end
-- ===== Bahasa (EN / ID) =====
-- Teks bisa dikasih sebagai tabel { EN = "...", ID = "..." } atau function yang mengembalikan itu.
local LANG = "EN"
local i18nBound = setmetatable({}, { __mode = "k" }) -- instance -> { Text = spec, ... }
local i18nRefresh = {}                               -- fungsi yang dipanggil saat bahasa ganti
local function L(spec)
    if type(spec) == "function" then spec = spec() end
    if type(spec) ~= "table" then return spec end
    return spec[LANG] or spec.EN or spec[1] or ""
end
local function plain(spec)
    if type(spec) == "function" then spec = spec() end
    if type(spec) == "table" then return spec.EN or spec[1] or "" end
    return spec
end
local function bindText(inst, prop, spec)
    if type(spec) == "table" or type(spec) == "function" then
        i18nBound[inst] = i18nBound[inst] or {}
        i18nBound[inst][prop] = spec
    end
    inst[prop] = L(spec)
end
local function searchKey(spec)
    local extra = type(spec) == "table" and (" " .. tostring(spec.ID or "")) or ""
    return (tostring(plain(spec) or "") .. extra):lower()
end

local function new(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(DEFAULTS[class] or {}) do inst[k] = v end
    for k, v in pairs(props) do
        if k ~= "Parent" then
            if (k == "Text" or k == "PlaceholderText") and (type(v) == "table" or type(v) == "function") then
                bindText(inst, k, v)
            else
                inst[k] = v
            end
        end
    end
    for _, child in ipairs(children or {}) do child.Parent = inst end
    inst.Parent = props.Parent
    for k, v in pairs(props) do
        if k ~= "Parent" and typeof(v) == "Color3" then
            local key = colorKeyOf(v)
            if key then table.insert(themed, { inst = inst, prop = k, key = key }) end
        end
    end
    return inst
end
local function corner(radius)
    return new("UICorner", { CornerRadius = radius and UDim.new(0, radius) or UDim.new(1, 0) })
end
local function stroke(color, transparency, thickness)
    return new("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Color = color or colors.border, Transparency = transparency or 0.4, Thickness = thickness or 1,
    })
end
local function fadeEnds(rotation)
    return new("UIGradient", {
        Rotation = rotation or 0,
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
        }),
    })
end
local function cancelThread(thread)
    if thread then pcall(task.cancel, thread) end
end
-- Build pacing: work is measured from the start of the current frame (frameId is bumped every
-- RenderStepped), so one long step still counts toward the budget instead of resetting it.
local BUILD_BUDGET_MIN, BUILD_BUDGET_MAX = 0.008, 0.045
local buildBudget = BUILD_BUDGET_MIN
local frameId, buildFrame, buildStart = 0, -1, 0
local function paceBuild()
    local now = os.clock()
    if buildFrame ~= frameId then
        buildFrame, buildStart = frameId, now
        return
    end
    if now - buildStart < buildBudget or not coroutine.isyieldable() then return end
    local waited = task.wait()
    buildBudget = math.clamp(waited, BUILD_BUDGET_MIN, BUILD_BUDGET_MAX)
    buildFrame, buildStart = frameId, os.clock()
end
local function safeCall(context, fn, ...)
    if not fn then return true end
    local ok, err = pcall(fn, ...)
    if not ok then warn(("[XyGUI] %s error: %s"):format(context, tostring(err))) end
    return ok
end
local function fireCallback(context, fn, ...)
    if fn then task.spawn(safeCall, context, fn, ...) end
end
local function isPress(input)
    local t = input.UserInputType
    return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch
end
local function onHover(guiObject, enter, leave)
    if isMobile then return end
    guiObject.MouseEnter:Connect(enter)
    guiObject.MouseLeave:Connect(leave)
end
local function getGuiParent()
    local ok, hidden = pcall(function() return gethui and gethui() end)
    if ok and typeof(hidden) == "Instance" then return hidden end
    local probe = Instance.new("ScreenGui")
    local canUseCore = pcall(function() probe.Parent = CoreGui end)
    probe:Destroy()
    if canUseCore then return CoreGui end
    while not Players.LocalPlayer do task.wait() end   
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function getScreenSize(gui)
    local size = gui.AbsoluteSize
    if size.X < 100 and workspace.CurrentCamera then size = workspace.CurrentCamera.ViewportSize end
    return size.X < 100 and v2(1920, 1080) or size
end
local function toKey(title)
    return (tostring(plain(title)):gsub("[%s%.]+", "_"))
end
local function textHeight(text, size, font, width)
    if text == "" then return 0 end
    return math.ceil(TextService:GetTextSize(text, size, font, v2(width, 10000)).Y)
end
local function formatRichText(text)
    if type(text) == "number" then text = tostring(text) end
    if type(text) ~= "string" or text == "" then return "" end
    return (text:gsub('<font color="rgb%s*%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)">', function(r, g, b)
        local function clamp(n) return math.clamp(math.floor(tonumber(n) or 0), 0, 255) end
        return ('<font color="#%02X%02X%02X">'):format(clamp(r), clamp(g), clamp(b))
    end))
end
local function deepCopy(value, seen)
    if type(value) ~= "table" then return value end
    seen = seen or {}
    if seen[value] then return seen[value] end
    local copy = {}
    seen[value] = copy
    for k, v in pairs(value) do copy[deepCopy(k, seen)] = deepCopy(v, seen) end
    return copy
end
local function isList(t)
    if type(t) ~= "table" then return false end
    for k in pairs(t) do
        if type(k) ~= "number" then return false end
    end
    return true
end
local function mergeTables(target, source)
    for k, v in pairs(source) do
        if type(v) == "table" and type(target[k]) == "table" and not isList(v) and not isList(target[k]) then
            mergeTables(target[k], v)
        else
            target[k] = deepCopy(v)
        end
    end
end
local Library = {
    flags         = {},
    pages         = {},
    ConfigSystem  = {},
    _navButtons   = {},
    _connections  = {},
    _searchIndex  = {},
    _staleParagraphs = {},
    _dirtyParagraphs = {},
    _connSeq      = 0,
    _initialized  = false,
}
function Library:AddConnection(name, connection)
    local old = self._connections[name]
    if old then pcall(function() old:Disconnect() end) end
    self._connections[name] = connection
    return connection
end
function Library:_nextConnId()
    self._connSeq = self._connSeq + 1
    return self._connSeq
end
local CONFIG_FOLDER = "Xy_Configs"
local LEGACY_FILE   = CONFIG_FOLDER .. "/Xy_config.json"
local LEGACY_BACKUP = CONFIG_FOLDER .. "/Xy_config.backup.json"
local COMPONENT_PREFIXES = { "Toggles", "Dropdowns", "MultiDropdowns", "Inputs", "Colors", "Keybinds" }
local Config        = Library.ConfigSystem
local CurrentConfig, DefaultConfig = {}, {}
local CallbackRegistry = {}
local isDirty, saveThread, lastSaveError = false, nil, nil
local configId, migratedFromLegacy = nil, false
local function resolveConfigId()
    if configId then return configId end
    local id = game.GameId
    if not id or id == 0 then id = game.PlaceId end
    return tostring(id)
end
-- Config yang sedang dipakai. nil = file default (memakai nama file asli, jadi config lama tetap terbaca).
local activeProfile = nil
local PROFILE_PREFIX = "config_"
local function idPart()
    return (resolveConfigId():gsub("[^%w_%-]", "_"))
end
local function configFile()
    if activeProfile then
        return ("%s/%s%s__%s.json"):format(CONFIG_FOLDER, PROFILE_PREFIX, idPart(), activeProfile)
    end
    return ("%s/config_%s.json"):format(CONFIG_FOLDER, idPart())
end
local function readJson(path)
    local exists = false
    local ok, data = pcall(function()
        exists = isfile(path)
        if not exists then return nil end
        local raw = readfile(path)
        return raw ~= "" and HttpService:JSONDecode(raw) or nil
    end)
    return ok and type(data) == "table" and data or nil, exists
end
function Config.SetConfigId(id)
    configId = id ~= nil and tostring(id) or nil
end
function Config.GetFileName()
    return configFile()
end
function Config.SetDefaults(defaults)
    DefaultConfig = deepCopy(defaults or {})
end
function Config.Save()
    return pcall(function()
        if isfolder and makefolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(configFile(), HttpService:JSONEncode(CurrentConfig))
    end)
end
local function takeLegacyConfig()
    local legacy = readJson(LEGACY_FILE)
    if not legacy then return nil end
    pcall(function()
        writefile(LEGACY_BACKUP, readfile(LEGACY_FILE))
        delfile(LEGACY_FILE)
    end)
    return legacy
end
-- ---------------------------------------------------------------------
-- Profile: beberapa set setting per game, bisa dipindah, dibuat, dan dihapus.
-- ---------------------------------------------------------------------
local function safeProfileName(name)
    return (tostring(name or ""):gsub("[^%w_%-]", "_")):sub(1, 32)
end
local function profileMetaFile()
    return ("%s/active_%s.json"):format(CONFIG_FOLDER, idPart())
end
local function readProfileMeta()
    local data = readJson(profileMetaFile())
    local name = data and data.active
    activeProfile = (type(name) == "string" and name ~= "" and name ~= "default") and name or nil
end
local function writeProfileMeta()
    pcall(function()
        if isfolder and makefolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        writefile(profileMetaFile(), HttpService:JSONEncode({ active = activeProfile or "default" }))
    end)
end
function Config.GetProfile()
    return activeProfile or "default"
end
function Config.ListProfiles()
    local names = {}
    local ok, files = pcall(function()
        if type(listfiles) ~= "function" or type(isfolder) ~= "function" or not isfolder(CONFIG_FOLDER) then
            return {}
        end
        return listfiles(CONFIG_FOLDER)
    end)
    if ok and type(files) == "table" then
        local prefix = PROFILE_PREFIX .. idPart() .. "__"
        for _, path in ipairs(files) do
            local base = tostring(path):match("([^/\\]+)$") or tostring(path)
            if base:sub(1, #prefix) == prefix and base:sub(-5) == ".json" then
                names[#names + 1] = base:sub(#prefix + 1, -6)
            end
        end
    end
    table.sort(names)
    table.insert(names, 1, "default")
    return names
end
function Config.SwitchProfile(name)
    local target
    if name ~= nil and name ~= "default" then
        target = safeProfileName(name)
        if target == "" then return false end
    end
    if target == activeProfile then return true end
    Config.Save() -- simpan profile yang sedang dipakai sebelum pindah
    isDirty = false
    cancelThread(saveThread)
    saveThread = nil
    activeProfile = target
    writeProfileMeta()
    Config.Load()
    return true
end
function Config.CreateProfile(name)
    local target = safeProfileName(name)
    if target == "" or target == "default" then
        return false, "Nama profile tidak valid."
    end
    for _, existing in ipairs(Config.ListProfiles()) do
        if existing == target then
            return false, "Profile itu sudah ada."
        end
    end
    Config.Save()
    activeProfile = target
    writeProfileMeta()
    return Config.Save() -- isi profile baru = setting yang sedang aktif
end
function Config.DeleteProfile(name)
    local target = safeProfileName(name)
    if target == "" or target == "default" then
        return false, "Profile default tidak bisa dihapus."
    end
    if activeProfile == target then
        Config.SwitchProfile("default")
    end
    pcall(function()
        local path = ("%s/%s%s__%s.json"):format(CONFIG_FOLDER, PROFILE_PREFIX, idPart(), target)
        if isfile(path) then delfile(path) end
    end)
    return true
end
-- Simpan setting yang sedang aktif ke file config tertentu. Tidak mengubah config yang sedang dipakai,
-- kecuali kalau nama yang dipilih memang config aktif.
function Config.SaveTo(name)
    local target = safeProfileName(name)
    if target == "" then
        return false, "Nama config tidak valid."
    end
    local wanted = target ~= "default" and target or nil
    if wanted == activeProfile then
        return Config.Save()
    end
    return pcall(function()
        if isfolder and makefolder and not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        local path = wanted and ("%s/%s%s__%s.json"):format(CONFIG_FOLDER, PROFILE_PREFIX, idPart(), wanted)
            or ("%s/config_%s.json"):format(CONFIG_FOLDER, idPart())
        writefile(path, HttpService:JSONEncode(CurrentConfig))
    end)
end
-- Buat file config baru dari setting sekarang. Nama yang sudah ada ditolak.
function Config.CreateFile(name)
    local target = safeProfileName(name)
    if target == "" then
        return false, "Nama file tidak valid."
    end
    for _, existing in ipairs(Config.ListProfiles()) do
        if existing == target then
            return false, "Nama '" .. target .. "' sudah ada."
        end
    end
    local ok, err = Config.SaveTo(target)
    if not ok then
        return false, tostring(err)
    end
    return true, target
end
-- Hapus file config apa pun, termasuk default. Kalau yang dihapus sedang dipakai, pindah ke default.
function Config.DeleteFile(name)
    local target = nil
    if name ~= nil and name ~= "default" then
        target = safeProfileName(name)
        if target == "" then
            return false, "Nama file tidak valid."
        end
    end
    local path = target and ("%s/%s%s__%s.json"):format(CONFIG_FOLDER, PROFILE_PREFIX, idPart(), target)
        or ("%s/config_%s.json"):format(CONFIG_FOLDER, idPart())
    local wasActive = target == activeProfile
    pcall(function()
        if isfile(path) then delfile(path) end
    end)
    if wasActive then
        isDirty = false
        cancelThread(saveThread)
        saveThread = nil
        activeProfile = nil
        writeProfileMeta()
        Config.Load()
    end
    return true
end

function Config.Load()
    CurrentConfig = deepCopy(DefaultConfig)
    migratedFromLegacy = false
    readProfileMeta()
    local loaded, exists = readJson(configFile())
    if not loaded and not exists and not activeProfile then
        loaded = takeLegacyConfig()
        migratedFromLegacy = loaded ~= nil
    end
    if loaded then
        mergeTables(CurrentConfig, loaded)
    elseif exists then
        warn("[XyGUI] File config tidak bisa dibaca, sementara memakai nilai default.")
    end
    return CurrentConfig
end
local function pruneLegacyKeys()
    if not migratedFromLegacy then return end
    migratedFromLegacy = false
    for _, prefix in ipairs(COMPONENT_PREFIXES) do
        local group = CurrentConfig[prefix]
        if type(group) == "table" then
            for key in pairs(group) do
                if not CallbackRegistry[prefix .. "." .. tostring(key)] then group[key] = nil end
            end
        end
    end
    Config.Save()
end
local function readPath(root, path)
    local value = root
    for key in path:gmatch("[^.]+") do
        if type(value) ~= "table" then return nil end
        value = value[key]
    end
    return value
end
function Config.Get(path, default)
    if not path then return default end
    local value = readPath(CurrentConfig, path)
    if value == nil then return default end
    return value
end
function Config.Set(path, value)
    if not path then return end
    local keys = {}
    for key in path:gmatch("[^.]+") do keys[#keys + 1] = key end
    if #keys == 0 then return end
    local target = CurrentConfig
    for i = 1, #keys - 1 do
        if type(target[keys[i]]) ~= "table" then target[keys[i]] = {} end
        target = target[keys[i]]
    end
    target[keys[#keys]] = value
end
function Config.Reset()
    CurrentConfig = deepCopy(DefaultConfig)
    Config.Save()
end
function Config.Delete()
    isDirty = false
    cancelThread(saveThread)
    saveThread = nil
    pcall(function()
        if isfile(configFile()) then delfile(configFile()) end
    end)
end
local function autoSaveOn() return _G.XyAutoSaveEnabled ~= false end
local function saveNow()
    cancelThread(saveThread)
    saveThread = nil
    isDirty = false
    return Config.Save()
end
local function markDirty()
    isDirty = true
    if saveThread or not autoSaveOn() then return end
    saveThread = task.delay(2, function()
        saveThread = nil
        if not isDirty or not autoSaveOn() then return end
        isDirty = false
        local ok, err = Config.Save()
        if not ok and err ~= lastSaveError then
            warn("[XyGUI] Config gagal disimpan: " .. tostring(err))
        end
        lastSaveError = not ok and err or nil
    end)
end
local function sameValue(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then return a == b end
    if #a ~= #b then return false end
    for i = 1, #a do
        if a[i] ~= b[i] then return false end
    end
    return true
end
local function saveValue(path, value)
    if not path or sameValue(Config.Get(path), value) then return end
    Config.Set(path, value)
    markDirty()
end
local function shouldFireOnLoad(kind, value)
    return kind ~= "toggle" or value == true
end
local function registerCallback(path, callback, kind, default, updateVisual)
    if not path then return end
    if CallbackRegistry[path] then
        warn(("[XyGUI] Judul komponen duplikat -> config '%s' dipakai lebih dari sekali; nilainya akan saling menimpa. Pakai judul yang unik."):format(path))
    end
    CallbackRegistry[path] = { path = path, callback = callback, kind = kind, default = default, updateVisual = updateVisual }
    if Library._initialized then
        local value = Config.Get(path, default)
        if updateVisual then safeCall("updateVisual @" .. path, updateVisual, value) end
        if shouldFireOnLoad(kind, value) then fireCallback("callback @" .. path, callback, value) end
    end
end
local function executeConfigCallbacks()
    local entries = {}
    for _, entry in pairs(CallbackRegistry) do entries[#entries + 1] = entry end
    for _, entry in ipairs(entries) do
        if entry.updateVisual then
            safeCall("updateVisual @" .. entry.path, entry.updateVisual, Config.Get(entry.path, entry.default))
            paceBuild()
        end
    end
    for _, wantToggle in ipairs({ false, true }) do
        for _, entry in ipairs(entries) do
            local value = Config.Get(entry.path, entry.default)
            if entry.callback and (entry.kind == "toggle") == wantToggle and shouldFireOnLoad(entry.kind, value) then
                fireCallback("callback @" .. entry.path, entry.callback, value)
                paceBuild()
            end
        end
    end
end
local function snapshotConfig()
    local before = {}
    for path, entry in pairs(CallbackRegistry) do before[path] = deepCopy(Config.Get(path, entry.default)) end
    return before
end
local function applyChangedConfig(before)
    local changed = {}
    for path, entry in pairs(CallbackRegistry) do
        local value = Config.Get(path, entry.default)
        if entry.updateVisual then safeCall("updateVisual @" .. path, entry.updateVisual, value) end
        if not sameValue(before[path], value) then changed[#changed + 1] = { entry = entry, value = value } end
    end
    local function rank(item)
        return item.entry.kind ~= "toggle" and 0 or item.value == true and 2 or 1
    end
    table.sort(changed, function(a, b) return rank(a) < rank(b) end)
    for _, item in ipairs(changed) do
        if item.entry.callback then fireCallback("callback @" .. item.entry.path, item.entry.callback, item.value) end
    end
    return #changed
end
function Config.ImportJson(raw)
    raw = type(raw) == "string" and raw:match("^%s*(.-)%s*$") or ""
    if raw == "" then return false, "Kotak JSON masih kosong." end
    local ok, data = pcall(HttpService.JSONDecode, HttpService, raw)
    if not ok or type(data) ~= "table" then return false, "JSON tidak valid, cek lagi formatnya." end
    if isList(data) then return false, "JSON harus berupa object config { ... }." end
    local matched = 0
    for path in pairs(CallbackRegistry) do
        if readPath(data, path) ~= nil then matched = matched + 1 end
    end
    if matched == 0 then return false, "Tidak ada setting yang cocok dengan script ini." end
    local before = snapshotConfig()
    CurrentConfig = deepCopy(DefaultConfig)
    mergeTables(CurrentConfig, data)
    isDirty = false
    cancelThread(saveThread)
    saveThread = nil
    Config.Save()
    return true, matched, applyChangedConfig(before)
end
function Config.ExportJson()
    if next(CurrentConfig) == nil then return "{}" end
    local ok, json = pcall(HttpService.JSONEncode, HttpService, CurrentConfig)
    return ok and json or nil
end
local function copyToClipboard(text)
    local clip = setclipboard or toclipboard or writeclipboard
        or (Clipboard and Clipboard.set) or (clipboard and clipboard.set)
    return clip ~= nil and pcall(clip, text)
end
_G.XyAutoSaveEnabled = true
function _G.XyGetConfigValue(key, default) return Config.Get(key, default) end
local SAVEABLE = { ["nil"] = true, boolean = true, number = true, string = true, table = true }
function _G.XySaveConfigValue(key, value)
    if not SAVEABLE[type(value)] then
        warn(("[XyGUI] SaveConfigValue('%s'): tipe %s tidak bisa disimpan; ubah ke angka/string/tabel dulu."):format(tostring(key), typeof(value)))
        return
    end
    Config.Set(key, value)
    markDirty()
end
function _G.XyGetFullConfig() return CurrentConfig end
function Library:Cleanup()
    if isDirty and autoSaveOn() then saveNow() end
    cancelThread(saveThread)
    saveThread = nil
    cancelThread(self._initWatchdog)
    self._initWatchdog = nil
    for _, conn in pairs(self._connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(self._connections)
    table.clear(CallbackRegistry)
    table.clear(self.flags)
    table.clear(self.pages)
    table.clear(self._navButtons)
    table.clear(self._searchIndex)
    table.clear(self._staleParagraphs)
    table.clear(self._dirtyParagraphs)
    self._gui, self._win, self._currentPage = nil, nil, nil
    self._pageParking, self._dropParking = nil, nil
    self._dropdown, self._openDropdown = nil, nil
    self._pendingWindow = nil
    self._connSeq = 0
    self._initialized = false
    self:_resetNotify()
end
local DRAG_THRESHOLD = isMobile and 12 or 6   
local function pixelPosition(guiObject, screen)
    local p = guiObject.Position
    return v2(p.X.Scale * screen.X + p.X.Offset, p.Y.Scale * screen.Y + p.Y.Offset)
end
local DRAG_END = { [Enum.UserInputState.End] = true, [Enum.UserInputState.Cancel] = true }
local function trackDrag(handle, onStart, onMove, onEnd)
    local finishActive
    handle.InputBegan:Connect(function(input)
        if not isPress(input) then return end
        if finishActive then finishActive(true) end
        local startPos, moved, conns = input.Position, false, {}
        local function finish(cancelled)
            if finishActive ~= finish then return end
            finishActive = nil
            for _, conn in ipairs(conns) do conn:Disconnect() end
            if onEnd then onEnd(moved or cancelled) end
        end
        local function cancel() finish(true) end
        finishActive = finish
        if onStart then onStart() end
        conns = {
            UserInputService.InputChanged:Connect(function(i)
                if i ~= input and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
                local delta = i.Position - startPos
                if delta.Magnitude > DRAG_THRESHOLD then moved = true end
                onMove(delta)
            end),
            input.Changed:Connect(function()
                if DRAG_END[input.UserInputState] then finish(false) end
            end),
            UserInputService.InputEnded:Connect(function(i)
                if i == input or (i.UserInputType == input.UserInputType and i.UserInputType ~= Enum.UserInputType.Touch) then
                    finish(false)
                end
            end),
            GuiService.MenuOpened:Connect(cancel),
            UserInputService.WindowFocusReleased:Connect(cancel),
        }
    end)
end
local PAGE_SIZE = u2(1, -12, 1, -(TOPBAR_H + 10))
local function freezePage(frame)
    local size = frame.Parent.AbsoluteSize
    frame.Size = u2(0, math.max(0, size.X - 12), 0, math.max(0, size.Y - (TOPBAR_H + 10)))
end
-- Partikel ringan: sedikit titik kecil yang naik pelan di dalam window.
-- Jumlah dan FPS-nya dibatasi (lebih sedikit di mobile), dan tidak jalan saat window di-minimize.
local PARTICLE_COUNT = isMobile and 8 or 14
local PARTICLE_STEP = 1 / (isMobile and 15 or 20)
local MOON_SIZE = 7 -- pixels; the crescent is drawn from two discs
function Library:_createParticles(win)
    local list = {}
    for i = 1, PARTICLE_COUNT do
        -- Crescent moon: a glowing disc with a dark disc offset on top of it.
        -- The mask uses colors.bg1, so it blends in only where the window is that dark.
        local moon = new("Frame", {
            Parent = win, ZIndex = 20, Active = false, AnchorPoint = v2(0.5, 0.5),
            Size = u2(0, MOON_SIZE, 0, MOON_SIZE), BackgroundTransparency = 1,
        })
        new("Frame", {
            Parent = moon, ZIndex = 20, Active = false, AnchorPoint = v2(0.5, 0.5),
            Position = u2(0.5, 0, 0.5, 0), Size = u2(1, 0, 1, 0),
            BackgroundColor3 = rgb(170, 220, 255), BackgroundTransparency = 0.15,
        }, { corner() })
        new("Frame", {
            Parent = moon, ZIndex = 21, Active = false, AnchorPoint = v2(0.5, 0.5),
            Position = u2(0.5, 2, 0.5, -1), Size = u2(0.85, 0, 0.85, 0),
            BackgroundColor3 = colors.bg1, BackgroundTransparency = 0,
        }, { corner() })
        list[i] = {
            frame = moon, x = math.random(), y = math.random(),
            speed = 0.06 + math.random() * 0.08, phase = math.random() * math.pi * 2,
        }
    end
    local last, clock = os.clock(), 0
    self:AddConnection("particles", RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if now - last < PARTICLE_STEP then return end
        local dt = math.min(now - last, 0.2)
        last = now
        if not win.Visible then return end
        clock = clock + dt
        for _, p in ipairs(list) do
            p.y = p.y - p.speed * dt
            if p.y < -0.05 then
                p.y, p.x = 1.05, math.random()
            end
            p.frame.Position = u2(p.x + math.sin(clock + p.phase) * 0.02, 0, p.y, 0)
        end
    end))
end
function Library:_createWatermark(title)
    if not self._gui then return end
    local label = new("TextLabel", {
        Parent = self._gui, Name = "XyWatermark", ZIndex = 50,
        AnchorPoint = Vector2.new(1, 0), Position = u2(1, -10, 0, 10), Size = u2(0, 280, 0, 20),
        BackgroundColor3 = colors.bg1, BackgroundTransparency = 0.35,
        Font = MEDIUM, TextSize = 12, TextColor3 = colors.text,
        TextXAlignment = Enum.TextXAlignment.Center, Text = "",
    }, { corner(4) })
    local netStats = game:GetService("Stats").Network
    local frames, acc = 0, 0
    self:AddConnection("watermark", game:GetService("RunService").RenderStepped:Connect(function(dt)
        frames = frames + 1
        acc = acc + dt
        if acc >= 0.5 then
            local fps = math.floor(frames / acc + 0.5)
            frames, acc = 0, 0
            local ok, ping = pcall(function()
                return math.floor(netStats.ServerStatsItem["Data Ping"]:GetValue())
            end)
            label.Text = string.format("%s  |  FPS %d  |  Ping %s", title, fps, ok and (ping .. "ms") or "-")
        end
    end))
end

function Library:CreateWindow(config)
    config = config or {}
    local name = config.Name or "XyGUI"
    self:Cleanup()
    self._guiParent = self._guiParent or getGuiParent()
    local existing = self._guiParent:FindFirstChild(name)
    if existing then existing:Destroy() end
    local gui = new("ScreenGui", {
        Name = name, Parent = self._guiParent, IgnoreGuiInset = true, ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147483647,
    })
    self._gui = gui
    gui.Destroying:Connect(function()
        if self._gui == gui then self:Cleanup() end
    end)
    local screen = getScreenSize(gui)
    local minSize = v2(math.min(MIN_SIZE.X, screen.X - 20), math.min(MIN_SIZE.Y, screen.Y - 20))
    local uiScaleValue = math.min(1, (screen.X - 16) / WINDOW_SIZE.X, (screen.Y - 16) / WINDOW_SIZE.Y)
    uiScaleValue = math.max(0.5, uiScaleValue)
    local startW = WINDOW_SIZE.X
    local startH = WINDOW_SIZE.Y
    local win = new("Frame", {
        Parent = gui, ZIndex = 3,
        Size = u2(0, startW, 0, startH), Position = u2(0.5, -startW * uiScaleValue / 2, 0.5, -startH * uiScaleValue / 2),
        BackgroundColor3 = colors.bg1, BackgroundTransparency = PANEL_T,
    }, { corner(7) })
    new("ImageLabel", {
        Parent = win, ZIndex = 3, Name = "Background", Image = "rbxassetid://77830137050016",
        Size = u2(1, 0, 1, 0), BackgroundTransparency = 1, ImageTransparency = 0.5,
        ScaleType = Enum.ScaleType.Crop,
    }, { corner(7) })
    self._win = win
    self._uiScale = new("UIScale", { Parent = win, Scale = uiScaleValue })
    self:_createParticles(win)
    self._sidebar = new("Frame", {
        Parent = win, ZIndex = 4, ClipsDescendants = true, BackgroundTransparency = 1,
        Size = u2(0, SIDEBAR_W, 1, -HEADER_H), Position = u2(0, 0, 0, HEADER_H),
    })
    new("Frame", {
        Parent = self._sidebar, ZIndex = 4, Size = u2(0, 1, 1, 0), Position = u2(1, 0, 0, 0),
        BackgroundColor3 = colors.border, BackgroundTransparency = 0.42,
    })
    self._navContainer = new("ScrollingFrame", {
        Parent = self._sidebar, ZIndex = 5, Size = u2(1, -10, 1, -39), Position = u2(0, 5, 0, 34),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
    local header = new("TextButton", { Parent = win, ZIndex = 5, Size = u2(1, 0, 0, HEADER_H) })
    new("Frame", {
        Parent = header, ZIndex = 5, Size = u2(1, -20, 0, 1), Position = u2(0, 10, 1, -1),
        BackgroundColor3 = colors.border, BackgroundTransparency = 0.62,
    })
    local titleText = config.Title or "Xy"
    local titleW = math.ceil(TextService:GetTextSize(titleText, FONT.title, BOLD, v2(1000, 100)).X)
    local iconX = 12 + titleW + 6
    local sepX = iconX + 16 + 8
    local subX = sepX + 14
    new("TextLabel", {
        Parent = header, ZIndex = 6, Text = titleText, Size = u2(0, titleW + 4, 1, 0), Position = u2(0, 12, 0, 0),
        TextSize = FONT.title, TextColor3 = colors.primary,
    })
    new("ImageLabel", {
        Parent = header, ZIndex = 6, Image = "rbxassetid://71938114737914", ImageColor3 = colors.primary,
        Size = u2(0, 16, 0, 16), Position = u2(0, iconX, 0.5, -8),
    })
    new("Frame", {
        Parent = header, ZIndex = 6, Size = u2(0, 1, 0, 16), Position = u2(0, sepX, 0.5, -8),
        BackgroundColor3 = colors.border, BackgroundTransparency = 0.2,
    })
    local subtitle = new("TextLabel", {
        Parent = header, ZIndex = 6, Text = config.Subtitle or "", Size = u2(1, -(subX + 140), 1, 0), Position = u2(0, subX, 0, 0),
        TextColor3 = colors.textDim, TextTruncate = Enum.TextTruncate.AtEnd,
    })
    local minBtn = new("TextButton", {
        Parent = header, ZIndex = 7, Size = u2(0, 22, 0, 22), Position = u2(1, -56, 0.5, -11),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
    }, { corner(5) })
    new("Frame", {
        Parent = minBtn, ZIndex = 8, AnchorPoint = v2(0.5, 0.5), Position = u2(0.5, 0, 0.5, 0),
        Size = u2(0, 10, 0, 2), BackgroundColor3 = colors.primary,
    }, { corner() })
    local closeBtn = new("TextButton", {
        Parent = header, ZIndex = 7, Size = u2(0, 22, 0, 22), Position = u2(1, -28, 0.5, -11),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
        Text = "X", TextSize = FONT.normal, TextColor3 = colors.danger, AutoButtonColor = true,
    }, { corner(5) })
    closeBtn.MouseButton1Click:Connect(function()
        local gui = self._gui
        if config.OnClose then pcall(config.OnClose) end
        self:Cleanup()
        if gui then pcall(function() gui:Destroy() end) end
    end)
    local discordLink, discordText = "https://discord.gg/jX9eVnreV", "Discord"
    local discordTextW = math.ceil(TextService:GetTextSize(discordText, FONT.small, BOLD, v2(1000, 100)).X)
    local discordW = discordTextW + 42
    subtitle.Size = u2(1, -(subX + 62 + discordW + 8), 1, 0)
    local discordBtn = new("TextButton", {
        Parent = header, ZIndex = 7, Size = u2(0, discordW, 0, 22), Position = u2(1, -(62 + discordW), 0.5, -11),
    })
    new("ImageLabel", {
        Parent = discordBtn, ZIndex = 8, Image = "rbxthumb://type=Asset&id=84640740142415&w=150&h=150",
        ImageColor3 = colors.primary, Size = u2(0, 15, 0, 15), Position = u2(0, 8, 0.5, -7.5),
    })
    new("Frame", {
        Parent = discordBtn, ZIndex = 8, Size = u2(0, 1, 0, 12), Position = u2(0, 28, 0.5, -6),
        BackgroundColor3 = colors.primary, BackgroundTransparency = 0.45,
    }, { fadeEnds(90) })
    new("TextLabel", {
        Parent = discordBtn, ZIndex = 8, Text = discordText, TextColor3 = colors.primary,
        TextTruncate = Enum.TextTruncate.AtEnd, Size = u2(0, discordTextW + 2, 1, 0), Position = u2(0, 33, 0, 0),
    })
    discordBtn.MouseButton1Click:Connect(function()
        if copyToClipboard(discordLink) then
            self:MakeNotify({ Title = "Discord", Description = { EN = "Invite link copied to clipboard!", ID = "Link invite disalin ke clipboard!" } })
        else
            self:MakeNotify({ Title = "Discord", Description = discordLink, Delay = 6 })
        end
    end)
    self._contentBg = new("Frame", {
        Parent = win, ZIndex = 4, ClipsDescendants = true, BackgroundTransparency = 1,
        Size = u2(1, -(SIDEBAR_W + 6), 1, -(HEADER_H + 3)), Position = u2(0, SIDEBAR_W + 3, 0, HEADER_H + 1),
    })
    local parking = new("Frame", { Parent = gui, Name = "Parking", Visible = false, BackgroundTransparency = 1 })
    self._pageParking = parking
    self._dropParking = new("Frame", { Parent = parking, BackgroundTransparency = 1 })
    local resizing = false
    local function syncParking()
        local winSize = win.AbsoluteSize
        self._dropParking.Size = u2(0, 160, 0, math.max(0, winSize.Y - HEADER_H - 16))
    end
    syncParking()
    self._contentBg:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if not resizing then syncParking() end
    end)
    local topBar = new("Frame", {
        Parent = self._contentBg, ZIndex = 5, BackgroundTransparency = 1,
        Size = u2(1, -4, 0, TOPBAR_H), Position = u2(0, 2, 0, 2),
    })
    new("Frame", {
        Parent = topBar, ZIndex = 6, Size = u2(0, 3, 0, 16), Position = u2(0, 0, 0.5, -8),
        BackgroundColor3 = colors.primary,
    }, { corner() })
    self._pageTitle = new("TextLabel", {
        Parent = topBar, ZIndex = 6, Text = "Dashboard", TextSize = FONT.header,
        Size = u2(1, -40, 1, 0), Position = u2(0, 10, 0, 0),
    })
    -- Klik judul page untuk membuka/menutup isi page. Status tiap page diingat.
    self._pageArrow = new("TextLabel", {
        Parent = topBar, ZIndex = 6, Text = "▲", TextColor3 = colors.primary, TextSize = FONT.header,
        TextXAlignment = Enum.TextXAlignment.Center, Size = u2(0, 18, 1, 0), Position = u2(1, -22, 0, 0),
    })
    local pageTitleToggle = new("TextButton", {
        Parent = topBar, ZIndex = 7, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
        Size = u2(1, 0, 1, 0),
    })
    pageTitleToggle.Activated:Connect(function() self:_togglePageCollapsed() end)
    new("Frame", {
        Parent = topBar, ZIndex = 5, Size = u2(1, -10, 0, 1), Position = u2(0, 5, 1, -1),
        BackgroundColor3 = colors.border, BackgroundTransparency = 0.7,
    })
    local dragStart, dragScreen, dragSize
    trackDrag(header, function()
        dragScreen, dragSize = gui.AbsoluteSize, win.AbsoluteSize
        dragStart = pixelPosition(win, dragScreen)
    end, function(delta)
        local x = math.clamp(dragStart.X + delta.X, 80 - dragSize.X, math.max(80 - dragSize.X, dragScreen.X - 80))
        local y = math.clamp(dragStart.Y + delta.Y, 0, math.max(0, dragScreen.Y - HEADER_H))
        win.Position = u2(0, math.floor(x + 0.5), 0, math.floor(y + 0.5))
    end)
    local resizeHandle = new("TextButton", {
        Parent = win, ZIndex = 100, AnchorPoint = v2(1, 1), Size = u2(0, 18, 0, 18), Position = u2(1, 0, 1, 0),
    })
    for _, grip in ipairs({ { -3, -3 }, { -7, -3 }, { -11, -3 }, { -3, -7 }, { -7, -7 }, { -3, -11 } }) do
        new("Frame", {
            Parent = resizeHandle, ZIndex = 101, AnchorPoint = v2(1, 1),
            Size = u2(0, 2, 0, 2), Position = u2(1, grip[1], 1, grip[2]),
            BackgroundColor3 = colors.textDim, BackgroundTransparency = 0.35,
        })
    end
    local sizeStart, frozenPage, frozenW, frozenH
    trackDrag(resizeHandle, function()
        sizeStart, resizing = win.AbsoluteSize, true
        local page = self.pages[self._currentPage]
        frozenPage = page and page.frame
        if frozenPage then
            freezePage(frozenPage)
            frozenW, frozenH = frozenPage.Size.X.Offset, frozenPage.Size.Y.Offset
        end
    end, function(delta)
        local w = math.clamp(sizeStart.X + delta.X, minSize.X, MAX_SIZE.X)
        local h = math.clamp(sizeStart.Y + delta.Y, minSize.Y, MAX_SIZE.Y)
        win.Size = u2(0, w, 0, h)
        if not frozenPage then return end
        local pageW = w - (SIDEBAR_W + 6) - 12
        local pageH = h - (HEADER_H + 3) - (TOPBAR_H + 10)
        if pageW < frozenW or pageH < frozenH then
            frozenW, frozenH = math.max(0, math.min(frozenW, pageW)), math.max(0, math.min(frozenH, pageH))
            frozenPage.Size = u2(0, frozenW, 0, frozenH)
        end
    end, function()
        resizing = false
        syncParking()
        if frozenPage and frozenPage.Visible then frozenPage.Size = PAGE_SIZE end
        frozenPage = nil
    end)
    local icon, iconPos = nil, u2(0, 20, 0, 100)
    minBtn.MouseButton1Click:Connect(function()
        if icon then return end
        win.Visible = false
        icon = new("ImageButton", {
            Parent = gui, ZIndex = 50, Active = true, Size = u2(0, 40, 0, 40), Position = iconPos,
            BackgroundColor3 = colors.bg2, Image = "rbxassetid://88139781014507", ScaleType = Enum.ScaleType.Fit,
        }, { corner(6) })
        local iconStart, iconScreen
        trackDrag(icon, function()
            iconScreen = gui.AbsoluteSize
            iconStart = pixelPosition(icon, iconScreen)
        end, function(delta)
            icon.Position = u2(
                0, math.floor(math.clamp(iconStart.X + delta.X, 0, math.max(0, iconScreen.X - 40)) + 0.5),
                0, math.floor(math.clamp(iconStart.Y + delta.Y, 0, math.max(0, iconScreen.Y - 40)) + 0.5)
            )
        end, function(moved)
            if not icon then return end
            iconPos = icon.Position
            if moved then return end
            icon:Destroy()
            icon = nil
            win.Visible = true
            self:_flushParagraphs()
        end)
    end)
    self._showProfile = config.Profile ~= false
    self:_createSearchBar()
    return self
end
function Library:_createSearchBar()
    -- Kartu profil (avatar + nama) di bawah sidebar; bisa dimatikan dengan Profile = false
    if self._showProfile then
        local me = Players.LocalPlayer
        self._navContainer.Size = u2(1, -10, 1, -91)
        local card = new("Frame", {
            Parent = self._sidebar, Name = "ProfileCard", ZIndex = 6,
            Size = u2(1, -10, 0, 46), Position = u2(0, 5, 1, -51),
            BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
        }, { corner(6) })
        new("ImageLabel", {
            Parent = card, ZIndex = 7, Size = u2(0, 34, 0, 34), Position = u2(0, 6, 0.5, -17),
            BackgroundColor3 = colors.bg3,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(me.UserId) .. "&w=150&h=150",
        }, { corner() })
        new("TextLabel", {
            Parent = card, ZIndex = 7, Text = me.DisplayName, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, TextSize = FONT.small, TextColor3 = colors.text,
            Size = u2(1, -50, 0, 16), Position = u2(0, 46, 0, 8),
        })
        new("TextLabel", {
            Parent = card, ZIndex = 7, Text = "@" .. me.Name, TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd, TextSize = FONT.small, TextColor3 = colors.textDimmer,
            Size = u2(1, -50, 0, 14), Position = u2(0, 46, 0, 24),
        })
        new("Frame", {
            Parent = card, Name = "OnlineDot", ZIndex = 8,
            Size = u2(0, 8, 0, 8), Position = u2(0, 31, 0, 31), BackgroundColor3 = colors.success,
        }, { corner() })
        local clickBtn = new("TextButton", {
            Parent = card, ZIndex = 9, Text = "", AutoButtonColor = false,
            BackgroundTransparency = 1, Size = u2(1, 0, 1, 0),
        })
        clickBtn.MouseButton1Click:Connect(function()
            if typeof(setclipboard) == "function" then setclipboard("@" .. me.Name) end
            self:MakeNotify({ Title = "Profil", Description = "Username @" .. me.Name .. " disalin", Delay = 2 })
        end)
    end

    local SEARCH_W, SEARCH_H = SIDEBAR_W - 12, 22
    local PANEL_W, ROW_H, ROW_GAP, LIST_PAD, MAX_PANEL_H = 230, 32, 2, 4, 200
    local ROW_STRIDE = ROW_H + ROW_GAP
    local POOL_SIZE = math.ceil(MAX_PANEL_H / ROW_STRIDE) + 1
    local container = new("Frame", {
        Parent = self._sidebar, Name = "SearchBar", ZIndex = 7,
        Size = u2(0, SEARCH_W, 0, SEARCH_H), Position = u2(0, 6, 0, 6),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
    }, { corner(5), stroke() })
    new("ImageLabel", {
        Parent = container, ZIndex = 8, Image = "rbxassetid://109869955247116", ImageColor3 = colors.textDimmer,
        Size = u2(0, 14, 0, 14), Position = u2(0, 6, 0.5, -7),
    })
    local searchBox = new("TextBox", {
        Parent = container, ZIndex = 9, PlaceholderText = { EN = "Search feature...", ID = "Cari fitur..." },
        Size = u2(1, -46, 1, 0), Position = u2(0, 26, 0, 0),
    })
    local clearBtn = new("TextButton", {
        Parent = container, ZIndex = 9, Visible = false, Text = "×", TextSize = 14, TextColor3 = colors.textDimmer,
        Size = u2(0, 16, 0, 16), Position = u2(1, -20, 0.5, -8),
    })
    local panel = new("Frame", {
        Parent = self._win, Name = "SearchResults", ZIndex = 60, Visible = false,
        Size = u2(0, PANEL_W, 0, ROW_H + LIST_PAD * 2), Position = u2(0, 6, 0, HEADER_H + SEARCH_H + 9),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = 0.05,
    }, { corner(5), stroke(nil, 0.35) })
    local list = new("ScrollingFrame", {
        Parent = panel, ZIndex = 61, Size = u2(1, -LIST_PAD * 2, 1, -LIST_PAD * 2), Position = u2(0, LIST_PAD, 0, LIST_PAD),
        ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 2,
        ScrollBarImageColor3 = colors.border, ScrollBarImageTransparency = 0.2,
    })
    local emptyLabel = new("TextLabel", {
        Parent = panel, ZIndex = 62, Visible = false, Text = { EN = "No features found", ID = "Fitur tidak ditemukan" }, Font = MEDIUM,
        TextColor3 = colors.textDimmer, TextXAlignment = Enum.TextXAlignment.Center, Size = u2(1, 0, 1, 0),
    })
    local function goToFeature(entry)
        panel.Visible = false
        searchBox.Text = ""
        if entry.pageName then self:_switchPage(entry.pageName) end
        safeCall("search expand", entry.expand)
        task.defer(function()
            local frame = entry.frame
            if not frame or not frame.Parent then return end
            task.wait()   
            local page = self.pages[entry.pageName]
            if page then
                local content = page.content
                local y = frame.AbsolutePosition.Y - content.AbsolutePosition.Y + content.CanvasPosition.Y
                content.CanvasPosition = v2(0, math.max(0, y - 4))
            end
        end)
    end
    local results, rows = {}, {}
    local function setRowHover(row, on)
        row.button.BackgroundTransparency = on and SECTION_T or 1
    end
    local function buildRow()
        local button = new("TextButton", {
            Parent = list, ZIndex = 62, Visible = false, Size = u2(1, -4, 0, ROW_H),
            BackgroundColor3 = colors.bg3, BackgroundTransparency = 1,
        }, { corner(4) })
        local row = { button = button }
        row.name = new("TextLabel", {
            Parent = button, ZIndex = 63, TextTruncate = Enum.TextTruncate.AtEnd,
            Size = u2(1, -16, 0, 14), Position = u2(0, 8, 0, 4),
        })
        row.meta = new("TextLabel", {
            Parent = button, ZIndex = 63, Font = MEDIUM, TextSize = 9, TextColor3 = colors.textDimmer,
            TextTruncate = Enum.TextTruncate.AtEnd, Size = u2(1, -16, 0, 11), Position = u2(0, 8, 0, 18),
        })
        onHover(button, function() setRowHover(row, true) end, function() setRowHover(row, false) end)
        button.MouseButton1Click:Connect(function()
            if row.entry then goToFeature(row.entry) end
        end)
        rows[#rows + 1] = row
    end
    local function renderRows()
        local total = #results
        local first = math.max(1, math.floor(list.CanvasPosition.Y / ROW_STRIDE) + 1)
        while #rows < math.min(total, POOL_SIZE) do buildRow() end
        for i, row in ipairs(rows) do
            local index = first + i - 1
            local entry = results[index]
            if entry then
                if row.entry ~= entry then
                    row.entry = entry
                    row.name.Text = L(entry.name)
                    row.meta.Text = L(entry.sectionTitle) ~= "" and (entry.pageName .. "  ›  " .. L(entry.sectionTitle)) or entry.pageName
                    setRowHover(row, false)
                end
                row.button.Position = u2(0, 0, 0, (index - 1) * ROW_STRIDE)
            else
                row.entry = nil
            end
            row.button.Visible = entry ~= nil
        end
    end
    list:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
        if panel.Visible then renderRows() end
    end)
    local function doSearch(query)
        query = query:lower():match("^%s*(.-)%s*$")
        table.clear(results)
        if query ~= "" then
            local later = {}
            for _, entry in ipairs(self._searchIndex) do
                if not entry.frame or entry.frame.Parent then
                    local at = entry.lname:find(query, 1, true)
                    if at == 1 then
                        results[#results + 1] = entry
                    elseif at then
                        later[#later + 1] = entry
                    end
                end
            end
            table.move(later, 1, #later, #results + 1, results)
        end
        local total = #results
        local canvasH = math.max(0, total * ROW_STRIDE - ROW_GAP)
        list.CanvasSize = u2(0, 0, 0, canvasH)
        list.CanvasPosition = v2(0, 0)
        emptyLabel.Visible = total == 0
        panel.Size = u2(0, PANEL_W, 0, total == 0 and (ROW_H + LIST_PAD * 2) or math.min(canvasH + LIST_PAD * 2, MAX_PANEL_H))
        panel.Visible = query ~= ""
        renderRows()
    end
    local searchThread
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local text = searchBox.Text
        cancelThread(searchThread)
        searchThread = nil
        clearBtn.Visible = text ~= ""
        if text == "" then return doSearch("") end
        searchThread = task.delay(0.1, function()
            searchThread = nil
            doSearch(text)
        end)
    end)
    clearBtn.MouseButton1Click:Connect(function() searchBox.Text = "" end)
    onHover(clearBtn,
        function() clearBtn.TextColor3 = colors.primary end,
        function() clearBtn.TextColor3 = colors.textDimmer end)
end
function Library:CreatePage(name, title, imageId, order)
    if self.pages[name] then
        warn(("[XyGUI] Nama tab duplikat -> '%s'. Tab lama akan tertimpa; pakai nama tab yang unik."):format(tostring(name)))
    end
    local page = new("Frame", {
        Parent = self._contentBg, ZIndex = 5, Visible = false, ClipsDescendants = true, BackgroundTransparency = 1,
        Size = PAGE_SIZE, Position = u2(0, 6, 0, TOPBAR_H + 6),
    })
    freezePage(page)
    local content = new("ScrollingFrame", {
        Parent = page, ZIndex = 5, Size = u2(1, 0, 1, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    }, {
        new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }),
        new("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2), PaddingRight = UDim.new(0, 4) }),
    })
    self.pages[name] = { frame = page, title = title, content = content, sections = {} }
    local btn = new("TextButton", {
        Parent = self._navContainer, ZIndex = 6, LayoutOrder = order or 999,
        Size = u2(1, 0, 0, 28), BackgroundColor3 = colors.bg2, BackgroundTransparency = 1,
    }, { corner(5) })
    self._navButtons[name] = {
        btn = btn,
        indicator = new("Frame", {
            Parent = btn, ZIndex = 7, Visible = false, Size = u2(0, 3, 0, 16), Position = u2(0, 0, 0.5, -8),
            BackgroundColor3 = colors.primary,
        }, { corner() }),
        icon = new("ImageLabel", {
            Parent = btn, ZIndex = 7, Image = imageId or "", ImageColor3 = colors.textDim,
            Size = u2(0, 15, 0, 15), Position = u2(0, 8, 0.5, -7),
        }),
        label = new("TextLabel", {
            Parent = btn, ZIndex = 7, Text = title or name, TextSize = FONT.normal, TextColor3 = colors.textDim,
            Size = u2(1, -35, 1, 0), Position = u2(0, 28, 0, 0),
        }),
    }
    btn.MouseButton1Click:Connect(function() self:_switchPage(name) end)
    return content
end
function Library:SetFirstPage(name, title)
    if title and self.pages[name] then self.pages[name].title = title end
    self:_switchPage(name)
end
function Library:_switchPage(name)
    if self._currentPage == name or not self.pages[name] then return end
    local previous = self.pages[self._currentPage]
    if previous then
        previous.frame.Visible = false
        freezePage(previous.frame)
    end
    self._currentPage = name
    local current = self.pages[name].frame
    current.Size = PAGE_SIZE
    current.Visible = true
    local basePos = u2(0, 6, 0, TOPBAR_H + 6)
    current.Position = u2(0, 18, 0, TOPBAR_H + 6)
    game:GetService("TweenService"):Create(
        current, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = basePos }
    ):Play()
    for pageName, nav in pairs(self._navButtons) do
        local active = pageName == name
        nav.btn.BackgroundTransparency = active and SECTION_T or 1
        nav.icon.ImageColor3 = active and colors.primary or colors.textDim
        nav.label.TextColor3 = active and colors.text or colors.textDim
        nav.indicator.Visible = active
    end
    bindText(self._pageTitle, "Text", self.pages[name].title or name)
    self:_applyPageCollapse()
    for _, onShown in ipairs(self.pages[name].sections) do safeCall("section build", onShown) end
    self:_flushParagraphs()
end
function Library:_applyPageCollapse()
    local page = self.pages[self._currentPage]
    if not page then return end
    local collapsed = page.collapsed == true
    page.content.Visible = not collapsed
    if self._pageArrow then
        self._pageArrow.Text = collapsed and "▼" or "▲"
    end
end
function Library:_togglePageCollapsed()
    local page = self.pages[self._currentPage]
    if not page then return end
    page.collapsed = not page.collapsed
    self:_applyPageCollapse()
    if not page.collapsed then self:_flushParagraphs() end
end
function Library:CreateCategory(parent, title, startOpen, onOpen, icon)
    local frame = new("Frame", {
        Parent = parent, ZIndex = 6, Size = u2(1, 0, 0, SECTION_H),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
    }, {
        corner(4),
        new("UIStroke", { Color = colors.primary, Transparency = 0.5, Thickness = 1 }),
        new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    local header = new("TextButton", {
        Parent = frame, ZIndex = 9, LayoutOrder = 1, Size = u2(1, 0, 0, SECTION_H),
        Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
    })
    local iconImg = Library.resolveIcon(icon)
    local textX = iconImg ~= "" and 30 or 10
    new("TextLabel", {
        Parent = header, ZIndex = 8, Text = title, TextSize = FONT.normal,
        Size = u2(1, -(textX + 32), 1, 0), Position = u2(0, textX, 0, 0),
    })
    if iconImg ~= "" then
        new("ImageLabel", {
            Parent = header, ZIndex = 8, Image = iconImg, ImageColor3 = colors.primary, BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5), Size = u2(0, 14, 0, 14), Position = u2(0, 10, 0.5, 0),
        })
    end
    local arrow = new("TextLabel", {
        Parent = header, ZIndex = 8, Text = "▼", TextColor3 = colors.primary,
        TextXAlignment = Enum.TextXAlignment.Center, Size = u2(0, 18, 1, 0), Position = u2(1, -24, 0, 0),
    })
    local layout = new("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder })
    local content = new("Frame", {
        Parent = frame, ZIndex = 7, LayoutOrder = 2, BackgroundTransparency = 1, ClipsDescendants = true,
        Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    }, {
        new("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }),
        layout,
    })
    local isOpen = startOpen == true
    local activeTween = nil
    local function updateHeight(animate)
        local h = isOpen and (SECTION_H + layout.AbsoluteContentSize.Y + 12) or SECTION_H
        if activeTween then
            activeTween:Cancel()
            activeTween = nil
        end
        if animate then
            frame.ClipsDescendants = true
            activeTween = game:GetService("TweenService"):Create(
                frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                { Size = u2(1, 0, 0, h) })
            activeTween.Completed:Connect(function(status)
                if status == Enum.PlaybackState.Completed then
                    frame.ClipsDescendants = false
                end
            end)
            activeTween:Play()
        else
            frame.Size = u2(1, 0, 0, h)
        end
    end
    local function setOpen(state, animate)
        isOpen = state
        content.Visible = state
        arrow.Text = state and "▲" or "▼"
        if state and onOpen then safeCall("section open", onOpen) end
        updateHeight(animate)
        if state then self:_flushParagraphs() end
    end
    setOpen(isOpen)
    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateHeight)
    header.Activated:Connect(function() setOpen(not isOpen, true) end)
    return content, function()
        if not isOpen then setOpen(true) end
    end
end
function Library:_makeToggle(label, configPath, callback, disableSave, defaultValue)
    local path = not disableSave and configPath or nil
    local flagKey = configPath or label
    local on, track, knob = false, nil, nil
    local function apply(value)
        on = value == true
        self.flags[flagKey] = on
        if not track then return end
        track.BackgroundColor3 = on and colors.primary or colors.bg3
        knob.Position = on and u2(1, -16, 0.5, -7) or u2(0, 2, 0.5, -7)
        knob.BackgroundColor3 = on and colors.text or colors.textDim
    end
    apply(Config.Get(path, defaultValue or false))
    local function build(parent, order)
        local frame = new("Frame", { ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1 })
        new("TextLabel", { Parent = frame, ZIndex = 8, Text = label, Size = u2(1, -45, 1, 0) })
        track = new("Frame", {
            Parent = frame, ZIndex = 8, Size = u2(0, 34, 0, 18), Position = u2(1, -34, 0.5, -9),
            BackgroundColor3 = colors.bg3,
        }, { corner() })
        table.insert(accentRefreshers, function()
            if track and on then track.BackgroundColor3 = colors.primary end
        end)
        knob = new("Frame", {
            Parent = track, ZIndex = 9, Size = u2(0, 14, 0, 14), Position = u2(0, 2, 0.5, -7),
            BackgroundColor3 = colors.textDim,
        }, { corner() })
        local button = new("TextButton", { Parent = track, ZIndex = 10, Size = u2(1, 0, 1, 0) })
        button.MouseButton1Click:Connect(function()
            apply(not on)
            saveValue(path, on)
            fireCallback("toggle '" .. tostring(label) .. "'", callback, on)
        end)
        apply(on)
        frame.Parent = parent
        return frame
    end
    registerCallback(path, callback, "toggle", defaultValue or false, apply)
    return {
        set = function(value)
            apply(value)
            saveValue(path, on)
        end,
        get = function() return on end,
    }, build
end
function Library:CreateToggle(parent, label, configPath, callback, disableSave, defaultValue)
    local toggle, build = self:_makeToggle(label, configPath, callback, disableSave, defaultValue)
    toggle.frame = build(parent)
    return toggle
end
function Library:_initDropdownSystem()
    if self._dropdown then return self._dropdown end
    local overlay = new("Frame", {
        Parent = self._win, Name = "DropdownOverlay", ZIndex = 150, Visible = false, ClipsDescendants = true,
        Size = u2(1, 0, 1, -HEADER_H), Position = u2(0, 0, 0, HEADER_H),
        BackgroundColor3 = colors.bg1, BackgroundTransparency = 0.95,
    })
    local closer = new("TextButton", { Parent = overlay, ZIndex = 151, Size = u2(1, 0, 1, 0) })
    local panel = new("Frame", {
        Parent = overlay, Name = "DropdownPanel", ZIndex = 152, ClipsDescendants = true, AnchorPoint = v2(1, 0.5),
        Size = u2(0, 160, 1, -16), Position = u2(1, -11, 0.5, 0),
        BackgroundColor3 = colors.bg2, BackgroundTransparency = 0.09,
    }, { corner(6), stroke(nil, 0.45) })
    closer.Activated:Connect(function() self:_hideDropdown() end)
    self._dropdown = { overlay = overlay, panel = panel }
    return self._dropdown
end
function Library:_showDropdown(container)
    local dropdown = self:_initDropdownSystem()
    if self._openDropdown and self._openDropdown ~= container then
        self._openDropdown.Visible = false
        self._openDropdown.Parent = self._dropParking
    end
    self._openDropdown = container
    container.Parent = dropdown.panel
    container.Visible = true
    dropdown.overlay.Visible = true
end
function Library:_hideDropdown()
    if self._openDropdown then
        self._openDropdown.Visible = false
        self._openDropdown.Parent = self._dropParking
    end
    self._openDropdown = nil
    if self._dropdown then self._dropdown.overlay.Visible = false end
end
local function normalizeOption(opt)
    local label, value = tostring(opt), opt
    if type(opt) == "table" and opt.Label and opt.Value ~= nil then
        label, value = tostring(opt.Label), opt.Value
    end
    return { label = label, value = value, lower = label:lower() }
end
function Library:_makeDropdown(title, items, configPath, onSelect, uniqueId, defaultValue, isMulti)
    local ROW_H, ROW_GAP, MIN_POOL, MAX_POOL, MAX_LABELS = 26, 3, 12, 48, 3
    local ROW_STRIDE = ROW_H + ROW_GAP
    local defaultText = isMulti and "Select Options" or "Select Option"
    local selectedLabel
    local container, searchBox, scroll
    local function copyValue(v)
        if not isMulti then return v end
        local out = {}
        if type(v) == "table" then
            for i = 1, #v do out[i] = v[i] end
        end
        return out
    end
    local DropdownFunc = { Value = copyValue(Config.Get(configPath, defaultValue)), Options = items or {} }
    local allOptions, filtered, selectedSet, labelByValue = {}, {}, {}, {}
    local rows, lastCanvasH, needsRefresh, searchThread, viewH = {}, nil, false, nil, 0
    local function isOpen() return container ~= nil and self._openDropdown == container end
    local function searchQuery() return searchBox and searchBox.Text:lower() or "" end
    local function emit(value)
        if not onSelect then return end
        if isMulti then
            fireCallback("dropdown '" .. tostring(title) .. "'", onSelect, copyValue(value))
        else
            fireCallback("dropdown '" .. tostring(title) .. "'", onSelect, value ~= nil and tostring(value) or "")
        end
    end
    local function setOptions(list)
        DropdownFunc.Options = table.clone(type(list) == "table" and list or {})
        table.clear(allOptions)
        table.clear(labelByValue)
        for _, opt in ipairs(DropdownFunc.Options) do
            local option = normalizeOption(opt)
            allOptions[#allOptions + 1] = option
            if labelByValue[option.value] == nil then labelByValue[option.value] = option.label end
        end
    end
    local function applyFilter()
        local query = searchQuery()
        table.clear(filtered)
        for _, opt in ipairs(allOptions) do
            if query == "" or opt.lower:find(query, 1, true) then filtered[#filtered + 1] = opt end
        end
    end
    local shownLabel = defaultText
    local function updateSelection()
        table.clear(selectedSet)
        if isMulti then
            for _, v in ipairs(DropdownFunc.Value) do selectedSet[v] = true end
        elseif DropdownFunc.Value ~= nil then
            selectedSet[DropdownFunc.Value] = true
        end
        local text
        if isMulti then
            local labels, count = {}, 0
            for _, v in ipairs(DropdownFunc.Value) do
                if labelByValue[v] then
                    count = count + 1
                    if count <= MAX_LABELS then labels[count] = labelByValue[v] end
                end
            end
            if count > 0 then
                text = table.concat(labels, ", ") .. (count > MAX_LABELS and (" (+%d)"):format(count - MAX_LABELS) or "")
            end
        elseif DropdownFunc.Value ~= nil then
            text = labelByValue[DropdownFunc.Value] or tostring(DropdownFunc.Value)
        end
        text = text or defaultText
        if shownLabel ~= text then
            shownLabel = text
            if selectedLabel then selectedLabel.Text = text end
        end
    end
    local function paintRow(row, opt, force)
        local selected = selectedSet[opt.value] == true
        if not force and row.opt == opt and row.selected == selected then return end
        row.opt, row.selected = opt, selected
        row.choose.Size = selected and u2(0, 3, 0, 16) or u2(0, 0, 0, 0)
        row.frame.BackgroundColor3 = selected and colors.bg3 or colors.bg2
        row.frame.BackgroundTransparency = selected and PANEL_T or 0.5
        row.text.TextColor3 = selected and colors.text or colors.textDim
        row.text.Text = opt.label
    end
    local function onRowClick(row)
        local opt = row.index and filtered[row.index]
        if not opt then return end
        if not isMulti then return DropdownFunc:Set(opt.value) end
        local newList, removed = {}, false
        for _, v in ipairs(DropdownFunc.Value) do
            if v == opt.value then removed = true else newList[#newList + 1] = v end
        end
        if not removed then newList[#newList + 1] = opt.value end
        DropdownFunc:Set(newList)
    end
    local function buildRow()
        local rowFrame = new("Frame", {
            Parent = scroll, ZIndex = 155, Visible = false, Size = u2(1, 0, 0, ROW_H),
            BackgroundColor3 = colors.bg2, BackgroundTransparency = 0.5,
        }, { corner(3) })
        local row = {
            frame = rowFrame,
            text = new("TextLabel", {
                Parent = rowFrame, ZIndex = 156, TextTruncate = Enum.TextTruncate.AtEnd,
                Size = u2(1, -16, 1, 0), Position = u2(0, 8, 0, 0),
            }),
            choose = new("Frame", {
                Parent = rowFrame, ZIndex = 156, AnchorPoint = v2(0, 0.5), Position = u2(0, 2, 0.5, 0),
                Size = u2(0, 0, 0, 0), BackgroundColor3 = colors.primary,
            }, { corner(3) }),
        }
        local button = new("TextButton", { Parent = rowFrame, ZIndex = 157, Size = u2(1, 0, 1, 0) })
        onHover(rowFrame, function()
            if row.index then rowFrame.BackgroundColor3 = colors.bg4 end
        end, function()
            if row.opt then paintRow(row, row.opt, true) end
        end)
        button.Activated:Connect(function() onRowClick(row) end)
        rows[#rows + 1] = row
    end
    local function refreshVisible()
        if #rows == 0 then return end
        if viewH <= 0 then viewH = scroll.AbsoluteSize.Y end
        if viewH <= 0 then
            needsRefresh = true
            return
        end
        needsRefresh = false
        local total = #filtered
        local canvasH = math.max(0, total * ROW_STRIDE - ROW_GAP)
        if lastCanvasH ~= canvasH then
            lastCanvasH = canvasH
            scroll.CanvasSize = u2(0, 0, 0, canvasH)
        end
        local first = math.max(1, math.floor(scroll.CanvasPosition.Y / ROW_STRIDE) + 1)
        local capacity = math.min(math.floor(viewH / ROW_STRIDE) + 2, MAX_POOL)
        while #rows < capacity do buildRow() end
        local last = math.min(total, first + capacity - 1)
        for i, row in ipairs(rows) do
            local index = first + i - 1
            local visible = index <= last
            row.index = visible and index or nil
            if visible then
                local y = (index - 1) * ROW_STRIDE
                if row.y ~= y then
                    row.y = y
                    row.frame.Position = u2(0, 0, 0, y)
                end
                paintRow(row, filtered[index])
            end
            if row.visible ~= visible then
                row.visible = visible
                row.frame.Visible = visible
            end
        end
    end
    local function buildPopup()
        if container then return end
        container = new("Frame", { Parent = self._dropParking, ZIndex = 153, Visible = false, Size = u2(1, 0, 1, 0), BackgroundTransparency = 1 })
        searchBox = new("TextBox", {
            Parent = container, ZIndex = 154, PlaceholderText = "Search...",
            Size = u2(1, -8, 0, 24), Position = u2(0, 4, 0, 4),
            BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
        }, { corner(4), stroke(nil, 0.5), new("UIPadding", { PaddingLeft = UDim.new(0, 8) }) })
        scroll = new("ScrollingFrame", {
            Parent = container, ZIndex = 154, Size = u2(1, -8, 1, -36), Position = u2(0, 4, 0, 32),
        })
        viewH = scroll.AbsoluteSize.Y
        local count = viewH > 0 and math.max(MIN_POOL, math.floor(viewH / ROW_STRIDE) + 2) or MIN_POOL
        for _ = 1, math.min(count, MAX_POOL) do buildRow() end
        scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(refreshVisible)
        scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            viewH = scroll.AbsoluteSize.Y
            if isOpen() then refreshVisible() end
        end)
        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            cancelThread(searchThread)
            searchThread = task.delay(searchBox.Text == "" and 0 or 0.08, function()
                searchThread = nil
                applyFilter()
                scroll.CanvasPosition = v2(0, 0)
                refreshVisible()
            end)
        end)
    end
    local function resetScroll()
        if scroll then scroll.CanvasPosition = v2(0, 0) end
    end
    local function refresh()
        updateSelection()
        if isOpen() then refreshVisible() end
    end
    function DropdownFunc:Set(value)
        DropdownFunc.Value = copyValue(value)
        saveValue(configPath, copyValue(DropdownFunc.Value))
        refresh()
        emit(DropdownFunc.Value)
    end
    function DropdownFunc:SetValue(value) DropdownFunc:Set(value) end
    function DropdownFunc:GetValue() return copyValue(DropdownFunc.Value) end
    function DropdownFunc:Clear()
        setOptions({})
        DropdownFunc.Value = copyValue(nil)
        applyFilter()
        resetScroll()
        refresh()
    end
    function DropdownFunc:AddOption(opt)
        local option = normalizeOption(opt)
        local query = searchQuery()
        table.insert(DropdownFunc.Options, opt)
        allOptions[#allOptions + 1] = option
        if labelByValue[option.value] == nil then labelByValue[option.value] = option.label end
        if query == "" or option.lower:find(query, 1, true) then filtered[#filtered + 1] = option end
        refresh()
    end
    function DropdownFunc:SetValues(list, selecting)
        setOptions(list)
        DropdownFunc.Value = copyValue(selecting)
        saveValue(configPath, copyValue(DropdownFunc.Value))
        applyFilter()
        resetScroll()
        refresh()
        emit(DropdownFunc.Value)
    end
    function DropdownFunc:Refresh(list)
        setOptions(list)
        if isMulti then
            local valid = {}
            for _, v in ipairs(DropdownFunc.Value) do
                if labelByValue[v] ~= nil then valid[#valid + 1] = v end
            end
            DropdownFunc.Value = valid
        elseif DropdownFunc.Value ~= nil and labelByValue[DropdownFunc.Value] == nil then
            DropdownFunc.Value = nil
        end
        saveValue(configPath, copyValue(DropdownFunc.Value))
        applyFilter()
        refresh()
    end
    local function openPopup()
        buildPopup()
        searchBox.Text = ""
        applyFilter()
        scroll.CanvasPosition = v2(0, 0)
        self:_showDropdown(container)
        task.defer(function()
            refreshVisible()
            if needsRefresh then task.defer(refreshVisible) end
        end)
    end
    local function build(parent, order)
        local frame = new("Frame", {
            Name = uniqueId or (isMulti and "MultiDropdown" or "Dropdown"), ZIndex = 7, LayoutOrder = order or 0,
            Size = u2(1, 0, 0, 28), BackgroundTransparency = 1,
        })
        new("TextLabel", {
            Parent = frame, ZIndex = 8, Text = title or (isMulti and "Multi Select" or "Dropdown"), Size = u2(0.5, 0, 1, 0),
        })
        local selectFrame = new("Frame", {
            Parent = frame, ZIndex = 8, AnchorPoint = v2(1, 0.5), Position = u2(1, 0, 0.5, 0), Size = u2(0.48, 0, 0, 22),
            BackgroundColor3 = colors.bg2, BackgroundTransparency = SECTION_T,
        }, { corner(4), stroke(nil, 0.5) })
        selectedLabel = new("TextLabel", {
            Parent = selectFrame, ZIndex = 9, Text = shownLabel, TextColor3 = colors.textDim,
            TextTruncate = Enum.TextTruncate.AtEnd, AnchorPoint = v2(0, 0.5), Position = u2(0, 8, 0.5, 0), Size = u2(1, -24, 1, 0),
        })
        new("ImageLabel", {
            Parent = selectFrame, ZIndex = 9, Image = "rbxassetid://6031091004", ImageColor3 = colors.primary,
            AnchorPoint = v2(1, 0.5), Position = u2(1, -6, 0.5, 0), Size = u2(0, 11, 0, 11),
        })
        local openButton = new("TextButton", { Parent = frame, ZIndex = 10, Size = u2(1, 0, 1, 0) })
        openButton.Activated:Connect(openPopup)
        frame.Parent = parent
        return frame
    end
    setOptions(items)
    applyFilter()
    updateSelection()
    registerCallback(configPath, onSelect and emit, isMulti and "multidropdown" or "dropdown",
        isMulti and (defaultValue or {}) or defaultValue,
        function(value)
            DropdownFunc.Value = copyValue(value)
            refresh()
        end)
    if uniqueId then self.flags[uniqueId] = DropdownFunc end
    return DropdownFunc, build
end
function Library:_createBaseDropdown(parent, title, _imageId, items, configPath, onSelect, uniqueId, defaultValue, isMulti)
    local _, build = self:_makeDropdown(title, items, configPath, onSelect, uniqueId, defaultValue, isMulti)
    return build(parent)
end
function Library:CreateDropdown(parent, title, imageId, items, configPath, onSelect, uniqueId, defaultValue)
    return self:_createBaseDropdown(parent, title, imageId, items, configPath, onSelect, uniqueId, defaultValue, false)
end
function Library:CreateMultiDropdown(parent, title, imageId, items, configPath, onSelect, uniqueId, defaultValues)
    return self:_createBaseDropdown(parent, title, imageId, items, configPath, onSelect, uniqueId, defaultValues, true)
end
local function resolveInput(text)
    text = text == nil and "" or tostring(text)
    if #text > 15 and text:match("^%d+$") then return text end
    local number = tonumber(text)
    if number and number == number and math.abs(number) ~= math.huge then return number end
    return text
end
function Library:_makeInput(label, configPath, defaultValue, callback, placeholder)
    local initial = Config.Get(configPath, defaultValue)
    local text = initial ~= nil and tostring(initial) or ""
    local textBox
    local function setText(value)
        text = value
        if textBox and textBox.Text ~= value then textBox.Text = value end
    end
    local context = "input '" .. tostring(label) .. "'"
    local function commit(raw)
        local value = resolveInput(raw)
        setText(tostring(value))
        saveValue(configPath, value)
        fireCallback(context, callback, value)
    end
    local function build(parent, order)
        local frame = new("Frame", { ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1 })
        new("TextLabel", { Parent = frame, ZIndex = 8, Text = label, Size = u2(0.52, 0, 1, 0) })
        local box = new("Frame", {
            Parent = frame, ZIndex = 8, Size = u2(0.45, 0, 0, 24), Position = u2(0.55, 0, 0.5, -12),
            BackgroundColor3 = colors.bg3, BackgroundTransparency = PANEL_T,
        }, { corner(4) })
        textBox = new("TextBox", {
            Parent = box, ZIndex = 9, TextTruncate = Enum.TextTruncate.AtEnd, Text = text,
            PlaceholderText = (placeholder and placeholder ~= "") and placeholder or "Enter Value",
            Size = u2(1, -16, 1, 0), Position = u2(0, 8, 0, 0),
        })
        textBox.FocusLost:Connect(function() commit(textBox.Text) end)
        frame.Parent = parent
        return frame
    end
    if configPath then
        registerCallback(configPath, callback and function(value)
            callback(resolveInput(value))
        end, "input", defaultValue, function(value)
            if value == nil then value = defaultValue end
            setText(value ~= nil and tostring(value) or "")
        end)
    else
        fireCallback(context, callback, resolveInput(initial))
    end
    return {
        set = commit,
        get = function() return resolveInput(textBox and textBox.Text or text) end,
    }, build
end
local sliderSeq = 0
function Library:_makeSlider(label, configPath, minV, maxV, step, defaultValue, callback)
    local path = configPath
    local lo, hi = tonumber(minV) or 0, tonumber(maxV) or 100
    if hi <= lo then hi = lo + 1 end
    local stepN = tonumber(step) or 1
    local fallback = tonumber(defaultValue) or lo
    local current = fallback
    local track, fill, knob, valueLabel
    local dragging = false
    local function snap(v)
        if stepN > 0 then v = lo + math.floor((v - lo) / stepN + 0.5) * stepN end
        v = math.clamp(v, lo, hi)
        return math.floor(v * 10000 + 0.5) / 10000
    end
    local function apply(value)
        current = snap(tonumber(value) or fallback)
        if not track then return end
        local pct = (current - lo) / (hi - lo)
        fill.Size = u2(pct, 0, 1, 0)
        knob.Position = u2(pct, 0, 0.5, 0)
        if valueLabel and not valueLabel:IsFocused() then
            valueLabel.Text = tostring(current)
        end
    end
    apply(Config.Get(path, fallback))
    local function commit(value)
        apply(value)
        saveValue(path, current)
        fireCallback("slider '" .. tostring(label) .. "'", callback, current)
    end
    local function setFromX(x)
        if not track then return end
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        local pct = math.clamp((x - track.AbsolutePosition.X) / w, 0, 1)
        commit(lo + pct * (hi - lo))
    end
    local function build(parent, order)
        local frame = new("Frame", { ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, 40), BackgroundTransparency = 1 })
        new("TextLabel", { Parent = frame, ZIndex = 8, Text = label, Size = u2(1, -60, 0, 18) })
        valueLabel = new("TextBox", {
            Parent = frame, ZIndex = 8, Text = "", Size = u2(0, 60, 0, 18), Position = u2(1, -60, 0, 0),
            BackgroundTransparency = 1, ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Right,
            TextColor3 = colors.textDim, TextSize = FONT.normal,
        })
        valueLabel.FocusLost:Connect(function()
            local typed = tonumber(valueLabel.Text)
            if typed then
                commit(typed)
            else
                valueLabel.Text = tostring(current)
            end
        end)
        track = new("Frame", {
            Parent = frame, ZIndex = 8, Size = u2(1, -12, 0, 6), Position = u2(0, 6, 0, 26),
            BackgroundColor3 = colors.bg3,
        }, { corner() })
        fill = new("Frame", { Parent = track, ZIndex = 9, Size = u2(0, 0, 1, 0), BackgroundColor3 = colors.primary }, { corner() })
        knob = new("Frame", {
            Parent = track, ZIndex = 10, AnchorPoint = Vector2.new(0.5, 0.5), Size = u2(0, 14, 0, 14),
            Position = u2(0, 0, 0.5, 0), BackgroundColor3 = colors.text,
        }, { corner() })
        local hit = new("TextButton", {
            Parent = track, ZIndex = 11, Text = "", AutoButtonColor = false, BackgroundTransparency = 1,
            Size = u2(1, 16, 0, 24), Position = u2(0, -8, 0, -9),
        })
        hit.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                setFromX(input.Position.X)
            end
        end)
        sliderSeq = sliderSeq + 1
        self:AddConnection("sliderMove" .. sliderSeq, UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                setFromX(input.Position.X)
            end
        end))
        self:AddConnection("sliderEnd" .. sliderSeq, UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
        apply(current)
        frame.Parent = parent
        return frame
    end
    if path then
        registerCallback(path, callback, "slider", fallback, apply)
    end
    return {
        set = function(value) commit(value) end,
        get = function() return current end,
    }, build
end
function Library:CreateInput(parent, label, configPath, defaultValue, callback, placeholder)
    local input, build = self:_makeInput(label, configPath, defaultValue, callback, placeholder)
    input.frame = build(parent)
    return input
end
function Library:CreateButton(parent, label, callback)
    local frame = new("Frame", { Parent = parent, ZIndex = 8, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1 })
    self:_fillButton(frame, label, callback)
    return frame
end
function Library:_fillButton(frame, label, callback, iconName)
    local button = new("TextButton", {
        Parent = frame, ZIndex = 9, Text = label, TextSize = FONT.normal, AutoButtonColor = true,
        Size = u2(1, 0, 1, 0), BackgroundColor3 = colors.bg3, BackgroundTransparency = PANEL_T,
    }, { corner(5) })
    local iconImg = self.resolveIcon(iconName)
    if iconImg ~= "" then
        new("ImageLabel", {
            Parent = button, ZIndex = 10, Image = iconImg, ImageColor3 = colors.textDim, BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5), Size = u2(0, 14, 0, 14), Position = u2(0, 10, 0.5, 0),
        })
    end
    local busy = false
    button.MouseButton1Click:Connect(function()
        if busy then return end
        busy = true
        fireCallback("button '" .. tostring(label) .. "'", callback)
        task.delay(0.1, function() busy = false end)
    end)
    return button
end
function Library:_isOnScreen(frame)
    if self._win and not self._win.Visible then return false end
    local node, root = frame, self._contentBg
    while node and node ~= root do
        if node:IsA("GuiObject") and not node.Visible then return false end
        node = node.Parent
    end
    return node ~= nil
end
function Library:_flushParagraphs()
    for flush in pairs(self._staleParagraphs) do
        flush()
    end
end
local PARAGRAPH_INTERVAL, PARAGRAPH_BUDGET = 0.1, 0.001
function Library:_queueParagraph(flush)
    self._dirtyParagraphs[flush] = true
    if self._paragraphFlushQueued then return end
    self._paragraphFlushQueued = true
    local batch, index
    local function run()
        if not batch then
            batch, index = {}, 1
            for queued in pairs(self._dirtyParagraphs) do batch[#batch + 1] = queued end
            table.clear(self._dirtyParagraphs)
        end
        local deadline = os.clock() + PARAGRAPH_BUDGET
        while index <= #batch do
            if os.clock() > deadline then
                task.delay(0, run)
                return
            end
            batch[index]()
            index = index + 1
        end
        self._paragraphFlushQueued = false
        self._lastParagraphFlush = os.clock()
        local pending = next(self._dirtyParagraphs)
        if pending then self:_queueParagraph(pending) end
    end
    local wait = (self._lastParagraphFlush or 0) + PARAGRAPH_INTERVAL - os.clock()
    if wait > 0 then task.delay(wait, run) else task.defer(run) end
end
function Library:_makeParagraph(config)
    local GAP, PAD_TOP, PAD_BOTTOM, PAD_LEFT, PAD_RIGHT = 3, 7, 8, 10, 10
    local frame
    local labels = {}
    local raw = { title = config.Title, content = config.Content }
    local latest = { title = formatRichText(L(config.Title)), content = formatRichText(L(config.Content)) }
    local shown = { title = "", content = "" }
    local function apply(key)
        local lbl, text, old = labels[key], latest[key], shown[key]
        if old == text then return end
        shown[key] = text
        lbl.Text = text
        if (old == "") ~= (text == "") then lbl.Visible = text ~= "" end
    end
    local function flush()
        if not frame or not frame.Parent then
            self._staleParagraphs[flush] = nil
            return
        end
        if not self:_isOnScreen(frame) then
            self._staleParagraphs[flush] = true
            return
        end
        self._staleParagraphs[flush] = nil
        apply("title")
        apply("content")
    end
    local function resolvedSet(key, spec)
        local resolved = formatRichText(L(spec))
        if latest[key] == resolved then return end
        latest[key] = resolved
        if frame then self:_queueParagraph(flush) end
    end
    local function setText(key, text)
        if raw[key] == text then return end
        raw[key] = text
        resolvedSet(key, text)
    end
    local api = {
        SetTitle = function(_, text) setText("title", text) end,
        SetContent = function(_, text) setText("content", text) end,
        GetTitle = function() return latest.title end,
        GetContent = function() return latest.content end,
    }
    local function build(parent, order)
        frame = new("Frame", {
            ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, PAD_TOP + PAD_BOTTOM + 12), AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = colors.bg3, BackgroundTransparency = 0.35,
        }, { corner(5) })
        local body = new("Frame", {
            Parent = frame, ZIndex = 8, BackgroundTransparency = 1,
            Size = u2(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        }, {
            new("UIPadding", {
                PaddingTop = UDim.new(0, PAD_TOP), PaddingBottom = UDim.new(0, PAD_BOTTOM),
                PaddingLeft = UDim.new(0, PAD_LEFT), PaddingRight = UDim.new(0, PAD_RIGHT),
            }),
            new("UIListLayout", { Padding = UDim.new(0, GAP), SortOrder = Enum.SortOrder.LayoutOrder }),
        })
        local function makeLabel(layoutOrder, font, size, color, minHeight)
            return new("TextLabel", {
                Parent = body, ZIndex = 9, LayoutOrder = layoutOrder, Font = font, TextSize = size, TextColor3 = color,
                TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, RichText = config.RichText ~= false,
                Visible = false, Size = u2(1, 0, 0, minHeight), AutomaticSize = Enum.AutomaticSize.Y,
            })
        end
        labels.title = makeLabel(1, BOLD, FONT.header, colors.text, 15)
        labels.content = makeLabel(2, BOLD, FONT.normal, colors.textDim, 13)
        labels.content.LineHeight = 1.15
        apply("title")
        apply("content")
        api._frame, api._titleLabel, api._contentLabel = frame, labels.title, labels.content
        frame.Parent = parent
        return frame
    end
    local function refresh()
        if frame and frame.Parent == nil then
            i18nRefresh[refresh] = nil
            return
        end
        resolvedSet("title", raw.title)
        resolvedSet("content", raw.content)
    end
    i18nRefresh[refresh] = true
    return api, build
end
function Library:CreateParagraph(parent, config)
    local paragraph, build = self:_makeParagraph(config or {})
    build(parent)
    return paragraph
end
function Library:Init()
    self:Initialize()
end
function Library:Initialize()
    if self._initialized then return end
    self._initialized = true
    cancelThread(self._initWatchdog)
    self._initWatchdog = nil
    if self._pendingWindow then
        safeCall("Config tab", self._createConfigTab, self, self._pendingWindow)
        self._pendingWindow = nil
    end
    pruneLegacyKeys()
    executeConfigCallbacks()
    self:AddConnection("playerRemoving", Players.PlayerRemoving:Connect(function(player)
        if player ~= Players.LocalPlayer or not isDirty or not autoSaveOn() then return end
        saveNow()
    end))
end
local NOTIFY = {
    WIDTH = isMobile and 220 or 250, MARGIN = 14, MAX_QUEUE = 10,
    TEXT_X = 19, PAD_R = 10, PAD_Y = 8, TITLE_H = 14,
    GAP = 0.1,         
    FAST_RATE = 1.6,   
}
NOTIFY.TEXT_W = NOTIFY.WIDTH - NOTIFY.TEXT_X - NOTIFY.PAD_R
function Library:MakeNotify(config)
    config = config or {}
    if not self._gui then return end
    local delay = tonumber(config.Delay)
    if not delay or delay ~= delay then delay = 3 end   
    local item = {
        title   = tostring(L(config.Title or "Notification")),
        desc    = tostring(L(config.Description or "")),
        content = tostring(L(config.Content or "")),
        color   = typeof(config.Color) == "Color3" and config.Color or colors.primary,
        delay   = math.clamp(delay, 1, 60),
        icon    = Library.resolveIcon(config.Icon), -- "" when no icon is given
    }
    item.key = item.title .. "\0" .. item.desc .. "\0" .. item.content
    self._notifQueue = self._notifQueue or {}
    local queue, current = self._notifQueue, self._notifCurrent
    if current and current.key == item.key then
        current.remaining, current.tick = current.total, os.clock()
        return self:_scheduleNotify()
    end
    local last = queue[#queue]
    if last and last.key == item.key then return end
    if #queue >= NOTIFY.MAX_QUEUE then table.remove(queue, 1) end
    queue[#queue + 1] = item
    if current then
        self:_scheduleNotify()   
    else
        self:_showNextNotify()
    end
end
function Library:_resetNotify()
    self._notifGen = (self._notifGen or 0) + 1
    if self._notifQueue then table.clear(self._notifQueue) end
    local state, ui = self._notifCurrent, self._notifUI
    self._notifCurrent, self._notifUI = nil, nil
    if state then cancelThread(state.timer) end
    if ui and ui.gui.Parent then pcall(function() ui.gui:Destroy() end) end
end
function Library:_getNotifyUI()
    local ui = self._notifUI
    if ui and ui.gui.Parent then return ui end
    if not self._gui then return nil end
    local guiName = self._gui.Name .. "_Notify"
    local stale = self._guiParent:FindFirstChild(guiName)
    if stale then stale:Destroy() end
    local midY = NOTIFY.PAD_Y + NOTIFY.TITLE_H / 2
    ui = { hovered = false }
    ui.gui = new("ScreenGui", {
        Name = guiName, Parent = self._guiParent, IgnoreGuiInset = true, ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 2147483647,
    })
    ui.card = new("Frame", {
        Parent = ui.gui, Name = "Card", Active = true, Visible = false, AnchorPoint = v2(1, 1),
        Size = u2(0, NOTIFY.WIDTH, 0, 30), Position = u2(1, -NOTIFY.MARGIN, 1, -NOTIFY.MARGIN),
        BackgroundColor3 = colors.bg1, BackgroundTransparency = PANEL_T,
    }, { corner(7) })
    ui.bar = new("Frame", {
        Parent = ui.card, ZIndex = 2, AnchorPoint = v2(0, 0.5), Size = u2(0, 3, 1, -16), Position = u2(0, 8, 0.5, 0),
        BackgroundColor3 = colors.primary,
    }, { corner() })
    ui.title = new("TextLabel", {
        Parent = ui.card, ZIndex = 2, TextSize = FONT.normal, TextTruncate = Enum.TextTruncate.AtEnd,
        Size = u2(0, NOTIFY.TEXT_W - 36, 0, NOTIFY.TITLE_H), Position = u2(0, NOTIFY.TEXT_X, 0, NOTIFY.PAD_Y),
    })
    ui.icon = new("ImageLabel", {
        Parent = ui.card, ZIndex = 2, Visible = false, BackgroundTransparency = 1, Image = "",
        Size = u2(0, 14, 0, 14), Position = u2(0, NOTIFY.TEXT_X, 0, NOTIFY.PAD_Y),
    })
    local function bodyLabel(font, color)
        return new("TextLabel", {
            Parent = ui.card, ZIndex = 2, Visible = false, Font = font, TextColor3 = color,
            TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
        })
    end
    ui.desc = bodyLabel(MEDIUM, colors.textDim)
    ui.content = bodyLabel(REGULAR, colors.textDimmer)
    ui.queueLabel = new("TextLabel", {
        Parent = ui.card, ZIndex = 2, Visible = false, TextSize = 9, TextColor3 = colors.textDimmer,
        TextXAlignment = Enum.TextXAlignment.Right, AnchorPoint = v2(1, 0.5),
        Size = u2(0, 20, 0, NOTIFY.TITLE_H), Position = u2(1, -26, 0, midY),
    })
    ui.closeBtn = new("TextButton", {
        Parent = ui.card, ZIndex = 3, Text = "×", TextSize = 14, TextColor3 = colors.textDimmer,
        AnchorPoint = v2(1, 0.5), Size = u2(0, 18, 0, 18), Position = u2(1, -6, 0, midY),
    })
    onHover(ui.card, function()
        ui.hovered = true
        self:_scheduleNotify()
    end, function()
        if not ui.hovered then return end
        ui.hovered = false
        self:_scheduleNotify()
    end)
    ui.closeBtn.MouseButton1Click:Connect(function() self:_hideNotify() end)
    onHover(ui.closeBtn,
        function() ui.closeBtn.TextColor3 = colors.text end,
        function() ui.closeBtn.TextColor3 = colors.textDimmer end)
    ui.gui.Destroying:Connect(function()
        if self._notifUI == ui then self:_resetNotify() end
    end)
    self._notifUI = ui
    return ui
end
function Library:_showNextNotify()
    local queue = self._notifQueue
    if self._notifCurrent or not queue or #queue == 0 then return end
    local ui = self:_getNotifyUI()
    if not ui then return table.clear(queue) end
    local item = table.remove(queue, 1)
    local y = NOTIFY.PAD_Y + NOTIFY.TITLE_H
    local function placeBody(lbl, text, font)
        local h = textHeight(text, FONT.small, font, NOTIFY.TEXT_W)
        lbl.Visible = h > 0
        if h == 0 then return end
        lbl.Text = text
        lbl.Size = u2(0, NOTIFY.TEXT_W, 0, h)
        lbl.Position = u2(0, NOTIFY.TEXT_X, 0, y + 2)
        y = y + 2 + h
    end
    ui.title.Text = item.title
    ui.bar.BackgroundColor3 = item.color
    -- Ikon di kiri judul. Judul bergeser ke kanan kalau ada ikon.
    local hasIcon = item.icon ~= ""
    ui.icon.Visible = hasIcon
    ui.icon.Image = item.icon
    ui.icon.ImageColor3 = item.color
    local titleShift = hasIcon and 18 or 0
    ui.title.Position = u2(0, NOTIFY.TEXT_X + titleShift, 0, NOTIFY.PAD_Y)
    ui.title.Size = u2(0, NOTIFY.TEXT_W - 36 - titleShift, 0, NOTIFY.TITLE_H)
    placeBody(ui.desc, item.desc, MEDIUM)
    placeBody(ui.content, item.content, REGULAR)
    ui.card.Size = u2(0, NOTIFY.WIDTH, 0, y + NOTIFY.PAD_Y)
    ui.queueLabel.Visible = false
    ui.hovered = false
    ui.closeBtn.TextColor3 = colors.textDimmer
    self._notifCurrent = { key = item.key, total = item.delay, remaining = item.delay, rate = 0, tick = os.clock() }
    ui.card.Visible = true
    self:_scheduleNotify()
end
function Library:_scheduleNotify()
    local state, ui = self._notifCurrent, self._notifUI
    if not state or not ui then return end
    local now = os.clock()
    state.remaining = state.remaining - (now - state.tick) * state.rate
    state.tick = now
    cancelThread(state.timer)
    state.timer = nil
    local pending = self._notifQueue and #self._notifQueue or 0
    ui.queueLabel.Text = "+" .. pending
    ui.queueLabel.Visible = pending > 0
    if state.remaining <= 0 then return self:_hideNotify() end
    state.rate = ui.hovered and 0 or (pending > 0 and NOTIFY.FAST_RATE or 1)
    if state.rate == 0 then return end
    state.timer = task.delay(state.remaining / state.rate, function()
        state.timer = nil
        if self._notifCurrent == state then self:_hideNotify() end
    end)
end
function Library:_hideNotify()
    local state = self._notifCurrent
    if not state then return end
    self._notifCurrent = nil
    cancelThread(state.timer)
    local ui = self._notifUI
    if ui and ui.gui.Parent then ui.card.Visible = false end
    local gen = self._notifGen
    task.delay(NOTIFY.GAP, function()
        if self._notifGen == gen then self:_showNextNotify() end
    end)
end
local function addConfirmButton(section, title, confirmColor, onConfirm)
    local frame, timeout, armedAt
    local function restore()
        cancelThread(timeout)
        timeout = nil
        local button = frame:FindFirstChildWhichIsA("TextButton")
        if button then button.Text, button.BackgroundColor3 = L(title), colors.bg3 end
    end
    frame = section:AddButton({
        Title = title,
        Callback = function()
            if timeout then
                -- ignore an accidental double tap: confirmation needs a deliberate second press
                if os.clock() - armedAt < 0.4 then return end
                restore()
                return onConfirm()
            end
            local button = frame:FindFirstChildWhichIsA("TextButton")
            if not button then return end
            armedAt = os.clock()
            button.Text, button.BackgroundColor3 = L({ EN = "Click again to confirm!", ID = "Klik lagi untuk konfirmasi!" }), confirmColor
            timeout = task.delay(3, function()
                timeout = nil
                restore()
            end)
        end,
    })
end
function Library:_createConfigTab(window)
    local tab = window:AddTab({ Name = { EN = "Config", ID = "Konfigurasi" }, Icon = "loop" })
    local appearance = tab:AddSection({ EN = "Appearance", ID = "Tampilan" }, true)
    appearance:AddDropdown({
        Title = { EN = "Language", ID = "Bahasa" },
        Options = { { Label = "English", Value = "EN" }, { Label = "Bahasa Indonesia", Value = "ID" } },
        Default = self:GetLanguage(),
        Callback = function(code)
            self:SetLanguage(code)
        end,
    })
    appearance:AddDropdown({
        Title = { EN = "Theme", ID = "Tema" },
        Options = Library.ThemeNames,
        Default = "Xy Night",
        Callback = function(name)
            self:SetTheme(name)
        end,
    })
    tab:AddSection({ EN = "Auto Save", ID = "Simpan otomatis" }):AddToggle({
        Title = { EN = "Auto Save Config", ID = "Simpan config otomatis" },
        Default = true,
        NoSave = true,
        Callback = function(on)
            _G.XyAutoSaveEnabled = on
            if on and isDirty then markDirty() end
            self:MakeNotify({
                Title = { EN = "Auto Save", ID = "Simpan otomatis" },
                Description = on and { EN = "Auto Save enabled", ID = "Simpan otomatis diaktifkan" }
                    or { EN = "Auto Save disabled", ID = "Simpan otomatis dinonaktifkan" },
                Delay = 2,
            })
        end,
    })

    local section = tab:AddSection({ EN = "Config Management", ID = "Manajemen config" }, true)
    local selectedName = Config.GetProfile()
    local function activeText()
        local name = Config.GetProfile()
        return { EN = "Active: " .. name, ID = "Aktif: " .. name }
    end
    local activeLabel = section:AddParagraph({
        Title = { EN = "Active config", ID = "Config aktif" },
        Content = activeText,
    })
    local function syncActive()
        activeLabel:SetContent(function() return activeText() end)
    end
    local fileDropdown
    local refresh
    -- Memilih file di dropdown TIDAK langsung mengubah setting. Setting dipakai setelah tombol Load ditekan.
    fileDropdown = section:AddDropdown({
        Title = { EN = "Select file", ID = "Pilih file" },
        NoSave = true,
        Options = Config.ListProfiles(),
        Default = selectedName,
        Callback = function(name)
            selectedName = name
        end,
    })
    local newName = section:AddInput({
        Title = { EN = "File name", ID = "Nama file" },
        NoSave = true,
        Placeholder = { EN = "empty = use selected file", ID = "kosongkan = pakai file terpilih" },
    })
    refresh = function(selectName)
        if selectName then selectedName = selectName end
        fileDropdown:SetOptions(Config.ListProfiles())
        fileDropdown:SetValue(selectedName)
        syncActive()
    end

    -- Save: kalau Nama File diisi, simpan ke file dengan nama itu. Kalau kosong, simpan ke file terpilih.
    addConfirmButton(section, { EN = "Save Config", ID = "Simpan config" }, colors.primary, function()
        local typed = newName:GetValue()
        local target = (typed and typed ~= "") and typed or selectedName
        local ok, err = Config.SaveTo(target)
        if ok then
            newName:SetValue("")
            refresh(target)
            self:MakeNotify({
                Title = "Config",
                Description = { EN = "Saved to '" .. target .. "'", ID = "Disimpan ke '" .. target .. "'" },
                Color = colors.success, Delay = 2,
            })
        else
            self:MakeNotify({
                Title = "Config",
                Description = err and tostring(err) or { EN = "Failed to save.", ID = "Gagal menyimpan." },
                Color = colors.danger, Delay = 3,
            })
        end
    end)

    addConfirmButton(section, { EN = "Delete Config", ID = "Hapus config" }, colors.danger, function()
        local name = selectedName
        local wasActive = name == Config.GetProfile()
        local before = snapshotConfig()
        Config.DeleteFile(name)
        if wasActive then applyChangedConfig(before) end
        refresh(Config.GetProfile())
        self:MakeNotify({
            Title = "Config",
            Description = { EN = "File '" .. name .. "' deleted.", ID = "File '" .. name .. "' dihapus." },
            Color = colors.danger, Delay = 2,
        })
    end)

    section:AddButton({
        Title = { EN = "Load Config", ID = "Muat config" },
        Callback = function()
            if selectedName == Config.GetProfile() then
                self:MakeNotify({
                    Title = "Config",
                    Description = { EN = "This file is already in use.", ID = "File ini sudah dipakai." },
                    Delay = 2,
                })
                return
            end
            local before = snapshotConfig()
            Config.SwitchProfile(selectedName)
            applyChangedConfig(before)
            refresh()
            self:MakeNotify({
                Title = "Config",
                Description = { EN = "Now using '" .. selectedName .. "'", ID = "Sekarang memakai '" .. selectedName .. "'" },
                Color = colors.success, Delay = 2,
            })
        end,
    })

    -- JSON eksternal: tempel JSON untuk dimuat, atau export setting sekarang.
    local jsonBox = section:AddInput({
        Title = { EN = "External Config JSON", ID = "JSON config eksternal" },
        Placeholder = { EN = "Paste JSON config here", ID = "Tempel JSON config di sini" },
        NoSave = true,
    })
    section:AddButton({
        Title = { EN = "Load External", ID = "Muat eksternal" },
        Callback = function()
            local ok, matched, changed = Config.ImportJson(jsonBox:GetValue())
            if ok then
                self:MakeNotify({
                    Title = "Config",
                    Description = {
                        EN = ("Config loaded! %d settings matched, %d changed."):format(matched, changed),
                        ID = ("Config berhasil dimuat! %d setting cocok, %d berubah."):format(matched, changed),
                    },
                    Color = colors.success, Delay = 3,
                })
            else
                self:MakeNotify({ Title = "Config", Description = matched, Color = colors.danger, Delay = 3 })
            end
        end,
    })
    section:AddButton({
        Title = { EN = "Export Config", ID = "Ekspor config" },
        Callback = function()
            local json = Config.ExportJson()
            if not json then
                return self:MakeNotify({
                    Title = "Config",
                    Description = { EN = "Failed to export config.", ID = "Gagal export config." },
                    Color = colors.danger, Delay = 2,
                })
            end
            jsonBox:SetValue(json)
            if copyToClipboard(json) then
                self:MakeNotify({
                    Title = "Config",
                    Description = { EN = "Config copied to clipboard!", ID = "Config disalin ke clipboard!" },
                    Color = colors.success, Delay = 2,
                })
            else
                self:MakeNotify({
                    Title = "Config",
                    Description = { EN = "Clipboard unavailable, copy from the JSON box.", ID = "Clipboard tidak tersedia, salin manual dari kotak JSON." },
                    Delay = 4,
                })
            end
        end,
    })
end
local ICONS = {
    player    = "rbxassetid://12120698352",
    web       = "rbxassetid://137601480983962",
    bag       = "rbxassetid://8601111810",
    shop      = "rbxassetid://4985385964",
    cart      = "rbxassetid://128874923961846",
    plug      = "rbxassetid://137601480983962",
    settings  = "rbxassetid://70386228443175",
    loop      = "rbxassetid://122032243989747",
    gps       = "rbxassetid://78381660144034",
    compas    = "rbxassetid://125300760963399",
    gamepad   = "rbxassetid://84173963561612",
    boss      = "rbxassetid://13132186360",
    scroll    = "rbxassetid://114127804740858",
    menu      = "rbxassetid://6340513838",
    crosshair = "rbxassetid://12614416478",
    user      = "rbxassetid://108483430622128",
    stat      = "rbxassetid://12094445329",
    eyes      = "rbxassetid://14321059114",
    sword     = "rbxassetid://82472368671405",
    discord   = "rbxassetid://94434236999817",
    star      = "rbxassetid://107005941750079",
    skeleton  = "rbxassetid://17313330026",
    payment   = "rbxassetid://18747025078",
    scan      = "rbxassetid://109869955247116",
    alert     = "rbxassetid://73186275216515",
    question  = "rbxassetid://17510196486",
    idea      = "rbxassetid://16833255748",
    strom     = "rbxassetid://13321880293",
    water     = "rbxassetid://100076212630732",
    dcs       = "rbxassetid://15310731934",
    start     = "rbxassetid://108886429866687",
    next      = "rbxassetid://12662718374",
    rod       = "rbxassetid://103247953194129",
    fish      = "rbxassetid://97167558235554",
    send      = "rbxassetid://122775063389583",
    home      = "rbxassetid://86450224791749",
}
-- Icon: nama di ICONS, "lucide:nama" / nama Lucide (map diambil sekali saat dibutuhkan), atau rbxassetid:// langsung
local LUCIDE_URL = "https://raw.githubusercontent.com/coconut0661-spec/cookies-hub/main/library/cookies-lucide.lua"
local LUCIDE = nil
local LUCIDE_RETRY_AT, LUCIDE_WARNED = 0, false
local function resolveIcon(name)
    if type(name) ~= "string" or name == "" then return "" end
    if name:find("^rbxassetid://") then return name end
    local key = (name:gsub("^lucide:", ""):lower())
    if ICONS[key] then return ICONS[key] end
    if not LUCIDE and os.clock() >= LUCIDE_RETRY_AT then
        local ok, map = pcall(function() return loadstring(game:HttpGet(LUCIDE_URL))() end)
        if ok and type(map) == "table" then
            LUCIDE = map
        else
            LUCIDE_RETRY_AT = os.clock() + 30
            if not LUCIDE_WARNED then
                LUCIDE_WARNED = true
                warn("[XyGUI] Gagal memuat icon Lucide dari " .. LUCIDE_URL .. ". Icon di luar daftar bawaan tidak akan tampil.")
            end
        end
    end
    return (LUCIDE or {})[key] or ""
end
Library.resolveIcon = resolveIcon
local function configPath(prefix, title)
    local path = prefix .. toKey(title)
    local legacy = prefix .. tostring(plain(title)):gsub("%s+", "_")
    if legacy ~= path and Config.Get(path) == nil and Config.Get(legacy) ~= nil then
        Config.Set(path, Config.Get(legacy))
    end
    return path
end
local LAZY_FIELDS = { _frame = true, _titleLabel = true, _contentLabel = true }
local function lazyHandle(handle, ensure)
    return setmetatable(handle, {
        __index = function(t, k)
            if LAZY_FIELDS[k] then
                ensure()
                return rawget(t, k)
            end
        end,
    })
end
local function createSection(lib, page, tabName, sectionTitle, isOpen, noHeader, icon)
    local Section = { _library = lib, _layoutOrder = 0 }
    local queue, materialized, opened = {}, false, false
    local function materialize()
        if materialized then return end
        materialized = true
        for i = 1, #queue do
            safeCall("build '" .. tostring(plain(sectionTitle)) .. "'", queue[i])
            paceBuild()
        end
        table.clear(queue)
    end
    local function tryMaterialize()
        if opened and lib._currentPage == tabName then materialize() end
    end
    local container, expand
    if noHeader then
        container, expand = page, function() end
        opened = true
    else
        container, expand = lib:CreateCategory(page, sectionTitle, isOpen, function()
            opened = true
            tryMaterialize()
        end, icon)
    end
    Section._container = container
    local pageInfo = lib.pages[tabName]
    if pageInfo then table.insert(pageInfo.sections, tryMaterialize) end
    local function add(name, build, onBuilt, eagerFrame)
        Section._layoutOrder = Section._layoutOrder + 1
        local order = Section._layoutOrder
        local entry
        if name then
            entry = {
                name = name, lname = searchKey(name), frame = eagerFrame,
                pageName = tabName, sectionTitle = sectionTitle, expand = expand,
            }
            table.insert(lib._searchIndex, entry)
        end
        if eagerFrame then
            eagerFrame.LayoutOrder = order
            eagerFrame.Parent = container
        end
        local frame
        local function ensure()
            if frame then return frame end
            frame = build(container, order)
            if entry then entry.frame = frame end
            if onBuilt then onBuilt(frame) end
            return frame
        end
        if materialized then ensure() else queue[#queue + 1] = ensure end
        paceBuild()
        return ensure
    end
    function Section:AddToggle(cfg)
        cfg = cfg or {}
        local title, callback = cfg.Title or "Toggle", cfg.Callback
        if cfg.Notify == true then
            local inner = callback
            callback = function(v)
                if inner then inner(v) end
                if Library._initialized then
                    lib:MakeNotify({ Title = title, Description = v and "ON" or "OFF", Delay = 2 })
                end
            end
        end
        local path = not cfg.NoSave and configPath("Toggles.", title) or nil
        local toggle, build = lib:_makeToggle(title, path, callback, cfg.NoSave, cfg.Default or false)
        add(title, build)
        return {
            SetValue = function(_, value)
                toggle.set(value)
                fireCallback("toggle '" .. tostring(title) .. "'", callback, toggle.get())
            end,
            GetValue = function() return toggle.get() end,
        }
    end
    function Section:AddDropdown(cfg)
        cfg = cfg or {}
        local title, options = cfg.Title or "Dropdown", cfg.Options or {}
        local id = toKey(title)
        local path = not cfg.NoSave and configPath(cfg.Multi and "MultiDropdowns." or "Dropdowns.", title) or nil
        local dropdown, build = lib:_makeDropdown(title, options, path, cfg.Callback, id, cfg.Default, cfg.Multi == true)
        add(title, build)
        -- .Value is read live so it stays correct after UI picks, Reset to Default and JSON import
        return setmetatable({
            _options = options,
            SetOptions = function(self, list)
                self._options = list
                dropdown:Refresh(list)
            end,
            GetOptions = function(self) return self._options end,
            SetValue = function(_, value) dropdown:SetValue(value) end,
            GetValue = function() return dropdown:GetValue() end,
        }, {
            __index = function(_, k)
                if k == "Value" then return dropdown:GetValue() end
            end,
        })
    end
    function Section:AddSlider(cfg)
        cfg = cfg or {}
        local title, callback = cfg.Title or "Slider", cfg.Callback
        local path = not cfg.NoSave and configPath("Sliders.", title) or nil
        local slider, build = lib:_makeSlider(title, path, cfg.Min, cfg.Max, cfg.Step, cfg.Default, callback)
        add(title, build)
        return {
            SetValue = function(_, value) slider.set(value) end,
            GetValue = function() return slider.get() end,
        }
    end
    function Section:AddInput(cfg)
        cfg = cfg or {}
        local title = cfg.Title or "Input"
        local path = not cfg.NoSave and configPath("Inputs.", title) or nil
        local input, build = lib:_makeInput(title, path, cfg.Default or "", cfg.Callback, cfg.Placeholder)
        local handle = {
            SetValue = function(_, value) input.set(value) end,
            GetValue = function() return input.get() end,
        }
        local ensure = add(title, build, function(frame) rawset(handle, "_frame", frame) end)
        return lazyHandle(handle, ensure)
    end
    function Section:AddButton(cfg)
        cfg = cfg or {}
        local title = cfg.Title or "Button"
        local frame = new("Frame", { ZIndex = 8, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1 })
        add(title, function()
            lib:_fillButton(frame, title, cfg.Callback, cfg.Icon)
            return frame
        end, nil, frame)
        return frame
    end
    -- Geser pointer (mouse/sentuh) di atas sebuah elemen: onPoint dipanggil saat ditekan dan saat digeser.
    local function pointerDrag(element, onPoint)
        element.InputBegan:Connect(function(input)
            local t = input.UserInputType
            if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
            onPoint(input.Position)
            local moveConn, endConn
            moveConn = UserInputService.InputChanged:Connect(function(i)
                local mt = i.UserInputType
                if mt == Enum.UserInputType.MouseMovement or mt == Enum.UserInputType.Touch then
                    onPoint(i.Position)
                end
            end)
            endConn = UserInputService.InputEnded:Connect(function(i)
                local et = i.UserInputType
                if et == Enum.UserInputType.MouseButton1 or et == Enum.UserInputType.Touch then
                    moveConn:Disconnect()
                    endConn:Disconnect()
                end
            end)
        end)
    end
    -- Posisi pointer relatif ke elemen, dalam rentang 0..1 untuk X dan Y.
    local function relativePoint(element, pos)
        local abs, size = element.AbsolutePosition, element.AbsoluteSize
        local x = math.clamp((pos.X - abs.X) / math.max(size.X, 1), 0, 1)
        local y = math.clamp((pos.Y - abs.Y) / math.max(size.Y, 1), 0, 1)
        return x, y
    end

    -- Color picker: baris dengan kotak warna. Diklik untuk membuka panel (kotak saturasi, bar hue, dan input hex).
    function Section:AddColorPicker(cfg)
        cfg = cfg or {}
        local title = cfg.Title or "Color"
        local callback = cfg.Callback
        local path = not cfg.NoSave and configPath("Colors.", title) or nil
        local function toHex(c)
            return ("#%02X%02X%02X"):format(math.round(c.R * 255), math.round(c.G * 255), math.round(c.B * 255))
        end
        local function fromHex(text)
            if type(text) ~= "string" then return nil end
            local ok, c = pcall(Color3.fromHex, text)
            return ok and c or nil
        end
        local defaultColor = typeof(cfg.Default) == "Color3" and cfg.Default or fromHex(cfg.Default) or rgb(255, 255, 255)
        local initial = fromHex(Config.Get(path, nil)) or defaultColor
        local hue, sat, val = 0, 0, 1
        local current = defaultColor
        local expanded = false
        local ui = {}

        local function paint()
            current = Color3.fromHSV(hue, sat, val)
            if not ui.swatch then return end
            ui.swatch.BackgroundColor3 = current
            ui.sv.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
            ui.svCursor.Position = u2(sat, 0, 1 - val, 0)
            ui.hueCursor.Position = u2(0.5, 0, hue, 0)
            if not ui.hexBox:IsFocused() then ui.hexBox.Text = toHex(current) end
        end
        local function setHSV(h, s, v, fromUser)
            hue, sat, val = h, s, v
            paint()
            if fromUser then
                if path then saveValue(path, toHex(current)) end
                if callback then fireCallback("colorpicker '" .. tostring(plain(title)) .. "'", callback, current) end
            end
        end
        local function setColor(color, fromUser)
            local h, s, v = color:ToHSV()
            if s > 0.001 and v > 0.001 then hue = h end -- jaga hue saat warna hitam/putih
            setHSV(hue, s, v, fromUser)
        end

        local function build(parent, order)
            local frame = new("Frame", {
                ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1,
            })
            new("TextLabel", {
                Parent = frame, ZIndex = 8, Text = title, TextSize = FONT.normal, TextXAlignment = LEFT,
                Size = u2(1, -60, 0, 28), BackgroundTransparency = 1,
            })
            local header = new("TextButton", {
                Parent = frame, ZIndex = 8, Text = "", AutoButtonColor = false,
                Size = u2(1, 0, 0, 28), BackgroundTransparency = 1,
            })
            ui.swatch = new("TextButton", {
                Parent = frame, ZIndex = 9, Text = "", AutoButtonColor = false,
                AnchorPoint = v2(1, 0.5), Position = u2(1, -6, 0, 14), Size = u2(0, 34, 0, 16),
            }, { corner(4), new("UIStroke", { Color = colors.border, Thickness = 1 }) })
            ui.swatch.BackgroundColor3 = current

            ui.panel = new("Frame", {
                Parent = frame, ZIndex = 7, Visible = false, Position = u2(0, 0, 0, 30),
                Size = u2(1, 0, 0, 126), BackgroundTransparency = 1,
            })
            ui.sv = new("TextButton", {
                Parent = ui.panel, ZIndex = 8, Text = "", AutoButtonColor = false, Active = true,
                Position = u2(0, 0, 0, 0), Size = u2(1, -28, 0, 96), ClipsDescendants = true,
            }, { corner(5) })
            local whiteLayer = new("Frame", { Parent = ui.sv, ZIndex = 9, Size = u2(1, 0, 1, 0) })
            whiteLayer.BackgroundColor3 = Color3.new(1, 1, 1)
            new("UIGradient", { Parent = whiteLayer, Transparency = NumberSequence.new(0, 1) })
            local blackLayer = new("Frame", { Parent = ui.sv, ZIndex = 9, Size = u2(1, 0, 1, 0) })
            blackLayer.BackgroundColor3 = Color3.new(0, 0, 0)
            new("UIGradient", { Parent = blackLayer, Rotation = 90, Transparency = NumberSequence.new(1, 0) })
            ui.svCursor = new("Frame", {
                Parent = ui.sv, ZIndex = 11, AnchorPoint = v2(0.5, 0.5), Size = u2(0, 8, 0, 8),
                BackgroundTransparency = 1,
            }, { corner(), new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

            ui.hue = new("TextButton", {
                Parent = ui.panel, ZIndex = 8, Text = "", AutoButtonColor = false,
                Position = u2(1, -20, 0, 0), Size = u2(0, 20, 0, 96),
            }, { corner(4) })
            ui.hue.BackgroundColor3 = Color3.new(1, 1, 1)
            new("UIGradient", {
                Parent = ui.hue, Rotation = 90,
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, rgb(255, 0, 0)),
                    ColorSequenceKeypoint.new(1 / 6, rgb(255, 255, 0)),
                    ColorSequenceKeypoint.new(2 / 6, rgb(0, 255, 0)),
                    ColorSequenceKeypoint.new(3 / 6, rgb(0, 255, 255)),
                    ColorSequenceKeypoint.new(4 / 6, rgb(0, 0, 255)),
                    ColorSequenceKeypoint.new(5 / 6, rgb(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, rgb(255, 0, 0)),
                }),
            })
            ui.hueCursor = new("Frame", {
                Parent = ui.hue, ZIndex = 10, AnchorPoint = v2(0.5, 0.5), Size = u2(1, 4, 0, 4),
                BackgroundTransparency = 1,
            }, { new("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }) })

            ui.hexBox = new("TextBox", {
                Parent = ui.panel, ZIndex = 8, Position = u2(0, 0, 0, 100), Size = u2(0, 90, 0, 20),
                Text = "", ClearTextOnFocus = false, TextSize = FONT.small,
                BackgroundColor3 = colors.bg3, BackgroundTransparency = PANEL_T,
            }, { corner(4) })
            ui.hexBox.FocusLost:Connect(function()
                local c = fromHex(ui.hexBox.Text)
                if c then setColor(c, true) else paint() end
            end)

            local function setExpanded(state)
                expanded = state
                ui.panel.Visible = state
                frame.Size = u2(1, 0, 0, state and 158 or 28)
            end
            header.Activated:Connect(function() setExpanded(not expanded) end)
            ui.swatch.Activated:Connect(function() setExpanded(not expanded) end)

            pointerDrag(ui.sv, function(pos)
                local x, y = relativePoint(ui.sv, pos)
                setHSV(hue, x, 1 - y, true)
            end)
            pointerDrag(ui.hue, function(pos)
                local _, y = relativePoint(ui.hue, pos)
                setHSV(y, sat, val, true)
            end)

            paint()
            frame.Parent = parent
            return frame
        end

        registerCallback(path, function(hex)
            local c = fromHex(hex)
            if c and callback then callback(c) end
        end, "colorpicker", toHex(defaultColor), function(hex)
            local c = fromHex(hex)
            if c then setColor(c, false) end
        end)
        setColor(initial, false)
        add(title, build)
        return {
            SetValue = function(_, value)
                local c = typeof(value) == "Color3" and value or fromHex(value)
                if c then setColor(c, true) end
            end,
            GetValue = function() return current end,
        }
    end

    -- Keybind: klik tombol, tekan satu tombol untuk mengikatnya. Esc membatalkan, Backspace menghapus ikatan.
    function Section:AddKeybind(cfg)
        cfg = cfg or {}
        local title = cfg.Title or "Keybind"
        local callback = cfg.Callback
        local path = not cfg.NoSave and configPath("Keybinds.", title) or nil
        local function keyFromName(name)
            if type(name) ~= "string" or name == "" then return nil end
            local ok, key = pcall(function() return Enum.KeyCode[name] end)
            return ok and key or nil
        end
        local defaultKey = typeof(cfg.Default) == "EnumItem" and cfg.Default or keyFromName(cfg.Default)
        local stored = Config.Get(path, nil)
        local current
        if stored == nil then
            current = defaultKey
        else
            current = keyFromName(stored)
        end
        local ui = {}
        local listening = false
        local listenConn

        local function paint()
            if ui.button then
                ui.button.Text = listening and "..." or (current and current.Name or "None")
            end
        end
        local function setKey(key, fromUser)
            current = key
            paint()
            if fromUser and path then saveValue(path, key and key.Name or "") end
        end
        local function stopListening()
            listening = false
            if listenConn then
                listenConn:Disconnect()
                listenConn = nil
            end
            paint()
        end
        local function startListening()
            if listening then return stopListening() end
            listening = true
            paint()
            listenConn = UserInputService.InputBegan:Connect(function(input)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
                if input.KeyCode == Enum.KeyCode.Escape then
                    stopListening()
                    return
                end
                if input.KeyCode == Enum.KeyCode.Backspace then
                    setKey(nil, true)
                else
                    setKey(input.KeyCode, true)
                end
                stopListening()
            end)
        end

        local trigger = UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or listening or not current then return end
            if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == current and callback then
                fireCallback("keybind '" .. tostring(plain(title)) .. "'", callback, current)
            end
        end)
        lib:AddConnection("keybind_" .. lib:_nextConnId(), trigger)

        local function build(parent, order)
            local frame = new("Frame", {
                ZIndex = 7, LayoutOrder = order or 0, Size = u2(1, 0, 0, 28), BackgroundTransparency = 1,
            })
            new("TextLabel", {
                Parent = frame, ZIndex = 8, Text = title, TextSize = FONT.normal, TextXAlignment = LEFT,
                Size = u2(1, -100, 1, 0), BackgroundTransparency = 1,
            })
            ui.button = new("TextButton", {
                Parent = frame, ZIndex = 8, Text = "", AutoButtonColor = false,
                AnchorPoint = v2(1, 0.5), Position = u2(1, -4, 0.5, 0), Size = u2(0, 90, 0, 20),
                BackgroundColor3 = colors.bg3, BackgroundTransparency = PANEL_T,
            }, { corner(4) })
            ui.button.Activated:Connect(startListening)
            paint()
            frame.Parent = parent
            return frame
        end

        registerCallback(path, nil, "keybind", defaultKey and defaultKey.Name or nil, function(name)
            if name == nil then
                setKey(defaultKey, false)
            else
                setKey(keyFromName(name), false)
            end
        end)
        add(title, build)
        return {
            SetValue = function(_, key)
                setKey(typeof(key) == "EnumItem" and key or keyFromName(key), true)
            end,
            GetValue = function() return current end,
        }
    end

    function Section:AddParagraph(cfg)
        local paragraph, build = lib:_makeParagraph(cfg or {})
        local ensure = add(nil, build)
        return lazyHandle(paragraph, ensure)
    end
    return Section
end
-- Tema bawaan. Setiap tema harus punya semua key di tabel `colors`.
local THEMES = {
    ["Xy Night"] = {
        primary = rgb(74, 158, 255), success = rgb(34, 197, 94), danger = rgb(220, 50, 50),
        bg1 = rgb(6, 10, 30), bg2 = rgb(11, 18, 46), bg3 = rgb(20, 32, 76), bg4 = rgb(32, 50, 108),
        text = rgb(236, 246, 255), textDim = rgb(170, 200, 238), textDimmer = rgb(116, 148, 196),
        border = rgb(44, 78, 150), reset = rgb(60, 120, 230),
    },
    ["Purple"] = {
        primary = rgb(139, 92, 246), success = rgb(34, 197, 94), danger = rgb(220, 50, 50),
        bg1 = rgb(14, 14, 18), bg2 = rgb(22, 22, 28), bg3 = rgb(32, 32, 40), bg4 = rgb(44, 44, 54),
        text = rgb(238, 238, 245), textDim = rgb(185, 185, 198), textDimmer = rgb(130, 130, 145),
        border = rgb(58, 58, 72), reset = rgb(139, 92, 246),
    },
    ["Ocean"] = {
        primary = rgb(34, 190, 230), success = rgb(34, 197, 94), danger = rgb(220, 50, 50),
        bg1 = rgb(5, 18, 28), bg2 = rgb(9, 30, 44), bg3 = rgb(16, 48, 68), bg4 = rgb(26, 68, 92),
        text = rgb(230, 248, 255), textDim = rgb(160, 210, 225), textDimmer = rgb(105, 150, 170),
        border = rgb(30, 90, 115), reset = rgb(34, 150, 200),
    },
    ["Emerald"] = {
        primary = rgb(52, 211, 153), success = rgb(34, 197, 94), danger = rgb(220, 50, 50),
        bg1 = rgb(6, 20, 16), bg2 = rgb(10, 32, 26), bg3 = rgb(18, 50, 40), bg4 = rgb(28, 70, 58),
        text = rgb(236, 255, 246), textDim = rgb(170, 225, 205), textDimmer = rgb(110, 160, 140),
        border = rgb(34, 95, 78), reset = rgb(40, 170, 120),
    },
}
Library.ThemeNames = { "Xy Night", "Purple", "Ocean", "Emerald", "Rainbow" }
-- Rainbow: warna aksen (primary) berputar terus. Latar dan teks memakai "Xy Night".
local rainbowThread = nil
local function stopRainbow()
    if rainbowThread then
        task.cancel(rainbowThread)
        rainbowThread = nil
    end
end
function Library:SetTheme(name)
    local isRainbow = name == "Rainbow"
    local theme = THEMES[isRainbow and "Xy Night" or name]
    if not theme then return false end
    stopRainbow()
    -- `colors` is an upvalue used everywhere, so updating it in place affects new elements too.
    for key, value in pairs(theme) do colors[key] = value end
    for _, entry in ipairs(themed) do
        entry.inst[entry.prop] = colors[entry.key]
    end
    self._themeName = name
    if isRainbow then
        rainbowThread = task.spawn(function()
            local hue = 0
            while true do
                hue = (hue + 0.01) % 1
                local accent = Color3.fromHSV(hue, 0.75, 1)
                colors.primary = accent
                -- pcall per elemen: satu elemen yang gagal tidak menghentikan animasi untuk yang lain.
                for _, entry in ipairs(themed) do
                    if entry.key == "primary" then
                        pcall(function() entry.inst[entry.prop] = accent end)
                    end
                end
                for _, refresh in ipairs(accentRefreshers) do
                    pcall(refresh)
                end
                for _, nav in pairs(self._navButtons or {}) do
                    nav.indicator.BackgroundColor3 = accent
                    if nav.indicator.Visible then
                        nav.icon.ImageColor3 = accent
                    end
                end
                task.wait(0.1)
            end
        end)
    end
    return true
end
-- =====================================================================
-- ESP: overlay GUI (tanpa Drawing API) + preview di panel samping window
-- Pakai:
--   local esp = Library:CreateESPTab(Window, { Name = { EN = "ESP", ID = "ESP" } })
--   print(esp.Settings().Enabled)
-- =====================================================================
local ESP_BOX_THICK = 1.5
local ESP_CORNER_THICK = 2

local function espSegments(x, y, w, h, cl)
    local t = ESP_CORNER_THICK
    return {
        { x, y, cl, t }, { x, y, t, cl },
        { x + w - cl, y, cl, t }, { x + w - t, y, t, cl },
        { x, y + h - t, cl, t }, { x, y + h - cl, t, cl },
        { x + w - cl, y + h - t, cl, t }, { x + w - t, y + h - cl, t, cl },
    }
end

local function espNewLabel(parent)
    return new("TextLabel", {
        Parent = parent, ZIndex = 6, Visible = false, BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 1), Size = u2(0, 240, 0, 16), Font = BOLD,
        TextSize = 13, TextColor3 = colors.text, TextXAlignment = Enum.TextXAlignment.Center,
        TextStrokeTransparency = 0.35, TextStrokeColor3 = Color3.new(0, 0, 0), Text = "",
    })
end

local function espMakeEntry(parent)
    local e = { All = {}, Corners = {} }
    local function track(obj)
        table.insert(e.All, obj)
        return obj
    end
    e.Stroke = stroke(colors.text, 0, ESP_BOX_THICK)
    e.Box = track(new("Frame", { Parent = parent, ZIndex = 5, Visible = false, BackgroundTransparency = 1 }, { e.Stroke }))
    e.Fill = track(new("Frame", { Parent = parent, ZIndex = 4, Visible = false, BackgroundTransparency = 0.78, BackgroundColor3 = colors.text }))
    for i = 1, 8 do
        e.Corners[i] = track(new("Frame", { Parent = parent, ZIndex = 5, Visible = false, BackgroundColor3 = colors.text }))
    end
    e.Name = track(espNewLabel(parent))
    e.Dist = track(espNewLabel(parent))
    e.Dist.AnchorPoint = Vector2.new(0.5, 0)
    e.HpBack = track(new("Frame", { Parent = parent, ZIndex = 5, Visible = false, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4 }))
    e.HpFill = track(new("Frame", { Parent = parent, ZIndex = 6, Visible = false, BackgroundColor3 = colors.success }))
    e.HpText = track(espNewLabel(parent))
    e.HpText.AnchorPoint = Vector2.new(1, 0.5)
    e.HpText.TextXAlignment = Enum.TextXAlignment.Right
    e.Dot = track(new("Frame", { Parent = parent, ZIndex = 6, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), Size = u2(0, 5, 0, 5), BackgroundColor3 = colors.text }, { corner() }))
    e.Tracer = track(new("Frame", { Parent = parent, ZIndex = 4, Visible = false, AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = colors.text, BackgroundTransparency = 0.2 }))
    return e
end

local function espHide(e)
    for _, o in ipairs(e.All) do o.Visible = false end
    if e.Highlight then e.Highlight.Enabled = false end
end

local function espDestroyEntry(e)
    for _, o in ipairs(e.All) do pcall(function() o:Destroy() end) end
    if e.Highlight then pcall(function() e.Highlight:Destroy() end) end
end

local function espSnapshot(ctl)
    local function g(key)
        local h = ctl[key]
        return h and h.GetValue() or nil
    end
    return {
        Enabled = g("Enabled") == true,
        TeamCheck = g("TeamCheck") == true,
        MaxDistance = tonumber(g("MaxDistance")) or 2000,
        TextSize = tonumber(g("TextSize")) or 13,
        Box = g("Box") == true,
        BoxStyle = g("BoxStyle") or "Full",
        BoxFill = g("BoxFill") == true,
        Name = g("Name") == true,
        Health = g("Health") == true,
        HealthText = g("HealthText") == true,
        Distance = g("Distance") == true,
        HeadDot = g("HeadDot") == true,
        Tracer = g("Tracer") == true,
        TracerFrom = g("TracerFrom") or "Bottom",
        Chams = g("Chams") == true,
        EnemyColor = g("EnemyColor") or Color3.fromRGB(255, 70, 70),
        FriendColor = g("FriendColor") or Color3.fromRGB(80, 220, 120),
    }
end

local function espProjectPoint(cam, pos)
    local p = cam:WorldToViewportPoint(pos)
    if p.Z > 0 then return Vector2.new(p.X, p.Y) end
    return nil
end

-- Kotak layar dari bounding box 3D (null kalau semua titik ada di belakang kamera)
local function espBounds(cf, size, cam)
    local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
    local hits = 0
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            for _, sz in ipairs({ -1, 1 }) do
                local p = cam:WorldToViewportPoint(cf * Vector3.new(sx * size.X / 2, sy * size.Y / 2, sz * size.Z / 2))
                if p.Z > 0 then
                    hits = hits + 1
                    minX = math.min(minX, p.X); maxX = math.max(maxX, p.X)
                    minY = math.min(minY, p.Y); maxY = math.max(maxY, p.Y)
                end
            end
        end
    end
    if hits == 0 then return nil end
    return minX, minY, maxX - minX, maxY - minY
end

local function espOrigin(S, screen)
    if S.TracerFrom == "Center" then return Vector2.new(screen.X / 2, screen.Y / 2) end
    if S.TracerFrom == "Mouse" then return UserInputService:GetMouseLocation() end
    return Vector2.new(screen.X / 2, screen.Y)
end

local function espPlayerData(player, cam, S, localRoot)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (root and hum) or hum.Health <= 0 then return nil end
    local friendly = player.Team ~= nil and player.Team == Players.LocalPlayer.Team
    if S.TeamCheck and friendly then return nil end
    local dist = localRoot and (root.Position - localRoot.Position).Magnitude or 0
    if dist > S.MaxDistance then return nil end
    local cf, size = char:GetBoundingBox()
    local x, y, w, h = espBounds(cf, size, cam)
    if not x then return nil end
    local head = char:FindFirstChild("Head")
    return {
        x = x, y = y, w = w, h = h,
        head = head and espProjectPoint(cam, head.Position) or nil,
        hp = hum.Health, maxhp = hum.MaxHealth, dist = dist,
        name = player.DisplayName ~= "" and player.DisplayName or player.Name,
        color = friendly and S.FriendColor or S.EnemyColor,
        target = char,
    }
end

local function espDrawEntry(e, d, S)
    if not d then
        espHide(e)
        return
    end
    local x, y, w, h, c = d.x, d.y, d.w, d.h, d.color
    local boxOn = S.Box
    local fullOn = boxOn and S.BoxStyle ~= "Corner"
    local cornerOn = boxOn and S.BoxStyle == "Corner"

    e.Box.Visible = fullOn
    e.Box.Position = u2(0, x, 0, y)
    e.Box.Size = u2(0, w, 0, h)
    e.Stroke.Color = c

    e.Fill.Visible = boxOn and S.BoxFill
    e.Fill.Position = u2(0, x, 0, y)
    e.Fill.Size = u2(0, w, 0, h)
    e.Fill.BackgroundColor3 = c

    local cl = math.max(4, math.min(w, h) * 0.22)
    local segs = espSegments(x, y, w, h, cl)
    for i, f in ipairs(e.Corners) do
        local sg = segs[i]
        f.Visible = cornerOn
        f.Position = u2(0, sg[1], 0, sg[2])
        f.Size = u2(0, sg[3], 0, sg[4])
        f.BackgroundColor3 = c
    end

    e.Name.Visible = S.Name
    if S.Name then
        e.Name.Text = d.name
        e.Name.TextColor3 = c
        e.Name.TextSize = S.TextSize
        e.Name.Position = u2(0, x + w / 2, 0, y - 3)
    end

    e.Dist.Visible = S.Distance
    if S.Distance then
        e.Dist.Text = tostring(math.floor(d.dist + 0.5)) .. "m"
        e.Dist.TextSize = math.max(9, S.TextSize - 1)
        e.Dist.Position = u2(0, x + w / 2, 0, y + h + 3)
    end

    local pct = d.maxhp > 0 and math.clamp(d.hp / d.maxhp, 0, 1) or 0
    local fillH = math.max(1, h * pct)
    e.HpBack.Visible = S.Health
    e.HpFill.Visible = S.Health
    if S.Health then
        e.HpBack.Position = u2(0, x - 6, 0, y)
        e.HpBack.Size = u2(0, 3, 0, h)
        e.HpFill.Position = u2(0, x - 6, 0, y + h - fillH)
        e.HpFill.Size = u2(0, 3, 0, fillH)
        e.HpFill.BackgroundColor3 = Color3.fromHSV(pct * 0.33, 0.9, 1)
    end
    e.HpText.Visible = S.Health and S.HealthText
    if e.HpText.Visible then
        e.HpText.Text = tostring(math.floor(d.hp))
        e.HpText.TextSize = math.max(9, S.TextSize - 1)
        e.HpText.Position = u2(0, x - 9, 0, y + h - fillH)
    end

    e.Dot.Visible = S.HeadDot and d.head ~= nil
    if e.Dot.Visible then
        e.Dot.Position = u2(0, d.head.X, 0, d.head.Y)
        e.Dot.BackgroundColor3 = c
    end

    e.Tracer.Visible = false
    if S.Tracer and d.origin then
        local a = d.origin
        local b = Vector2.new(x + w / 2, y + h)
        local delta = b - a
        local len = delta.Magnitude
        if len > 1 then
            e.Tracer.Visible = true
            e.Tracer.Position = u2(0, (a.X + b.X) / 2, 0, (a.Y + b.Y) / 2)
            e.Tracer.Size = u2(0, len, 0, 1.5)
            e.Tracer.Rotation = math.deg(math.atan2(delta.Y, delta.X))
            e.Tracer.BackgroundColor3 = c
        end
    end

    if S.Chams and d.target then
        local hl = e.Highlight
        if not hl or hl.Parent == nil then
            hl = Instance.new("Highlight")
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillTransparency = 0.6
            hl.OutlineTransparency = 0
            e.Highlight = hl
        end
        if hl.Parent ~= d.target then hl.Parent = d.target end
        hl.Adornee = d.target
        hl.Enabled = true
        hl.FillColor = c
        hl.OutlineColor = c
    elseif e.Highlight then
        e.Highlight.Enabled = false
    end
end

function Library:CreateESPTab(window, options)
    options = options or {}
    local lib = self
    if not lib._gui or not lib._win then
        warn("[XyGUI] CreateESPTab harus dipanggil setelah Library:Window(...)")
        return nil
    end
    local tabName = options.Name or { EN = "ESP", ID = "ESP" }
    local tab = window:AddTab({ Name = tabName, Icon = options.Icon or "eyes" })
    local pageInfo = lib.pages[plain(tabName)]
    local pageFrame = pageInfo and pageInfo.frame
    local ctl = {}
    local function put(key, handle)
        ctl[key] = handle
        return handle
    end

    -- Kontrol ESP
    local main = tab:AddSection({ EN = "ESP", ID = "ESP" }, true)
    put("Enabled", main:AddToggle({ Title = { EN = "Enable ESP", ID = "Aktifkan ESP" }, Default = false }))
    put("TeamCheck", main:AddToggle({ Title = { EN = "Team check", ID = "Cek tim" }, Default = true }))
    put("MaxDistance", main:AddSlider({ Title = { EN = "Max distance", ID = "Jarak maks" }, Min = 50, Max = 5000, Step = 50, Default = 2000 }))
    put("TextSize", main:AddSlider({ Title = { EN = "Text size", ID = "Ukuran teks" }, Min = 9, Max = 20, Step = 1, Default = 13 }))

    local look = tab:AddSection({ EN = "Look", ID = "Tampilan ESP" }, true)
    put("Box", look:AddToggle({ Title = { EN = "Box", ID = "Kotak" }, Default = true }))
    put("BoxStyle", look:AddDropdown({ Title = { EN = "Box style", ID = "Gaya kotak" }, Options = { "Full", "Corner" }, Default = "Full" }))
    put("BoxFill", look:AddToggle({ Title = { EN = "Box fill", ID = "Isi kotak" } }))
    put("Name", look:AddToggle({ Title = { EN = "Name", ID = "Nama" }, Default = true }))
    put("Health", look:AddToggle({ Title = { EN = "Health bar", ID = "Bar darah" }, Default = true }))
    put("HealthText", look:AddToggle({ Title = { EN = "Health number", ID = "Angka darah" } }))
    put("Distance", look:AddToggle({ Title = { EN = "Distance", ID = "Jarak" }, Default = true }))
    put("HeadDot", look:AddToggle({ Title = { EN = "Head dot", ID = "Titik kepala" } }))
    put("Tracer", look:AddToggle({ Title = { EN = "Tracers", ID = "Garis tracer" } }))
    put("TracerFrom", look:AddDropdown({ Title = { EN = "Tracer from", ID = "Garis dari" }, Options = { "Bottom", "Center", "Mouse" }, Default = "Bottom" }))
    put("Chams", look:AddToggle({ Title = { EN = "Chams (see through walls)", ID = "Chams (tembus dinding)" } }))

    local colorSec = tab:AddSection({ EN = "Colors", ID = "Warna" }, true)
    put("EnemyColor", colorSec:AddColorPicker({ Title = { EN = "Enemy", ID = "Musuh" }, Default = Color3.fromRGB(255, 70, 70) }))
    put("FriendColor", colorSec:AddColorPicker({ Title = { EN = "Friendly", ID = "Tim sendiri" }, Default = Color3.fromRGB(80, 220, 120) }))

    -- Layer ESP di dunia (overlay, di belakang window)
    local liveFrame = new("Frame", {
        Parent = lib._gui, Name = "EspLive", ZIndex = 1, Size = u2(1, 0, 1, 0),
        BackgroundTransparency = 1, Active = false,
    })

    -- Panel preview di samping window (muncul saat tab ESP dibuka)
    local panel = new("Frame", {
        Parent = lib._win, Name = "EspPreview", ZIndex = 8, Visible = false,
        Position = u2(1, 6, 0, 0), Size = u2(0, 230, 1, 0),
        BackgroundColor3 = colors.bg1, BackgroundTransparency = PANEL_T,
    }, { corner(7), stroke(nil, 0.4) })
    new("TextLabel", {
        Parent = panel, ZIndex = 9, Position = u2(0, 12, 0, 8), Size = u2(1, -24, 0, 22),
        Font = BOLD, TextSize = FONT.header, TextColor3 = colors.text,
        Text = { EN = "ESP Preview", ID = "Preview ESP" },
    })
    local vpPos, vpSize = u2(0, 8, 0, 36), u2(1, -16, 1, -44)
    local viewport = new("ViewportFrame", {
        Parent = panel, ZIndex = 9, BackgroundTransparency = 1, Position = vpPos, Size = vpSize,
        Ambient = Color3.new(1, 1, 1), LightColor = Color3.new(1, 1, 1),
    })
    local camera = Instance.new("Camera")
    camera.Parent = viewport
    viewport.CurrentCamera = camera
    local overlay = new("Frame", {
        Parent = panel, ZIndex = 10, BackgroundTransparency = 1, Position = vpPos, Size = vpSize, Active = false,
    })
    local previewEntry = espMakeEntry(overlay)
    local noModelLabel = new("TextLabel", {
        Parent = panel, ZIndex = 11, Visible = false, BackgroundTransparency = 1,
        Position = vpPos, Size = vpSize, Font = BOLD, TextSize = 13,
        TextColor3 = colors.textDim, TextWrapped = true,
        Text = { EN = "Character not loaded", ID = "Karakter belum dimuat" },
    })
    local preview = { model = nil, angle = 0, retryAt = 0, t = 0 }

    local function previewModel()
        if preview.model and preview.model.Parent then return preview.model end
        if os.clock() < preview.retryAt then return nil end
        preview.retryAt = os.clock() + 1
        local me = Players.LocalPlayer
        local char = me and me.Character
        local clone = nil
        if char then
            -- Beberapa game mematikan Archivable, jadi Clone gagal tanpa error
            local wasArchivable = char.Archivable
            pcall(function() char.Archivable = true end)
            local ok, result = pcall(function() return char:Clone() end)
            pcall(function() char.Archivable = wasArchivable end)
            if ok and result then clone = result end
        end
        if not clone and me then
            -- Cadangan: avatar dari UserId (tidak bergantung pada karakter di game)
            local ok, result = pcall(function()
                return Players:CreateHumanoidModelFromUserId(me.UserId)
            end)
            if ok and result then clone = result end
        end
        if not clone then return nil end
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("Script") or d:IsA("LocalScript") then
                d:Destroy()
            elseif d:IsA("BasePart") then
                d.Anchored = true
                d.CanCollide = false
            end
        end
        clone.Parent = viewport
        preview.model = clone
        return clone
    end

    local function stepPreview(dt)
        local model = previewModel()
        if not model then return nil end
        preview.angle = (preview.angle + dt * 0.6) % (math.pi * 2)
        preview.t = preview.t + dt
        model:PivotTo(CFrame.Angles(0, preview.angle, 0))
        local cf, size = model:GetBoundingBox()
        local center = cf.Position
        local dist = size.Y * 1.1 + 1
        camera.CFrame = CFrame.lookAt(center + Vector3.new(0, size.Y * 0.05, -dist), center)
        return model, cf, size
    end

    local function previewData(model, cf, size, S)
        local x, y, w, h = espBounds(cf, size, camera)
        if not x then return nil end
        local head = model:FindFirstChild("Head")
        local vs = viewport.AbsoluteSize
        local t = preview.t
        local pct = 0.55 + 0.45 * math.sin(t * 1.2)
        local origin = S.TracerFrom == "Mouse" and Vector2.new(vs.X / 2, vs.Y) or espOrigin(S, vs)
        return {
            x = x, y = y, w = w, h = h,
            head = head and espProjectPoint(camera, head.Position) or nil,
            hp = 100 * pct, maxhp = 100,
            dist = 18 + 12 * (0.5 + 0.5 * math.sin(t * 0.7)),
            name = (Players.LocalPlayer and Players.LocalPlayer.DisplayName) or "Preview",
            color = S.EnemyColor,
            target = model,
            origin = origin,
        }
    end

    -- Entry ESP per pemain
    local liveEntries = {}
    local function step(dt)
        local panelOn = lib._win.Visible and pageFrame ~= nil and pageFrame.Visible == true
        panel.Visible = panelOn
        local S = espSnapshot(ctl)
        local cam = workspace.CurrentCamera

        -- Live ESP
        local screen = liveFrame.AbsoluteSize
        if screen.X < 10 then
            screen = cam and cam.ViewportSize or Vector2.new(1920, 1080)
        end
        local active = {}
        if S.Enabled and cam then
            local me = Players.LocalPlayer
            local myRoot = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
            local origin = espOrigin(S, screen)
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= me then
                    active[plr] = true
                    local e = liveEntries[plr]
                    if not e then
                        e = espMakeEntry(liveFrame)
                        liveEntries[plr] = e
                    end
                    local d = espPlayerData(plr, cam, S, myRoot)
                    if d then d.origin = origin end
                    espDrawEntry(e, d, S)
                end
            end
        end
        for plr, e in pairs(liveEntries) do
            if not active[plr] then
                espDestroyEntry(e)
                liveEntries[plr] = nil
            end
        end

        -- Preview
        if panelOn then
            local model, cf, size = stepPreview(dt)
            noModelLabel.Visible = model == nil
            if model then
                espDrawEntry(previewEntry, previewData(model, cf, size, S), S)
            else
                espHide(previewEntry)
            end
        else
            noModelLabel.Visible = false
            espHide(previewEntry)
        end
    end

    lib:AddConnection("espRender", RunService.RenderStepped:Connect(step))
    -- Dipanggil saat window ditutup: hapus highlight dan entry, GUI-nya ikut hilang bersama gui
    lib:AddConnection("espCleanup", {
        Disconnect = function()
            for plr, e in pairs(liveEntries) do
                espDestroyEntry(e)
                liveEntries[plr] = nil
            end
            espDestroyEntry(previewEntry)
            if preview.model then pcall(function() preview.model:Destroy() end) end
        end,
    })

    return {
        Tab = tab,
        Settings = function() return espSnapshot(ctl) end,
        Controls = ctl,
    }
end

-- ===== API bahasa =====
function Library:SetLanguage(code)
    if code ~= "EN" and code ~= "ID" then return false end
    LANG = code
    for inst, bound in pairs(i18nBound) do
        for prop, spec in pairs(bound) do
            pcall(function() inst[prop] = L(spec) end)
        end
    end
    for fn in pairs(i18nRefresh) do
        pcall(fn)
    end
    return true
end

function Library:GetLanguage()
    return LANG
end

function Library:Window(config)
    config = config or {}
    if config.Theme then self:SetTheme(config.Theme) end
    if config.Language then self:SetLanguage(config.Language) end
    self:CreateWindow({ Name = "XyGui", Title = config.Title or "Xy", Subtitle = config.Footer or "" })
    if config.Watermark ~= false then
        self:_createWatermark(plain(config.Title or "Xy"))
    end
    self:AddConnection("buildPacer", RunService.RenderStepped:Connect(function() frameId = frameId + 1 end))
    buildFrame, buildStart = frameId, os.clock()
    if config.ConfigId ~= nil then Config.SetConfigId(config.ConfigId) end
    Config.Load()
    paceBuild()
    local lib = self
    local Window = { _library = lib, _tabs = {}, _tabOrder = 0 }
    lib._pendingWindow = Window
    lib._initWatchdog = task.delay(6, function()
        lib._initWatchdog = nil
        if not lib._initialized then
            warn("[XyGUI] Library:Init() belum dipanggil. Tambahkan 'Library:Init()' di baris paling bawah script supaya fitur yang ON dari config benar-benar berjalan.")
        end
    end)
    function Window:AddTab(tabConfig)
        tabConfig = tabConfig or {}
        local tabName = plain(tabConfig.Name or "Tab")
        local icon = resolveIcon(tabConfig.Icon)
        self._tabOrder = self._tabOrder + 1
        local page = lib:CreatePage(tabName, tabConfig.Name or "Tab", icon, self._tabOrder)
        local Tab = { _page = page, _library = lib, _sections = {} }
        function Tab:AddSection(sectionTitle, isOpen, icon)
            local section = createSection(lib, page, tabName, (sectionTitle or "Section"), isOpen, nil, icon)
            table.insert(self._sections, section)
            paceBuild()
            return section
        end
        -- Elemen langsung di tab (tanpa header section)
        local direct
        local function directSection()
            if not direct then direct = createSection(lib, page, tabName, tabName, true, true) end
            return direct
        end
        for _, name in ipairs({ "AddToggle", "AddSlider", "AddDropdown", "AddInput", "AddButton", "AddParagraph" }) do
            Tab[name] = function(_, cfg)
                local section = directSection()
                return section[name](section, cfg)
            end
        end
        if self._tabOrder == 1 then lib:SetFirstPage(tabName) end
        table.insert(self._tabs, Tab)
        paceBuild()
        return Tab
    end
    return Window
end
return Library
