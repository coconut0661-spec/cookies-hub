local __DwagUIModules = {}
__DwagUIModules.Theme = (function()
local Theme = {}

-- Preset yang dipakai kalau tidak ada yang dipilih
Theme.Default = "Obsidian Mono Glass"

local function hsv(h, s, v)
    return Color3.fromHSV(h % 1, math.clamp(s, 0, 1), math.clamp(v, 0, 1))
end

-- Generator palet dark berwarna dari satu hue (0..1): permukaan gelap bernuansa hue + aksen cerah
local function Generate(hue, surfaceSat, accentSat)
    surfaceSat = surfaceSat or 0.40
    accentSat = accentSat or 0.72
    return {
        Background        = hsv(hue, surfaceSat, 0.055),
        Surface           = hsv(hue, surfaceSat, 0.095),
        SurfaceElevated   = hsv(hue, surfaceSat * 0.95, 0.140),
        SurfaceHover      = hsv(hue, surfaceSat * 0.90, 0.195),
        Sidebar           = hsv(hue, surfaceSat, 0.072),
        Header            = hsv(hue, surfaceSat, 0.082),
        InputBg           = hsv(hue, surfaceSat, 0.115),
        TrackOff          = hsv(hue, surfaceSat * 0.70, 0.290),
        Accent            = hsv(hue, accentSat, 0.93),
        AccentBright      = hsv(hue, accentSat * 0.62, 1.00),
        AccentDark        = hsv(hue, accentSat + 0.08, 0.42),
        TextPrimary       = hsv(hue, 0.05, 0.97),
        TextSecondary     = hsv(hue, 0.12, 0.76),
        TextMuted         = hsv(hue, 0.14, 0.52),
        BorderSubtle      = hsv(hue, 0.18, 1.00),
        BorderSubtleAlpha = 0.92,
        BorderAccent      = hsv(hue, accentSat * 0.85, 0.96),
        BorderAccentAlpha = 0.62,
        Success           = Color3.fromRGB(110, 204, 125),
        Warning           = Color3.fromRGB(245, 192, 76),
        Danger            = Color3.fromRGB(238, 94, 92),
    }
end

Theme.Generate = Generate

-- Preset monokrom (tema lama), dipertahankan supaya nama lama tetap valid
local Mono = {
    Background        = Color3.fromRGB(10, 10, 10),
    Surface           = Color3.fromRGB(19, 19, 19),
    SurfaceElevated   = Color3.fromRGB(29, 29, 29),
    SurfaceHover      = Color3.fromRGB(42, 42, 42),
    Sidebar           = Color3.fromRGB(14, 14, 14),
    Header            = Color3.fromRGB(16, 16, 16),
    InputBg           = Color3.fromRGB(22, 22, 22),
    TrackOff          = Color3.fromRGB(62, 62, 62),
    Accent            = Color3.fromRGB(150, 150, 150),
    AccentBright      = Color3.fromRGB(222, 222, 222),
    AccentDark        = Color3.fromRGB(76, 76, 76),
    TextPrimary       = Color3.fromRGB(244, 244, 244),
    TextSecondary     = Color3.fromRGB(174, 174, 174),
    TextMuted         = Color3.fromRGB(120, 120, 120),
    BorderSubtle      = Color3.fromRGB(255, 255, 255),
    BorderSubtleAlpha = 0.93,
    BorderAccent      = Color3.fromRGB(184, 184, 184),
    BorderAccentAlpha = 0.70,
    Success           = Color3.fromRGB(190, 190, 190),
    Warning           = Color3.fromRGB(160, 160, 160),
    Danger            = Color3.fromRGB(130, 130, 130),
}

local function monoVariant(overrides)
    local t = {}
    for k, v in pairs(Mono) do t[k] = v end
    for k, v in pairs(overrides) do t[k] = v end
    return t
end

Theme.Presets = {
    -- Tema berwarna (opsional): "Cookies" = cokelat gelap + karamel/amber
    ["Cookies"]         = Generate(0.078, 0.46, 0.74),
    ["Midnight Violet"] = Generate(0.740, 0.46, 0.60),
    ["Ocean"]           = Generate(0.560, 0.50, 0.68),
    ["Emerald"]         = Generate(0.400, 0.46, 0.66),
    ["Rose"]            = Generate(0.960, 0.42, 0.55),
    ["Ruby"]            = Generate(0.000, 0.50, 0.70),

    -- Preset monokrom lama
    ["Obsidian Mono Glass"] = Mono,
    ["Graphite"] = monoVariant({
        Accent = Color3.fromRGB(120, 120, 120),
        AccentBright = Color3.fromRGB(190, 190, 190),
        AccentDark = Color3.fromRGB(55, 55, 55),
        BorderAccent = Color3.fromRGB(145, 145, 145),
    }),
    ["Silver Graphite"] = monoVariant({
        Accent = Color3.fromRGB(185, 185, 185),
        AccentBright = Color3.fromRGB(235, 235, 235),
        AccentDark = Color3.fromRGB(95, 95, 95),
        BorderAccent = Color3.fromRGB(205, 205, 205),
    }),
    ["Soft Ash"] = monoVariant({
        Accent = Color3.fromRGB(145, 145, 145),
        AccentBright = Color3.fromRGB(210, 210, 210),
        AccentDark = Color3.fromRGB(65, 65, 65),
        BorderAccent = Color3.fromRGB(170, 170, 170),
    }),
    ["Slate"] = monoVariant({
        Accent = Color3.fromRGB(130, 130, 130),
        AccentBright = Color3.fromRGB(200, 200, 200),
        AccentDark = Color3.fromRGB(58, 58, 58),
        BorderAccent = Color3.fromRGB(155, 155, 155),
    }),
}

Theme.Typography = {
    Title       = { Font = Enum.Font.GothamBold,     Size = 15 },
    TabHeader   = { Font = Enum.Font.GothamBold,     Size = 14 },
    Section     = { Font = Enum.Font.GothamSemibold, Size = 12 },
    Label       = { Font = Enum.Font.GothamMedium,   Size = 12 },
    Description = { Font = Enum.Font.Gotham,         Size = 10 },
    Control     = { Font = Enum.Font.GothamSemibold, Size = 11 },
    Badge       = { Font = Enum.Font.GothamBold,     Size = 10 },
    Mono        = { Font = Enum.Font.RobotoMono,     Size = 11 },
}

Theme.Metrics = {
    WindowRadius    = 12,
    CardRadius      = 8,
    ControlRadius   = 6,
    PillRadius      = 99,
    SidebarWidth    = 176,
    HeaderHeight    = 52,
    SectionPadding  = 10,
    RowHeight       = 38,
    RowGap          = 6,
    SectionGap      = 10,
}

-- Turunkan token aksen dari satu warna (hue & saturasi dipertahankan, tidak lagi dijadikan abu-abu)
function Theme.BuildFromAccent(accentColor)
    local h, s, v = Color3.toHSV(accentColor)
    return {
        Accent = accentColor,
        AccentBright = Color3.fromHSV(h, math.clamp(s * 0.62, 0, 1), math.min(1, v * 1.12 + 0.04)),
        AccentDark = Color3.fromHSV(h, math.clamp(s + 0.06, 0, 1), math.max(0.18, v * 0.45)),
        BorderAccent = accentColor,
    }
end

return Theme
    end)()
    __DwagUIModules.Cleanup = (function()

local Cleanup = {}
Cleanup.__index = Cleanup

function Cleanup.new()
    return setmetatable({
        _connections = {},
        _instances   = {},
        _callbacks   = {},
        _cleaned     = false,
    }, Cleanup)
end

function Cleanup:AddConnection(conn)
    if not conn then return nil end
    if self._cleaned then
        pcall(function() conn:Disconnect() end)
        return nil
    end
    table.insert(self._connections, conn)
    return conn
end

function Cleanup:AddInstance(inst)
    if not inst then return nil end
    if self._cleaned then
        pcall(function() inst:Destroy() end)
        return nil
    end
    table.insert(self._instances, inst)
    return inst
end

function Cleanup:AddCallback(fn)
    if type(fn) ~= "function" then return nil end
    if self._cleaned then
        pcall(fn)
        return nil
    end
    table.insert(self._callbacks, fn)
    return fn
end

function Cleanup:CleanAll()
    if self._cleaned then return end
    self._cleaned = true

    for i = #self._connections, 1, -1 do
        local c = self._connections[i]
        self._connections[i] = nil
        pcall(function() c:Disconnect() end)
    end
    for i = #self._callbacks, 1, -1 do
        local fn = self._callbacks[i]
        self._callbacks[i] = nil
        pcall(fn)
    end
    for i = #self._instances, 1, -1 do
        local inst = self._instances[i]
        self._instances[i] = nil
        pcall(function() inst:Destroy() end)
    end
end

return Cleanup
    end)()
    __DwagUIModules.Animation = (function()

local TweenService = game:GetService("TweenService")

local Animation = {}

Animation.Enabled = true

Animation.Durations = {
    Hover        = 0.14,
    Press        = 0.08,
    Toggle       = 0.18,
    Slider       = 0.10,
    Dropdown     = 0.18,
    Tab          = 0.22,
    Window       = 0.26,
    Notification = 0.22,
}

local activeTweens = setmetatable({}, { __mode = "k" })

function Animation.SetEnabled(enabled)
    Animation.Enabled = (enabled ~= false)
end

function Animation.Tween(instance, props, durationOrPreset, easingStyle, easingDirection, onCompleted)
    if not instance or not props then
        if onCompleted then task.spawn(onCompleted) end
        return nil
    end

    local dur = durationOrPreset
    if type(dur) == "string" then
        dur = Animation.Durations[dur] or 0.16
    elseif type(dur) ~= "number" then
        dur = 0.16
    end

    if not Animation.Enabled or dur <= 0 then
        for prop, val in pairs(props) do
            pcall(function() instance[prop] = val end)
        end
        if onCompleted then task.spawn(onCompleted) end
        return nil
    end

    local prev = activeTweens[instance]
    if prev then
        pcall(function() prev:Cancel() end)
        activeTweens[instance] = nil
    end

    local info = TweenInfo.new(
        dur,
        easingStyle or Enum.EasingStyle.Quint,
        easingDirection or Enum.EasingDirection.Out
    )
    local ok, tween = pcall(function()
        return TweenService:Create(instance, info, props)
    end)
    if ok and tween then
        activeTweens[instance] = tween
        if onCompleted then
            tween.Completed:Once(function(playbackState)
                if playbackState == Enum.PlaybackState.Completed then
                    pcall(onCompleted)
                end
            end)
        end
        tween:Play()
        return tween
    else
        for prop, val in pairs(props) do
            pcall(function() instance[prop] = val end)
        end
        if onCompleted then task.spawn(onCompleted) end
    end
    return nil
end

return Animation
    end)()
    __DwagUIModules.ThemeManager = (function()

local ThemeManager = {}
ThemeManager.__index = ThemeManager

function ThemeManager.new(ThemeModule, AnimationModule)
    local defaultName = ThemeModule.Default or "Obsidian Mono Glass"
    local base = {}
    for k, v in pairs(ThemeModule.Presets[defaultName]) do
        base[k] = v
    end
    return setmetatable({
        _themeModule = ThemeModule,
        _anim        = AnimationModule,
        Tokens       = base,
        CurrentName  = defaultName,
        _bindings    = {},
        _listeners   = {},
        _roots       = {},
    }, ThemeManager)
end

function ThemeManager:Get(tokenKey)
    return self.Tokens[tokenKey]
end

function ThemeManager:Bind(instance, property, tokenKey, conditionFn)
    if not instance or not property or not tokenKey then return instance end
    local val = self.Tokens[tokenKey]
    if val ~= nil then
        pcall(function() instance[property] = val end)
    end
    table.insert(self._bindings, {
        inst = instance,
        prop = property,
        token = tokenKey,
        cond = conditionFn,
    })
    return instance
end

function ThemeManager:OnChange(fn)
    if type(fn) == "function" then
        table.insert(self._listeners, fn)
    end
end

-- Daftarkan GUI root supaya semua warna di dalamnya ikut berubah saat tema diganti
function ThemeManager:AddRoot(inst)
    if inst then
        table.insert(self._roots, inst)
    end
end

local function colorKey(c)
    return string.format("%.5f,%.5f,%.5f", c.R, c.G, c.B)
end

-- Ganti semua warna yang masih sama dengan token lama menjadi warna token baru
function ThemeManager:_recolor(oldTokens)
    local map = {}
    local any = false
    for key, newVal in pairs(self.Tokens) do
        local oldVal = oldTokens[key]
        if typeof(newVal) == "Color3" and typeof(oldVal) == "Color3" and oldVal ~= newVal then
            map[colorKey(oldVal)] = newVal
            any = true
        end
    end
    if not any then return end

    local function fix(inst, prop)
        local ok, cur = pcall(function() return inst[prop] end)
        if ok and typeof(cur) == "Color3" then
            local nv = map[colorKey(cur)]
            if nv then
                pcall(function() inst[prop] = nv end)
            end
        end
    end

    for _, root in ipairs(self._roots) do
        local alive = false
        pcall(function() alive = root.Parent ~= nil end)
        if alive then
            local list = root:GetDescendants()
            table.insert(list, root)
            for _, inst in ipairs(list) do
                if inst:IsA("GuiObject") then
                    fix(inst, "BackgroundColor3")
                end
                if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
                    fix(inst, "TextColor3")
                end
                if inst:IsA("TextBox") then
                    fix(inst, "PlaceholderColor3")
                end
                if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
                    fix(inst, "ImageColor3")
                end
                if inst:IsA("ScrollingFrame") then
                    fix(inst, "ScrollBarImageColor3")
                end
                if inst:IsA("UIStroke") then
                    fix(inst, "Color")
                end
            end
        end
    end
end

function ThemeManager:_propagate(oldTokens)
    if oldTokens then
        pcall(function() self:_recolor(oldTokens) end)
    end

    for i = #self._bindings, 1, -1 do
        local b = self._bindings[i]
        if not b.inst or not b.inst.Parent then

            local alive = pcall(function() return b.inst.ClassName end)
            if not alive then
                table.remove(self._bindings, i)
            end
        end
        if b.inst then
            local shouldApply = true
            if b.cond then
                local ok, res = pcall(b.cond)
                shouldApply = ok and res == true
            end
            if shouldApply then
                local val = self.Tokens[b.token]
                if val ~= nil then
                    pcall(function() b.inst[b.prop] = val end)
                end
            end
        end
    end

    for _, fn in ipairs(self._listeners) do
        pcall(fn, self.Tokens)
    end
end

local function snapshot(tokens)
    local copy = {}
    for k, v in pairs(tokens) do
        copy[k] = v
    end
    return copy
end

function ThemeManager:SetAccent(accentColor)
    if typeof(accentColor) ~= "Color3" then return end
    local old = snapshot(self.Tokens)
    local derived = self._themeModule.BuildFromAccent(accentColor)
    for k, v in pairs(derived) do
        self.Tokens[k] = v
    end
    self:_propagate(old)
end

function ThemeManager:ApplyPreset(presetName)
    local base = self._themeModule.Presets[self._themeModule.Default or "Obsidian Mono Glass"]
    local preset = self._themeModule.Presets[presetName]
    if not preset then return false end
    local old = snapshot(self.Tokens)
    for k, v in pairs(base) do
        self.Tokens[k] = v
    end
    for k, v in pairs(preset) do
        self.Tokens[k] = v
    end
    self.CurrentName = presetName
    self:_propagate(old)
    return true
end

function ThemeManager:GetPresetNames()
    local names = {}
    for k in pairs(self._themeModule.Presets) do
        table.insert(names, k)
    end
    table.sort(names)
    return names
end

return ThemeManager
    end)()
    __DwagUIModules.UIBackend = (function()

local CoreGui = nil
pcall(function() CoreGui = game:GetService("CoreGui") end)
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local _isMobile = (UIS.TouchEnabled and not UIS.KeyboardEnabled) or (UIS.TouchEnabled and UIS.MouseEnabled == false)

local UIBackend = {}

local GOTHAM_FAMILY = "rbxasset://fonts/families/GothamSSm.json"
local MONO_FAMILY   = "rbxasset://fonts/families/RobotoMono.json"

local WEIGHT_MAP = {
    Regular   = Enum.FontWeight.Regular,
    Medium    = Enum.FontWeight.Medium,
    SemiBold  = Enum.FontWeight.SemiBold,
    Bold      = Enum.FontWeight.Bold,
    ExtraBold = Enum.FontWeight.ExtraBold,
}

local FALLBACK_ENUM = {
    Regular   = Enum.Font.Gotham,
    Medium    = Enum.Font.GothamMedium,
    SemiBold  = Enum.Font.GothamSemibold,
    Bold      = Enum.Font.GothamBold,
    ExtraBold = Enum.Font.GothamBlack,
}

local function applyCrispFont(inst, fontEnum)
    local isMono = (fontEnum == Enum.Font.RobotoMono or fontEnum == Enum.Font.Code)
    local weightKey = "Medium"
    if fontEnum == Enum.Font.Gotham then weightKey = "Regular"
    elseif fontEnum == Enum.Font.GothamMedium then weightKey = "Medium"
    elseif fontEnum == Enum.Font.GothamSemibold then weightKey = "SemiBold"
    elseif fontEnum == Enum.Font.GothamBold then weightKey = "Bold"
    elseif fontEnum == Enum.Font.GothamBlack then weightKey = "ExtraBold" end

    local ok = pcall(function()
        inst.Font = isMono and Enum.Font.RobotoMono or (FALLBACK_ENUM[weightKey] or Enum.Font.GothamMedium)
    end)
    if not ok then
        pcall(function()
            inst.Font = isMono and Enum.Font.RobotoMono or (FALLBACK_ENUM[weightKey] or Enum.Font.GothamMedium)
        end)
    end
end

function UIBackend.DetectCapabilities()
    local hasDrawing = false
    pcall(function()
        hasDrawing = (type(Drawing) == "table" or typeof(Drawing) == "table") and type(Drawing.new) == "function"
    end)
    return {
        Instance = true,
        Drawing  = hasDrawing,
        GetHui   = (type(gethui) == "function"),
        PreferredUIBackend = "Instance",
    }
end

function UIBackend.ResolveGuiParent()
    local target = nil
    pcall(function()
        if type(gethui) == "function" then target = gethui() end
    end)
    if target then return target end
    local ok, cg = pcall(function() return CoreGui end)
    if ok and cg then
        local testOk = pcall(function() local t = Instance.new("Folder"); t.Parent = cg; t:Destroy() end)
        if testOk then return cg end
    end
    local lp = Players.LocalPlayer
    if lp then
        local okP, pg = pcall(function() return lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5) end)
        if okP and pg then return pg end
    end
    return nil
end

UIBackend.Instance = {}

function UIBackend.Instance.ApplyFont(inst, fontEnum)
    applyCrispFont(inst, fontEnum)
end

function UIBackend.Instance.Create(className, props, parent)
    local obj = Instance.new(className)
    if className == "ScreenGui" then
        pcall(function() obj.AutoLocalize = false end)
    elseif className == "TextBox" then
        obj.ClipsDescendants = true
        pcall(function() obj.TextTruncate = Enum.TextTruncate.AtEnd end)
    end
    local requestedFont = nil
    if props then
        for k, v in pairs(props) do
            if k == "Font" then
                requestedFont = v
            else
                obj[k] = v
            end
        end
    end
    if requestedFont ~= nil then
        applyCrispFont(obj, requestedFont)
    end

    if props and props.BackgroundColor3 ~= nil then
        local currentTransparency = 0
        pcall(function() currentTransparency = obj.BackgroundTransparency end)
        if currentTransparency < 1 then
            local minimumTransparency = nil
            if className == "Frame" then
                local size = props.Size
                local isLargeSurface = props.AutomaticSize ~= nil
                    or (size and (size.Y.Scale > 0.2 or size.Y.Offset >= 36))
                if isLargeSurface then
                    minimumTransparency = 0.18
                end
            elseif className == "TextButton" or className == "TextBox" then
                minimumTransparency = 0.10
            end
            if minimumTransparency then
                obj.BackgroundTransparency = math.max(currentTransparency, minimumTransparency)
            end
        end
    end

    if parent then
        obj.Parent = parent
    end
    return obj
end

function UIBackend.Instance.Corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = parent
    return c
end

function UIBackend.Instance.Stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(255, 255, 255)
    s.Thickness = thickness or 1
    s.Transparency = transparency ~= nil and transparency or 0.93
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

function UIBackend.Instance.Padding(parent, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, top or 0)
    p.PaddingBottom = UDim.new(0, bottom or top or 0)
    p.PaddingLeft   = UDim.new(0, left or top or 0)
    p.PaddingRight  = UDim.new(0, right or left or top or 0)
    p.Parent = parent
    return p
end

function UIBackend.Instance.Shadow(parent, transparency)
    local sh = Instance.new("ImageLabel")
    sh.Name = "AmbientShadow"
    sh.BackgroundTransparency = 1
    sh.Image = "rbxassetid://1316045217"
    sh.ImageColor3 = Color3.fromRGB(0, 0, 0)
    sh.ImageTransparency = transparency or 0.35
    sh.ScaleType = Enum.ScaleType.Slice
    sh.SliceCenter = Rect.new(10, 10, 118, 118)
    sh.Size = UDim2.new(1, 36, 1, 36)
    sh.Position = UDim2.fromOffset(-18, -16)
    sh.ZIndex = 0
    sh.Parent = parent
    return sh
end

function UIBackend.Instance.Gradient(parent, c1, c2, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2),
    })
    g.Rotation = rotation or 90
    g.Parent = parent
    return g
end

UIBackend.Drawing = {}

function UIBackend.Drawing.IsSupported()
    return UIBackend.DetectCapabilities().Drawing
end

function UIBackend.Drawing.Create(drawType, props)
    if not UIBackend.Drawing.IsSupported() then return nil end
    local ok, obj = pcall(Drawing.new, drawType)
    if not ok or not obj then return nil end
    if props then
        for k, v in pairs(props) do
            pcall(function() obj[k] = v end)
        end
    end
    return obj
end

function UIBackend.Drawing.Destroy(obj)
    if not obj then return end
    pcall(function()
        obj.Visible = false
        if obj.Remove then obj:Remove()
        elseif obj.Destroy then obj:Destroy() end
    end)
end

return UIBackend
    end)()
    __DwagUIModules.InputManager = (function()

local UIS = game:GetService("UserInputService")

local InputManager = {}
InputManager.__index = InputManager

function InputManager.new(cleanup)
    local self = setmetatable({
        _changedHandlers = {},
        _endedHandlers   = {},
        _nextId          = 0,
    }, InputManager)

    local c1 = UIS.InputChanged:Connect(function(input)
        for _, fn in pairs(self._changedHandlers) do
            pcall(fn, input)
        end
    end)
    local c2 = UIS.InputEnded:Connect(function(input)
        for _, fn in pairs(self._endedHandlers) do
            pcall(fn, input)
        end
    end)

    if cleanup then
        cleanup:AddConnection(c1)
        cleanup:AddConnection(c2)
        cleanup:AddCallback(function()
            table.clear(self._changedHandlers)
            table.clear(self._endedHandlers)
        end)
    end

    return self
end

function InputManager:IsTyping()
    local focused = nil
    pcall(function() focused = UIS:GetFocusedTextBox() end)
    return focused ~= nil
end

function InputManager:OnInputChanged(fn)
    self._nextId = self._nextId + 1
    local id = self._nextId
    self._changedHandlers[id] = fn
    return function()
        self._changedHandlers[id] = nil
    end
end

function InputManager:OnInputEnded(fn)
    self._nextId = self._nextId + 1
    local id = self._nextId
    self._endedHandlers[id] = fn
    return function()
        self._endedHandlers[id] = nil
    end
end

function InputManager:BeginDrag(onMove, onEnd)
    local unsubMove, unsubEnd
    local active = true
    unsubMove = self:OnInputChanged(function(input)
        if not active then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            pcall(onMove, input)
        end
    end)
    unsubEnd = self:OnInputEnded(function(input)
        if not active then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            active = false
            if unsubMove then unsubMove() end
            if unsubEnd then unsubEnd() end
            if onEnd then pcall(onEnd, input) end
        end
    end)
    return function()
        if not active then return end
        active = false
        if unsubMove then unsubMove() end
        if unsubEnd then unsubEnd() end
    end
end

return InputManager
    end)()
    __DwagUIModules.KeybindManager = (function()

local UIS = game:GetService("UserInputService")

local KeybindManager = {}
KeybindManager.__index = KeybindManager

local CLEAR_KEYS = {
    Escape    = true,
    Backspace = true,
    Delete    = true,
}

local function normalizeKey(key)
    if not key then return "NONE" end
    local s = tostring(key)
    if s == "" or s == "Unknown" or s == "NONE" or s == "None" then
        return "NONE"
    end
    return s
end

function KeybindManager.new(cleanup, inputManager, onConflictFn)
    local self = setmetatable({
        _entries       = {},
        _capturing     = nil,
        _inputManager  = inputManager,
        _onConflict    = onConflictFn,
        _menuKey       = "RightAlt",
        _menuCallback  = nil,
        _debounceSec   = 0.12,
        _enabled       = true,
    }, KeybindManager)

    local conn = UIS.InputBegan:Connect(function(input, gameProcessed)
        if not self._enabled then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode == Enum.KeyCode.Unknown then return end

        local keyName = input.KeyCode.Name

        if self._capturing then
            if self._inputManager and self._inputManager:IsTyping() then return end
            local cap = self._capturing
            self._capturing = nil
            if CLEAR_KEYS[keyName] then
                if cap.onCaptured then pcall(cap.onCaptured, "NONE") end
            else
                if cap.onCaptured then pcall(cap.onCaptured, keyName) end
            end
            return
        end

        if gameProcessed then return end
        if self._inputManager and self._inputManager:IsTyping() then return end

        if self._menuKey ~= "NONE" and keyName == self._menuKey and self._menuCallback then
            pcall(self._menuCallback)
            return
        end

        local now = os.clock()
        for _, entry in pairs(self._entries) do
            if entry.key ~= "NONE" and entry.key == keyName then
                if (now - (entry.lastFired or 0)) >= (entry.debounce or self._debounceSec) then
                    entry.lastFired = now
                    if entry.callback then
                        task.spawn(entry.callback, keyName)
                    end
                end
            end
        end
    end)

    if cleanup then
        cleanup:AddConnection(conn)
        cleanup:AddCallback(function()
            self._enabled = false
            self._capturing = nil
            table.clear(self._entries)
        end)
    end

    return self
end

function KeybindManager:SetMenuToggle(keyName, callback)
    self._menuKey = normalizeKey(keyName)
    if callback then self._menuCallback = callback end
end

function KeybindManager:GetMenuToggleKey()
    return self._menuKey
end

function KeybindManager:FindConflicts(keyName, excludeId)
    local norm = normalizeKey(keyName)
    if norm == "NONE" then return {} end
    local conflicts = {}
    if excludeId ~= "__MENU_TOGGLE__" and self._menuKey == norm then
        table.insert(conflicts, "Menu Toggle")
    end
    for id, entry in pairs(self._entries) do
        if id ~= excludeId and entry.key == norm then
            table.insert(conflicts, id)
        end
    end
    return conflicts
end

function KeybindManager:Register(id, initialKey, callback, onChanged)
    local norm = normalizeKey(initialKey)
    local entry = {
        id        = id,
        key       = norm,
        callback  = callback,
        onChanged = onChanged,
        lastFired = 0,
        debounce  = self._debounceSec,
    }
    self._entries[id] = entry
    return entry
end

function KeybindManager:Unregister(id)
    if self._capturing and self._capturing.id == id then
        self._capturing = nil
    end
    self._entries[id] = nil
end

function KeybindManager:Reassign(id, newKey, silent)
    local norm = normalizeKey(newKey)
    local entry = self._entries[id]
    if not entry then return norm, {} end

    local conflicts = self:FindConflicts(norm, id)
    entry.key = norm

    if not silent and #conflicts > 0 and self._onConflict then
        pcall(self._onConflict, id, norm, conflicts)
    end
    if not silent and entry.onChanged then
        pcall(entry.onChanged, norm)
    end
    return norm, conflicts
end

function KeybindManager:BeginCapture(id, onCaptured, onCancel)
    if self._capturing and self._capturing.onCancel then
        pcall(self._capturing.onCancel)
    end
    self._capturing = {
        id         = id,
        onCaptured = onCaptured,
        onCancel   = onCancel,
    }
end

function KeybindManager:CancelCapture(id)
    if self._capturing and (not id or self._capturing.id == id) then
        local cancel = self._capturing.onCancel
        self._capturing = nil
        if cancel then pcall(cancel) end
    end
end

function KeybindManager:Export()
    local out = {}
    for id, entry in pairs(self._entries) do
        if entry.key ~= "NONE" then
            out[id] = entry.key
        end
    end
    return out
end

function KeybindManager:GetAll()
    local list = {}
    for id, entry in pairs(self._entries) do
        if entry.key ~= "NONE" then
            table.insert(list, { Id = id, Key = entry.key })
        end
    end
    table.sort(list, function(a, b) return a.Id < b.Id end)
    return list
end

return KeybindManager
    end)()
    __DwagUIModules.StateManager = (function()

local StateManager = {}
StateManager.__index = StateManager

function StateManager.new(externalState)
    return setmetatable({
        _store      = externalState or {},
        _components = {},
        _listeners  = {},
    }, StateManager)
end

function StateManager:BindComponent(key, componentObj, initialValue)
    if not key then return end
    self._components[key] = componentObj
    if initialValue ~= nil and self._store[key] == nil then
        self._store[key] = initialValue
    end
end

function StateManager:Get(key)
    return self._store[key]
end

function StateManager:Set(key, value, silent)
    self._store[key] = value
    if not silent and self._listeners[key] then
        for _, fn in ipairs(self._listeners[key]) do
            pcall(fn, value)
        end
    end
end

function StateManager:PushToComponent(key, value, silent)
    self._store[key] = value
    local comp = self._components[key]
    if comp and comp.Set then
        pcall(function() comp:Set(value, silent) end)
    end
end

function StateManager:Subscribe(key, fn)
    if not self._listeners[key] then self._listeners[key] = {} end
    table.insert(self._listeners[key], fn)
end

function StateManager:GetComponent(key)
    return self._components[key]
end

function StateManager:ExportSnapshot()
    local snap = {}
    for k, v in pairs(self._store) do
        if typeof(v) ~= "Color3" then
            snap[k] = v
        end
    end
    return snap
end

return StateManager
    end)()
    __DwagUIModules.Notification = (function()

local Notification = {}
Notification.__index = Notification

function Notification.new(ctx)
    local self = setmetatable({
        _ctx      = ctx,
        _gui      = nil,
        _list     = nil,
        _scaleObj = nil,
        _enabled  = true,
    }, Notification)
    return self
end

function Notification:SetEnabled(enabled)
    self._enabled = (enabled ~= false)
end

function Notification:SetScale(scaleVal)
    if self._scaleObj then
        self._scaleObj.Scale = math.clamp(tonumber(scaleVal) or 1.0, 0.5, 1.5)
    end
end

function Notification:_ensureContainer()
    if self._gui and self._gui.Parent then return end
    local ui = self._ctx.Backend.Instance
    local parent = self._ctx.Backend.ResolveGuiParent()
    local existing = parent and parent:FindFirstChild("DwagUI_Notif")
    if existing then pcall(function() existing:Destroy() end) end

    self._gui = ui.Create("ScreenGui", {
        Name = "DwagUI_Notif",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 1000,
    }, parent)

    local isMob = _isMobile
    self._scaleObj = ui.Create("UIScale", { Scale = isMob and 0.84 or 1.0 }, self._gui)
    local listW = isMob and 236 or 316
    self._list = ui.Create("Frame", {
        Size = UDim2.new(0, listW, 1, -24),
        Position = UDim2.new(1, -(listW + 10), 0, 12),
        BackgroundTransparency = 1,
    }, self._gui)

    ui.Create("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding = UDim.new(0, 8),
    }, self._list)

    if self._ctx.Cleanup then
        self._ctx.Cleanup:AddInstance(self._gui)
    end
end

function Notification:Push(opts)
    if not self._enabled then return end
    opts = opts or {}
    self:_ensureContainer()

    local ui    = self._ctx.Backend.Instance
    local theme = self._ctx.ThemeManager
    local anim  = self._ctx.Animation
    local T     = theme.Tokens
    local dur   = tonumber(opts.Duration) or 3.5

    local toast = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = T.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self._list)
    ui.Corner(toast, 8)
    local border = ui.Stroke(toast, T.BorderAccent, 1, 1)

    local bar = ui.Create("Frame", {
        Size = UDim2.new(0, 3, 1, -14),
        Position = UDim2.new(0, 6, 0, 7),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
    }, toast)
    ui.Corner(bar, 2)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 18),
        Position = UDim2.new(0, 18, 0, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(opts.Title or "COOKIES HUB"),
    }, toast)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -26, 0, 28),
        Position = UDim2.new(0, 18, 0, 27),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Text = tostring(opts.Content or opts.Description or ""),
    }, toast)

    local progBg = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        Position = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
    }, toast)
    local progFill = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
    }, progBg)

    anim.Tween(toast, { BackgroundTransparency = 0.04 }, "Notification")
    anim.Tween(border, { Transparency = T.BorderAccentAlpha }, "Notification")
    anim.Tween(progFill, { Size = UDim2.new(0, 0, 1, 0) }, dur, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)

    task.delay(dur, function()
        if not toast or not toast.Parent then return end
        anim.Tween(toast, { BackgroundTransparency = 1 }, 0.22)
        anim.Tween(border, { Transparency = 1 }, 0.22)
        task.wait(0.24)
        if toast and toast.Parent then
            pcall(function() toast:Destroy() end)
        end
    end)
end

return Notification
    end)()
    __DwagUIModules.Tooltip = (function()

local Tooltip = {}
Tooltip.__index = Tooltip

function Tooltip.new(ctx, hostFrame)
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local box = ui.Create("Frame", {
        Name = "DwagTooltip",
        Size = UDim2.fromOffset(200, 28),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = T.Background,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 200,
    }, hostFrame)
    ui.Corner(box, 6)
    ui.Stroke(box, T.BorderAccent, 1, T.BorderAccentAlpha)
    ui.Padding(box, 5, 5, 9, 9)

    local lbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(0, 0),
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = T.TextPrimary,
        TextWrapped = true,
        Text = "",
        ZIndex = 201,
    }, box)

    return setmetatable({
        _box  = box,
        _lbl  = lbl,
        _host = hostFrame,
    }, Tooltip)
end

function Tooltip:Attach(target, text)
    if not target or not text or text == "" then return end
    target.MouseEnter:Connect(function()
        self._lbl.Text = tostring(text)
        local relX = target.AbsolutePosition.X - self._host.AbsolutePosition.X + 8
        local relY = target.AbsolutePosition.Y - self._host.AbsolutePosition.Y - 30
        if relY < 8 then
            relY = target.AbsolutePosition.Y - self._host.AbsolutePosition.Y + target.AbsoluteSize.Y + 6
        end
        self._box.Position = UDim2.fromOffset(math.max(8, relX), math.max(8, relY))
        self._box.Visible = true
    end)
    target.MouseLeave:Connect(function()
        self._box.Visible = false
    end)
end

return Tooltip
    end)()
    __DwagUIModules.Controls = (function()

local Controls = {}

local function colorToHex(c)
    return string.format("#%02X%02X%02X",
        math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.B * 255 + 0.5), 0, 255))
end

local function hexToColor(hex)
    if type(hex) ~= "string" then return nil end
    local clean = hex:gsub("#", ""):gsub("%s+", "")
    if #clean ~= 6 then return nil end
    local r = tonumber(clean:sub(1, 2), 16)
    local g = tonumber(clean:sub(3, 4), 16)
    local b = tonumber(clean:sub(5, 6), 16)
    if not (r and g and b) then return nil end
    return Color3.fromRGB(r, g, b)
end

local function addBottomDivider(ui, parent)
    ui.Create("Frame", {
        Size = UDim2.new(1, -8, 0, 1),
        Position = UDim2.new(0, 4, 1, -1),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.94,
        BorderSizePixel = 0,
    }, parent)
end

local function openFullColorPickerPopup(ctx, windowObj, anchorInst, currentColor, defaultColor, onSelect)
    if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens
    local win   = windowObj.Frame
    local sc    = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1

    local abs = (anchorInst.AbsolutePosition - win.AbsolutePosition) / sc
    local ancW = anchorInst.AbsoluteSize.X / sc
    local ancH = anchorInst.AbsoluteSize.Y / sc
    local winW = win.AbsoluteSize.X / sc
    local winH = win.AbsoluteSize.Y / sc

    local pw, ph = 242, 272
    local px = math.clamp(abs.X + ancW - pw, 10, math.max(10, winW - pw - 10))
    local py = abs.Y + ancH + 6
    if py + ph > winH - 10 then
        py = math.max(10, abs.Y - ph - 6)
    end

    local h, s, v = Color3.toHSV(currentColor or Color3.fromRGB(240, 153, 60))
    local defCol  = defaultColor or Color3.fromRGB(240, 153, 60)

    local popup = ui.Create("Frame", {
        Name = "ObsidianColorPickerPopup",
        Size = UDim2.fromOffset(pw, ph),
        Position = UDim2.fromOffset(px, py),
        BackgroundColor3 = T.Background,
        BorderSizePixel = 0,
        ZIndex = 150,
        ClipsDescendants = true,
    }, win)
    ui.Corner(popup, 10)
    ui.Stroke(popup, T.Accent, 1.2, 0.35)

    local svBox = ui.Create("TextButton", {
        Size = UDim2.fromOffset(pw - 20, 120),
        Position = UDim2.fromOffset(10, 10),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 151,
        ClipsDescendants = true,
    }, popup)
    ui.Corner(svBox, 7)
    ui.Stroke(svBox, T.BorderSubtle, 1, 0.90)

    local whiteLayer = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 152,
    }, svBox)
    local wg = Instance.new("UIGradient")
    wg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) })
    wg.Parent = whiteLayer

    local blackLayer = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 153,
    }, svBox)
    local bg = Instance.new("UIGradient")
    bg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) })
    bg.Rotation = 90
    bg.Parent = blackLayer

    local svKnob = ui.Create("Frame", {
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(s, 0, 1 - v, 0),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        ZIndex = 155,
    }, svBox)
    ui.Corner(svKnob, 6)
    ui.Stroke(svKnob, Color3.new(0, 0, 0), 1.5, 0.15)

    local hueBar = ui.Create("TextButton", {
        Size = UDim2.fromOffset(pw - 20, 14),
        Position = UDim2.fromOffset(10, 138),
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 151,
    }, popup)
    ui.Corner(hueBar, 7)
    local hg = Instance.new("UIGradient")
    hg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
    })
    hg.Parent = hueBar

    local hueKnob = ui.Create("Frame", {
        Size = UDim2.fromOffset(12, 16),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(h, 0, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
        ZIndex = 154,
    }, hueBar)
    ui.Corner(hueKnob, 4)
    ui.Stroke(hueKnob, Color3.new(0, 0, 0), 1, 0.2)

    local preview = ui.Create("Frame", {
        Size = UDim2.fromOffset(28, 26),
        Position = UDim2.fromOffset(10, 160),
        BackgroundColor3 = Color3.fromHSV(h, s, v),
        BorderSizePixel = 0,
        ZIndex = 151,
    }, popup)
    ui.Corner(preview, 6)
    ui.Stroke(preview, T.BorderSubtle, 1, 0.72)

    local hexBox = ui.Create("TextBox", {
        Size = UDim2.fromOffset(88, 26),
        Position = UDim2.fromOffset(44, 160),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = colorToHex(Color3.fromHSV(h, s, v)),
        ClearTextOnFocus = false,
        ZIndex = 151,
    }, popup)
    ui.Corner(hexBox, 6)
    ui.Stroke(hexBox, T.BorderSubtle, 1, 0.90)

    local rgbLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(92, 26),
        Position = UDim2.fromOffset(138, 160),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "",
        ZIndex = 151,
    }, popup)

    local function applyHSV(fire)
        local col = Color3.fromHSV(h, s, v)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
        hueKnob.Position = UDim2.new(h, 0, 0.5, 0)
        preview.BackgroundColor3 = col
        hexBox.Text = colorToHex(col)
        rgbLbl.Text = string.format("%d,%d,%d",
            math.floor(col.R * 255 + 0.5),
            math.floor(col.G * 255 + 0.5),
            math.floor(col.B * 255 + 0.5))
        if fire and onSelect then onSelect(col) end
    end
    applyHSV(false)

    local function updateSV(pos)
        local rx = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(svBox.AbsoluteSize.X, 1), 0, 1)
        local ry = math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(svBox.AbsoluteSize.Y, 1), 0, 1)
        s = rx; v = 1 - ry
        applyHSV(true)
    end
    svBox.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateSV(input.Position)
            inp:BeginDrag(function(m) updateSV(m.Position) end)
        end
    end)

    local function updateHue(pos)
        h = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
        applyHSV(true)
    end
    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            updateHue(input.Position)
            inp:BeginDrag(function(m) updateHue(m.Position) end)
        end
    end)

    hexBox.FocusLost:Connect(function()
        local parsed = hexToColor(hexBox.Text)
        if parsed then
            h, s, v = Color3.toHSV(parsed)
            applyHSV(true)
        else
            applyHSV(false)
        end
    end)

    local presets = {
        Color3.fromRGB(240, 153, 60),
        Color3.fromRGB(238, 94, 92),
        Color3.fromRGB(236, 110, 173),
        Color3.fromRGB(160, 120, 240),
        Color3.fromRGB(80, 150, 240),
        Color3.fromRGB(70, 200, 210),
        Color3.fromRGB(110, 204, 125),
        Color3.fromRGB(245, 200, 76),
    }
    local presetRow = ui.Create("Frame", {
        Size = UDim2.fromOffset(pw - 20, 22),
        Position = UDim2.fromOffset(10, 195),
        BackgroundTransparency = 1,
        ZIndex = 151,
    }, popup)
    ui.Create("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, presetRow)

    for _, pcol in ipairs(presets) do
        local sw = ui.Create("TextButton", {
            Size = UDim2.fromOffset(22, 22),
            BackgroundColor3 = pcol,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 152,
        }, presetRow)
        ui.Corner(sw, 5)
        ui.Stroke(sw, T.BorderSubtle, 1, 0.72)
        sw.MouseButton1Click:Connect(function()
            h, s, v = Color3.toHSV(pcol)
            applyHSV(true)
        end)
    end

    local resetBtn = ui.Create("TextButton", {
        Size = UDim2.fromOffset(136, 28),
        Position = UDim2.fromOffset(10, 232),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = "Reset Color",
        AutoButtonColor = false,
        ZIndex = 152,
    }, popup)
    ui.Corner(resetBtn, 6)
    ui.Stroke(resetBtn, T.BorderSubtle, 1, 0.90)
    resetBtn.MouseButton1Click:Connect(function()
        h, s, v = Color3.toHSV(defCol)
        applyHSV(true)
    end)

    local doneBtn = ui.Create("TextButton", {
        Size = UDim2.fromOffset(78, 28),
        Position = UDim2.fromOffset(154, 232),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = "Done",
        AutoButtonColor = false,
        ZIndex = 152,
    }, popup)
    ui.Corner(doneBtn, 6)
    doneBtn.MouseButton1Click:Connect(function()
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end
    end)

    popup.Size = UDim2.fromOffset(pw, 0)
    anim.Tween(popup, { Size = UDim2.fromOffset(pw, ph) }, "Dropdown")

    windowObj._activePopup = popup
    windowObj._closeActivePopup = function()
        if popup and popup.Parent then pcall(function() popup:Destroy() end) end
        windowObj._activePopup = nil
        windowObj._closeActivePopup = nil
    end
end

local function attachInlineKeybind(ctx, parentRow, bindId, defaultKey, rightOffset, onTriggered, onBindChanged)
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local km    = ctx.KeybindManager
    local T     = theme.Tokens

    local btn = ui.Create("TextButton", {
        Name = "InlineKeybind",
        Size = UDim2.fromOffset(48, 24),
        Position = UDim2.new(1, -(rightOffset + 48), 0.5, -12),
        BackgroundColor3 = T.Header,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextMuted,
        Text = "NONE",
        AutoButtonColor = false,
        ZIndex = 12,
    }, parentRow)
    ui.Corner(btn, 6)
    local bStroke = ui.Stroke(btn, T.BorderSubtle, 1, 0.88)

    local kbObj = {
        Value = tostring(defaultKey or "NONE"),
        CurrentKeybind = tostring(defaultKey or "NONE"),
        Callback = onTriggered,
    }
    local isListening = false

    local function paint()
        isListening = false
        local isEmpty = (kbObj.Value == "" or kbObj.Value == "NONE")
        btn.Text = isEmpty and "NONE" or tostring(kbObj.Value)
        btn.TextColor3 = isEmpty and T.TextMuted or T.TextPrimary
        bStroke.Color = isEmpty and T.BorderSubtle or T.Accent
        bStroke.Transparency = isEmpty and 0.88 or 0.35
    end

    km:Register(bindId, kbObj.Value, onTriggered, function(newKey)
        kbObj.Value = newKey
        kbObj.CurrentKeybind = newKey
        paint()
        if onBindChanged then pcall(onBindChanged, newKey) end
    end)

    function kbObj:Set(v, silent)
        local resolved = km:Reassign(bindId, v, silent)
        kbObj.Value = resolved
        kbObj.CurrentKeybind = resolved
        paint()
    end

    btn.MouseButton1Click:Connect(function()
        if isListening then
            km:CancelCapture(bindId)
            kbObj:Set("NONE")
            return
        end
        isListening = true
        btn.Text = "..."
        btn.TextColor3 = T.AccentBright
        bStroke.Color = T.AccentBright
        bStroke.Transparency = 0.1
        km:BeginCapture(bindId, function(capturedKey)
            kbObj:Set(capturedKey, false)
        end, paint)
    end)

    theme:OnChange(function()
        if not isListening then paint() end
    end)

    paint()
    return kbObj
end

function Controls.Toggle(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Toggle")
    local descStr  = opts.Description or opts.Desc
    local val      = (opts.Default == true) or (opts.CurrentValue == true) or (opts.Value == true)
    local hasDesc  = type(descStr) == "string" and #descStr > 0
    local rowH     = hasDesc and 48 or 38

    local row = ui.Create("TextButton", {
        Name = "Toggle_" .. titleStr,
        Size = UDim2.new(1, 0, 0, rowH),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 7)
    addBottomDivider(ui, row)

    local ind = ui.Create("Frame", {
        Size = UDim2.fromOffset(4, 14),
        Position = UDim2.new(0, 4, 0.5, -7),
        BackgroundColor3 = val and T.AccentBright or T.TrackOff,
        BackgroundTransparency = val and 0 or 0.5,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(ind, 2)

    local rightUsed = 6
    local obj = { Value = val }

    if opts.Keybind ~= false and (opts.Keybind ~= nil or opts.WithKeybind) then
        local bindId = opts.KeybindId or titleStr
        local kbObj = attachInlineKeybind(ctx, row, bindId, opts.Keybind or "NONE", rightUsed, function(key)
            if opts.KeybindCallback then
                opts.KeybindCallback(key, obj)
            else
                obj:Set(not val)
            end
        end, opts.OnBindChanged)
        obj.Keybind = kbObj
        rightUsed = rightUsed + 56
    end

    local pillW, pillH = 38, 20
    local pill = ui.Create("Frame", {
        Size = UDim2.fromOffset(pillW, pillH),
        Position = UDim2.new(1, -(rightUsed + pillW), 0.5, -pillH / 2),
        BackgroundColor3 = val and T.Accent or T.TrackOff,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 11)
    local pillStroke = ui.Stroke(pill, val and T.AccentBright or T.BorderSubtle, 1, val and 0.35 or 0.90)

    local knob = ui.Create("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = val and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
    }, pill)
    ui.Corner(knob, 8)
    rightUsed = rightUsed + pillW + 10

    if opts.Color ~= nil then
        local curCol = opts.Color
        local defCol = opts.Color
        local swatch = ui.Create("TextButton", {
            Size = UDim2.fromOffset(20, 18),
            Position = UDim2.new(1, -(rightUsed + 20), 0.5, -9),
            BackgroundColor3 = curCol,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 12,
        }, row)
        ui.Corner(swatch, 5)
        ui.Stroke(swatch, T.TextPrimary, 1, 0.55)

        local cpObj = { Value = curCol }
        function cpObj:Set(col, silent)
            curCol = col; cpObj.Value = col
            swatch.BackgroundColor3 = col
            if not silent and opts.ColorCallback then task.spawn(opts.ColorCallback, col) end
        end
        swatch.MouseButton1Click:Connect(function()
            openFullColorPickerPopup(ctx, windowObj, swatch, curCol, defCol, function(c) cpObj:Set(c, false) end)
        end)
        obj.ColorPicker = cpObj
        rightUsed = rightUsed + 28
    end

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -(rightUsed + 20), 0, 18),
        Position = UDim2.new(0, 16, 0, hasDesc and 7 or 10),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -(rightUsed + 20), 0, 14),
            Position = UDim2.new(0, 16, 0, 26),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextColor3 = T.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = descStr,
        }, row)
    end

    local function renderState(animated)
        local dur = animated and "Toggle" or 0
        anim.Tween(pill, { BackgroundColor3 = val and T.Accent or T.TrackOff }, dur)
        anim.Tween(knob, { Position = val and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3) }, dur)
        anim.Tween(ind, { BackgroundColor3 = val and T.AccentBright or T.TrackOff, BackgroundTransparency = val and 0 or 0.55 }, dur)
        pillStroke.Color = val and T.AccentBright or T.BorderSubtle
        pillStroke.Transparency = val and 0.35 or 0.90
    end

    function obj:Set(v, silent)
        val = (v == true)
        obj.Value = val
        renderState(true)
        if not silent and opts.Callback then task.spawn(opts.Callback, val) end
    end

    theme:OnChange(function() renderState(false) end)

    row.MouseEnter:Connect(function() anim.Tween(row, { BackgroundTransparency = 0.65 }, "Hover") end)
    row.MouseLeave:Connect(function() anim.Tween(row, { BackgroundTransparency = 1 }, "Hover") end)
    row.MouseButton1Click:Connect(function() obj:Set(not val) end)

    renderState(false)
    return obj
end

function Controls.Checkbox(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Checkbox")
    local val      = (opts.Default == true) or (opts.CurrentValue == true)

    local row = ui.Create("TextButton", {
        Name = "Checkbox_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 7)
    addBottomDivider(ui, row)

    local box = ui.Create("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = UDim2.new(0, 8, 0.5, -8.5),
        BackgroundColor3 = val and T.Accent or T.Header,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(box, 5)
    local boxStroke = ui.Stroke(box, val and T.AccentBright or T.BorderSubtle, 1, val and 0.30 or 0.85)

    local mark = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = val and "✓" or "",
    }, box)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local obj = { Value = val }
    local function paint(animated)
        anim.Tween(box, { BackgroundColor3 = val and T.Accent or T.Header }, animated and "Toggle" or 0)
        mark.Text = val and "✓" or ""
        boxStroke.Color = val and T.AccentBright or T.BorderSubtle
        boxStroke.Transparency = val and 0.30 or 0.85
    end

    function obj:Set(v, silent)
        val = (v == true); obj.Value = val; paint(true)
        if not silent and opts.Callback then task.spawn(opts.Callback, val) end
    end

    theme:OnChange(function() paint(false) end)
    row.MouseEnter:Connect(function() anim.Tween(row, { BackgroundTransparency = 0.65 }, "Hover") end)
    row.MouseLeave:Connect(function() anim.Tween(row, { BackgroundTransparency = 1 }, "Hover") end)
    row.MouseButton1Click:Connect(function() obj:Set(not val) end)
    return obj
end

function Controls.Slider(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Slider")
    local vtbl     = type(opts.Value) == "table" and opts.Value or {}
    local mn       = tonumber(opts.Min or vtbl.Min) or 0
    local mx       = tonumber(opts.Max or vtbl.Max) or 100
    local step     = tonumber(opts.Step or opts.Increment) or 1
    local suffix   = tostring(opts.Suffix or "")
    local cur      = tonumber(opts.Default or vtbl.Default) or mn

    local row = ui.Create("Frame", {
        Name = "Slider_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -130, 0, 18),
        Position = UDim2.new(0, 8, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local valLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(66, 18),
        Position = UDim2.new(1, -122, 0, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "",
    }, row)

    local function makeStepBtn(txt, offX)
        local b = ui.Create("TextButton", {
            Size = UDim2.fromOffset(20, 18),
            Position = UDim2.new(1, offX, 0, 6),
            BackgroundColor3 = T.InputBg,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = T.TextSecondary,
            Text = txt,
            AutoButtonColor = false,
        }, row)
        ui.Corner(b, 5)
        ui.Stroke(b, T.BorderSubtle, 1, 0.90)
        b.MouseEnter:Connect(function() anim.Tween(b, { BackgroundColor3 = T.SurfaceHover, TextColor3 = T.TextPrimary }, "Hover") end)
        b.MouseLeave:Connect(function() anim.Tween(b, { BackgroundColor3 = T.InputBg, TextColor3 = T.TextSecondary }, "Hover") end)
        return b
    end
    local minusBtn = makeStepBtn("-", -48)
    local plusBtn  = makeStepBtn("+", -24)

    local trackHit = ui.Create("TextButton", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.new(0, 8, 0, 26),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
    }, row)

    local track = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 4),
        Position = UDim2.new(0, 0, 0.5, -2),
        BackgroundColor3 = T.TrackOff,
        BorderSizePixel = 0,
    }, trackHit)
    ui.Corner(track, 2)

    local fill = ui.Create("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
    }, track)
    ui.Corner(fill, 2)
    theme:Bind(fill, "BackgroundColor3", "AccentBright")

    local thumb = ui.Create("Frame", {
        Size = UDim2.fromOffset(13, 13),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = T.TextPrimary,
        BorderSizePixel = 0,
    }, track)
    ui.Corner(thumb, 7)
    local thumbStroke = ui.Stroke(thumb, T.Accent, 1.5, 0.15)
    theme:Bind(thumbStroke, "Color", "Accent")

    local function fmt(v)
        if step < 1 then return string.format("%.2f%s", v, suffix) end
        return tostring(math.floor(v + 0.5)) .. suffix
    end

    local obj = { Value = cur }
    function obj:Set(v, silent)
        v = tonumber(v) or mn
        v = math.clamp(math.floor((v - mn) / step + 0.5) * step + mn, mn, mx)
        cur = v; obj.Value = cur
        local pct = mx == mn and 0 or math.clamp((cur - mn) / (mx - mn), 0, 1)
        anim.Tween(fill, { Size = UDim2.new(pct, 0, 1, 0) }, silent and 0 or "Slider", Enum.EasingStyle.Quad)
        anim.Tween(thumb, { Position = UDim2.new(pct, 0, 0.5, 0) }, silent and 0 or "Slider", Enum.EasingStyle.Quad)
        valLbl.Text = fmt(cur)
        if not silent and opts.Callback then task.spawn(opts.Callback, cur) end
    end

    local function setFromX(px)
        local w = math.max(track.AbsoluteSize.X, 1)
        local pct = math.clamp((px - track.AbsolutePosition.X) / w, 0, 1)
        obj:Set(mn + pct * (mx - mn))
    end

    trackHit.MouseEnter:Connect(function() anim.Tween(thumb, { Size = UDim2.fromOffset(16, 16) }, "Hover", Enum.EasingStyle.Back) end)
    trackHit.MouseLeave:Connect(function() anim.Tween(thumb, { Size = UDim2.fromOffset(13, 13) }, "Hover") end)
    trackHit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            anim.Tween(thumb, { Size = UDim2.fromOffset(17, 17) }, "Press", Enum.EasingStyle.Back)
            setFromX(input.Position.X)
            inp:BeginDrag(function(m) setFromX(m.Position.X) end, function()
                anim.Tween(thumb, { Size = UDim2.fromOffset(13, 13) }, "Hover")
            end)
        end
    end)

    minusBtn.MouseButton1Click:Connect(function() obj:Set(cur - step) end)
    plusBtn.MouseButton1Click:Connect(function() obj:Set(cur + step) end)

    obj:Set(cur, true)
    return obj
end

function Controls.Dropdown(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Dropdown")
    local values   = opts.Options or opts.Values or {}
    local selected = opts.Default or opts.Value
    if type(selected) == "table" then selected = selected[1] end
    selected = selected or values[1] or "None"

    local row = ui.Create("TextButton", {
        Name = "Dropdown_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 7)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(0.46, -8, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local pill = ui.Create("Frame", {
        Size = UDim2.new(0.52, -8, 0, 26),
        Position = UDim2.new(0.48, 2, 0.5, -13),
        BackgroundColor3 = T.InputBg,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 6)
    ui.Stroke(pill, T.BorderSubtle, 1, 0.88)

    local valLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -24, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(selected),
    }, pill)

    local arrow = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(18, 26),
        Position = UDim2.new(1, -20, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        Text = "▾",
    }, pill)

    local obj = { Value = selected }
    function obj:Set(v, silent)
        local sv = type(v) == "table" and v[1] or v
        if sv == nil then return end
        selected = tostring(sv); obj.Value = selected; valLbl.Text = selected
        if not silent and opts.Callback then task.spawn(opts.Callback, selected) end
    end
    function obj:SetOptions(newOpts)
        if type(newOpts) ~= "table" then return end
        values = newOpts
        if windowObj._activePopup and windowObj._activePopupOwner == row and windowObj._closeActivePopup then
            windowObj:_closeActivePopup()
        end
        if not table.find(values, selected) and #values > 0 then
            selected = tostring(values[1])
            obj.Value = selected
            valLbl.Text = selected
        end
    end

    local function openPopup()
        if windowObj._activePopup and windowObj._activePopupOwner == row then
            windowObj:_closeActivePopup()
            return
        end
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

        local win  = windowObj.Frame
        local sc   = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1
        local abs  = (row.AbsolutePosition - win.AbsolutePosition) / sc
        local rowW = row.AbsoluteSize.X / sc
        local rowH = row.AbsoluteSize.Y / sc
        local winH = win.AbsoluteSize.Y / sc

        local showSearch = (#values > 6)
        local searchH = showSearch and 32 or 0
        local listH   = math.min(#values * 28 + 8, 176)
        local totalH  = listH + searchH + 6
        local pw      = math.max(190, math.floor(rowW * 0.58))
        local px      = abs.X + rowW - pw
        local py      = abs.Y + rowH + 4
        if py + totalH > winH - 10 then py = math.max(10, abs.Y - totalH - 4) end

        local popup = ui.Create("Frame", {
            Name = "ObsidianDropdownPopup",
            Size = UDim2.fromOffset(pw, 0),
            Position = UDim2.fromOffset(px, py),
            BackgroundColor3 = T.Background,
            BorderSizePixel = 0,
            ZIndex = 140,
            ClipsDescendants = true,
        }, win)
        ui.Corner(popup, 8)
        ui.Stroke(popup, T.Accent, 1.1, 0.38)

        local searchBox = nil
        if showSearch then
            searchBox = ui.Create("TextBox", {
                Size = UDim2.new(1, -12, 0, 24),
                Position = UDim2.fromOffset(6, 6),
                BackgroundColor3 = T.SurfaceElevated,
                BorderSizePixel = 0,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = T.TextPrimary,
                PlaceholderText = "Filter options...",
                PlaceholderColor3 = T.TextMuted,
                Text = "",
                ClearTextOnFocus = false,
                ZIndex = 142,
            }, popup)
            ui.Corner(searchBox, 5)
            ui.Padding(searchBox, 0, 0, 8, 8)
        end

        local scroll = ui.Create("ScrollingFrame", {
            Size = UDim2.new(1, -8, 1, -(searchH + 8)),
            Position = UDim2.fromOffset(4, searchH + 4),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 141,
        }, popup)
        ui.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

        local optBtns = {}
        for _, optVal in ipairs(values) do
            local sVal = tostring(optVal)
            local isSel = (sVal == tostring(selected))
            local b = ui.Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 26),
                BackgroundColor3 = isSel and T.AccentDark or T.Header,
                BorderSizePixel = 0,
                Font = isSel and Enum.Font.GothamSemibold or Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = isSel and T.TextPrimary or T.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = "  " .. sVal,
                AutoButtonColor = false,
                ZIndex = 142,
            }, scroll)
            ui.Corner(b, 5)
            b.MouseEnter:Connect(function()
                if sVal ~= tostring(selected) then anim.Tween(b, { BackgroundColor3 = T.SurfaceHover, TextColor3 = T.TextPrimary }, "Hover") end
            end)
            b.MouseLeave:Connect(function()
                if sVal ~= tostring(selected) then anim.Tween(b, { BackgroundColor3 = T.Header, TextColor3 = T.TextSecondary }, "Hover") end
            end)
            b.MouseButton1Click:Connect(function()
                obj:Set(sVal)
                if windowObj._closeActivePopup then windowObj:_closeActivePopup() end
            end)
            table.insert(optBtns, { btn = b, key = sVal:lower() })
        end

        if searchBox then
            searchBox:GetPropertyChangedSignal("Text"):Connect(function()
                local q = searchBox.Text:lower()
                for _, item in ipairs(optBtns) do
                    item.btn.Visible = (q == "" or item.key:find(q, 1, true) ~= nil)
                end
            end)
        end

        arrow.Text = "▴"
        anim.Tween(popup, { Size = UDim2.fromOffset(pw, totalH) }, "Dropdown")

        windowObj._activePopup = popup
        windowObj._activePopupOwner = row
        windowObj._closeActivePopup = function()
            arrow.Text = "▾"
            local p = popup
            popup = nil
            if p and p.Parent then
                anim.Tween(p, { Size = UDim2.fromOffset(pw, 0) }, 0.14, Enum.EasingStyle.Quint, Enum.EasingDirection.In, function()
                    if p and p.Parent then pcall(function() p:Destroy() end) end
                end)
            end
            windowObj._activePopup = nil
            windowObj._activePopupOwner = nil
            windowObj._closeActivePopup = nil
        end
    end

    row.MouseEnter:Connect(function() anim.Tween(row, { BackgroundTransparency = 0.65 }, "Hover") end)
    row.MouseLeave:Connect(function() anim.Tween(row, { BackgroundTransparency = 1 }, "Hover") end)
    row.MouseButton1Click:Connect(openPopup)
    return obj
end

function Controls.MultiDropdown(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Multi Select")
    local values   = opts.Options or opts.Values or {}
    local selected = {}
    if type(opts.Default) == "table" then
        for _, v in ipairs(opts.Default) do selected[tostring(v)] = true end
    end

    local row = ui.Create("TextButton", {
        Name = "MultiDropdown_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 40),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 7)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(0.45, -8, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    local pill = ui.Create("Frame", {
        Size = UDim2.new(0.53, -8, 0, 26),
        Position = UDim2.new(0.47, 2, 0.5, -13),
        BackgroundColor3 = T.InputBg,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(pill, 6)
    ui.Stroke(pill, T.BorderSubtle, 1, 0.88)

    local summaryLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = "None",
    }, pill)

    local function getSelectedList()
        local out = {}
        for _, v in ipairs(values) do
            if selected[tostring(v)] then table.insert(out, tostring(v)) end
        end
        return out
    end

    local function updateSummary()
        local list = getSelectedList()
        summaryLbl.Text = #list == 0 and "None" or table.concat(list, ", ")
        summaryLbl.TextColor3 = #list == 0 and T.TextMuted or T.TextPrimary
    end
    updateSummary()

    local obj = { Value = getSelectedList() }
    function obj:Set(list, silent)
        table.clear(selected)
        if type(list) == "table" then
            for _, v in ipairs(list) do selected[tostring(v)] = true end
        end
        obj.Value = getSelectedList()
        updateSummary()
        if not silent and opts.Callback then task.spawn(opts.Callback, obj.Value) end
    end

    row.MouseButton1Click:Connect(function()
        if windowObj._activePopup and windowObj._activePopupOwner == row then
            windowObj:_closeActivePopup(); return
        end
        if windowObj._closeActivePopup then windowObj:_closeActivePopup() end

        local win  = windowObj.Frame
        local sc   = (windowObj.UIScale and windowObj.UIScale.Parent ~= nil) and math.max(windowObj.UIScale.Scale, 0.5) or 1
        local abs  = (row.AbsolutePosition - win.AbsolutePosition) / sc
        local rowW = row.AbsoluteSize.X / sc
        local rowH = row.AbsoluteSize.Y / sc
        local winH = win.AbsoluteSize.Y / sc

        local pw = math.max(210, math.floor(rowW * 0.6))
        local ph = math.min(#values * 28 + 68, 224)
        local px = abs.X + rowW - pw
        local py = abs.Y + rowH + 4
        if py + ph > winH - 10 then py = math.max(10, abs.Y - ph - 4) end

        local popup = ui.Create("Frame", {
            Name = "ObsidianMultiDropdownPopup",
            Size = UDim2.fromOffset(pw, 0),
            Position = UDim2.fromOffset(px, py),
            BackgroundColor3 = T.Background,
            BorderSizePixel = 0,
            ZIndex = 140,
            ClipsDescendants = true,
        }, win)
        ui.Corner(popup, 8)
        ui.Stroke(popup, T.Accent, 1.1, 0.38)

        local searchBox = ui.Create("TextBox", {
            Size = UDim2.new(1, -68, 0, 24),
            Position = UDim2.fromOffset(6, 6),
            BackgroundColor3 = T.SurfaceElevated,
            BorderSizePixel = 0,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextColor3 = T.TextPrimary,
            PlaceholderText = "Filter options...",
            PlaceholderColor3 = T.TextMuted,
            Text = "",
            ClearTextOnFocus = false,
            ZIndex = 142,
        }, popup)
        ui.Corner(searchBox, 5)
        ui.Padding(searchBox, 0, 0, 8, 8)

        local clearBtn = ui.Create("TextButton", {
            Size = UDim2.fromOffset(52, 24),
            Position = UDim2.new(1, -58, 0, 6),
            BackgroundColor3 = T.AccentDark,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextColor3 = T.TextPrimary,
            Text = "Clear",
            AutoButtonColor = false,
            ZIndex = 142,
        }, popup)
        ui.Corner(clearBtn, 5)

        local scroll = ui.Create("ScrollingFrame", {
            Size = UDim2.new(1, -8, 1, -40),
            Position = UDim2.fromOffset(4, 36),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = T.Accent,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ZIndex = 141,
        }, popup)
        ui.Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, scroll)

        local items = {}
        local function paintBtn(btn, key)
            local on = selected[key] == true
            btn.BackgroundColor3 = on and T.AccentDark or T.Header
            btn.TextColor3 = on and T.TextPrimary or T.TextSecondary
            btn.Text = (on and "  ✓ " or "    ") .. key
        end

        for _, optVal in ipairs(values) do
            local key = tostring(optVal)
            local b = ui.Create("TextButton", {
                Size = UDim2.new(1, -4, 0, 26),
                BackgroundColor3 = T.Header,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                AutoButtonColor = false,
                ZIndex = 142,
            }, scroll)
            ui.Corner(b, 5)
            paintBtn(b, key)
            b.MouseButton1Click:Connect(function()
                selected[key] = not selected[key]
                paintBtn(b, key)
                obj.Value = getSelectedList()
                updateSummary()
                if opts.Callback then task.spawn(opts.Callback, obj.Value) end
            end)
            table.insert(items, { btn = b, key = key, lower = key:lower() })
        end

        clearBtn.MouseButton1Click:Connect(function()
            table.clear(selected)
            for _, it in ipairs(items) do paintBtn(it.btn, it.key) end
            obj.Value = {}
            updateSummary()
            if opts.Callback then task.spawn(opts.Callback, obj.Value) end
        end)

        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local q = searchBox.Text:lower()
            for _, it in ipairs(items) do
                it.btn.Visible = (q == "" or it.lower:find(q, 1, true) ~= nil)
            end
        end)

        anim.Tween(popup, { Size = UDim2.fromOffset(pw, ph) }, "Dropdown")
        windowObj._activePopup = popup
        windowObj._activePopupOwner = row
        windowObj._closeActivePopup = function()
            if popup and popup.Parent then pcall(function() popup:Destroy() end) end
            windowObj._activePopup = nil
            windowObj._activePopupOwner = nil
            windowObj._closeActivePopup = nil
        end
    end)

    return obj
end

function Controls.ColorPicker(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Color")
    local current  = opts.Default or opts.Color or T.Accent
    local default  = current

    local row = ui.Create("TextButton", {
        Name = "ColorPicker_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = T.SurfaceHover,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    ui.Corner(row, 7)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    local hexLbl = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(62, 18),
        Position = UDim2.new(1, -104, 0.5, -9),
        BackgroundTransparency = 1,
        Font = Enum.Font.RobotoMono,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = colorToHex(current),
    }, row)

    local swatch = ui.Create("Frame", {
        Size = UDim2.fromOffset(24, 18),
        Position = UDim2.new(1, -34, 0.5, -9),
        BackgroundColor3 = current,
        BorderSizePixel = 0,
    }, row)
    ui.Corner(swatch, 5)
    ui.Stroke(swatch, T.TextPrimary, 1, 0.55)

    local obj = { Value = current }
    function obj:Set(col, silent)
        current = col; obj.Value = col
        swatch.BackgroundColor3 = col
        hexLbl.Text = colorToHex(col)
        if not silent and opts.Callback then task.spawn(opts.Callback, col) end
    end

    row.MouseEnter:Connect(function() anim.Tween(row, { BackgroundTransparency = 0.65 }, "Hover") end)
    row.MouseLeave:Connect(function() anim.Tween(row, { BackgroundTransparency = 1 }, "Hover") end)
    row.MouseButton1Click:Connect(function()
        openFullColorPickerPopup(ctx, windowObj, row, current, default, function(c) obj:Set(c, false) end)
    end)
    return obj
end

function Controls.Keybind(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Keybind")
    local row = ui.Create("Frame", {
        Name = "Keybind_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -76, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    return attachInlineKeybind(ctx, row, opts.Id or titleStr, opts.Value or opts.Default or "NONE", 6, opts.Callback, opts.OnBindChanged)
end

function Controls.Button(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.DisplayName or opts.Name or opts.Title or "Button")
    local descStr  = opts.Description or opts.Desc
    local hasDesc  = type(descStr) == "string" and #descStr > 0
    local isAccent = opts.Variant == "Accent" or opts.Accent == true

    local wrap = ui.Create("Frame", {
        Name = "ButtonWrap_" .. titleStr,
        Size = UDim2.new(1, 0, 0, hasDesc and 50 or 38),
        BackgroundTransparency = 1,
    }, parent)
    wrap:SetAttribute("SearchKey", titleStr)

    local row = ui.Create("TextButton", {
        Name = "Button_" .. titleStr,
        Size = UDim2.new(1, 0, 1, -4),
        Position = UDim2.fromOffset(0, 2),
        BackgroundColor3 = isAccent and T.AccentDark or T.InputBg,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "",
    }, wrap)
    ui.Corner(row, 7)
    local bStroke = ui.Stroke(row, isAccent and T.Accent or T.BorderSubtle, 1, isAccent and 0.45 or 0.90)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -36, 0, 17),
        Position = UDim2.new(0, 12, 0, hasDesc and 6 or 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, row)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -36, 0, 13),
            Position = UDim2.new(0, 12, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextColor3 = T.TextSecondary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = descStr,
        }, row)
    end

    local chev = ui.Create("TextLabel", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(1, -24, 0.5, -9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = T.AccentBright,
        Text = "",
    }, row)
    theme:Bind(chev, "TextColor3", "AccentBright")

    local btnObj = { Instance = row }
    if opts.Keybind then
        local rightUsed = 12
        local kbObj = attachInlineKeybind(ctx, row, opts.KeybindId or titleStr, opts.Keybind, rightUsed, function(k)
            if opts.Callback then task.spawn(opts.Callback) end
        end, opts.OnBindChanged)
        btnObj.Keybind = kbObj
        chev.Visible = false
    end

    row.MouseEnter:Connect(function()
        anim.Tween(row, { BackgroundColor3 = isAccent and T.Accent or T.SurfaceElevated }, "Hover")
        bStroke.Color = T.Accent
        bStroke.Transparency = 0.45
    end)
    row.MouseLeave:Connect(function()
        anim.Tween(row, { BackgroundColor3 = isAccent and T.AccentDark or T.InputBg }, "Hover")
        bStroke.Color = isAccent and T.Accent or T.BorderSubtle
        bStroke.Transparency = isAccent and 0.45 or 0.90
    end)
    row.MouseButton1Down:Connect(function()
        anim.Tween(row, { Size = UDim2.new(1, -4, 1, -6), Position = UDim2.fromOffset(2, 3) }, "Press")
    end)
    row.MouseButton1Up:Connect(function()
        anim.Tween(row, { Size = UDim2.new(1, 0, 1, -4), Position = UDim2.fromOffset(0, 2) }, "Hover")
    end)
    row.MouseButton1Click:Connect(function()
        if opts.Callback then task.spawn(opts.Callback) end
    end)
    return btnObj
end

function Controls.Input(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Input")
    local row = ui.Create("Frame", {
        Name = "Input_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 54),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, parent)
    row:SetAttribute("SearchKey", titleStr)
    addBottomDivider(ui, row)

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.new(0, 8, 0, 4),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
    }, row)

    local box = ui.Create("TextBox", {
        Size = UDim2.new(1, -16, 0, 26),
        Position = UDim2.new(0, 8, 0, 22),
        BackgroundColor3 = T.Header,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        PlaceholderText = tostring(opts.Placeholder or "Enter value..."),
        PlaceholderColor3 = T.TextMuted,
        Text = tostring(opts.CurrentValue or opts.Default or ""),
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    ui.Corner(box, 6)
    ui.Padding(box, 0, 0, 8, 8)
    local bStroke = ui.Stroke(box, T.BorderSubtle, 1, 0.88)

    box.Focused:Connect(function() bStroke.Color = T.Accent; bStroke.Transparency = 0.25 end)
    box.FocusLost:Connect(function(enterPressed)
        bStroke.Color = T.BorderSubtle; bStroke.Transparency = 0.88
        if opts.Callback then task.spawn(opts.Callback, box.Text, enterPressed) end
    end)

    local obj = { TextBox = box }
    function obj:Set(v) box.Text = tostring(v or "") end
    function obj:Get() return box.Text end
    return obj
end

function Controls.Paragraph(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Information")
    local bodyStr  = tostring(opts.Content or opts.Desc or opts.Description or "")

    local card = ui.Create("Frame", {
        Name = "Paragraph_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = T.Header,
        BorderSizePixel = 0,
    }, parent)
    card:SetAttribute("SearchKey", titleStr)
    ui.Corner(card, 7)
    ui.Stroke(card, T.BorderSubtle, 1, 0.92)
    ui.Padding(card, 9, 9, 10, 10)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, card)

    local titleLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 15),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = titleStr,
        LayoutOrder = 1,
    }, card)

    local bodyLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        TextWrapped = true,
        Text = bodyStr,
        LayoutOrder = 2,
    }, card)

    return {
        Instance = card,
        SetTitle = function(_, t) titleLbl.Text = tostring(t) end,
        SetContent = function(_, c) bodyLbl.Text = tostring(c) end,
    }
end

function Controls.MetricStrip(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local T  = ctx.ThemeManager.Tokens
    local items = opts.Items or {}
    local count = math.max(#items, 1)

    local strip = ui.Create("Frame", {
        Name = "MetricStrip",
        Size = UDim2.new(1, 0, 0, 56),
        BackgroundColor3 = T.Header,
        BorderSizePixel = 0,
    }, parent)
    ui.Corner(strip, 8)
    ui.Stroke(strip, T.BorderSubtle, 1, 0.92)

    local valLabels = {}
    for i, it in ipairs(items) do
        local cell = ui.Create("Frame", {
            Size = UDim2.new(1 / count, 0, 1, 0),
            Position = UDim2.new((i - 1) / count, 0, 0, 0),
            BackgroundTransparency = 1,
        }, strip)
        if i > 1 then
            ui.Create("Frame", {
                Size = UDim2.new(0, 1, 0, 32),
                Position = UDim2.new(0, 0, 0.5, -16),
                BackgroundColor3 = T.BorderSubtle,
                BackgroundTransparency = 0.90,
                BorderSizePixel = 0,
            }, cell)
        end
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 14),
            Position = UDim2.fromOffset(12, 10),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 11,
            TextColor3 = T.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = tostring(it.Label or ""),
        }, cell)
        local vLbl = ui.Create("TextLabel", {
            Size = UDim2.new(1, -16, 0, 22),
            Position = UDim2.fromOffset(12, 25),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 15,
            TextColor3 = it.Accent and T.AccentBright or T.TextPrimary,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(it.Value or "--"),
        }, cell)
        valLabels[it.Key or i] = vLbl
    end

    return {
        Instance = strip,
        SetValue = function(_, key, val)
            if valLabels[key] then valLabels[key].Text = tostring(val) end
        end,
    }
end

function Controls.KeybindsOverview(ctx, windowObj, parent, opts)
    opts = opts or {}
    local ui = ctx.Backend.Instance
    local km = ctx.KeybindManager
    local T  = ctx.ThemeManager.Tokens

    local box = ui.Create("Frame", {
        Name = "KeybindsOverview",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, parent)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, box)

    local chipGrid = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
    }, box)
    ui.Create("UIGridLayout", {
        CellSize = UDim2.fromOffset(118, 42),
        CellPadding = UDim2.fromOffset(6, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, chipGrid)

    local function rebuild()
        for _, c in ipairs(chipGrid:GetChildren()) do
            if not c:IsA("UIGridLayout") then c:Destroy() end
        end
        local list = km:GetAll()
        if #list == 0 then
            local emptyChip = ui.Create("Frame", {
                BackgroundColor3 = T.InputBg,
                BorderSizePixel = 0,
            }, chipGrid)
            ui.Corner(emptyChip, 7)
            ui.Stroke(emptyChip, T.BorderSubtle, 1, 0.90)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -8, 1, 0),
                Position = UDim2.fromOffset(4, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextColor3 = T.TextMuted,
                Text = "Menu: " .. km:GetMenuToggleKey(),
            }, emptyChip)
            return
        end
        for i = 1, math.min(#list, 9) do
            local entry = list[i]
            local chip = ui.Create("Frame", {
                BackgroundColor3 = T.InputBg,
                BorderSizePixel = 0,
            }, chipGrid)
            ui.Corner(chip, 7)
            ui.Stroke(chip, T.BorderAccent, 1, 0.65)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -10, 0, 15),
                Position = UDim2.fromOffset(5, 5),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                TextSize = 11,
                TextColor3 = T.TextSecondary,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Text = tostring(entry.Id),
            }, chip)
            ui.Create("TextLabel", {
                Size = UDim2.new(1, -10, 0, 16),
                Position = UDim2.fromOffset(5, 21),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                TextSize = 11,
                TextColor3 = T.AccentBright,
                Text = tostring(entry.Key),
            }, chip)
        end
    end

    local btnRow = ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, box)

    local refBtn = ui.Create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        BackgroundColor3 = T.InputBg,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = "Refresh Keybinds",
        AutoButtonColor = false,
    }, btnRow)
    ui.Corner(refBtn, 6)
    ui.Stroke(refBtn, T.BorderSubtle, 1, 0.90)
    refBtn.MouseButton1Click:Connect(rebuild)

    local clearBtn = ui.Create("TextButton", {
        Size = UDim2.new(0.48, 0, 1, 0),
        Position = UDim2.new(0.52, 0, 0, 0),
        BackgroundColor3 = T.AccentDark,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = T.TextPrimary,
        Text = "Reset All Keybinds",
        AutoButtonColor = false,
    }, btnRow)
    ui.Corner(clearBtn, 6)
    ui.Stroke(clearBtn, T.Accent, 1, 0.45)
    clearBtn.MouseButton1Click:Connect(function()
        if opts.OnResetAll then pcall(opts.OnResetAll) end
        rebuild()
    end)

    rebuild()
    return { Refresh = rebuild }
end

return Controls
    end)()
    __DwagUIModules.Section = (function()

local Section = {}
Section.__index = Section

function Section.new(ctx, windowObj, parentColumn, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Section")
    local descStr  = opts.Description or opts.Desc
    local hasDesc  = type(descStr) == "string" and #descStr > 0

    local card = ui.Create("Frame", {
        Name = "Section_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, parentColumn)
    card:SetAttribute("IsSection", true)
    card:SetAttribute("SearchKey", titleStr)
    ui.Corner(card, 10)
    local cardStroke = ui.Stroke(card, T.BorderSubtle, 1, 0.91)

    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)

    local headerH = hasDesc and 44 or 34
    local header = ui.Create("Frame", {
        Name = "CardHeader",
        Size = UDim2.new(1, 0, 0, headerH),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        LayoutOrder = 0,
    }, card)

    ui.Gradient(header, Color3.fromRGB(255, 255, 255), Color3.fromRGB(212, 212, 212), 0)

    local tick = ui.Create("Frame", {
        Size = UDim2.fromOffset(3, hasDesc and 22 or 16),
        Position = UDim2.new(0, 11, 0.5, hasDesc and -11 or -8),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
    }, header)
    ui.Corner(tick, 1)
    theme:Bind(tick, "BackgroundColor3", "Accent")

    ui.Create("TextLabel", {
        Size = UDim2.new(1, -28, 0, 17),
        Position = UDim2.new(0, 23, 0, hasDesc and 7 or 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
    }, header)

    if hasDesc then
        ui.Create("TextLabel", {
            Size = UDim2.new(1, -28, 0, 14),
            Position = UDim2.new(0, 23, 0, 24),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            TextSize = 11,
            TextColor3 = T.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = tostring(descStr),
        }, header)
    end

    ui.Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = T.Accent,
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, card)

    local body = ui.Create("Frame", {
        Name = "Body",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, card)
    ui.Padding(body, 6, 8, 10, 10)
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 2),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, body)

    card.MouseEnter:Connect(function()
        anim.Tween(cardStroke, { Color = T.Accent, Transparency = 0.62 }, "Hover")
    end)
    card.MouseLeave:Connect(function()
        anim.Tween(cardStroke, { Color = T.BorderSubtle, Transparency = 0.91 }, "Hover")
    end)

    return setmetatable({
        _ctx    = ctx,
        _window = windowObj,
        Card    = card,
        Body    = body,
    }, Section)
end

function Section:CreateToggle(opts)           return self._ctx.Controls.Toggle(self._ctx, self._window, self.Body, opts) end
function Section:CreateCheckbox(opts)         return self._ctx.Controls.Checkbox(self._ctx, self._window, self.Body, opts) end
function Section:CreateSlider(opts)           return self._ctx.Controls.Slider(self._ctx, self._window, self.Body, opts) end
function Section:CreateDropdown(opts)         return self._ctx.Controls.Dropdown(self._ctx, self._window, self.Body, opts) end
function Section:CreateMultiDropdown(opts)    return self._ctx.Controls.MultiDropdown(self._ctx, self._window, self.Body, opts) end
function Section:CreateColorPicker(opts)      return self._ctx.Controls.ColorPicker(self._ctx, self._window, self.Body, opts) end
function Section:CreateKeybind(opts)          return self._ctx.Controls.Keybind(self._ctx, self._window, self.Body, opts) end
function Section:CreateButton(opts)           return self._ctx.Controls.Button(self._ctx, self._window, self.Body, opts) end
function Section:CreateInput(opts)            return self._ctx.Controls.Input(self._ctx, self._window, self.Body, opts) end
function Section:CreateParagraph(opts)        return self._ctx.Controls.Paragraph(self._ctx, self._window, self.Body, opts) end
function Section:CreateLabel(opts)            return self._ctx.Controls.Paragraph(self._ctx, self._window, self.Body, opts) end
function Section:CreateMetricStrip(opts)      return self._ctx.Controls.MetricStrip(self._ctx, self._window, self.Body, opts) end
function Section:CreateKeybindsOverview(opts) return self._ctx.Controls.KeybindsOverview(self._ctx, self._window, self.Body, opts) end

Section.Toggle      = Section.CreateToggle
Section.Checkbox    = Section.CreateCheckbox
Section.Slider      = Section.CreateSlider
Section.Dropdown    = Section.CreateDropdown
Section.Colorpicker = Section.CreateColorPicker
Section.Keybind     = Section.CreateKeybind
Section.Button      = Section.CreateButton
Section.Input       = Section.CreateInput
Section.Paragraph   = Section.CreateParagraph

return Section
    end)()
    __DwagUIModules.Window = (function()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local _isMobile = (UIS.TouchEnabled and not UIS.KeyboardEnabled) or (UIS.TouchEnabled and UIS.MouseEnabled == false)

local Window = {}
Window.__index = Window

local TAB = {}
TAB.__index = TAB

-- Terima ID angka (123456), "123456", "rbxassetid://123456", "rbxthumb://...", atau link http(s).
-- Nama biasa (mis. "home") bukan asset -> nil, supaya tidak jadi gambar rusak.
local function normalizeAsset(a)
    if a == nil then return nil end
    if type(a) == "number" then
        return "rbxassetid://" .. tostring(math.floor(a))
    end
    local str = tostring(a)
    if str == "" then return nil end
    if str:match("^%d+$") then
        return "rbxassetid://" .. str
    end
    if str:match("^rbxassetid://") or str:match("^rbxthumb://") or str:match("^rbxasset://") or str:match("^https?://") then
        return str
    end
    return nil
end

function Window.new(ctx, opts)
    opts = opts or {}
    local ui    = ctx.Backend.Instance
    local theme = ctx.ThemeManager
    local anim  = ctx.Animation
    local inp   = ctx.InputManager
    local T     = theme.Tokens

    -- Branding (bisa diubah lewat opsi CreateWindow: Title, TitleSuffix, Subtitle, StatusText)
    local brandName   = tostring(opts.Title or opts.Name or "COOKIES")
    local brandSuffix = tostring(opts.TitleSuffix or "HUB")
    local brandLetter = string.upper(string.sub(brandName, 1, 1))
    local logoAsset   = normalizeAsset(opts.LogoAsset) -- logo brand & launcher (rbxassetid)
    local brandSubStr = tostring(opts.Subtitle or "PREMIUM SCRIPT HUB")
    local statusStr   = tostring(opts.StatusText or (brandName .. " CLIENT · ACTIVE"))
    local defaultTabDesc = brandName .. " " .. brandSuffix .. "  /  MODULE WORKSPACE"
    local function toHex(c)
        return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end
    local function brandText()
        return string.format('<font color="%s">%s</font> %s', toHex(T.AccentBright), brandName, brandSuffix)
    end

    local parent = ctx.Backend.ResolveGuiParent()
    local old = parent and parent:FindFirstChild("DwagUI_Main")
    if old then pcall(function() old:Destroy() end) end

    local dpiCfg = opts.DPIConfig or {
        Mode = "Auto (Device Fit)",
        Scale = 1.0,
        HudScale = 1.0,
        CompactMobile = false,
        AlwaysShowLauncher = _isMobile,
    }

    local baseSize = opts.Size or UDim2.fromOffset(800, 504)

    local gui = ui.Create("ScreenGui", {
        Name = "DwagUI_Main",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 500,
    }, parent)
    ctx.Cleanup:AddInstance(gui)
    theme:AddRoot(gui) -- supaya ganti tema berlaku ke seluruh UI

    local scaleRoot = ui.Create("Frame", {
        Name = "ScaleRoot",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, gui)

    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local isMobileDevice = (UIS.TouchEnabled and not UIS.KeyboardEnabled) or vp.X < 900 or vp.Y < 600

    local initScale = tonumber(dpiCfg.Scale)
    if not initScale or dpiCfg.Mode == "Auto (Device Fit)" or (isMobileDevice and initScale > 0.85) then
        local sx = (vp.X * 0.90) / math.max(baseSize.X.Offset, 1)
        local sy = (vp.Y * 0.88) / math.max(baseSize.Y.Offset, 1)
        initScale = math.clamp(math.min(sx, sy), 0.55, 1.15)
        initScale = math.floor(initScale * 20 + 0.5) / 20
        dpiCfg.Scale = initScale
        dpiCfg.Mode = "Auto (Device Fit)"
    end

    dpiCfg.Scale = initScale
    local uiScale = Instance.new("UIScale")
    uiScale.Scale = initScale

    local shadowHost = ui.Create("Frame", {
        Name = "WindowShadowHost",
        Size = baseSize,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, scaleRoot)
    uiScale.Parent = shadowHost

    local main = ui.Create("Frame", {
        Name = "WindowFrame",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = T.Background,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, shadowHost)
    ui.Corner(main, 16)
    ui.Stroke(main, T.BorderAccent, 1, 0.72)

    -- ===== Background & partikel (opsional, ringan untuk mobile) =====
    -- Background = ID asset Roblox (angka / "rbxassetid://ID"), BackgroundTransparency = 0..1 (default 0.6)
    -- Particles  = true, atau table { Count = 12, FPS = 20, Color = Color3 }
    local bgAsset = normalizeAsset(opts.Background)
    if bgAsset then
        local bgImg = ui.Create("ImageLabel", {
            Name = "WindowBackground",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = bgAsset,
            ImageTransparency = tonumber(opts.BackgroundTransparency) or 0.6,
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 0,
        }, main)
        ui.Corner(bgImg, 16)
    end

    if opts.Particles then
        local pcfg = type(opts.Particles) == "table" and opts.Particles or {}
        local RunService = game:GetService("RunService")
        local count = math.clamp(tonumber(pcfg.Count) or (_isMobile and 10 or 22), 0, 60)
        local fpsCap = tonumber(pcfg.FPS) or (_isMobile and 20 or 30)
        local interval = 1 / math.max(fpsCap, 5)

        local holder = ui.Create("Frame", {
            Name = "Particles",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 1,
        }, main)

        local rng = Random.new()
        local dots = {}
        local function resetDot(p, fromBottom)
            p.x = rng:NextNumber(0.02, 0.98)
            p.y = fromBottom and 1.05 or rng:NextNumber(0, 1)
            p.speed = rng:NextNumber(0.025, 0.07)   -- fraksi tinggi layar per detik
            p.sway = rng:NextNumber(0.005, 0.02)
            p.freq = rng:NextNumber(0.6, 1.4)
            p.t = rng:NextNumber(0, 6)
        end

        for i = 1, count do
            local size = rng:NextInteger(2, _isMobile and 3 or 4)
            local dot = ui.Create("Frame", {
                Name = "P",
                Size = UDim2.fromOffset(size, size),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = pcfg.Color or T.AccentBright,
                BackgroundTransparency = rng:NextNumber(0.45, 0.75),
                BorderSizePixel = 0,
                ZIndex = 1,
            }, holder)
            ui.Corner(dot, 99)
            if not pcfg.Color then theme:Bind(dot, "BackgroundColor3", "AccentBright") end
            local p = { frame = dot }
            resetDot(p, false)
            table.insert(dots, p)
        end

        local acc = 0
        local conn = RunService.Heartbeat:Connect(function(dt)
            -- berhenti total saat menu ditutup / di-destroy
            if not shadowHost.Visible then return end
            acc += dt
            if acc < interval then return end
            local step = acc
            acc = 0
            for _, p in ipairs(dots) do
                p.t += step
                p.y -= p.speed * step
                if p.y < -0.05 then resetDot(p, true) end
                local x = p.x + math.sin(p.t * p.freq * 2) * p.sway
                p.frame.Position = UDim2.fromScale(x, p.y)
            end
        end)
        ctx.Cleanup:AddConnection(conn)
    end

    local sideW = dpiCfg.CompactMobile and 58 or 184
    local sidebar = ui.Create("Frame", {
        Name = "FloatingSidebar",
        Size = UDim2.new(0, sideW, 1, -20),
        Position = UDim2.fromOffset(10, 10),
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, main)
    ui.Corner(sidebar, 12)
    ui.Stroke(sidebar, Color3.fromRGB(255, 255, 255), 1, 0.93)

    local brandBox = ui.Create("Frame", {
        Name = "BrandHeader",
        Size = UDim2.new(1, -16, 0, 48),
        Position = UDim2.fromOffset(8, 7),
        BackgroundTransparency = 1,
        ZIndex = 5,
    }, sidebar)

    if logoAsset then
        ui.Create("ImageLabel", {
            Size = UDim2.fromOffset(27, 27),
            Position = UDim2.fromOffset(5, 9),
            BackgroundTransparency = 1,
            Image = logoAsset,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 6,
        }, brandBox)
    else
        ui.Create("TextLabel", {
            Size = UDim2.fromOffset(27, 27),
            Position = UDim2.fromOffset(5, 9),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 18,
            TextColor3 = T.AccentBright,
            Text = brandLetter,
            ZIndex = 6,
        }, brandBox)
    end

    local brandTitle = ui.Create("TextLabel", {
        Size = UDim2.new(1, -38, 0, 18),
        Position = UDim2.fromOffset(37, 6),
        BackgroundTransparency = 1,
        RichText = true,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = brandText(),
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 6,
    }, brandBox)

    local brandSub = ui.Create("TextLabel", {
        Size = UDim2.new(1, -38, 0, 13),
        Position = UDim2.fromOffset(37, 25),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = T.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = brandSubStr,
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 6,
    }, brandBox)

    -- Garis aksen yang memudar di kiri-kanan (dipakai di sidebar & header)
    local function accentFade(parentFrame, size, pos, z)
        local line = ui.Create("Frame", {
            Size = size,
            Position = pos,
            BackgroundColor3 = T.Accent,
            BorderSizePixel = 0,
            ZIndex = z or 7,
        }, parentFrame)
        local g = Instance.new("UIGradient")
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.18, 0.35),
            NumberSequenceKeypoint.new(0.82, 0.35),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = line
        theme:Bind(line, "BackgroundColor3", "Accent")
        return line
    end
    accentFade(sidebar, UDim2.new(1, -20, 0, 1), UDim2.fromOffset(10, 58), 6)
    theme:OnChange(function() brandTitle.Text = brandText() end)

    local tabScroll = ui.Create("ScrollingFrame", {
        Size = UDim2.new(1, -12, 1, -126),
        Position = UDim2.fromOffset(6, 64),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 5,
    }, sidebar)
    theme:Bind(tabScroll, "ScrollBarImageColor3", "Accent")
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 3),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabScroll)

    local statusCard = ui.Create("Frame", {
        Name = "StatusFooter",
        Size = UDim2.new(1, -14, 0, 46),
        Position = UDim2.new(0, 7, 1, -53),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Visible = not dpiCfg.CompactMobile,
        ZIndex = 5,
    }, sidebar)
    ui.Corner(statusCard, 10)
    ui.Stroke(statusCard, Color3.fromRGB(255, 255, 255), 1, 0.94)

    local lp = Players.LocalPlayer
    local showProfile = opts.ShowProfile ~= false

    -- Profil Roblox: foto avatar (headshot) + nama + indikator online
    local avatar = ui.Create("ImageLabel", {
        Name = "ProfileAvatar",
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.fromOffset(8, 7),
        BackgroundColor3 = T.SurfaceHover,
        BorderSizePixel = 0,
        Image = (lp and showProfile) and ("rbxthumb://type=AvatarHeadShot&id=" .. tostring(lp.UserId) .. "&w=150&h=150") or "",
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 6,
    }, statusCard)
    ui.Corner(avatar, 16)
    local avatarStroke = ui.Stroke(avatar, T.Accent, 1.4, 0.35)
    theme:Bind(avatarStroke, "Color", "Accent")

    local statusDot = ui.Create("Frame", {
        Size = UDim2.fromOffset(10, 10),
        Position = UDim2.fromOffset(32, 31),
        BackgroundColor3 = T.Success,
        BorderSizePixel = 0,
        ZIndex = 8,
    }, statusCard)
    ui.Corner(statusDot, 5)
    ui.Stroke(statusDot, T.SurfaceElevated, 2, 0)

    local displayName = brandName
    if lp then
        displayName = (lp.DisplayName ~= "" and lp.DisplayName) or lp.Name
    end
    ui.Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 16),
        Position = UDim2.fromOffset(48, 7),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(displayName),
        ZIndex = 6,
    }, statusCard)

    -- baris kedua: @username (atau StatusText kalau diisi lewat opsi CreateWindow)
    local subLine = statusStr
    if lp and not opts.StatusText then
        subLine = "@" .. lp.Name
    end
    ui.Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 14),
        Position = UDim2.fromOffset(48, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = T.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = tostring(subLine),
        ZIndex = 6,
    }, statusCard)

    local rightHost = ui.Create("Frame", {
        Name = "RightHost",
        Size = UDim2.new(1, -(sideW + 30), 1, -20),
        Position = UDim2.fromOffset(sideW + 20, 10),
        BackgroundTransparency = 1,
        ZIndex = 4,
    }, main)

    local header = ui.Create("Frame", {
        Name = "CommandBar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = T.Surface,
        BorderSizePixel = 0,
        ZIndex = 6,
    }, rightHost)
    ui.Corner(header, 11)
    ui.Stroke(header, T.BorderSubtle, 1, 0.91)
    local headerRail = ui.Create("Frame", {
        Name = "MonoRail",
        Size = UDim2.new(0, 3, 1, -18),
        Position = UDim2.fromOffset(0, 9),
        BackgroundColor3 = T.Accent,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, header)
    ui.Corner(headerRail, 2)
    theme:Bind(headerRail, "BackgroundColor3", "Accent")
    accentFade(header, UDim2.new(1, -28, 0, 2), UDim2.new(0, 14, 1, -2), 7)

    local activeTabTitle = ui.Create("TextLabel", {
        Size = UDim2.new(0.45, 0, 0, 19),
        Position = UDim2.fromOffset(14, 5),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextColor3 = T.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "Main",
        ZIndex = 7,
    }, header)

    local activeTabDesc = ui.Create("TextLabel", {
        Size = UDim2.new(0.48, 0, 0, 14),
        Position = UDim2.fromOffset(14, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = T.TextMuted,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = defaultTabDesc,
        ZIndex = 7,
    }, header)

    ui.Create("TextLabel", {
        Name = "SearchGlyph",
        Size = UDim2.fromOffset(16, 28),
        Position = UDim2.new(1, -246, 0.5, -14),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextColor3 = T.AccentBright,
        Text = "⌕",
        ZIndex = 8,
    }, header)

    local searchBox = ui.Create("TextBox", {
        Size = UDim2.fromOffset(126, 28),
        Position = UDim2.new(1, -228, 0.5, -14),
        BackgroundColor3 = T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = T.TextPrimary,
        PlaceholderText = "Find feature...",
        PlaceholderColor3 = T.TextMuted,
        Text = "",
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 8,
    }, header)
    ui.Corner(searchBox, 8)
    ui.Padding(searchBox, 0, 0, 10, 8)
    local searchStroke = ui.Stroke(searchBox, Color3.fromRGB(255, 255, 255), 1, 0.93)
    searchBox.Focused:Connect(function() anim.Tween(searchStroke, { Color = T.Accent, Transparency = 0.30 }, "Hover") end)
    searchBox.FocusLost:Connect(function() anim.Tween(searchStroke, { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.93 }, "Hover") end)

    local self = setmetatable({
        _ctx            = ctx,
        Gui             = gui,
        ScaleRoot       = scaleRoot,
        UIScale         = uiScale,
        ShadowHost      = shadowHost,
        Frame           = main,
        Sidebar         = sidebar,
        RightHost       = rightHost,
        TabScroll       = tabScroll,
        Closed          = false,
        _destroyed      = false,
        _tabs           = {},
        _active         = nil,
        _dpiCfg         = dpiCfg,
        _baseSize       = baseSize,
        _onVisChanged   = opts.OnVisibilityChanged,
        _resolveIcon    = opts.ResolveIcon,
        _activeTabTitle = activeTabTitle,
        _activeTabDesc  = activeTabDesc,
        _brandTitle     = brandTitle,
        _brandSub       = brandSub,
        _statusCard     = statusCard,
        _savedPos       = shadowHost.Position,
        _defaultTabDesc = defaultTabDesc,
    }, Window)

    local function hdrBtn(lbl, xOff, hoverBg, cb)
        local b = ui.Create("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, xOff, 0.5, -13),
            BackgroundColor3 = T.SurfaceElevated,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamBold,
            TextSize = 14,
            TextColor3 = T.TextSecondary,
            Text = lbl,
            AutoButtonColor = false,
            ZIndex = 8,
        }, header)
        ui.Corner(b, 13)
        b.MouseEnter:Connect(function() anim.Tween(b, { BackgroundColor3 = hoverBg, TextColor3 = T.TextPrimary }, "Hover") end)
        b.MouseLeave:Connect(function() anim.Tween(b, { BackgroundColor3 = T.SurfaceElevated, TextColor3 = T.TextSecondary }, "Hover") end)
        b.MouseButton1Click:Connect(cb)
        return b
    end
    hdrBtn("–", -60, T.SurfaceHover, function() self:Close() end)
    hdrBtn("×", -30, T.Accent, function() self:Close() end)
    local compactBtn = ui.Create("TextButton", {
        Name = "CompactSidebarBtn",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -92, 0.5, -13),
        BackgroundColor3 = dpiCfg.CompactMobile and T.Accent or T.SurfaceElevated,
        BorderSizePixel = 0,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = dpiCfg.CompactMobile and Color3.new(1, 1, 1) or T.TextSecondary,
        Text = "⇄",
        AutoButtonColor = false,
        ZIndex = 8,
    }, header)
    ui.Corner(compactBtn, 13)
    self._compactBtn = compactBtn
    self._onCompactChanged = opts.OnCompactChanged
    compactBtn.MouseButton1Click:Connect(function()
        local nextC = not self._dpiCfg.CompactMobile
        self:SetCompactMode(nextC)
        if self._onCompactChanged then pcall(self._onCompactChanged, nextC) end
    end)

    local pageHost = ui.Create("Frame", {
        Name = "PageHost",
        Size = UDim2.new(1, 0, 1, -54),
        Position = UDim2.fromOffset(0, 54),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 5,
    }, rightHost)
    self.PageHost = pageHost

    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local startPos = input.Position
            local startFrame = shadowHost.Position
            local sc = (uiScale.Parent ~= nil) and math.max(uiScale.Scale, 0.5) or 1.0
            inp:BeginDrag(function(m)
                local delta = (m.Position - startPos) / sc
                shadowHost.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + delta.X, startFrame.Y.Scale, startFrame.Y.Offset + delta.Y)
                self._savedPos = shadowHost.Position
            end)
        end
    end)

    local grip = ui.Create("TextButton", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.new(1, -18, 1, -18),
        BackgroundTransparency = 1,
        Text = "◢",
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = T.TextMuted,
        AutoButtonColor = false,
        ZIndex = 20,
    }, main)
    grip.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local startPos = input.Position
            local startSize = shadowHost.Size
            local sc = (uiScale.Parent ~= nil) and math.max(uiScale.Scale, 0.5) or 1.0
            inp:BeginDrag(function(m)
                local delta = (m.Position - startPos) / sc
                local nw = math.clamp(startSize.X.Offset + delta.X, 660, 1200)
                local nh = math.clamp(startSize.Y.Offset + delta.Y, 420, 820)
                shadowHost.Size = UDim2.fromOffset(nw, nh)
            end)
        end
    end)

    local launcher = ui.Create("TextButton", {
        Name = "ObsidianLauncher",
        Size = UDim2.fromOffset(44, 44),
        Position = UDim2.new(0, 18, 0.5, -22),
        BackgroundColor3 = T.Background,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = (_isMobile or dpiCfg.AlwaysShowLauncher) and true or false,
        ZIndex = 60,
    }, gui)
    ui.Corner(launcher, 22)
    local launchStroke = ui.Stroke(launcher, T.Accent, 1.4, 0.25)
    theme:Bind(launchStroke, "Color", "Accent")

    if logoAsset then
        ui.Create("ImageLabel", {
            Size = UDim2.new(1, -10, 1, -10),
            Position = UDim2.fromOffset(5, 5),
            BackgroundTransparency = 1,
            Image = logoAsset,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 61,
        }, launcher)
    else
        ui.Create("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 18,
            TextColor3 = T.AccentBright,
            Text = brandLetter,
            ZIndex = 61,
        }, launcher)
    end

    launcher.MouseEnter:Connect(function()
        anim.Tween(launcher, { Size = UDim2.fromOffset(50, 50) }, "Hover", Enum.EasingStyle.Back)
        anim.Tween(launchStroke, { Transparency = 0, Thickness = 1.8 }, "Hover")
    end)
    launcher.MouseLeave:Connect(function()
        anim.Tween(launcher, { Size = UDim2.fromOffset(44, 44) }, "Hover")
        anim.Tween(launchStroke, { Transparency = 0.25, Thickness = 1.4 }, "Hover")
    end)

    local movedLauncher = false
    launcher.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            movedLauncher = false
            local startPos = input.Position
            local startFrame = launcher.Position
            inp:BeginDrag(function(m)
                local d = m.Position - startPos
                if d.Magnitude > 5 then movedLauncher = true end
                launcher.Position = UDim2.new(startFrame.X.Scale, startFrame.X.Offset + d.X, startFrame.Y.Scale, startFrame.Y.Offset + d.Y)
            end)
        end
    end)
    launcher.MouseButton1Click:Connect(function()
        if not movedLauncher then self:Toggle() end
    end)
    self.Launcher = launcher

    local cam = workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if self.Closed or self._destroyed then return end
            if self._dpiCfg.Mode == "Auto (Device Fit)" then
                local newScale = self:ComputeAutoScale()
                self:SetScale(newScale)
            end
        end)
    end

    local function filterContainer(container, q)
        if not container then return end
        for _, child in ipairs(container:GetChildren()) do
            if child:IsA("GuiObject") and child:GetAttribute("IsSection") then
                local body = child:FindFirstChild("Body")
                local anyVis = false
                if body then
                    for _, ctrl in ipairs(body:GetChildren()) do
                        if ctrl:IsA("GuiObject") and not ctrl:IsA("UIListLayout") then
                            local k = tostring(ctrl:GetAttribute("SearchKey") or ctrl.Name):lower()
                            local match = (q == "" or k:find(q, 1, true) ~= nil)
                            ctrl.Visible = match
                            if match then anyVis = true end
                        end
                    end
                end
                local secKey = tostring(child:GetAttribute("SearchKey") or ""):lower()
                child.Visible = anyVis or (q ~= "" and secKey:find(q, 1, true) ~= nil) or (q == "")
            end
        end
    end

    local function applySearchFilter()
        local q = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")
        local active = self._active
        if not active then return end
        filterContainer(active.LeftCol, q)
        filterContainer(active.RightCol, q)
        filterContainer(active.FullCol, q)
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(applySearchFilter)
    self._applySearchFilter = applySearchFilter

    ctx.KeybindManager:SetMenuToggle(opts.MenuKeybind or "RightAlt", function()
        self:Toggle()
    end)

    local targetPos = shadowHost.Position
    shadowHost.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 18)
    anim.Tween(shadowHost, { Position = targetPos }, "Window", Enum.EasingStyle.Quint)

    if self._onVisChanged then pcall(self._onVisChanged, true) end
    return self
end

function Window:SetScale(scaleVal)
    local sc = math.clamp(tonumber(scaleVal) or 1.0, 0.45, 1.5)

    if sc >= 0.94 and sc <= 1.06 and self._dpiCfg.Mode ~= "Auto (Device Fit)" then sc = 1.0 end
    self._dpiCfg.Scale = sc
    self.UIScale.Parent = self.ShadowHost
    self._ctx.Animation.Tween(self.UIScale, { Scale = sc }, 0.16)
end

function Window:GetScale()
    return self._dpiCfg.Scale or 1.0
end

function Window:ComputeAutoScale()
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local sx = (vp.X * 0.90) / math.max(self._baseSize.X.Offset, 1)
    local sy = (vp.Y * 0.88) / math.max(self._baseSize.Y.Offset, 1)
    local raw = math.clamp(math.min(sx, sy), 0.50, 1.15)
    return math.floor(raw * 20 + 0.5) / 20
end

function Window:SetHudScale(scaleVal)
    local sc = math.clamp(tonumber(scaleVal) or 1.0, 0.5, 1.5)
    self._dpiCfg.HudScale = sc
    if self._ctx.Notification then self._ctx.Notification:SetScale(sc) end
    if self._onHudScaleChanged then pcall(self._onHudScaleChanged, sc) end
end

function Window:SetCompactMode(isCompact)
    self._dpiCfg.CompactMobile = (isCompact == true)
    local sideW = isCompact and 58 or 184
    local anim = self._ctx.Animation
    anim.Tween(self.Sidebar, { Size = UDim2.new(0, sideW, 1, -20) }, "Tab")
    anim.Tween(self.RightHost, { Size = UDim2.new(1, -(sideW + 30), 1, -20), Position = UDim2.fromOffset(sideW + 20, 10) }, "Tab")
    self._brandTitle.Visible = not isCompact
    self._brandSub.Visible = not isCompact
    self._statusCard.Visible = not isCompact
    if self._compactBtn then
        local T = self._ctx.ThemeManager.Tokens
        self._compactBtn.BackgroundColor3 = isCompact and T.Accent or T.SurfaceElevated
        self._compactBtn.TextColor3 = isCompact and Color3.new(1, 1, 1) or T.TextSecondary
    end
    for _, t in ipairs(self._tabs) do
        if t.NameLbl then t.NameLbl.Visible = not isCompact end
    end
end

function Window:CenterWindow()
    local pos = UDim2.fromScale(0.5, 0.5)
    self.ShadowHost.AnchorPoint = Vector2.new(0.5, 0.5)
    self._savedPos = pos
    self._ctx.Animation.Tween(self.ShadowHost, { Size = self._baseSize, Position = pos }, "Window")
end

function Window:Open()
    if self._destroyed then return end
    local anim = self._ctx.Animation
    local targetPos = self._savedPos or self.ShadowHost.Position

    self.Closed = false
    self.ScaleRoot.Visible = true
    self.ShadowHost.Visible = true
    self.Launcher.Visible = (_isMobile or self._dpiCfg.AlwaysShowLauncher) and true or false

    self.ShadowHost.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 18)
    anim.Tween(self.ShadowHost, { Position = targetPos }, "Window", Enum.EasingStyle.Quint)
    if self._onVisChanged then pcall(self._onVisChanged, true) end
end

function Window:Close()
    if self._destroyed then return end
    if self._closeActivePopup then self._closeActivePopup() end
    local anim = self._ctx.Animation
    local basePos = self._savedPos or self.ShadowHost.Position
    self._savedPos = basePos
    self.Closed = true
    self.Launcher.Visible = (_isMobile or self._dpiCfg.AlwaysShowLauncher) and true or false

    anim.Tween(self.ShadowHost, {
        Position = UDim2.new(basePos.X.Scale, basePos.X.Offset, basePos.Y.Scale, basePos.Y.Offset + 16)
    }, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.In, function()
        if self.Closed and not self._destroyed then
            self.ScaleRoot.Visible = false
            self.ShadowHost.Visible = false
            self.ShadowHost.Position = self._savedPos
        end
    end)
    if self._onVisChanged then pcall(self._onVisChanged, false) end
end

function Window:Toggle()
    if self.Closed then self:Open() else self:Close() end
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    self.Closed = true
    if self._onVisChanged then pcall(self._onVisChanged, false) end
    self._ctx.Cleanup:CleanAll()
end

function Window:_Select(tab)
    if self._closeActivePopup then self._closeActivePopup() end
    local anim = self._ctx.Animation
    local T    = self._ctx.ThemeManager.Tokens
    local ui   = self._ctx.Backend.Instance

    for _, t in ipairs(self._tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        anim.Tween(t.TabButton, {
            BackgroundColor3 = on and T.AccentDark or T.Surface,
            BackgroundTransparency = on and 0.28 or 1,
        }, "Tab")
        if t.IconImg then
            anim.Tween(t.IconImg, { ImageColor3 = on and T.AccentBright or T.TextMuted }, "Tab")
        end
        anim.Tween(t.NameLbl, { TextColor3 = on and T.TextPrimary or T.TextSecondary }, "Tab")
        ui.ApplyFont(t.NameLbl, on and Enum.Font.GothamSemibold or Enum.Font.GothamMedium)

        if on then
            t.Bar.Visible = true
            t.Bar.Size = UDim2.new(0, 3, 0, 4)
            t.Bar.Position = UDim2.new(0, 2, 0.5, -2)
            anim.Tween(t.Bar, { Size = UDim2.new(0, 3, 0, 16), Position = UDim2.new(0, 2, 0.5, -8) }, "Tab", Enum.EasingStyle.Quint)
            t.Page.Position = UDim2.fromOffset(0, 12)
            anim.Tween(t.Page, { Position = UDim2.fromOffset(0, 0) }, "Tab", Enum.EasingStyle.Quint)
        else
            t.Bar.Visible = false
        end
    end

    self._active = tab
    self._activeTabTitle.Text = tab.Title
    self._activeTabTitle.Position = UDim2.fromOffset(24, 5)
    anim.Tween(self._activeTabTitle, { Position = UDim2.fromOffset(14, 5) }, 0.20, Enum.EasingStyle.Quint)
    self._activeTabDesc.Text = (tab.Description ~= nil and tab.Description ~= "") and tab.Description or self._defaultTabDesc
    if self._applySearchFilter then pcall(self._applySearchFilter) end
end

function Window:CreateTab(opts)
    opts = opts or {}
    local ui    = self._ctx.Backend.Instance
    local theme = self._ctx.ThemeManager
    local anim  = self._ctx.Animation
    local T     = theme.Tokens

    local titleStr = tostring(opts.Name or opts.Title or "Tab")
    local descStr  = opts.Description or opts.Desc or ""
    -- Icon tab: ID asset langsung (angka / rbxassetid://...) atau nama lewat ResolveIcon
    local iconAsset = nil
    if opts.Icon then
        if self._resolveIcon then
            local okIcon, resolved = pcall(self._resolveIcon, opts.Icon)
            if okIcon then iconAsset = normalizeAsset(resolved) or (type(resolved) == "string" and resolved ~= "" and resolved) or nil end
        end
        if not iconAsset then iconAsset = normalizeAsset(opts.Icon) end
    end

    local btn = ui.Create("TextButton", {
        Name = "Tab_" .. titleStr,
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = T.Header,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 6,
    }, self.TabScroll)
    ui.Corner(btn, 7)

    local bar = ui.Create("Frame", {
        Size = UDim2.new(0, 3, 0, 16),
        Position = UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = T.AccentBright,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 8,
    }, btn)
    ui.Corner(bar, 2)
    theme:Bind(bar, "BackgroundColor3", "AccentBright")

    local iconImg = nil
    if iconAsset then
        iconImg = ui.Create("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.new(0, 12, 0.5, -7),
            BackgroundTransparency = 1,
            Image = iconAsset,
            ImageColor3 = T.TextMuted,
            ZIndex = 7,
        }, btn)
    end

    local nameLbl = ui.Create("TextLabel", {
        Size = UDim2.new(1, -36, 1, 0),
        Position = UDim2.new(0, 33, 0, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = T.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = titleStr,
        Visible = not self._dpiCfg.CompactMobile,
        ZIndex = 7,
    }, btn)

    local page = ui.Create("ScrollingFrame", {
        Name = "Page_" .. titleStr,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        ZIndex = 5,
    }, self.PageHost)
    theme:Bind(page, "ScrollBarImageColor3", "Accent")
    ui.Padding(page, 0, 10, 0, 6)
    ui.Create("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    local fullCol = ui.Create("Frame", {
        Name = "FullColumn",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Visible = false,
    }, page)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, fullCol)

    local gridRow = ui.Create("Frame", {
        Name = "TwoColumnGrid",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, page)

    local leftCol = ui.Create("Frame", {
        Name = "LeftColumn",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
    }, gridRow)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, leftCol)

    local rightCol = ui.Create("Frame", {
        Name = "RightColumn",
        Size = UDim2.new(0.5, -5, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = UDim2.new(0.5, 5, 0, 0),
        BackgroundTransparency = 1,
    }, gridRow)
    ui.Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, rightCol)

    local tab = setmetatable({
        _ctx         = self._ctx,
        Window       = self,
        Title        = titleStr,
        Description  = descStr,
        IconAsset    = iconAsset,
        TabButton    = btn,
        IconImg      = iconImg,
        NameLbl      = nameLbl,
        Bar          = bar,
        Page         = page,
        FullCol      = fullCol,
        LeftCol      = leftCol,
        RightCol     = rightCol,
        _sectionCount = 0,
        _currSection = nil,
    }, TAB)

    btn.MouseEnter:Connect(function()
        if self._active ~= tab then
            anim.Tween(btn, { BackgroundColor3 = T.SurfaceElevated, BackgroundTransparency = 0 }, "Hover")
            anim.Tween(nameLbl, { Position = UDim2.new(0, 36, 0, 0), TextColor3 = T.TextPrimary }, "Hover")
        end
    end)
    btn.MouseLeave:Connect(function()
        if self._active ~= tab then
            anim.Tween(btn, { BackgroundTransparency = 1 }, "Hover")
            anim.Tween(nameLbl, { Position = UDim2.new(0, 33, 0, 0), TextColor3 = T.TextSecondary }, "Hover")
        end
    end)
    btn.MouseButton1Click:Connect(function() self:_Select(tab) end)

    table.insert(self._tabs, tab)
    if #self._tabs == 1 then self:_Select(tab) end
    return tab
end

Window.Tab = Window.CreateTab

function TAB:CreateSection(opts)
    opts = opts or {}
    self._sectionCount = self._sectionCount + 1
    local col = opts.Column
    local targetParent
    if col == "Full" then
        self.FullCol.Visible = true
        targetParent = self.FullCol
    elseif col == "Left" then
        targetParent = self.LeftCol
    elseif col == "Right" then
        targetParent = self.RightCol
    else
        targetParent = (self._sectionCount % 2 == 1) and self.LeftCol or self.RightCol
    end
    local sec = self._ctx.Section.new(self._ctx, self.Window, targetParent, opts)
    self._currSection = sec
    return sec
end

TAB.Section = TAB.CreateSection

function TAB:_targetParent()
    return (self._currSection and self._currSection.Body) or self.LeftCol
end

function TAB:CreateToggle(o)        return self._ctx.Controls.Toggle(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateCheckbox(o)      return self._ctx.Controls.Checkbox(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateSlider(o)        return self._ctx.Controls.Slider(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateDropdown(o)      return self._ctx.Controls.Dropdown(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateMultiDropdown(o) return self._ctx.Controls.MultiDropdown(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateColorPicker(o)   return self._ctx.Controls.ColorPicker(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateKeybind(o)       return self._ctx.Controls.Keybind(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateButton(o)        return self._ctx.Controls.Button(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateInput(o)         return self._ctx.Controls.Input(self._ctx, self.Window, self:_targetParent(), o) end
function TAB:CreateParagraph(o)     return self._ctx.Controls.Paragraph(self._ctx, self.Window, self:_targetParent(), o) end

TAB.Toggle      = TAB.CreateToggle
TAB.Checkbox    = TAB.CreateCheckbox
TAB.Slider      = TAB.CreateSlider
TAB.Dropdown    = TAB.CreateDropdown
TAB.Colorpicker = TAB.CreateColorPicker
TAB.Keybind     = TAB.CreateKeybind
TAB.Button      = TAB.CreateButton
TAB.Input       = TAB.CreateInput
TAB.Paragraph   = TAB.CreateParagraph

return Window
    end)()
    __DwagUIModules.Lux= (function()

local Lux = {}
Lux.__index = Lux
Lux.Version = "1.1.0"
Lux.ThemeName = "Obsidian Mono Glass"

function Lux.new(modules, externalState)
    local cleanup = modules.Cleanup.new()
    local themeManager = modules.ThemeManager.new(modules.Theme, modules.Animation)
    local inputManager = modules.InputManager.new(cleanup)
    local stateManager = modules.StateManager.new(externalState)

    local self = setmetatable({
        _modules       = modules,
        Cleanup        = cleanup,
        Theme          = modules.Theme,
        ThemeManager   = themeManager,
        Animation      = modules.Animation,
        Backend        = modules.UIBackend,
        InputManager   = inputManager,
        StateManager   = stateManager,
        Controls       = modules.Controls,
        Section        = modules.Section,
        Notification   = nil,
        KeybindManager = nil,
    }, Lux)

    self.Notification = modules.Notification.new(self)
    self.KeybindManager = modules.KeybindManager.new(cleanup, inputManager, function(bindId, keyName, conflicts)
        self:Notify({
            Title = "Keybind Conflict",
            Content = string.format("[%s] assigned to %s (also bound to: %s)", keyName, tostring(bindId), table.concat(conflicts, ", ")),
            Duration = 4,
        })
    end)

    return self
end

function Lux:CreateWindow(opts)
    opts = opts or {}
    if opts.Theme and self.Theme.Presets[opts.Theme] then
        self.ThemeManager:ApplyPreset(opts.Theme)
    end
    return self._modules.Window.new(self, opts)
end

function Lux:Notify(opts)
    if self.Notification then
        self.Notification:Push(opts)
    end
end

function Lux:SetAccentColor(color3)
    self.ThemeManager:SetAccent(color3)
end

function Lux:SetTheme(presetName)
    return self.ThemeManager:ApplyPreset(presetName)
end

function Lux:SetAnimationsEnabled(enabled)
    self.Animation.SetEnabled(enabled)
end

function Lux:SetNotificationsEnabled(enabled)
    if self.Notification then self.Notification:SetEnabled(enabled) end
end

function Lux:GetThemes()
    return self.ThemeManager:GetPresetNames()
end

function Lux:AddTheme(name, tokens)
    if type(name) == "string" and type(tokens) == "table" then
        self.Theme.Presets[name] = tokens
        return true
    end
    return false
end

function Lux:GetCapabilities()
    return self.Backend.DetectCapabilities()
end

return Lux
    end)()

return __DwagUIModules
