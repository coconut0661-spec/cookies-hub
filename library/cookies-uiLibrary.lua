local Lib = {}

function Lib.new(opts)
	opts = opts or {}
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")

	local LP = Players.LocalPlayer
	local CAM = workspace.CurrentCamera
	local IS_MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled

	-- ================= Config =================
	local CONFIG = {
		Title = "COOKIES",
		TitleSuffix = " HUB",
		Subtitle = "https://discord.gg/jX9eVnreV",
		Background = "rbxassetid://126211561293395", -- kosongkan ("") kalau tidak mau background
		BackgroundTransparency = 0.6,
		ParticleCount = IS_MOBILE and 6 or 14,
		ParticleFPS = IS_MOBILE and 12 or 20,
		MenuKey = Enum.KeyCode.RightShift,
		DefaultTheme = "Obsidian",
	}
	for k, v in pairs(opts or {}) do
		CONFIG[k] = v
	end

	-- ================= Tema =================
	local PRESETS = {
		["Obsidian"] = {
			Bg = Color3.fromRGB(12, 12, 14),
			Surface = Color3.fromRGB(22, 22, 26),
			Stroke = Color3.fromRGB(44, 44, 52),
			Text = Color3.fromRGB(237, 237, 240),
			Muted = Color3.fromRGB(138, 138, 150),
			Dark = Color3.fromRGB(12, 12, 14),
		},
		["Midnight Violet"] = {
			Bg = Color3.fromRGB(14, 10, 22),
			Surface = Color3.fromRGB(28, 22, 40),
			Stroke = Color3.fromRGB(60, 46, 84),
			Text = Color3.fromRGB(240, 236, 250),
			Muted = Color3.fromRGB(150, 138, 175),
			Dark = Color3.fromRGB(14, 10, 22),
		},
		["Rainbow"] = {
			Bg = Color3.fromRGB(12, 12, 16),
			Surface = Color3.fromRGB(24, 24, 32),
			Stroke = Color3.fromRGB(70, 70, 90),
			Text = Color3.fromRGB(245, 245, 250),
			Muted = Color3.fromRGB(160, 160, 180),
			Dark = Color3.fromRGB(12, 12, 16),
		},
		["Emerald"] = {
			Bg = Color3.fromRGB(8, 16, 13),
			Surface = Color3.fromRGB(16, 30, 25),
			Stroke = Color3.fromRGB(38, 66, 56),
			Text = Color3.fromRGB(232, 246, 240),
			Muted = Color3.fromRGB(130, 170, 152),
			Dark = Color3.fromRGB(8, 16, 13),
		},
	}
	if not PRESETS[CONFIG.DefaultTheme] then
		CONFIG.DefaultTheme = "Obsidian"
	end
	local currentTheme = CONFIG.DefaultTheme

	local THEME = {}
	for k, v in pairs(PRESETS[currentTheme]) do
		THEME[k] = v
	end

    local ICONS = {
		["layers"] = {"rbxassetid://81914421960723", 768, 512},
		["bell"] = {"rbxassetid://133454478968909", 768, 640},
		["play"] = {"rbxassetid://120220597097660", 0, 384},
		["star"] = {"rbxassetid://72166980445410", 768, 256},
	}

	-- ================= Helper =================
	local connections = {}

	local function new(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do
			o[k] = v
		end
		if parent then
			o.Parent = parent
		end
		return o
	end

	local function corner(o, r)
		new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
	end

	local function stroke(o)
		return new("UIStroke", {Color = THEME.Stroke, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
	end

	-- ================= Lucide (ikon dari cookies-lucide.lua di repo) =================
	local LUCIDE = nil
	local function loadLucide()
		if LUCIDE ~= nil then
			return LUCIDE
		end
		local ok, t = pcall(function()
			return loadstring(game:HttpGet("https://raw.githubusercontent.com/coconut0661-spec/cookies-hub/main/library/cookies-lucide.lua"))()
		end)
		LUCIDE = (ok and type(t) == "table") and t or {}
		return LUCIDE
	end

	local function isLucide(name)
		return type(name) == "string" and string.sub(name, 1, 7) == "lucide:"
	end

	local function makeIcon(parent, name, size, color)
		-- "lucide:nama" diubah jadi ID asset Roblox
		if isLucide(name) then
			name = loadLucide()[string.sub(name, 8)] or ""
		end
		local d = ICONS[name]
		local isRaw = type(name) == "string" and string.sub(name, 1, 13) == "rbxassetid://"
		return new("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(size, size),
			Image = d and d[1] or (isRaw and name) or "",
			ImageRectOffset = d and Vector2.new(d[2], d[3]) or Vector2.new(0, 0),
			ImageRectSize = isRaw and Vector2.new(0, 0) or Vector2.new(128, 128),
			ImageColor3 = color or THEME.Text,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = 2,
		}, parent)
	end

	local function label(parent, text, props)
		local p = {
			BackgroundTransparency = 1,
			Text = text,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = THEME.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.new(1, -24, 0, 18),
			Position = UDim2.fromOffset(12, 10),
			ZIndex = 2,
		}
		for k, v in pairs(props or {}) do
			p[k] = v
		end
		return new("TextLabel", p, parent)
	end

	-- ================= GUI =================
	local guiParent = (typeof(gethui) == "function" and gethui()) or LP:WaitForChild("PlayerGui")
	local old = guiParent:FindFirstChild("CookiesHub")
	if old then
		old:Destroy()
	end

	local vp = CAM and CAM.ViewportSize or Vector2.new(800, 600)
	local W = math.floor(math.min(440, vp.X - 24))
	local H = math.floor(math.min(350, vp.Y - 72))
	local minW = math.min(310, W)
	local minH = 260

	local screen = new("ScreenGui", {
		Name = "CookiesHub",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 50,
	}, guiParent)

	local main = new("Frame", {
		Name = "Main",
		Size = UDim2.fromOffset(W, H),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = THEME.Bg,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, screen)
	corner(main, 14)
	local mainStroke = stroke(main)

	local expandedW, expandedH = W, H
	local minimized = false

	-- background (ZIndex 0, paling belakang)
	if CONFIG.Background ~= "" then
		new("ImageLabel", {
			Name = "Background",
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Image = CONFIG.Background,
			ImageTransparency = CONFIG.BackgroundTransparency,
			ScaleType = Enum.ScaleType.Crop,
			ZIndex = 0,
		}, main)
	end

	-- Background ikut dibulatkan supaya sudutnya tidak keluar dari window (bikin "hitam-hitam")
	for _, ch in ipairs(main:GetChildren()) do
		if ch.Name == "Background" then
			corner(ch, 14)
		end
	end

	-- ================= Partikel (ringan) =================
	local particleHolder = new("Frame", {
		Name = "Particles",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 1,
	}, main)

	local particles = {}

	local function resetParticle(p, fromBottom)
		p.x = math.random() * 0.96 + 0.02
		p.y = fromBottom and 1.05 or math.random()
		p.speed = 0.03 + math.random() * 0.05
		p.t = math.random() * 6
	end

	for i = 1, CONFIG.ParticleCount do
		local size = IS_MOBILE and 2 or math.random(2, 3)
		local dot = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = THEME.Text,
			BackgroundTransparency = 0.45 + math.random() * 0.3,
			BorderSizePixel = 0,
			ZIndex = 1,
		}, particleHolder)
		corner(dot, 99)
		local p = {frame = dot}
		resetParticle(p, false)
		particles[i] = p
	end

	local particleAcc = 0
	local particleInterval = 1 / CONFIG.ParticleFPS
	table.insert(connections, RunService.Heartbeat:Connect(function(dt)
		if not main.Visible or not particleHolder.Visible then
			return
		end
		particleAcc = particleAcc + dt
		if particleAcc < particleInterval then
			return
		end
		local step = particleAcc
		particleAcc = 0
		for _, p in ipairs(particles) do
			p.t = p.t + step
			p.y = p.y - p.speed * step
			if p.y < -0.05 then
				resetParticle(p, true)
			end
			p.frame.Position = UDim2.fromScale(p.x + math.sin(p.t * 1.2) * 0.01, p.y)
		end
	end))

	-- ================= Unload =================
	local function unload()
		for _, c in ipairs(connections) do
			c:Disconnect()
		end
		screen:Destroy()
	end

	do
		local g = (typeof(getgenv) == "function" and getgenv()) or _G
		if typeof(g.__CookiesHubUnload) == "function" then
			pcall(g.__CookiesHubUnload)
		end
		g.__CookiesHubUnload = unload
	end

	-- ================= Header =================
	local header = new("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, 50),
		BackgroundTransparency = 1,
		Active = true,
		ZIndex = 2,
	}, main)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 8),
		Size = UDim2.new(1, -110, 0, 22),
		RichText = true,
		Text = "<b>" .. CONFIG.Title .. "</b><font color=\"#8A8A96\">" .. CONFIG.TitleSuffix .. "</font>",
		TextColor3 = THEME.Text,
		TextSize = 17,
		Font = Enum.Font.GothamBold,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
	}, header)

	new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(16, 28),
		Size = UDim2.new(1, -110, 0, 14),
		Text = CONFIG.Subtitle,
		TextColor3 = THEME.Muted,
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 2,
	}, header)

	new("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.fromOffset(0, 50),
		BackgroundColor3 = THEME.Stroke,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, main)

	local function headerBtn(text, xOff)
		local b = new("TextButton", {
			Size = UDim2.fromOffset(26, 26),
			Position = UDim2.new(1, xOff, 0, 12),
			BackgroundColor3 = THEME.Surface,
			BorderSizePixel = 0,
			Text = text,
			TextColor3 = THEME.Text,
			TextSize = 16,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			ZIndex = 2,
		}, header)
		corner(b, 8)
		stroke(b)
		return b
	end

	local minBtn = headerBtn("-", -66)
	local closeBtn = headerBtn("X", -36)

	-- ================= Tab Bar =================
	-- Sidebar vertikal di kiri (gaya referensi)
	local tabBar = new("ScrollingFrame", {
		Name = "TabBar",
		Position = UDim2.fromOffset(10, 58),
		Size = UDim2.new(0, 116, 1, -120),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		ZIndex = 3,
	}, main)
	new("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		Padding = UDim.new(0, 4),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, tabBar)

	local pagesHolder = new("Frame", {
		Name = "Pages",
		Position = UDim2.fromOffset(134, 58),
		Size = UDim2.new(1, -146, 1, -70),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, main)

	local tabs = {}
	local activeTab = nil

	local function renderTabs()
		for _, t in ipairs(tabs) do
			local selected = (t == activeTab)
			t.button.BackgroundColor3 = selected and THEME.Text or THEME.Surface
			t.label.TextColor3 = selected and THEME.Dark or THEME.Muted
			if t.icon then
				t.icon.ImageColor3 = selected and THEME.Dark or THEME.Muted
			end
			t.page.Visible = selected
		end
	end

	-- ================= Komponen per Container =================
	local function createContainerAPI(container)
		local orderCounter = 0
		local function nextOrder()
			orderCounter = orderCounter + 1
			return orderCounter
		end

		local function card(h)
			local c = new("Frame", {
				Size = UDim2.new(1, 0, 0, h),
				BackgroundColor3 = THEME.Surface,
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
				LayoutOrder = nextOrder(),
				ZIndex = 2,
			}, container)
			corner(c, 10)
			stroke(c)
			return c
		end

		local function addSection(text)
			new("TextLabel", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 16),
				Text = string.upper(text),
				TextColor3 = THEME.Muted,
				TextSize = 10,
				Font = Enum.Font.GothamBold,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = nextOrder(),
				ZIndex = 2,
			}, container)
		end

		local function addToggle(name, default, callback)
			callback = callback or function() end
			local c = card(40)
			label(c, name, {Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(12, 0)})

			local sw = new("TextButton", {
				Size = UDim2.fromOffset(40, 22),
				Position = UDim2.new(1, -52, 0.5, -11),
				BorderSizePixel = 0,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 2,
			}, c)
			corner(sw, 11)

			local knob = new("Frame", {Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0, ZIndex = 3}, sw)
			corner(knob, 8)

			local state = default and true or false
			local itemApi = {}

			local function render()
				TweenService:Create(sw, TweenInfo.new(0.15), {
					BackgroundColor3 = state and THEME.Text or THEME.Stroke,
				}):Play()
				TweenService:Create(knob, TweenInfo.new(0.15), {
					Position = state and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3),
					BackgroundColor3 = state and THEME.Dark or THEME.Muted,
				}):Play()
			end

			function itemApi.Set(v, silent)
				state = v and true or false
				render()
				if not silent then
					callback(state)
				end
			end

			function itemApi.Get()
				return state
			end

			sw.MouseButton1Click:Connect(function()
				itemApi.Set(not state)
			end)

			render()
			return itemApi
		end

		local function addSlider(name, minV, maxV, default, step, suffix, callback)
			callback = callback or function() end
			step = math.max(step or 1, 0.0001)
			local c = card(54)
			local value = default
			local valueLbl = label(c, name .. ": " .. value .. (suffix or ""))

			local bar = new("Frame", {
				Size = UDim2.new(1, -24, 0, 6),
				Position = UDim2.new(0, 12, 1, -18),
				BackgroundColor3 = THEME.Stroke,
				BorderSizePixel = 0,
				ZIndex = 2,
			}, c)
			corner(bar, 3)

			local fill = new("Frame", {
				Size = UDim2.fromScale((default - minV) / (maxV - minV), 1),
				BackgroundColor3 = THEME.Text,
				BorderSizePixel = 0,
				ZIndex = 3,
			}, bar)
			corner(fill, 3)

			local hit = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 24),
				Position = UDim2.new(0, 0, 0.5, -12),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 4,
			}, bar)

			local dragging = false
			local itemApi = {}

			local function setValue(v, silent)
				value = math.clamp(minV + math.floor((v - minV) / step + 0.5) * step, minV, maxV)
				fill.Size = UDim2.fromScale((value - minV) / (maxV - minV), 1)
				valueLbl.Text = name .. ": " .. value .. (suffix or "")
				if not silent then
					callback(value)
				end
			end

			local function setFromX(x)
				local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
				setValue(minV + (maxV - minV) * rel)
			end

			function itemApi.Set(v, silent)
				setValue(v, silent)
			end

			function itemApi.Get()
				return value
			end

			hit.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					setFromX(input.Position.X)
				end
			end)
			table.insert(connections, UIS.InputChanged:Connect(function(input)
				if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					setFromX(input.Position.X)
				end
			end))
			table.insert(connections, UIS.InputEnded:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end))

			return itemApi
		end

		local function addButton(text, callback, iconName)
			callback = callback or function() end
			local b = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundColor3 = THEME.Surface,
				BackgroundTransparency = 0.1,
				BorderSizePixel = 0,
				Text = text,
				TextColor3 = THEME.Text,
				TextSize = 13,
				Font = Enum.Font.GothamMedium,
				AutoButtonColor = false,
				LayoutOrder = nextOrder(),
				ZIndex = 2,
			}, container)
			corner(b, 10)
			stroke(b)
			-- Ikon + teks dipisah, supaya tidak bentrok (sama seperti tab)
			if iconName and (ICONS[iconName] or string.sub(tostring(iconName), 1, 13) == "rbxassetid://" or isLucide(iconName)) then
				local txt = b.Text
				b.Text = ""
				local ic = makeIcon(b, iconName, 16, THEME.Text)
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.fromOffset(14, 18)
				label(b, txt, {
					Position = UDim2.fromOffset(40, 0),
					Size = UDim2.new(1, -48, 1, 0),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextSize = 13,
					Font = Enum.Font.GothamMedium,
				})
			end
			b.MouseButton1Click:Connect(callback)
			return b
		end

		local function addLabel(text)
			local c = card(34)
			return label(c, text, {
				Size = UDim2.new(1, -24, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				TextColor3 = THEME.Muted,
				TextSize = 12,
				TextWrapped = true,
				TextYAlignment = Enum.TextYAlignment.Center,
			})
		end

		-- Divider: garis pemisah tipis
		local function addDivider()
			new("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = THEME.Stroke,
				BorderSizePixel = 0,
				LayoutOrder = nextOrder(),
				ZIndex = 2,
			}, container)
		end

		-- Paragraph: judul + deskripsi + tombol opsional dalam satu kartu
		local function addParagraph(title, desc, buttons)
			local hasBtn = buttons ~= nil and #buttons > 0
			local h = 12 + 18 + (desc and 30 or 0) + (hasBtn and 36 or 0) + 8
			local c = card(h)
			label(c, tostring(title or ""), {
				Size = UDim2.new(1, -24, 0, 18),
				Position = UDim2.fromOffset(12, 10),
				Font = Enum.Font.GothamBold,
			})
			if desc then
				label(c, tostring(desc), {
					Size = UDim2.new(1, -24, 0, 28),
					Position = UDim2.fromOffset(12, 28),
					TextSize = 11,
					TextColor3 = THEME.Muted,
					TextWrapped = true,
					TextYAlignment = Enum.TextYAlignment.Top,
				})
			end
			if hasBtn then
				for i, bt in ipairs(buttons) do
					local bb = new("TextButton", {
						Size = UDim2.fromOffset(120, 24),
						Position = UDim2.fromOffset(12 + (i - 1) * 128, h - 32),
						BackgroundColor3 = THEME.Dark,
						BorderSizePixel = 0,
						Text = tostring(bt.Title or "Button"),
						TextColor3 = THEME.Text,
						TextSize = 11,
						Font = Enum.Font.GothamMedium,
						AutoButtonColor = false,
						ZIndex = 2,
					}, c)
					corner(bb, 7)
					bb.MouseButton1Click:Connect(bt.Callback or function() end)
				end
			end
			return c
		end

		local function addDropdown(name, options, default, callback)
			callback = callback or function() end
			local c = card(40)
			c.ClipsDescendants = true
			local current = default or options[1]
			local open = false
			local itemApi = {}

			label(c, name, {Size = UDim2.new(0.5, -12, 0, 40), Position = UDim2.fromOffset(12, 0), TextYAlignment = Enum.TextYAlignment.Center})
			local valueLbl = label(c, tostring(current) .. "  v", {
				Size = UDim2.new(0.5, -24, 0, 40),
				Position = UDim2.new(0.5, 0, 0, 0),
				TextXAlignment = Enum.TextXAlignment.Right,
				TextColor3 = THEME.Muted,
				TextYAlignment = Enum.TextYAlignment.Center,
			})

			local head = new("TextButton", {
				Size = UDim2.new(1, 0, 0, 40),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 4,
			}, c)

			local optionBtns = {}
			for i, opt in ipairs(options) do
				local ob = new("TextButton", {
					Size = UDim2.new(1, -24, 0, 28),
					Position = UDim2.fromOffset(12, 40 + (i - 1) * 30),
					BackgroundColor3 = THEME.Dark,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					Text = tostring(opt),
					TextColor3 = THEME.Text,
					TextSize = 12,
					Font = Enum.Font.GothamMedium,
					AutoButtonColor = false,
					Visible = false,
					ZIndex = 3,
				}, c)
				corner(ob, 7)
				optionBtns[i] = ob
				ob.MouseButton1Click:Connect(function()
					itemApi.Set(opt)
					callback(opt)
				end)
			end

			-- Ganti daftar pilihan dropdown (misalnya daftar config yang berubah)
			local function rebuildOptions(list)
				for _, ob in ipairs(optionBtns) do
					ob:Destroy()
				end
				optionBtns = {}
				options = list
				for i, opt in ipairs(list) do
					local ob = new("TextButton", {
						Size = UDim2.new(1, -24, 0, 28),
						Position = UDim2.fromOffset(12, 40 + (i - 1) * 30),
						BackgroundColor3 = THEME.Dark,
						BackgroundTransparency = 0.1,
						BorderSizePixel = 0,
						Text = tostring(opt),
						TextColor3 = THEME.Text,
						TextSize = 12,
						Font = Enum.Font.GothamMedium,
						AutoButtonColor = false,
						Visible = false,
						ZIndex = 3,
					}, c)
					corner(ob, 7)
					optionBtns[i] = ob
					ob.MouseButton1Click:Connect(function()
						itemApi.Set(opt)
						callback(opt)
					end)
				end
			end

			function itemApi.Refresh(list)
				rebuildOptions(list or {})
				open = false
				c.Size = UDim2.new(1, 0, 0, 40)
			end

			local function setOpen(v)
				open = v
				for _, ob in ipairs(optionBtns) do
					ob.Visible = open
				end
				c.Size = UDim2.new(1, 0, 0, open and (40 + #options * 30 + 6) or 40)
			end

			function itemApi.Set(v)
				current = v
				valueLbl.Text = tostring(v) .. "  v"
				setOpen(false)
			end

			function itemApi.Get()
				return current
			end

			head.MouseButton1Click:Connect(function()
				setOpen(not open)
			end)

			return itemApi
		end

		local function addTextbox(name, placeholder, default, callback)
			callback = callback or function() end
			local c = card(40)
			label(c, name, {Size = UDim2.new(0.5, -12, 1, 0), Position = UDim2.fromOffset(12, 0), TextYAlignment = Enum.TextYAlignment.Center})

			local box = new("TextBox", {
				Size = UDim2.new(0.5, -18, 0, 26),
				Position = UDim2.new(0.5, 0, 0.5, -13),
				BackgroundColor3 = THEME.Dark,
				BorderSizePixel = 0,
				Text = default or "",
				PlaceholderText = placeholder or "",
				PlaceholderColor3 = THEME.Muted,
				TextColor3 = THEME.Text,
				TextSize = 12,
				Font = Enum.Font.Gotham,
				ClearTextOnFocus = false,
				ZIndex = 2,
			}, c)
			corner(box, 7)
			box.FocusLost:Connect(function(enterPressed)
				callback(box.Text, enterPressed)
			end)

			local itemApi = {}
			function itemApi.Set(v)
				box.Text = tostring(v)
			end
			function itemApi.Get()
				return box.Text
			end
			return itemApi
		end

		local function addKeybind(name, default, callback)
			callback = callback or function() end
			local key = default
			local listening = false
			local c = card(40)
			label(c, name, {Size = UDim2.new(1, -124, 1, 0), Position = UDim2.fromOffset(12, 0), TextYAlignment = Enum.TextYAlignment.Center})

			local btn = new("TextButton", {
				Size = UDim2.fromOffset(100, 24),
				Position = UDim2.new(1, -112, 0.5, -12),
				BackgroundColor3 = THEME.Dark,
				BorderSizePixel = 0,
				Text = key and key.Name or "NONE",
				TextColor3 = THEME.Text,
				TextSize = 11,
				Font = Enum.Font.GothamMedium,
				AutoButtonColor = false,
				ZIndex = 2,
			}, c)
			corner(btn, 7)

			btn.MouseButton1Click:Connect(function()
				listening = true
				btn.Text = "..."
			end)

			table.insert(connections, UIS.InputBegan:Connect(function(input, gp)
				if listening and input.UserInputType == Enum.UserInputType.Keyboard then
					listening = false
					if input.KeyCode == Enum.KeyCode.Escape then
						key = nil
					else
						key = input.KeyCode
					end
					btn.Text = key and key.Name or "NONE"
					return
				end
				if not gp and key and input.KeyCode == key then
					callback(key)
				end
			end))

			local itemApi = {}
			function itemApi.Get()
				return key
			end
			return itemApi
		end

		return {
			addSection = function(_, text)
				addSection(text)
			end,
			addToggle = function(_, name, default, callback)
				return addToggle(name, default, callback)
			end,
			addSlider = function(_, name, minV, maxV, default, step, suffix, callback)
				return addSlider(name, minV, maxV, default, step, suffix, callback)
			end,
			addButton = function(_, text, callback, icon)
				return addButton(text, callback, icon)
			end,
			addDivider = function(_)
				addDivider()
			end,
			addParagraph = function(_, t, d, b)
				return addParagraph(t, d, b)
			end,
			addLabel = function(_, text)
				return addLabel(text)
			end,
			addDropdown = function(_, name, options, default, callback)
				return addDropdown(name, options, default, callback)
			end,
			addTextbox = function(_, name, placeholder, default, callback)
				return addTextbox(name, placeholder, default, callback)
			end,
			addKeybind = function(_, name, default, callback)
				return addKeybind(name, default, callback)
			end,
		}
	end

	local function addTab(name, iconName)
		local hasIcon = iconName ~= nil and (ICONS[iconName] ~= nil or string.sub(tostring(iconName), 1, 13) == "rbxassetid://" or isLucide(iconName))
		local tabBtn = new("TextButton", {
			Name = "Tab_" .. tostring(name),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = THEME.Surface,
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			Text = "",
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			LayoutOrder = #tabs + 1,
			ZIndex = 3,
		}, tabBar)
		corner(tabBtn, 8)
		stroke(tabBtn)
		new("UIPadding", {
			PaddingLeft = UDim.new(0, 0),
			PaddingRight = UDim.new(0, 0),
		}, tabBtn)

		local tabIcon = nil
		if hasIcon then
			tabIcon = makeIcon(tabBtn, iconName, 14, THEME.Muted)
			tabIcon.AnchorPoint = Vector2.new(0, 0.5)
			tabIcon.Position = UDim2.fromOffset(10, 16)
		end

		-- Label teks dipisah dari tombol, jadi posisinya tidak bentrok dengan ikon
		local tabLabel = new("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(hasIcon and 30 or 12, 0),
			Size = UDim2.new(1, hasIcon and -38 or -20, 1, 0),
			Text = tostring(name),
			TextColor3 = THEME.Muted,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Font = Enum.Font.GothamBold,
			ZIndex = 4,
		}, tabBtn)

		local page = new("ScrollingFrame", {
			Name = "Page_" .. tostring(name),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = THEME.Stroke,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			Visible = false,
			ZIndex = 2,
		}, pagesHolder)
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		new("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)}, page)

		local entry = {
			name = tostring(name),
			button = tabBtn,
			page = page,
			icon = tabIcon,
			label = tabLabel,
		}
		table.insert(tabs, entry)

		tabBtn.MouseButton1Click:Connect(function()
			activeTab = entry
			renderTabs()
		end)

		if not activeTab then
			activeTab = entry
		end
		renderTabs()

		return createContainerAPI(page)
	end

	-- ================= Ganti tema (ubah warna semua elemen yang sudah ada) =================
	local function applyTheme(name)
		local target = PRESETS[name]
		if not target then
			return
		end

		local pairsList = {}
		for k, newColor in pairs(target) do
			if THEME[k] then
				table.insert(pairsList, {THEME[k], newColor})
			end
		end

		local function remap(c)
			for _, pr in ipairs(pairsList) do
				if c == pr[1] then
					return pr[2]
				end
			end
			return nil
		end

		local function fix(inst)
			for _, prop in ipairs({"BackgroundColor3", "TextColor3", "ImageColor3", "Color"}) do
				local ok, c = pcall(function()
					return inst[prop]
				end)
				if ok and typeof(c) == "Color3" then
					local nc = remap(c)
					if nc then
						pcall(function()
							inst[prop] = nc
						end)
					end
				end
			end
		end

		fix(screen)
		for _, inst in ipairs(screen:GetDescendants()) do
			fix(inst)
		end

		for k, v in pairs(target) do
			THEME[k] = v
		end
		currentTheme = name
		renderTabs()
	end

	-- ================= Kartu profil (kiri bawah) =================
	local profileCard = new("Frame", {
		Name = "Profile",
		Position = UDim2.new(0, 10, 1, -54),
		Size = UDim2.new(0, 116, 0, 46),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.1,
		BorderSizePixel = 0,
		ZIndex = 2,
	}, main)
	corner(profileCard, 10)
	stroke(profileCard)

	local avatar = new("ImageLabel", {
		Name = "Avatar",
		Size = UDim2.fromOffset(34, 34),
		Position = UDim2.fromOffset(6, 6),
		BackgroundColor3 = THEME.Dark,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, profileCard)
	corner(avatar, 17)
	task.spawn(function()
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and avatar.Parent and img then
			avatar.Image = img
		end
	end)

	label(profileCard, LP.DisplayName, {Position = UDim2.fromOffset(48, 8), Size = UDim2.new(1, -54, 0, 16), TextSize = 12, ZIndex = 3})
	label(profileCard, "@" .. LP.Name, {Position = UDim2.fromOffset(48, 24), Size = UDim2.new(1, -54, 0, 14), TextSize = 10, TextColor3 = THEME.Muted, ZIndex = 3})

	-- ================= Resize grip =================
	local resizeGrip = new("TextButton", {
		Name = "Resize",
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.new(1, -22, 1, -22),
		BackgroundTransparency = 1,
		Text = "◢",
		TextColor3 = THEME.Muted,
		TextSize = 14,
		Font = Enum.Font.Gotham,
		AutoButtonColor = false,
		ZIndex = 5,
	}, main)

	-- ================= Minimize, close, resize =================
	local function setMinimized(v)
		minimized = v
		if v then
			expandedW, expandedH = main.Size.X.Offset, main.Size.Y.Offset
			main.Size = UDim2.fromOffset(expandedW, 50)
		else
			main.Size = UDim2.fromOffset(expandedW, expandedH)
		end
		tabBar.Visible = not v
		pagesHolder.Visible = not v
		profileCard.Visible = not v
		resizeGrip.Visible = not v
		minBtn.Text = v and "+" or "-"
	end

	minBtn.MouseButton1Click:Connect(function()
		setMinimized(not minimized)
	end)
	closeBtn.MouseButton1Click:Connect(unload)

	local resizing = false
	local startInput, startSize
	resizeGrip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			startInput = input.Position
			startSize = Vector2.new(main.Size.X.Offset, main.Size.Y.Offset)
		end
	end)
	table.insert(connections, UIS.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local d = input.Position - startInput
			local nw = math.clamp(startSize.X + d.X, minW, math.floor(vp.X - 8))
			local nh = math.clamp(startSize.Y + d.Y, minH, math.floor(vp.Y - 8))
			expandedW, expandedH = nw, nh
			main.Size = UDim2.fromOffset(nw, nh)
		end
	end))
	table.insert(connections, UIS.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = false
		end
	end))

	-- ================= Drag generik =================
	local function makeDraggable(target, handle, smooth)
		smooth = smooth or 22
		handle.Active = true
		local dragging = false
		local moved = false
		local startInput, startAbs
		local dragInput = nil -- input (sentuhan) yang sedang menggeser, supaya sentuhan lain tidak ikut
		local goal, cur

		handle.InputBegan:Connect(function(input)
			if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) and not dragging then
				dragging = true
				moved = false
				startInput = input.Position
				dragInput = input
				local abs = target.AbsolutePosition
				target.AnchorPoint = Vector2.new(0, 0)
				target.Position = UDim2.fromOffset(abs.X, abs.Y)
				startAbs = Vector2.new(abs.X, abs.Y)
				cur = startAbs
				goal = startAbs
			end
		end)

		table.insert(connections, UIS.InputChanged:Connect(function(input)
			if not dragging then
				return
			end
			if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
				return
			end
			local d = input.Position - startInput
			if not moved and math.abs(d.X) + math.abs(d.Y) > 8 then
				moved = true
			end
			if moved then
				local size = target.AbsoluteSize
				local x = math.clamp(startAbs.X + d.X, 0, math.max(vp.X - size.X, 0))
				local y = math.clamp(startAbs.Y + d.Y, 0, math.max(vp.Y - size.Y, 0))
				goal = Vector2.new(x, y)
			end
		end))

		table.insert(connections, UIS.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))

		table.insert(connections, RunService.RenderStepped:Connect(function(dt)
			if not goal or not cur or (not dragging and (goal - cur).Magnitude < 0.2) then
				return
			end
			if (goal - cur).Magnitude < 0.2 then
				cur = goal
			else
				cur = cur:Lerp(goal, math.min(1, dt * smooth))
			end
			target.Position = UDim2.fromOffset(cur.X, cur.Y)
		end))

		return function()
			return moved
		end
	end

	makeDraggable(main, header)
	makeDraggable(main, profileCard)

	-- ================= Notifikasi =================
	local notifHolder = new("Frame", {
		Name = "Notifs",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(240, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 10,
	}, screen)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, notifHolder)

	local function notify(title, text, iconName, duration)
		local n = new("Frame", {
			Size = UDim2.new(1, 0, 0, 52),
			BackgroundColor3 = THEME.Surface,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			ZIndex = 10,
		}, notifHolder)
		corner(n, 10)
		stroke(n)

		-- Klik notifikasi untuk menutupnya
		local dismiss = new("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 12,
		}, n)
		dismiss.MouseButton1Click:Connect(function()
			if n.Parent then
				n:Destroy()
			end
		end)

		local x = 12
		if iconName then
			local ic = makeIcon(n, iconName, 18, THEME.Text)
			ic.Position = UDim2.fromOffset(12, 17)
			ic.ZIndex = 11
			x = 40
		end
		label(n, title, {Position = UDim2.fromOffset(x, 8), Size = UDim2.new(1, -(x + 10), 0, 18), TextSize = 13, ZIndex = 11})
		label(n, text, {Position = UDim2.fromOffset(x, 26), Size = UDim2.new(1, -(x + 10), 0, 20), TextSize = 11, TextColor3 = THEME.Muted, ZIndex = 11})

		task.delay(duration or 3, function()
			if n.Parent then
				n:Destroy()
			end
		end)
	end

	-- ================= Tombol buka/tutup menu =================
	local function toggleMenu()
		main.Visible = not main.Visible
	end

	local menuBtn = new("TextButton", {
		Name = "MenuButton",
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(0, 12, 0.5, -22),
		BackgroundColor3 = THEME.Surface,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 10,
	}, screen)
	corner(menuBtn, 22)
	stroke(menuBtn)
	local menuIcon = makeIcon(menuBtn, "rbxassetid://82128348172746", 20, THEME.Text)
	menuIcon.Position = UDim2.new(0.5, -10, 0.5, -10)
	menuIcon.ZIndex = 11

	local menuWasDragged = makeDraggable(menuBtn, menuBtn, 34)
	menuBtn.MouseButton1Click:Connect(function()
		if not menuWasDragged() then
			toggleMenu()
		end
	end)

	table.insert(connections, UIS.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == CONFIG.MenuKey then
			toggleMenu()
		end
	end))

	-- ================= Rainbow theme (animasi, dibatasi ~10x/detik biar ringan) =================
	local rainbowAt = 0
	table.insert(connections, RunService.RenderStepped:Connect(function()
		if os.clock() - rainbowAt < 0.1 then return end
		rainbowAt = os.clock()
		if currentTheme ~= "Rainbow" then
			if mainStroke.Color ~= THEME.Stroke then
				mainStroke.Color = THEME.Stroke
			end
			return
		end
		local c = Color3.fromHSV((os.clock() * 0.25) % 1, 0.75, 1)
		mainStroke.Color = c
		for _, t in ipairs(tabs) do
			if t == activeTab then
				t.button.BackgroundColor3 = c
				if t.icon then
					t.icon.ImageColor3 = THEME.Dark
				end
			end
		end
	end))

	-- ================= Mulai =================
	if CONFIG.Welcome ~= false then
		notify("Cookies Hub", "UI berhasil dimuat.", "bell", 5)
	end

	-- ================= API window =================
	local api = {}

	function api:addTab(name, iconName)
		return addTab(name, iconName)
	end

	function api:applyTheme(name)
		applyTheme(name)
	end

	function api:notify(title, text, iconName, duration)
		notify(title, text, iconName, duration)
	end

	function api:Toggle()
		main.Visible = not main.Visible
	end

	function api:Unload()
		unload()
	end

	return api
end

return Lib
