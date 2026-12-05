local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local ContentProvider = game:GetService("ContentProvider")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
	warn("[MonoBlock] Must run on the client (LocalScript / client executor).")
	return {}
end

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local oldGui = PlayerGui:FindFirstChild("MonoBlockUI")
if oldGui then oldGui:Destroy() end

local function safeFont(enumFont, fallback)
	local ok, res = pcall(Font.fromEnum, enumFont)
	return (ok and res) and res or Font.fromEnum(fallback)
end

local FONT_TITLE = safeFont(Enum.Font.BuilderSansExtraBold, Enum.Font.GothamBlack)
local FONT_BOLD  = safeFont(Enum.Font.BuilderSansBold, Enum.Font.GothamBold)
local FONT_MONO  = safeFont(Enum.Font.Code, Enum.Font.Code)

--// Built-in Pixel Icons (6x6 monochrome shaded sprites)
local PIXEL_ICONS = {
	Home     = { "..55..", ".5445.", "543345", "531135", "531135", "555555" },
	Modules  = { "155551", "544445", "541145", "541145", "533335", "155551" },
	Combat   = { "....55", "...541", "..541.", "1541..", "531...", "11...." },
	Visuals  = { ".1551.", "154451", "541145", "541145", "133331", ".1221." },
	Lab      = { "154321", "543210", "432101", "321012", "210123", "101234" },
	Settings = { ".1551.", "152251", "521125", "521125", "152251", ".1551." },
	Save     = { "555551", "514415", "514415", "555555", "522225", "555555" },
	Theme    = { "..55..", ".5445.", "543345", "532235", ".2112.", "..11.." },
	Info     = { "555555", "511115", "514415", "513315", "511115", "555555" },
}

local PIXEL_PALETTE = {
	["1"] = Color3.fromRGB(8, 8, 8),
	["2"] = Color3.fromRGB(56, 56, 56),
	["3"] = Color3.fromRGB(124, 124, 124),
	["4"] = Color3.fromRGB(196, 196, 196),
	["5"] = Color3.fromRGB(252, 252, 252),
}

--// Built-in Monochrome Themes
local BUILTIN_THEMES = {
	["Obsidian (Dark)"] = {
		Name = "Obsidian (Dark)", IsLight = false,
		Shadow = Color3.fromRGB(0, 0, 0),
		BgTop = Color3.fromRGB(26, 26, 26), BgMid = Color3.fromRGB(15, 15, 15), BgBot = Color3.fromRGB(7, 7, 7),
		CardTop = Color3.fromRGB(36, 36, 36), CardMid = Color3.fromRGB(23, 23, 23), CardBot = Color3.fromRGB(13, 13, 13),
		HeaderTop = Color3.fromRGB(255, 255, 255), HeaderBot = Color3.fromRGB(196, 196, 196), HeaderText = Color3.fromRGB(10, 10, 10),
		GroupHdrTop = Color3.fromRGB(48, 48, 48), GroupHdrBot = Color3.fromRGB(26, 26, 26),
		Accent = Color3.fromRGB(250, 250, 250), AccentMid = Color3.fromRGB(195, 195, 195), AccentText = Color3.fromRGB(10, 10, 10),
		TextPrimary = Color3.fromRGB(246, 246, 246), TextSecondary = Color3.fromRGB(154, 154, 154),
		Border = Color3.fromRGB(236, 236, 236), BorderMuted = Color3.fromRGB(72, 72, 72),
		BevelLight = Color3.fromRGB(255, 255, 255), BevelLightTrans = 0.82,
		BevelDark = Color3.fromRGB(0, 0, 0), BevelDarkTrans = 0.22,
		SlotBg = Color3.fromRGB(9, 9, 9),
		ScanlineColor = Color3.fromRGB(255, 255, 255), ScanlineTrans = 0.96,
		DitherA = Color3.fromRGB(230, 230, 230), DitherB = Color3.fromRGB(24, 24, 24),
	},
	["Paper (Light)"] = {
		Name = "Paper (Light)", IsLight = true,
		Shadow = Color3.fromRGB(12, 12, 12),
		BgTop = Color3.fromRGB(248, 248, 248), BgMid = Color3.fromRGB(230, 230, 230), BgBot = Color3.fromRGB(210, 210, 210),
		CardTop = Color3.fromRGB(255, 255, 255), CardMid = Color3.fromRGB(238, 238, 238), CardBot = Color3.fromRGB(218, 218, 218),
		HeaderTop = Color3.fromRGB(28, 28, 28), HeaderBot = Color3.fromRGB(8, 8, 8), HeaderText = Color3.fromRGB(250, 250, 250),
		GroupHdrTop = Color3.fromRGB(224, 224, 224), GroupHdrBot = Color3.fromRGB(198, 198, 198),
		Accent = Color3.fromRGB(18, 18, 18), AccentMid = Color3.fromRGB(52, 52, 52), AccentText = Color3.fromRGB(250, 250, 250),
		TextPrimary = Color3.fromRGB(14, 14, 14), TextSecondary = Color3.fromRGB(86, 86, 86),
		Border = Color3.fromRGB(15, 15, 15), BorderMuted = Color3.fromRGB(146, 146, 146),
		BevelLight = Color3.fromRGB(255, 255, 255), BevelLightTrans = 0.18,
		BevelDark = Color3.fromRGB(0, 0, 0), BevelDarkTrans = 0.78,
		SlotBg = Color3.fromRGB(204, 204, 204),
		ScanlineColor = Color3.fromRGB(0, 0, 0), ScanlineTrans = 0.95,
		DitherA = Color3.fromRGB(24, 24, 24), DitherB = Color3.fromRGB(230, 230, 230),
	},
	["Graphite (Soft)"] = {
		Name = "Graphite (Soft)", IsLight = false,
		Shadow = Color3.fromRGB(14, 14, 14),
		BgTop = Color3.fromRGB(58, 58, 58), BgMid = Color3.fromRGB(44, 44, 44), BgBot = Color3.fromRGB(32, 32, 32),
		CardTop = Color3.fromRGB(70, 70, 70), CardMid = Color3.fromRGB(54, 54, 54), CardBot = Color3.fromRGB(40, 40, 40),
		HeaderTop = Color3.fromRGB(232, 232, 232), HeaderBot = Color3.fromRGB(180, 180, 180), HeaderText = Color3.fromRGB(22, 22, 22),
		GroupHdrTop = Color3.fromRGB(82, 82, 82), GroupHdrBot = Color3.fromRGB(58, 58, 58),
		Accent = Color3.fromRGB(226, 226, 226), AccentMid = Color3.fromRGB(170, 170, 170), AccentText = Color3.fromRGB(20, 20, 20),
		TextPrimary = Color3.fromRGB(238, 238, 238), TextSecondary = Color3.fromRGB(172, 172, 172),
		Border = Color3.fromRGB(210, 210, 210), BorderMuted = Color3.fromRGB(108, 108, 108),
		BevelLight = Color3.fromRGB(255, 255, 255), BevelLightTrans = 0.84,
		BevelDark = Color3.fromRGB(0, 0, 0), BevelDarkTrans = 0.35,
		SlotBg = Color3.fromRGB(28, 28, 28),
		ScanlineColor = Color3.fromRGB(255, 255, 255), ScanlineTrans = 0.96,
		DitherA = Color3.fromRGB(205, 205, 205), DitherB = Color3.fromRGB(48, 48, 48),
	},
	["High Contrast"] = {
		Name = "High Contrast", IsLight = false,
		Shadow = Color3.fromRGB(0, 0, 0),
		BgTop = Color3.fromRGB(0, 0, 0), BgMid = Color3.fromRGB(0, 0, 0), BgBot = Color3.fromRGB(0, 0, 0),
		CardTop = Color3.fromRGB(14, 14, 14), CardMid = Color3.fromRGB(4, 4, 4), CardBot = Color3.fromRGB(0, 0, 0),
		HeaderTop = Color3.fromRGB(255, 255, 255), HeaderBot = Color3.fromRGB(255, 255, 255), HeaderText = Color3.fromRGB(0, 0, 0),
		GroupHdrTop = Color3.fromRGB(28, 28, 28), GroupHdrBot = Color3.fromRGB(8, 8, 8),
		Accent = Color3.fromRGB(255, 255, 255), AccentMid = Color3.fromRGB(240, 240, 240), AccentText = Color3.fromRGB(0, 0, 0),
		TextPrimary = Color3.fromRGB(255, 255, 255), TextSecondary = Color3.fromRGB(190, 190, 190),
		Border = Color3.fromRGB(255, 255, 255), BorderMuted = Color3.fromRGB(130, 130, 130),
		BevelLight = Color3.fromRGB(255, 255, 255), BevelLightTrans = 0.72,
		BevelDark = Color3.fromRGB(0, 0, 0), BevelDarkTrans = 0.0,
		SlotBg = Color3.fromRGB(0, 0, 0),
		ScanlineColor = Color3.fromRGB(255, 255, 255), ScanlineTrans = 0.94,
		DitherA = Color3.fromRGB(255, 255, 255), DitherB = Color3.fromRGB(0, 0, 0),
	}
}

--// Public Library Table (Obsidian Compatible)
local Library = {
	Unloaded = false,
	Toggles = {},
	Options = {},
	Keybinds = {},
	Signals = {},
	Themes = BUILTIN_THEMES,
	Icons = PIXEL_ICONS,
	PixelPalette = PIXEL_PALETTE,
	ShowCustomCursor = false,
	NotifySide = "TopRight",
	DPIScale = 1,
	ToggleKeybind = Enum.KeyCode.M,
	SfxEnabled = true,
	SfxVolume = 0.75,
}

local State = {
	ThemeName = "Obsidian (Dark)",
	ActiveTabKey = nil,
	IsMenuOpen = true,
	BaseViewportScale = 1,
	ClickEnergy = 0,
	IsHoveringTitleBtns = false,
	ActiveSliderDrag = nil,
	ListeningKeybind = nil,
	BootToken = 0,
	FooterWriteToken = 0,
	OnUnloadCallbacks = {},
	ThemeCallbacks = {},
	CustomWatermark = nil,
}

local Refs = {
	ScreenGui = nil, MainWrapper = nil, WindowScale = nil, MainWindow = nil,
	ScanlineOverlay = nil, TitleBar = nil, TitleLabel = nil, SubtitleLabel = nil,
	ContentArea = nil, NavContainer = nil, FooterStatus = nil, FooterUptime = nil,
	FooterSfxBtn = nil, FooterHint = nil, HudToggle = nil, HudPulseDot = nil,
	WatermarkWrapper = nil, WatermarkText = nil, KeybindHudWrapper = nil,
	KeybindHudBody = nil, CustomCursor = nil, NotifyContainer = nil, NotifyList = nil,
	CurrentBootOverlay = nil, Reticles = {}, Pages = {}, TabButtons = {},
	EqBars = {}, TitleMatrixCells = {}, CubeSprite = nil, CubePixels = {},
	SetFooterStatus = function() end, RefreshFooterSfx = function() end,
	RefreshKeybindHud = function() end, RunBootSequence = function() end,
	UpdateWindowScale = function() end,
}

--// ScreenGui Mount
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MonoBlockUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui
Refs.ScreenGui = ScreenGui

function Library:GiveSignal(conn)
	table.insert(self.Signals, conn)
	return conn
end

function Library:OnUnload(cb)
	table.insert(State.OnUnloadCallbacks, cb)
end

local function getTheme()
	return Library.Themes[State.ThemeName] or BUILTIN_THEMES["Obsidian (Dark)"]
end

local function registerTheme(cb)
	table.insert(State.ThemeCallbacks, cb)
	cb(getTheme())
end

local function applyThemeToAll()
	local t = getTheme()
	for _, fn in ipairs(State.ThemeCallbacks) do
		fn(t)
	end
end

--// Audio Engine
do
	local bank = Instance.new("Folder")
	bank.Name = "SoundBank"
	bank.Parent = ScreenGui

	local active = Instance.new("Folder")
	active.Name = "ActiveSounds"
	active.Parent = ScreenGui

	local DEFS = {
		Hover      = { Id = "rbxassetid://10066931761", Vol = 0.22, Cd = 0.035 },
		Click      = { Id = "rbxassetid://15675059323", Vol = 0.45, Cd = 0.02 },
		ClickHeavy = { Id = "rbxassetid://6895079853",  Vol = 0.45, Cd = 0.02 },
		Toggle     = { Id = "rbxassetid://10066921516", Vol = 0.40, Cd = 0.03 },
		Back       = { Id = "rbxassetid://10066926605", Vol = 0.36, Cd = 0.03 },
		Tick       = { Id = "rbxassetid://12221976",    Vol = 0.28, Cd = 0.03 },
		Ping       = { Id = "rbxassetid://12221990",    Vol = 0.35, Cd = 0.05 },
	}
	local templates, lastAt, preload = {}, {}, {}

	for k, d in pairs(DEFS) do
		local s = Instance.new("Sound")
		s.Name = k
		s.SoundId = d.Id
		s.Volume = d.Vol
		s.Parent = bank
		templates[k] = s
		lastAt[k] = 0
		table.insert(preload, s)
	end

	task.spawn(function()
		pcall(function() ContentProvider:PreloadAsync(preload) end)
	end)

	function Library:PlaySfx(name, pitch, spike)
		if self.Unloaded then return end
		if spike then State.ClickEnergy = math.min(State.ClickEnergy + spike, 1.4) end
		if not self.SfxEnabled or self.SfxVolume <= 0.01 then return end
		local d, tpl = DEFS[name], templates[name]
		if not d or not tpl then return end
		local now = os.clock()
		if (now - lastAt[name]) < d.Cd then return end
		lastAt[name] = now

		local snd = tpl:Clone()
		snd.Volume = d.Vol * self.SfxVolume
		snd.PlaybackSpeed = pitch or ((name == "Click" or name == "ClickHeavy") and (0.97 + math.random() * 0.06) or 1)
		snd.Parent = active
		snd:Play()
		snd.Ended:Once(function() if snd and snd.Parent then snd:Destroy() end end)
		task.delay(2.5, function() if snd and snd.Parent then snd:Destroy() end end)
	end
end

--// UI Shading Primitives
local function tween(obj, duration, props, style, dir)
	local tw = TweenService:Create(obj, TweenInfo.new(duration, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local function addStroke(parent, thickness, color)
	local st = Instance.new("UIStroke")
	st.Thickness = thickness or 2
	st.Color = color or getTheme().Border
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.LineJoinMode = Enum.LineJoinMode.Miter
	st.Parent = parent
	return st
end

local function addShadedGradient(parent, cTop, cMid, cBot, rot)
	local g = Instance.new("UIGradient")
	g.Rotation = rot or 90
	g.Color = cMid and ColorSequence.new({
		ColorSequenceKeypoint.new(0, cTop),
		ColorSequenceKeypoint.new(0.45, cMid),
		ColorSequenceKeypoint.new(1, cBot),
	}) or ColorSequence.new(cTop, cBot)
	g.Parent = parent
	return g
end

local function addBevelShading(parent, px)
	local t = px or 2
	local edges = {}
	for _, d in ipairs({
		{ S = UDim2.new(1, 0, 0, t), P = UDim2.fromOffset(0, 0), L = true },
		{ S = UDim2.new(0, t, 1, -t), P = UDim2.fromOffset(0, t), L = true },
		{ S = UDim2.new(1, 0, 0, t), P = UDim2.new(0, 0, 1, -t), L = false },
		{ S = UDim2.new(0, t, 1, -t), P = UDim2.new(1, -t, 0, 0), L = false },
	}) do
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.Size = d.S
		f.Position = d.P
		f.ZIndex = 4
		f.Parent = parent
		table.insert(edges, { F = f, L = d.L })
	end
	registerTheme(function(th)
		for _, e in ipairs(edges) do
			e.F.BackgroundColor3 = e.L and th.BevelLight or th.BevelDark
			e.F.BackgroundTransparency = e.L and th.BevelLightTrans or th.BevelDarkTrans
		end
	end)
end

local function addCornerCrosshairs(parent, inset)
	local d = inset or 4
	local marks = {}
	for _, p in ipairs({ { 0, d, 0, d }, { 1, -d - 5, 0, d }, { 0, d, 1, -d - 5 }, { 1, -d - 5, 1, -d - 5 } }) do
		local h = Instance.new("Frame")
		h.BorderSizePixel = 0
		h.Size = UDim2.fromOffset(5, 1)
		h.Position = UDim2.new(p[1], p[2], p[3], p[4] + 2)
		h.ZIndex = 4
		h.Parent = parent
		local v = Instance.new("Frame")
		v.BorderSizePixel = 0
		v.Size = UDim2.fromOffset(1, 5)
		v.Position = UDim2.new(p[1], p[2] + 2, p[3], p[4])
		v.ZIndex = 4
		v.Parent = parent
		table.insert(marks, h)
		table.insert(marks, v)
	end
	registerTheme(function(t) for _, m in ipairs(marks) do m.BackgroundColor3 = t.BorderMuted end end)
end

local function drawPixelSprite(parent, pixelSize, grid)
	local rows, cols = #grid, #grid[1]
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromOffset(cols * pixelSize, rows * pixelSize)
	holder.Parent = parent

	local map = {}
	for r = 1, rows do
		map[r] = {}
		for c = 1, cols do
			local col = PIXEL_PALETTE[string.sub(grid[r], c, c)]
			if col then
				local px = Instance.new("Frame")
				px.BorderSizePixel = 0
				px.BackgroundColor3 = col
				px.Size = UDim2.fromOffset(pixelSize, pixelSize)
				px.Position = UDim2.fromOffset((c - 1) * pixelSize, (r - 1) * pixelSize)
				px.ZIndex = 3
				px.Parent = holder
				map[r][c] = px
			end
		end
	end
	return holder, map
end

local function spawnClickRipple(btn)
	local wrap = btn.Parent
	if not wrap then return end
	local r = Instance.new("Frame")
	r.BackgroundTransparency = 1
	r.BorderSizePixel = 0
	r.AnchorPoint = Vector2.new(0.5, 0.5)
	r.Position = UDim2.new(0.5, -2, 0.5, -2)
	r.Size = btn.Size
	r.ZIndex = 12
	r.Parent = wrap
	local st = addStroke(r, 2, getTheme().Accent)
	st.Transparency = 0.1
	tween(r, 0.24, { Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 14, btn.Size.Y.Scale, btn.Size.Y.Offset + 14) })
	tween(st, 0.24, { Transparency = 1 }).Completed:Once(function() r:Destroy() end)
end

local function createBlockCard(props)
	local off = props.ShadowOffset or 4
	local wrap = Instance.new("Frame")
	wrap.Name = props.Name or "Card"
	wrap.BackgroundTransparency = 1
	wrap.Size = props.Size or UDim2.fromOffset(140, 100)
	wrap.Position = props.Position or UDim2.fromOffset(0, 0)
	wrap.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	wrap.LayoutOrder = props.LayoutOrder or 0
	wrap.Parent = props.Parent

	local shadow = Instance.new("Frame")
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.new(1, -off, 1, -off)
	shadow.Position = UDim2.fromOffset(off, off)
	shadow.ZIndex = 1
	shadow.Parent = wrap

	local face = Instance.new("Frame")
	face.BorderSizePixel = 0
	face.BackgroundColor3 = Color3.new(1, 1, 1)
	face.Size = UDim2.new(1, -off, 1, -off)
	face.ClipsDescendants = true
	face.ZIndex = 2
	face.Parent = wrap

	local st = addStroke(face, props.StrokeThickness or 2)
	local grad = addShadedGradient(face, Color3.new(1, 1, 1), Color3.new(0.8, 0.8, 0.8), Color3.new(0.6, 0.6, 0.6), 115)
	addBevelShading(face, 2)
	if props.Crosshairs then addCornerCrosshairs(face, 4) end

	registerTheme(function(t)
		shadow.BackgroundColor3 = t.Shadow
		st.Color = props.MutedBorder and t.BorderMuted or t.Border
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.CardTop),
			ColorSequenceKeypoint.new(0.5, t.CardMid),
			ColorSequenceKeypoint.new(1, t.CardBot),
		})
	end)
	return { Wrapper = wrap, Face = face, Stroke = st }
end

local function createBlockButton(props)
	local off = props.ShadowOffset or 3
	local isPrimary = props.Primary or false
	local isSelected = false
	local sfxName = props.Sfx or "Click"

	local wrap = Instance.new("Frame")
	wrap.Name = props.Name or "Button"
	wrap.BackgroundTransparency = 1
	wrap.Size = props.Size or UDim2.new(1, 0, 0, 32)
	wrap.Position = props.Position or UDim2.fromOffset(0, 0)
	wrap.AnchorPoint = props.AnchorPoint or Vector2.new(0, 0)
	wrap.LayoutOrder = props.LayoutOrder or 0
	wrap.ClipsDescendants = false
	wrap.Parent = props.Parent

	local shadow = Instance.new("Frame")
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.new(1, -off, 1, -off)
	shadow.Position = UDim2.fromOffset(off, off)
	shadow.ZIndex = 1
	shadow.Parent = wrap

	local btn = Instance.new("TextButton")
	btn.BorderSizePixel = 0
	btn.BackgroundColor3 = Color3.new(1, 1, 1)
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.Size = UDim2.new(1, -off, 1, -off)
	btn.ZIndex = 2
	btn.Parent = wrap

	local st = addStroke(btn, props.Stroke or 2)
	local grad = addShadedGradient(btn, Color3.new(1, 1, 1), nil, Color3.new(0.8, 0.8, 0.8), 90)
	addBevelShading(btn, 2)

	local pip = Instance.new("Frame")
	pip.BorderSizePixel = 0
	pip.Size = UDim2.fromOffset(4, 14)
	pip.Position = UDim2.new(0, 5, 0.5, -7)
	pip.Visible = false
	pip.ZIndex = 5
	pip.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.Text = props.Text or "BUTTON"
	lbl.FontFace = props.FontFace or FONT_BOLD
	lbl.TextSize = props.TextSize or 12
	lbl.TextXAlignment = props.Align or Enum.TextXAlignment.Center
	lbl.ZIndex = 5
	lbl.Parent = btn

	if props.Align == Enum.TextXAlignment.Left then
		local p = Instance.new("UIPadding")
		p.PaddingLeft = UDim.new(0, 14)
		p.Parent = lbl
	end

	local hovering = false
	local function refresh()
		local t = getTheme()
		shadow.BackgroundColor3 = t.Shadow
		local active = isPrimary or isSelected
		if active then
			st.Color = t.Border
			lbl.TextColor3 = t.AccentText
			pip.BackgroundColor3 = t.AccentText
			pip.Visible = (props.ShowPip == true)
			grad.Color = ColorSequence.new(t.Accent, t.AccentMid)
		elseif hovering then
			st.Color = t.Border
			lbl.TextColor3 = t.TextPrimary
			pip.Visible = false
			grad.Color = ColorSequence.new(t.CardTop, t.CardMid)
		else
			st.Color = t.BorderMuted
			lbl.TextColor3 = t.TextPrimary
			pip.Visible = false
			grad.Color = ColorSequence.new(t.CardMid, t.CardBot)
		end
	end
	registerTheme(refresh)

	btn.MouseEnter:Connect(function()
		hovering = true
		refresh()
		Library:PlaySfx("Hover", 1.0 + math.random() * 0.05)
		if not (isPrimary or isSelected) then tween(btn, 0.08, { Position = UDim2.fromOffset(-1, -1) }) end
		if props.HoverHint then Refs.SetFooterStatus(props.HoverHint) end
	end)
	btn.MouseLeave:Connect(function()
		hovering = false
		refresh()
		tween(btn, 0.08, { Position = UDim2.fromOffset(0, 0) })
	end)
	btn.MouseButton1Down:Connect(function()
		tween(btn, 0.04, { Position = UDim2.fromOffset(off - 1, off - 1) })
	end)
	btn.MouseButton1Up:Connect(function()
		tween(btn, 0.08, { Position = UDim2.fromOffset(0, 0) })
	end)
	btn.MouseButton1Click:Connect(function()
		Library:PlaySfx(sfxName, nil, 0.65)
		if not props.NoRipple then spawnClickRipple(btn) end
		if props.OnClick then props.OnClick() end
	end)

	return {
		SetSelected = function(v) isSelected = v refresh() end,
		SetText = function(s) lbl.Text = s end,
		Wrapper = function() return wrap end,
		Button = function() return btn end,
	}
end

--// Helper: Obsidian Flexible Argument Parser
local function parseArgs(idxOrOpts, maybeOpts)
	if type(idxOrOpts) == "table" then
		return nil, idxOrOpts
	end
	return idxOrOpts, maybeOpts or {}
end

local function parseIcon(iconInput)
	if type(iconInput) == "table" then return iconInput end
	if type(iconInput) == "string" and PIXEL_ICONS[iconInput] then return PIXEL_ICONS[iconInput] end
	return nil
end

--// Groupbox Builder
local function createGroupbox(parentColumn, titleStr, tagStr, iconInput)
	local wrapper = Instance.new("Frame")
	wrapper.Name = "Group_" .. titleStr
	wrapper.BackgroundTransparency = 1
	wrapper.Size = UDim2.new(1, 0, 0, 60)
	wrapper.Parent = parentColumn

	local shadow = Instance.new("Frame")
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.new(1, -4, 0, 56)
	shadow.Position = UDim2.fromOffset(4, 4)
	shadow.ZIndex = 1
	shadow.Parent = wrapper

	local face = Instance.new("Frame")
	face.BorderSizePixel = 0
	face.BackgroundColor3 = Color3.new(1, 1, 1)
	face.Size = UDim2.new(1, -4, 0, 56)
	face.ClipsDescendants = true
	face.ZIndex = 2
	face.Parent = wrapper

	local stroke = addStroke(face, 2)
	local grad = addShadedGradient(face, Color3.new(1, 1, 1), Color3.new(0.8, 0.8, 0.8), Color3.new(0.6, 0.6, 0.6), 115)
	addBevelShading(face, 2)

	local topAccent = Instance.new("Frame")
	topAccent.BorderSizePixel = 0
	topAccent.Size = UDim2.new(1, 0, 0, 2)
	topAccent.ZIndex = 6
	topAccent.Parent = face

	local hdr = Instance.new("Frame")
	hdr.BorderSizePixel = 0
	hdr.BackgroundColor3 = Color3.new(1, 1, 1)
	hdr.Size = UDim2.new(1, 0, 0, 28)
	hdr.Position = UDim2.fromOffset(0, 2)
	hdr.ZIndex = 4
	hdr.Parent = face
	local hdrGrad = addShadedGradient(hdr, Color3.new(1, 1, 1), nil, Color3.new(0.8, 0.8, 0.8), 90)

	local hdrLine = Instance.new("Frame")
	hdrLine.BorderSizePixel = 0
	hdrLine.Size = UDim2.new(1, 0, 0, 2)
	hdrLine.Position = UDim2.new(0, 0, 1, -2)
	hdrLine.ZIndex = 5
	hdrLine.Parent = hdr

	local titleOffsetX = 10
	local iconGrid = parseIcon(iconInput)
	if iconGrid then
		local ico = drawPixelSprite(hdr, 2, iconGrid)
		ico.Position = UDim2.fromOffset(8, 8)
		titleOffsetX = 24
	end

	local hdrTitle = Instance.new("TextLabel")
	hdrTitle.BackgroundTransparency = 1
	hdrTitle.Position = UDim2.fromOffset(titleOffsetX, 0)
	hdrTitle.Size = UDim2.new(1, -(titleOffsetX + 68), 1, -2)
	hdrTitle.FontFace = FONT_BOLD
	hdrTitle.TextSize = 11
	hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
	hdrTitle.TextTruncate = Enum.TextTruncate.AtEnd
	hdrTitle.Text = string.upper(titleStr)
	hdrTitle.ZIndex = 5
	hdrTitle.Parent = hdr

	local hdrTag = Instance.new("TextLabel")
	hdrTag.BackgroundTransparency = 1
	hdrTag.Position = UDim2.new(1, -8, 0, 0)
	hdrTag.AnchorPoint = Vector2.new(1, 0)
	hdrTag.Size = UDim2.new(0, 62, 1, -2)
	hdrTag.FontFace = FONT_MONO
	hdrTag.TextSize = 9
	hdrTag.TextXAlignment = Enum.TextXAlignment.Right
	hdrTag.Text = tagStr or ""
	hdrTag.ZIndex = 5
	hdrTag.Parent = hdr

	registerTheme(function(t)
		shadow.BackgroundColor3 = t.Shadow
		stroke.Color = t.BorderMuted
		topAccent.BackgroundColor3 = t.Accent
		hdrLine.BackgroundColor3 = t.BorderMuted
		hdrTitle.TextColor3 = t.TextPrimary
		hdrTag.TextColor3 = t.TextSecondary
		hdrGrad.Color = ColorSequence.new(t.GroupHdrTop, t.GroupHdrBot)
		grad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.CardTop),
			ColorSequenceKeypoint.new(0.5, t.CardMid),
			ColorSequenceKeypoint.new(1, t.CardBot),
		})
	end)

	local body = Instance.new("Frame")
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(0, 30)
	body.Size = UDim2.new(1, 0, 0, 16)
	body.ZIndex = 3
	body.Parent = face

	local bodyPad = Instance.new("UIPadding")
	bodyPad.PaddingTop = UDim.new(0, 8)
	bodyPad.PaddingBottom = UDim.new(0, 8)
	bodyPad.PaddingLeft = UDim.new(0, 8)
	bodyPad.PaddingRight = UDim.new(0, 8)
	bodyPad.Parent = body

	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.Padding = UDim.new(0, 7)
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Parent = body

	local function syncHeight()
		local h = bodyLayout.AbsoluteContentSize.Y + 16
		body.Size = UDim2.new(1, 0, 0, h)
		face.Size = UDim2.new(1, -4, 0, 30 + h)
		shadow.Size = UDim2.new(1, -4, 0, 30 + h)
		wrapper.Size = UDim2.new(1, 0, 0, 34 + h)
	end
	bodyLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncHeight)
	syncHeight()

	-- Attach standard Obsidian methods to any container
	local function attachContainerMethods(targetBody, targetLayout)
		local Group = {}
		local orderCounter = 0
		local function nextOrder()
			orderCounter += 1
			return orderCounter
		end

		function Group:AddCustom(height, buildFn)
			local holder = Instance.new("Frame")
			holder.BackgroundTransparency = 1
			holder.Size = UDim2.new(1, 0, 0, height)
			holder.LayoutOrder = nextOrder()
			holder.Parent = targetBody
			if buildFn then buildFn(holder) end
			return holder
		end

		function Group:AddDivider(labelText)
			local wrap = Instance.new("Frame")
			wrap.BackgroundTransparency = 1
			wrap.Size = UDim2.new(1, 0, 0, labelText and 16 or 6)
			wrap.LayoutOrder = nextOrder()
			wrap.Parent = targetBody

			local line = Instance.new("Frame")
			line.BorderSizePixel = 0
			line.Size = UDim2.new(1, 0, 0, 1)
			line.Position = UDim2.fromScale(0, 0.5)
			line.ZIndex = 4
			line.Parent = wrap

			if labelText then
				local pill = Instance.new("TextLabel")
				pill.BorderSizePixel = 0
				pill.AnchorPoint = Vector2.new(0.5, 0.5)
				pill.Position = UDim2.fromScale(0.5, 0.5)
				pill.Size = UDim2.fromOffset(#labelText * 6 + 14, 14)
				pill.FontFace = FONT_MONO
				pill.TextSize = 9
				pill.Text = string.upper(labelText)
				pill.ZIndex = 5
				pill.Parent = wrap
				registerTheme(function(t)
					line.BackgroundColor3 = t.BorderMuted
					pill.BackgroundColor3 = t.CardMid
					pill.TextColor3 = t.TextSecondary
				end)
			else
				registerTheme(function(t) line.BackgroundColor3 = t.BorderMuted end)
			end
		end

		function Group:AddLabel(textOrOpts, doesWrap)
			local text = type(textOrOpts) == "table" and (textOrOpts.Text or "") or (textOrOpts or "")
			local wrapText = type(textOrOpts) == "table" and (textOrOpts.DoesWrap == true) or (doesWrap == true)

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, 0, 0, 16)
			if wrapText then lbl.AutomaticSize = Enum.AutomaticSize.Y end
			lbl.FontFace = FONT_MONO
			lbl.TextSize = 10
			lbl.TextWrapped = wrapText
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = text
			lbl.LayoutOrder = nextOrder()
			lbl.ZIndex = 5
			lbl.Parent = targetBody

			local muted = type(textOrOpts) == "table" and textOrOpts.Muted
			registerTheme(function(t) lbl.TextColor3 = muted and t.TextSecondary or t.TextPrimary end)

			return {
				SetText = function(_, s) lbl.Text = s end,
				Instance = lbl,
			}
		end

		function Group:AddToggle(idxOrOpts, maybeOpts)
			local idx, opts = parseArgs(idxOrOpts, maybeOpts)
			local changedCbs = {}

			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, 24)
			row.LayoutOrder = nextOrder()
			row.Parent = targetBody

			local btn = Instance.new("TextButton")
			btn.BackgroundTransparency = 1
			btn.AutoButtonColor = false
			btn.Text = ""
			btn.Size = UDim2.new(1, 0, 1, 0)
			btn.ZIndex = 5
			btn.Parent = row

			local box = Instance.new("Frame")
			box.BorderSizePixel = 0
			box.Size = UDim2.fromOffset(18, 18)
			box.Position = UDim2.new(0, 0, 0.5, -9)
			box.ZIndex = 5
			box.Parent = btn
			local boxStroke = addStroke(box, 2)

			local innerPip = Instance.new("Frame")
			innerPip.BorderSizePixel = 0
			innerPip.AnchorPoint = Vector2.new(0.5, 0.5)
			innerPip.Position = UDim2.fromScale(0.5, 0.5)
			innerPip.Size = (opts.Default == true) and UDim2.fromOffset(10, 10) or UDim2.fromOffset(0, 0)
			innerPip.ZIndex = 6
			innerPip.Parent = box

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Position = UDim2.fromOffset(26, 0)
			lbl.Size = UDim2.new(1, -28, 1, 0)
			lbl.FontFace = FONT_BOLD
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Text = opts.Text or idx or "Toggle"
			lbl.ZIndex = 5
			lbl.Parent = btn

			local toggleObj = {
				Type = "Toggle",
				Value = opts.Default == true,
				ChangedCallbacks = changedCbs,
			}

			local function refresh()
				local t = getTheme()
				box.BackgroundColor3 = t.SlotBg
				boxStroke.Color = toggleObj.Value and t.Border or t.BorderMuted
				innerPip.BackgroundColor3 = t.Accent
				lbl.TextColor3 = toggleObj.Value and t.TextPrimary or t.TextSecondary
			end
			registerTheme(refresh)

			function toggleObj:SetValue(val, silent)
				self.Value = (val == true)
				tween(innerPip, 0.1, { Size = self.Value and UDim2.fromOffset(10, 10) or UDim2.fromOffset(0, 0) })
				refresh()
				if not silent then
					Library:PlaySfx("Toggle", self.Value and 1.08 or 0.92, 0.6)
				end
				if opts.Callback then task.spawn(opts.Callback, self.Value) end
				for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, self.Value) end
			end

			function toggleObj:OnChanged(fn)
				table.insert(self.ChangedCallbacks, fn)
				task.spawn(fn, self.Value)
			end

			-- Support Obsidian's Toggle:AddKeyPicker(...) chaining!
			function toggleObj:AddKeyPicker(kbIdxOrOpts, kbMaybeOpts)
				local kbIdx, kbOpts = parseArgs(kbIdxOrOpts, kbMaybeOpts)
				btn.Size = UDim2.new(1, -62, 1, 0)

				local defKey = kbOpts.Default
				if type(defKey) == "string" then defKey = Enum.KeyCode[defKey] end
				defKey = defKey or Enum.KeyCode.F

				local kbObj = {
					Type = "KeyPicker",
					Value = defKey.Name,
					KeyCode = defKey,
					Mode = kbOpts.Mode or "Toggle",
					Active = false,
					Text = kbOpts.Text or opts.Text or kbIdx or "Keybind",
					NoUI = kbOpts.NoUI == true,
					SyncToggleState = kbOpts.SyncToggleState == true,
					ChangedCallbacks = {},
					ClickCallbacks = {},
				}

				local kbBtn = Instance.new("TextButton")
				kbBtn.BorderSizePixel = 0
				kbBtn.AutoButtonColor = false
				kbBtn.Size = UDim2.fromOffset(56, 20)
				kbBtn.Position = UDim2.new(1, 0, 0.5, 0)
				kbBtn.AnchorPoint = Vector2.new(1, 0.5)
				kbBtn.FontFace = FONT_MONO
				kbBtn.TextSize = 10
				kbBtn.Text = "[" .. defKey.Name .. "]"
				kbBtn.ZIndex = 6
				kbBtn.Parent = row
				local kbSt = addStroke(kbBtn, 1)

				registerTheme(function(t)
					kbBtn.BackgroundColor3 = t.SlotBg
					kbBtn.TextColor3 = t.TextPrimary
					kbSt.Color = t.BorderMuted
				end)

				function kbObj:SetValue(tbl)
					if type(tbl) == "table" then
						local kName = tbl[1]
						if type(kName) == "string" and Enum.KeyCode[kName] then
							self.KeyCode = Enum.KeyCode[kName]
							self.Value = kName
							kbBtn.Text = "[" .. kName .. "]"
						end
						if tbl[2] then self.Mode = tbl[2] end
					elseif typeof(tbl) == "EnumItem" then
						self.KeyCode = tbl
						self.Value = tbl.Name
						kbBtn.Text = "[" .. tbl.Name .. "]"
					end
					Refs.RefreshKeybindHud()
					for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, self.KeyCode) end
				end

				function kbObj:GetState()
					if self.Mode == "Always" then return true end
					if self.SyncToggleState then return toggleObj.Value end
					return self.Active
				end

				function kbObj:OnClick(fn) table.insert(self.ClickCallbacks, fn) end
				function kbObj:OnChanged(fn) table.insert(self.ChangedCallbacks, fn) end

				kbObj._Trigger = function(isDown)
					if kbObj.Mode == "Hold" then
						kbObj.Active = isDown
						if kbObj.SyncToggleState then toggleObj:SetValue(isDown, false) end
					elseif kbObj.Mode == "Toggle" and isDown then
						if kbObj.SyncToggleState then
							toggleObj:SetValue(not toggleObj.Value, false)
							kbObj.Active = toggleObj.Value
						else
							kbObj.Active = not kbObj.Active
						end
					end
					if isDown then
						for _, fn in ipairs(kbObj.ClickCallbacks) do task.spawn(fn, kbObj:GetState()) end
					end
					Refs.RefreshKeybindHud()
				end

				kbBtn.MouseButton1Click:Connect(function()
					Library:PlaySfx("Click", 1.1)
					kbBtn.Text = "[ ... ]"
					State.ListeningKeybind = function(newKey)
						if newKey then
							kbObj:SetValue({ newKey.Name, kbObj.Mode })
							if kbOpts.Callback then task.spawn(kbOpts.Callback, newKey) end
						else
							kbBtn.Text = "[" .. kbObj.Value .. "]"
						end
					end
				end)

				if kbIdx then Library.Options[kbIdx] = kbObj end
				table.insert(Library.Keybinds, kbObj)
				Refs.RefreshKeybindHud()
				return kbObj
			end

			btn.MouseEnter:Connect(function()
				Library:PlaySfx("Hover", 1.04)
				if opts.Tooltip then Refs.SetFooterStatus("> INFO // " .. opts.Tooltip) end
			end)
			btn.MouseButton1Click:Connect(function()
				toggleObj:SetValue(not toggleObj.Value, false)
			end)

			if idx then Library.Toggles[idx] = toggleObj end
			return toggleObj
		end

		Group.AddCheckbox = Group.AddToggle

		function Group:AddKeyPicker(idxOrOpts, maybeOpts)
			local idx, opts = parseArgs(idxOrOpts, maybeOpts)
			local defKey = opts.Default
			if type(defKey) == "string" then defKey = Enum.KeyCode[defKey] end
			defKey = defKey or Enum.KeyCode.M

			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, 24)
			row.LayoutOrder = nextOrder()
			row.Parent = targetBody

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, -78, 1, 0)
			lbl.FontFace = FONT_BOLD
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = opts.Text or idx or "Keybind"
			lbl.ZIndex = 5
			lbl.Parent = row

			local kbBtn = Instance.new("TextButton")
			kbBtn.BorderSizePixel = 0
			kbBtn.AutoButtonColor = false
			kbBtn.Size = UDim2.fromOffset(72, 22)
			kbBtn.Position = UDim2.new(1, 0, 0.5, 0)
			kbBtn.AnchorPoint = Vector2.new(1, 0.5)
			kbBtn.FontFace = FONT_MONO
			kbBtn.TextSize = 10
			kbBtn.Text = "[" .. defKey.Name .. "]"
			kbBtn.ZIndex = 6
			kbBtn.Parent = row
			local kbSt = addStroke(kbBtn, 1)

			registerTheme(function(t)
				lbl.TextColor3 = t.TextPrimary
				kbBtn.BackgroundColor3 = t.SlotBg
				kbBtn.TextColor3 = t.TextPrimary
				kbSt.Color = t.BorderMuted
			end)

			local kbObj = {
				Type = "KeyPicker",
				Value = defKey.Name,
				KeyCode = defKey,
				Mode = opts.Mode or "Toggle",
				Active = false,
				Text = opts.Text or idx or "Keybind",
				NoUI = opts.NoUI == true,
				ChangedCallbacks = {},
				ClickCallbacks = {},
			}

			function kbObj:SetValue(tbl)
				local kName = type(tbl) == "table" and tbl[1] or (typeof(tbl) == "EnumItem" and tbl.Name or tbl)
				if type(kName) == "string" and Enum.KeyCode[kName] then
					self.KeyCode = Enum.KeyCode[kName]
					self.Value = kName
					kbBtn.Text = "[" .. kName .. "]"
					Refs.RefreshKeybindHud()
					for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, self.KeyCode) end
				end
			end
			function kbObj:GetState() return self.Mode == "Always" or self.Active end
			function kbObj:OnClick(fn) table.insert(self.ClickCallbacks, fn) end
			function kbObj:OnChanged(fn) table.insert(self.ChangedCallbacks, fn) end

			kbObj._Trigger = function(isDown)
				if kbObj.Mode == "Hold" then
					kbObj.Active = isDown
				elseif kbObj.Mode == "Toggle" and isDown then
					kbObj.Active = not kbObj.Active
				end
				if isDown then
					for _, fn in ipairs(kbObj.ClickCallbacks) do task.spawn(fn, kbObj:GetState()) end
				end
				Refs.RefreshKeybindHud()
			end

			kbBtn.MouseEnter:Connect(function() Library:PlaySfx("Hover", 1.04) end)
			kbBtn.MouseButton1Click:Connect(function()
				Library:PlaySfx("Click", 1.12, 0.5)
				kbBtn.Text = "[ PRESS KEY ]"
				State.ListeningKeybind = function(newKey)
					if newKey then
						kbObj:SetValue({ newKey.Name, kbObj.Mode })
						if opts.Callback then task.spawn(opts.Callback, newKey) end
					else
						kbBtn.Text = "[" .. kbObj.Value .. "]"
					end
				end
			end)

			if idx then Library.Options[idx] = kbObj end
			table.insert(Library.Keybinds, kbObj)
			Refs.RefreshKeybindHud()
			return kbObj
		end

		function Group:AddSlider(idxOrOpts, maybeOpts)
			local idx, opts = parseArgs(idxOrOpts, maybeOpts)
			local minV, maxV = opts.Min or 0, opts.Max or 100
			local defV = opts.Default or minV
			local rounding = opts.Rounding or 0
			local suf = opts.Suffix or ""

			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, 38)
			row.LayoutOrder = nextOrder()
			row.Parent = targetBody

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, -64, 0, 16)
			lbl.FontFace = FONT_BOLD
			lbl.TextSize = 11
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = opts.Text or idx or "Slider"
			lbl.ZIndex = 5
			lbl.Parent = row

			local valLbl = Instance.new("TextLabel")
			valLbl.BackgroundTransparency = 1
			valLbl.Position = UDim2.new(1, 0, 0, 0)
			valLbl.AnchorPoint = Vector2.new(1, 0)
			valLbl.Size = UDim2.fromOffset(62, 16)
			valLbl.FontFace = FONT_MONO
			valLbl.TextSize = 11
			valLbl.TextXAlignment = Enum.TextXAlignment.Right
			valLbl.ZIndex = 5
			valLbl.Parent = row

			local track = Instance.new("TextButton")
			track.BorderSizePixel = 0
			track.AutoButtonColor = false
			track.Text = ""
			track.Position = UDim2.fromOffset(0, 20)
			track.Size = UDim2.new(1, 0, 0, 14)
			track.ZIndex = 5
			track.Parent = row
			local trackSt = addStroke(track, 1)

			local fill = Instance.new("Frame")
			fill.BorderSizePixel = 0
			fill.BackgroundColor3 = Color3.new(1, 1, 1)
			fill.ZIndex = 6
			fill.Parent = track
			local fillGrad = addShadedGradient(fill, Color3.new(1, 1, 1), nil, Color3.new(0.7, 0.7, 0.7), 0)

			local thumb = Instance.new("Frame")
			thumb.BorderSizePixel = 0
			thumb.AnchorPoint = Vector2.new(0.5, 0.5)
			thumb.Size = UDim2.fromOffset(8, 18)
			thumb.ZIndex = 7
			thumb.Parent = track
			local thumbSt = addStroke(thumb, 1)

			local sliderObj = {
				Type = "Slider",
				Value = defV,
				Min = minV,
				Max = maxV,
				ChangedCallbacks = {},
			}

			local function formatVal(v)
				if rounding <= 0 then return tostring(math.round(v)) end
				local mult = 10 ^ rounding
				return tostring(math.round(v * mult) / mult)
			end

			function sliderObj:SetValue(v, silent)
				local mult = 10 ^ rounding
				local rounded = math.clamp(math.round(v * mult) / mult, minV, maxV)
				local changed = (rounded ~= self.Value)
				self.Value = rounded
				local ratio = (maxV > minV) and ((rounded - minV) / (maxV - minV)) or 0
				fill.Size = UDim2.fromScale(ratio, 1)
				thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
				valLbl.Text = formatVal(rounded) .. suf
				if changed and not silent then
					Library:PlaySfx("Tick", 0.85 + ratio * 0.45, 0.25)
				end
				if opts.Callback then task.spawn(opts.Callback, rounded) end
				for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, rounded) end
			end
			function sliderObj:OnChanged(fn)
				table.insert(self.ChangedCallbacks, fn)
				task.spawn(fn, self.Value)
			end

			sliderObj:SetValue(defV, true)

			local function updateInput(pos)
				local ratio = math.clamp((pos.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
				sliderObj:SetValue(minV + ratio * (maxV - minV), false)
			end

			track.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					tween(thumb, 0.08, { Size = UDim2.fromOffset(11, 22) })
					State.ActiveSliderDrag = {
						Update = updateInput,
						Release = function() tween(thumb, 0.1, { Size = UDim2.fromOffset(8, 18) }) end,
					}
					updateInput(inp.Position)
				end
			end)

			registerTheme(function(t)
				lbl.TextColor3 = t.TextPrimary
				valLbl.TextColor3 = t.TextPrimary
				track.BackgroundColor3 = t.SlotBg
				trackSt.Color = t.BorderMuted
				fillGrad.Color = ColorSequence.new(t.AccentMid, t.Accent)
				thumb.BackgroundColor3 = t.Accent
				thumbSt.Color = t.Shadow
			end)

			if idx then Library.Options[idx] = sliderObj end
			return sliderObj
		end

		function Group:AddDropdown(idxOrOpts, maybeOpts)
			local idx, opts = parseArgs(idxOrOpts, maybeOpts)
			local values = opts.Values or {}
			local isOpen = false

			local dropObj = {
				Type = "Dropdown",
				Value = opts.AllowNull and opts.Default or (opts.Default or values[1]),
				Values = values,
				ChangedCallbacks = {},
			}

			local wrap = Instance.new("Frame")
			wrap.BackgroundTransparency = 1
			wrap.Size = UDim2.new(1, 0, 0, 42)
			wrap.LayoutOrder = nextOrder()
			wrap.Parent = targetBody

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, 0, 0, 14)
			lbl.FontFace = FONT_BOLD
			lbl.TextSize = 10
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = opts.Text or idx or "Dropdown"
			lbl.ZIndex = 5
			lbl.Parent = wrap

			local selBtn = Instance.new("TextButton")
			selBtn.BorderSizePixel = 0
			selBtn.AutoButtonColor = false
			selBtn.Text = ""
			selBtn.Position = UDim2.fromOffset(0, 16)
			selBtn.Size = UDim2.new(1, 0, 0, 26)
			selBtn.ZIndex = 5
			selBtn.Parent = wrap
			local selSt = addStroke(selBtn, 1)

			local selTxt = Instance.new("TextLabel")
			selTxt.BackgroundTransparency = 1
			selTxt.Position = UDim2.fromOffset(8, 0)
			selTxt.Size = UDim2.new(1, -28, 1, 0)
			selTxt.FontFace = FONT_MONO
			selTxt.TextSize = 11
			selTxt.TextXAlignment = Enum.TextXAlignment.Left
			selTxt.TextTruncate = Enum.TextTruncate.AtEnd
			selTxt.ZIndex = 6
			selTxt.Parent = selBtn

			local arrow = Instance.new("TextLabel")
			arrow.BackgroundTransparency = 1
			arrow.Position = UDim2.new(1, -6, 0, 0)
			arrow.AnchorPoint = Vector2.new(1, 0)
			arrow.Size = UDim2.fromOffset(18, 26)
			arrow.FontFace = FONT_MONO
			arrow.TextSize = 11
			arrow.Text = "v"
			arrow.ZIndex = 6
			arrow.Parent = selBtn

			local listBox = Instance.new("Frame")
			listBox.BorderSizePixel = 0
			listBox.Position = UDim2.fromOffset(0, 44)
			listBox.Visible = false
			listBox.ZIndex = 7
			listBox.Parent = wrap
			local listSt = addStroke(listBox, 1)

			local listLayout = Instance.new("UIListLayout")
			listLayout.Padding = UDim.new(0, 2)
			listLayout.Parent = listBox

			local optBtns = {}
			local function refreshOpts()
				local t = getTheme()
				lbl.TextColor3 = t.TextSecondary
				selBtn.BackgroundColor3 = t.SlotBg
				selSt.Color = isOpen and t.Border or t.BorderMuted
				selTxt.TextColor3 = dropObj.Value and t.TextPrimary or t.TextSecondary
				selTxt.Text = dropObj.Value and tostring(dropObj.Value) or "-- SELECT --"
				arrow.TextColor3 = t.TextSecondary
				listBox.BackgroundColor3 = t.BgBot
				listSt.Color = t.BorderMuted
				for _, ob in ipairs(optBtns) do
					local act = (ob.Val == dropObj.Value)
					ob.Btn.BackgroundColor3 = act and t.Accent or t.CardBot
					ob.Btn.TextColor3 = act and t.AccentText or t.TextPrimary
					ob.Btn.Text = (act and "> " or "  ") .. tostring(ob.Val)
				end
			end

			function dropObj:SetValue(v, silent)
				self.Value = v
				refreshOpts()
				if not silent then
					if opts.Callback then task.spawn(opts.Callback, v) end
					for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, v) end
				end
			end

			function dropObj:OnChanged(fn)
				table.insert(self.ChangedCallbacks, fn)
				task.spawn(fn, self.Value)
			end

			function dropObj:SetValues(newVals)
				for _, ob in ipairs(optBtns) do
					if ob.Btn and ob.Btn.Parent then ob.Btn:Destroy() end
				end
				optBtns = {}
				self.Values = newVals or {}
				if self.Value ~= nil and not table.find(self.Values, self.Value) then
					self.Value = opts.AllowNull and nil or self.Values[1]
				elseif self.Value == nil and #self.Values > 0 and not opts.AllowNull then
					self.Value = self.Values[1]
				end
				local boxH = math.max(#self.Values, 1) * 22 + 4
				listBox.Size = UDim2.new(1, 0, 0, boxH)
				if isOpen then wrap.Size = UDim2.new(1, 0, 0, 44 + boxH) end

				for _, v in ipairs(self.Values) do
					local ob = Instance.new("TextButton")
					ob.BorderSizePixel = 0
					ob.AutoButtonColor = false
					ob.Size = UDim2.new(1, 0, 0, 20)
					ob.FontFace = FONT_MONO
					ob.TextSize = 10
					ob.TextXAlignment = Enum.TextXAlignment.Left
					ob.ZIndex = 8
					ob.Parent = listBox
					table.insert(optBtns, { Val = v, Btn = ob })

					ob.MouseEnter:Connect(function() Library:PlaySfx("Hover", 1.06) end)
					ob.MouseButton1Click:Connect(function()
						isOpen = false
						listBox.Visible = false
						arrow.Text = "v"
						wrap.Size = UDim2.new(1, 0, 0, 42)
						Library:PlaySfx("Click", 1.05, 0.5)
						dropObj:SetValue(v, false)
					end)
				end
				refreshOpts()
			end

			dropObj:SetValues(values)
			registerTheme(refreshOpts)

			selBtn.MouseEnter:Connect(function() Library:PlaySfx("Hover", 1.0) end)
			selBtn.MouseButton1Click:Connect(function()
				isOpen = not isOpen
				listBox.Visible = isOpen
				arrow.Text = isOpen and "^" or "v"
				local boxH = math.max(#dropObj.Values, 1) * 22 + 4
				wrap.Size = UDim2.new(1, 0, 0, isOpen and (44 + boxH) or 42)
				refreshOpts()
				Library:PlaySfx("Click", isOpen and 1.12 or 0.92, 0.4)
			end)

			if idx then Library.Options[idx] = dropObj end
			return dropObj
		end

		function Group:AddInput(idxOrOpts, maybeOpts)
			local idx, opts = parseArgs(idxOrOpts, maybeOpts)
			local wrap = Instance.new("Frame")
			wrap.BackgroundTransparency = 1
			wrap.Size = UDim2.new(1, 0, 0, 42)
			wrap.LayoutOrder = nextOrder()
			wrap.Parent = targetBody

			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, 0, 0, 14)
			lbl.FontFace = FONT_BOLD
			lbl.TextSize = 10
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = opts.Text or idx or "Input"
			lbl.ZIndex = 5
			lbl.Parent = wrap

			local box = Instance.new("TextBox")
			box.BorderSizePixel = 0
			box.Position = UDim2.fromOffset(0, 16)
			box.Size = UDim2.new(1, 0, 0, 26)
			box.FontFace = FONT_MONO
			box.TextSize = 11
			box.TextXAlignment = Enum.TextXAlignment.Left
			box.ClearTextOnFocus = opts.ClearOnFocus == true
			box.PlaceholderText = opts.Placeholder or "TYPE & PRESS ENTER..."
			box.Text = opts.Default or ""
			box.ZIndex = 5
			box.Parent = wrap
			local boxSt = addStroke(box, 1)

			local p = Instance.new("UIPadding")
			p.PaddingLeft = UDim.new(0, 8)
			p.PaddingRight = UDim.new(0, 8)
			p.Parent = box

			registerTheme(function(t)
				lbl.TextColor3 = t.TextSecondary
				box.BackgroundColor3 = t.SlotBg
				box.TextColor3 = t.TextPrimary
				box.PlaceholderColor3 = t.TextSecondary
				boxSt.Color = t.BorderMuted
			end)

			local inputObj = {
				Type = "Input",
				Value = box.Text,
				ChangedCallbacks = {},
				Box = box,
			}

			function inputObj:SetValue(str, silent)
				local s = tostring(str or "")
				self.Value = s
				box.Text = s
				if not silent then
					if opts.Callback then task.spawn(opts.Callback, s, false) end
					for _, fn in ipairs(self.ChangedCallbacks) do task.spawn(fn, s) end
				end
			end
			function inputObj:OnChanged(fn) table.insert(self.ChangedCallbacks, fn) end

			box.Focused:Connect(function()
				boxSt.Color = getTheme().Border
				Library:PlaySfx("Tick", 1.15)
			end)
			box.FocusLost:Connect(function(enterPressed)
				boxSt.Color = getTheme().BorderMuted
				inputObj.Value = box.Text
				if enterPressed or not opts.Finished then
					Library:PlaySfx("Click", 1.0, 0.4)
					if opts.Callback then task.spawn(opts.Callback, box.Text, enterPressed) end
					for _, fn in ipairs(inputObj.ChangedCallbacks) do task.spawn(fn, box.Text) end
				end
				if opts.ClearAfterEnter and enterPressed then
					box.Text = ""
					inputObj.Value = ""
				end
			end)

			if idx then Library.Options[idx] = inputObj end
			return inputObj
		end

		-- Obsidian Button (Supports both standalone AND chained :AddButton()!)
		function Group:AddButton(optsOrText, funcArg)
			local opts = type(optsOrText) == "table" and optsOrText or { Text = optsOrText, Func = funcArg }
			local row = Instance.new("Frame")
			row.BackgroundTransparency = 1
			row.Size = UDim2.new(1, 0, 0, opts.Height or 30)
			row.LayoutOrder = nextOrder()
			row.Parent = targetBody

			local function makeBtnInside(bOpts, size, pos)
				local armed = false
				local ctrl
				ctrl = createBlockButton({
					Parent = row, Size = size, Position = pos, ShadowOffset = 3,
					Text = bOpts.Text or "BUTTON", FontFace = FONT_MONO, TextSize = 10,
					Sfx = bOpts.Sfx or "Click", HoverHint = bOpts.Tooltip,
					OnClick = function()
						local cb = bOpts.Func or bOpts.Callback
						if bOpts.DoubleClick and not armed then
							armed = true
							ctrl.SetText("[ CONFIRM " .. (bOpts.ConfirmWord or "?") .. " ]")
							ctrl.SetSelected(true)
							Refs.SetFooterStatus("> CLICK AGAIN TO CONFIRM")
							task.delay(2.5, function()
								if armed then
									armed = false
									ctrl.SetText(bOpts.Text or "BUTTON")
									ctrl.SetSelected(false)
								end
							end)
							return
						end
						armed = false
						ctrl.SetText(bOpts.Text or "BUTTON")
						ctrl.SetSelected(false)
						if cb then cb() end
					end
				})
				return ctrl
			end

			local firstBtn = makeBtnInside(opts, UDim2.fromScale(1, 1), UDim2.fromOffset(0, 0))
			local btnApi = {
				SetText = firstBtn.SetText,
			}
			function btnApi:AddButton(subOptsOrText, subFunc)
				local subOpts = type(subOptsOrText) == "table" and subOptsOrText or { Text = subOptsOrText, Func = subFunc }
				firstBtn.Wrapper().Size = UDim2.new(0.5, -3, 1, 0)
				makeBtnInside(subOpts, UDim2.new(0.5, -3, 1, 0), UDim2.new(0.5, 3, 0, 0))
				return self
			end
			return btnApi
		end

		function Group:AddButtonPair(leftOpts, rightOpts)
			return self:AddButton(leftOpts):AddButton(rightOpts)
		end

		-- Obsidian DependencyBox (auto-hides/shows based on Toggle/Dropdown values)
		function Group:AddDependencyBox()
			local depFrame = Instance.new("Frame")
			depFrame.BackgroundTransparency = 1
			depFrame.Size = UDim2.new(1, 0, 0, 0)
			depFrame.Visible = true
			depFrame.LayoutOrder = nextOrder()
			depFrame.Parent = targetBody

			local depLayout = Instance.new("UIListLayout")
			depLayout.Padding = UDim.new(0, 7)
			depLayout.SortOrder = Enum.SortOrder.LayoutOrder
			depLayout.Parent = depFrame

			depLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				depFrame.Size = UDim2.new(1, 0, 0, depLayout.AbsoluteContentSize.Y)
			end)

			local depGroup = attachContainerMethods(depFrame, depLayout)
			function depGroup:SetupDependencies(deps)
				local function check()
					local ok = true
					for _, pair in ipairs(deps) do
						local ctrl, expected = pair[1], pair[2]
						if ctrl and ctrl.Value ~= expected then
							ok = false
							break
						end
					end
					depFrame.Visible = ok
				end
				for _, pair in ipairs(deps) do
					if pair[1] and pair[1].OnChanged then
						pair[1]:OnChanged(check)
					end
				end
				check()
			end
			return depGroup
		end

		function Group:AddTabbox(tabNames, contentHeight)
			local box = Instance.new("Frame")
			box.BackgroundTransparency = 1
			box.Size = UDim2.new(1, 0, 0, 26 + contentHeight)
			box.LayoutOrder = nextOrder()
			box.Parent = targetBody

			local tabStrip = Instance.new("Frame")
			tabStrip.BackgroundTransparency = 1
			tabStrip.Size = UDim2.new(1, 0, 0, 24)
			tabStrip.Parent = box

			local tabContent = Instance.new("Frame")
			tabContent.BorderSizePixel = 0
			tabContent.Position = UDim2.fromOffset(0, 26)
			tabContent.Size = UDim2.new(1, 0, 0, contentHeight)
			tabContent.ZIndex = 3
			tabContent.Parent = box
			local tcSt = addStroke(tabContent, 1)
			registerTheme(function(t) tabContent.BackgroundColor3 = t.SlotBg tcSt.Color = t.BorderMuted end)

			local subPages, subBtns = {}, {}
			local count = #tabNames
			local function selectSub(name)
				for _, n in ipairs(tabNames) do
					subPages[n].Visible = (n == name)
					subBtns[n].SetSelected(n == name)
				end
			end

			for i, name in ipairs(tabNames) do
				local w = 1 / count
				subBtns[name] = createBlockButton({
					Parent = tabStrip, Size = UDim2.new(w, -2, 1, 0),
					Position = UDim2.new((i - 1) * w, (i > 1) and 2 or 0, 0, 0),
					ShadowOffset = 2, Stroke = 1, Text = name, FontFace = FONT_MONO, TextSize = 10, NoRipple = true,
					OnClick = function() selectSub(name) end
				})
				local pg = Instance.new("Frame")
				pg.BackgroundTransparency = 1
				pg.Size = UDim2.fromScale(1, 1)
				pg.Visible = (i == 1)
				pg.Parent = tabContent
				subPages[name] = pg
			end
			selectSub(tabNames[1])
			return subPages
		end

		return Group
	end

	local grp = attachContainerMethods(body, bodyLayout)
	grp.Wrapper = wrapper
	grp.Face = face
	grp.Body = body
	return grp
end

--// Overlays: Toasts, Watermark, Keybind List, Custom Cursor, Modal Dialog
local function setupOverlays()
	local notifyCont = Instance.new("Frame")
	notifyCont.Name = "NotifyContainer"
	notifyCont.BackgroundTransparency = 1
	notifyCont.Size = UDim2.fromOffset(268, 420)
	notifyCont.Position = UDim2.new(1, -16, 0, 64)
	notifyCont.AnchorPoint = Vector2.new(1, 0)
	notifyCont.ZIndex = 60
	notifyCont.Parent = ScreenGui
	Refs.NotifyContainer = notifyCont

	local nList = Instance.new("UIListLayout")
	nList.Padding = UDim.new(0, 8)
	nList.SortOrder = Enum.SortOrder.LayoutOrder
	nList.VerticalAlignment = Enum.VerticalAlignment.Top
	nList.Parent = notifyCont
	Refs.NotifyList = nList

	local notifyOrder = 0
	function Library:Notify(titleOrOpts, descStr, durSec)
		if self.Unloaded then return end
		local title, desc, dur
		if type(titleOrOpts) == "table" then
			title = titleOrOpts.Title or "SYSTEM"
			desc = titleOrOpts.Description or ""
			dur = titleOrOpts.Time or 3.0
		else
			title = titleOrOpts or "SYSTEM"
			desc = descStr or ""
			dur = durSec or 3.0
		end

		notifyOrder += 1
		local card = createBlockCard({
			Parent = notifyCont, Name = "Toast", Size = UDim2.fromOffset(268, 58),
			ShadowOffset = 4, LayoutOrder = notifyOrder,
		})
		card.Wrapper.ZIndex = 60

		local accentBar = Instance.new("Frame")
		accentBar.BorderSizePixel = 0
		accentBar.Size = UDim2.new(0, 4, 1, 0)
		accentBar.ZIndex = 5
		accentBar.Parent = card.Face

		local nTitle = Instance.new("TextLabel")
		nTitle.BackgroundTransparency = 1
		nTitle.Position = UDim2.fromOffset(12, 6)
		nTitle.Size = UDim2.new(1, -20, 0, 16)
		nTitle.FontFace = FONT_BOLD
		nTitle.TextSize = 12
		nTitle.TextXAlignment = Enum.TextXAlignment.Left
		nTitle.TextTruncate = Enum.TextTruncate.AtEnd
		nTitle.Text = string.upper(title)
		nTitle.ZIndex = 5
		nTitle.Parent = card.Face

		local nDesc = Instance.new("TextLabel")
		nDesc.BackgroundTransparency = 1
		nDesc.Position = UDim2.fromOffset(12, 24)
		nDesc.Size = UDim2.new(1, -20, 0, 18)
		nDesc.FontFace = FONT_MONO
		nDesc.TextSize = 10
		nDesc.TextXAlignment = Enum.TextXAlignment.Left
		nDesc.TextTruncate = Enum.TextTruncate.AtEnd
		nDesc.Text = desc
		nDesc.ZIndex = 5
		nDesc.Parent = card.Face

		local timerBar = Instance.new("Frame")
		timerBar.BorderSizePixel = 0
		timerBar.Size = UDim2.new(1, 0, 0, 3)
		timerBar.Position = UDim2.new(0, 0, 1, -3)
		timerBar.ZIndex = 6
		timerBar.Parent = card.Face

		local t = getTheme()
		accentBar.BackgroundColor3 = t.Accent
		nTitle.TextColor3 = t.TextPrimary
		nDesc.TextColor3 = t.TextSecondary
		timerBar.BackgroundColor3 = t.Accent

		card.Face.Position = UDim2.fromOffset(40, 0)
		tween(card.Face, 0.16, { Position = UDim2.fromOffset(0, 0) })
		tween(timerBar, dur, { Size = UDim2.new(0, 0, 0, 3) }, Enum.EasingStyle.Linear).Completed:Once(function()
			tween(card.Face, 0.14, { Position = UDim2.fromOffset(290, 0) }).Completed:Once(function()
				if card.Wrapper and card.Wrapper.Parent then card.Wrapper:Destroy() end
			end)
		end)
	end

	function Library:SetNotifySide(sideStr)
		self.NotifySide = sideStr
		if sideStr == "BottomRight" or sideStr == "BOTTOM RIGHT" then
			notifyCont.AnchorPoint = Vector2.new(1, 1)
			notifyCont.Position = UDim2.new(1, -16, 1, -16)
			nList.VerticalAlignment = Enum.VerticalAlignment.Bottom
		else
			notifyCont.AnchorPoint = Vector2.new(1, 0)
			notifyCont.Position = UDim2.new(1, -16, 0, 64)
			nList.VerticalAlignment = Enum.VerticalAlignment.Top
		end
	end

	-- Watermark Badge
	local wm = createBlockCard({
		Parent = ScreenGui, Name = "Watermark", Size = UDim2.fromOffset(252, 40),
		Position = UDim2.new(1, -16, 0, 14), AnchorPoint = Vector2.new(1, 0), ShadowOffset = 4,
	})
	Refs.WatermarkWrapper = wm.Wrapper

	local wmTxt = Instance.new("TextLabel")
	wmTxt.BackgroundTransparency = 1
	wmTxt.Size = UDim2.fromScale(1, 1)
	wmTxt.FontFace = FONT_MONO
	wmTxt.TextSize = 12
	wmTxt.Text = "MONOBLOCK // LIVE"
	wmTxt.ZIndex = 5
	wmTxt.Parent = wm.Face
	Refs.WatermarkText = wmTxt
	registerTheme(function(t) wmTxt.TextColor3 = t.TextPrimary end)

	-- Keybind HUD
	local kbCard = createBlockCard({
		Parent = ScreenGui, Name = "KeybindHud", Size = UDim2.fromOffset(178, 56),
		Position = UDim2.new(0, 16, 0, 64), ShadowOffset = 4,
	})
	Refs.KeybindHudWrapper = kbCard.Wrapper

	local kbHdr = Instance.new("Frame")
	kbHdr.BorderSizePixel = 0
	kbHdr.Size = UDim2.new(1, 0, 0, 22)
	kbHdr.ZIndex = 4
	kbHdr.Parent = kbCard.Face

	local kbTit = Instance.new("TextLabel")
	kbTit.BackgroundTransparency = 1
	kbTit.Position = UDim2.fromOffset(8, 0)
	kbTit.Size = UDim2.new(1, -16, 1, 0)
	kbTit.FontFace = FONT_MONO
	kbTit.TextSize = 10
	kbTit.TextXAlignment = Enum.TextXAlignment.Left
	kbTit.Text = "// KEYBINDS"
	kbTit.ZIndex = 5
	kbTit.Parent = kbHdr

	local kbBody = Instance.new("Frame")
	kbBody.BackgroundTransparency = 1
	kbBody.Position = UDim2.fromOffset(0, 24)
	kbBody.Size = UDim2.new(1, 0, 0, 24)
	kbBody.ZIndex = 5
	kbBody.Parent = kbCard.Face
	Refs.KeybindHudBody = kbBody

	local kbList = Instance.new("UIListLayout")
	kbList.Padding = UDim.new(0, 2)
	kbList.Parent = kbBody

	Refs.RefreshKeybindHud = function()
		if not kbBody then return end
		for _, ch in ipairs(kbBody:GetChildren()) do
			if ch:IsA("TextLabel") then ch:Destroy() end
		end
		local t = getTheme()
		local count = 0

		local function addKbRow(kName, label, active)
			count += 1
			local r = Instance.new("TextLabel")
			r.BackgroundTransparency = 1
			r.Size = UDim2.new(1, -16, 0, 16)
			r.FontFace = FONT_MONO
			r.TextSize = 10
			r.TextXAlignment = Enum.TextXAlignment.Left
			r.TextTruncate = Enum.TextTruncate.AtEnd
			r.Text = string.format(" [%s] %s (%s)", kName, string.upper(label), active and "ON" or "OFF")
			r.TextColor3 = active and t.TextPrimary or t.TextSecondary
			r.ZIndex = 5
			r.Parent = kbBody
		end

		addKbRow(Library.ToggleKeybind.Name, "MENU", State.IsMenuOpen)
		for _, kb in ipairs(Library.Keybinds) do
			if not kb.NoUI then
				addKbRow(kb.Value, kb.Text, kb:GetState())
			end
		end
		local totalH = 32 + count * 18
		kbCard.Wrapper.Size = UDim2.fromOffset(178, totalH)
	end

	registerTheme(function(t)
		kbHdr.BackgroundColor3 = t.SlotBg
		kbTit.TextColor3 = t.TextSecondary
		Refs.RefreshKeybindHud()
	end)

	-- Custom Crosshair Cursor
	local cursor = Instance.new("Frame")
	cursor.BackgroundTransparency = 1
	cursor.AnchorPoint = Vector2.new(0.5, 0.5)
	cursor.Size = UDim2.fromOffset(18, 18)
	cursor.Visible = false
	cursor.ZIndex = 100
	cursor.Parent = ScreenGui
	Refs.CustomCursor = cursor

	local ch = Instance.new("Frame")
	ch.BorderSizePixel = 0
	ch.Size = UDim2.fromOffset(16, 2)
	ch.Position = UDim2.fromOffset(1, 8)
	ch.ZIndex = 101
	ch.Parent = cursor
	addStroke(ch, 1, Color3.new(0, 0, 0))

	local cv = Instance.new("Frame")
	cv.BorderSizePixel = 0
	cv.Size = UDim2.fromOffset(2, 16)
	cv.Position = UDim2.fromOffset(8, 1)
	cv.ZIndex = 101
	cv.Parent = cursor
	addStroke(cv, 1, Color3.new(0, 0, 0))

	local cDot = Instance.new("Frame")
	cDot.BorderSizePixel = 0
	cDot.Size = UDim2.fromOffset(4, 4)
	cDot.Position = UDim2.fromOffset(7, 7)
	cDot.ZIndex = 102
	cDot.Parent = cursor

	registerTheme(function(t)
		ch.BackgroundColor3 = t.Accent
		cv.BackgroundColor3 = t.Accent
		cDot.BackgroundColor3 = t.Accent
	end)

	function Library:ShowConfirm(titleStr, bodyStr, confirmLabel, onConfirm)
		local modalBg = Instance.new("TextButton")
		modalBg.BorderSizePixel = 0
		modalBg.AutoButtonColor = false
		modalBg.Text = ""
		modalBg.BackgroundColor3 = Color3.new(0, 0, 0)
		modalBg.BackgroundTransparency = 0.45
		modalBg.Size = UDim2.fromScale(1, 1)
		modalBg.ZIndex = 80
		modalBg.Parent = Refs.MainWindow

		local modalCard = createBlockCard({
			Parent = modalBg, Name = "ConfirmModal", Size = UDim2.fromOffset(360, 164),
			Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), ShadowOffset = 6,
		})
		modalCard.Wrapper.ZIndex = 82

		local t = getTheme()
		local mHdr = Instance.new("Frame")
		mHdr.BorderSizePixel = 0
		mHdr.BackgroundColor3 = t.HeaderTop
		mHdr.Size = UDim2.new(1, 0, 0, 30)
		mHdr.ZIndex = 83
		mHdr.Parent = modalCard.Face

		local mTitle = Instance.new("TextLabel")
		mTitle.BackgroundTransparency = 1
		mTitle.Position = UDim2.fromOffset(10, 0)
		mTitle.Size = UDim2.new(1, -20, 1, 0)
		mTitle.FontFace = FONT_TITLE
		mTitle.TextSize = 13
		mTitle.TextXAlignment = Enum.TextXAlignment.Left
		mTitle.TextColor3 = t.HeaderText
		mTitle.Text = string.upper(titleStr)
		mTitle.ZIndex = 84
		mTitle.Parent = mHdr

		local mBody = Instance.new("TextLabel")
		mBody.BackgroundTransparency = 1
		mBody.Position = UDim2.fromOffset(14, 42)
		mBody.Size = UDim2.new(1, -28, 0, 58)
		mBody.FontFace = FONT_MONO
		mBody.TextSize = 11
		mBody.TextWrapped = true
		mBody.TextXAlignment = Enum.TextXAlignment.Left
		mBody.TextYAlignment = Enum.TextYAlignment.Top
		mBody.TextColor3 = t.TextPrimary
		mBody.Text = bodyStr
		mBody.ZIndex = 84
		mBody.Parent = modalCard.Face

		local function closeModal() if modalBg and modalBg.Parent then modalBg:Destroy() end end
		createBlockButton({
			Parent = modalCard.Face, Size = UDim2.new(0.5, -18, 0, 34),
			Position = UDim2.new(0, 12, 1, -12), AnchorPoint = Vector2.new(0, 1),
			ShadowOffset = 3, Primary = true, Text = confirmLabel or "CONFIRM",
			FontFace = FONT_MONO, TextSize = 11, Sfx = "Back",
			OnClick = function() closeModal() if onConfirm then onConfirm() end end
		})
		createBlockButton({
			Parent = modalCard.Face, Size = UDim2.new(0.5, -18, 0, 34),
			Position = UDim2.new(1, -12, 1, -12), AnchorPoint = Vector2.new(1, 1),
			ShadowOffset = 3, Text = "CANCEL", FontFace = FONT_MONO, TextSize = 11,
			Sfx = "Click", OnClick = closeModal,
		})
	end
end

--// Public Library Control Methods
function Library:SetTheme(themeName, noWipe)
	if not self.Themes[themeName] then return end
	State.ThemeName = themeName
	if noWipe or not Refs.MainWindow then
		applyThemeToAll()
		return
	end
	local wipe = Instance.new("Frame")
	wipe.BorderSizePixel = 0
	wipe.BackgroundColor3 = getTheme().Accent
	wipe.Size = UDim2.fromScale(0, 1)
	wipe.ZIndex = 46
	wipe.Parent = Refs.MainWindow
	tween(wipe, 0.11, { Size = UDim2.fromScale(1, 1) }).Completed:Once(function()
		applyThemeToAll()
		tween(wipe, 0.16, { Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0, 1) }).Completed:Once(function()
			wipe:Destroy()
		end)
	end)
end

function Library:SetDPIScale(pct)
	self.DPIScale = math.clamp(pct / 100, 0.5, 1.5)
	Refs.UpdateWindowScale()
end

function Library:SetScanlines(enabled)
	if Refs.ScanlineOverlay then Refs.ScanlineOverlay.Visible = enabled end
end

function Library:SetWatermark(text)
	State.CustomWatermark = text
	if Refs.WatermarkText and text then Refs.WatermarkText.Text = text end
end

function Library:SetWatermarkVisibility(visible)
	if Refs.WatermarkWrapper then Refs.WatermarkWrapper.Visible = visible end
end

function Library:SetKeybindVisibility(visible)
	if Refs.KeybindHudWrapper then Refs.KeybindHudWrapper.Visible = visible end
end

function Library:SetCustomCursor(enabled)
	self.ShowCustomCursor = enabled
	if Refs.CustomCursor then Refs.CustomCursor.Visible = enabled end
	UserInputService.MouseIconEnabled = not enabled
end

function Library:SetToggleKey(keyCode)
	self.ToggleKeybind = keyCode
	if Refs.HudToggle then Refs.HudToggle.SetText("  MENU // [ " .. keyCode.Name .. " ]") end
	if Refs.FooterHint then Refs.FooterHint.Text = "[" .. keyCode.Name .. "] TOGGLE" end
	Refs.RefreshKeybindHud()
end

function Library:SetWindowTitle(text)
	if Refs.TitleLabel then Refs.TitleLabel.Text = string.upper(text) end
end

function Library:Toggle(force)
	if self.Unloaded or not Refs.MainWrapper then return end
	State.IsMenuOpen = (force ~= nil) and force or (not State.IsMenuOpen)
	Refs.RefreshKeybindHud()

	local targetScale = State.BaseViewportScale * self.DPIScale
	if State.IsMenuOpen then
		Refs.MainWrapper.Visible = true
		Refs.WindowScale.Scale = targetScale * 0.86
		tween(Refs.WindowScale, 0.16, { Scale = targetScale }, Enum.EasingStyle.Back)
		for _, r in ipairs(Refs.Reticles) do
			r.Holder.Position = UDim2.new(r.Info.sx, r.Info.ox * 2, r.Info.sy, r.Info.oy * 2)
			tween(r.Holder, 0.2, { Position = UDim2.new(r.Info.sx, r.Info.ox, r.Info.sy, r.Info.oy) })
		end
		Refs.SetFooterStatus("> SYSTEM RESUMED")
	else
		tween(Refs.WindowScale, 0.11, { Scale = targetScale * 0.86 }).Completed:Once(function()
			if not State.IsMenuOpen and not self.Unloaded then Refs.MainWrapper.Visible = false end
		end)
	end
end

function Library:Unload()
	if self.Unloaded then return end
	self:PlaySfx("Back", 0.85)
	self.Unloaded = true
	for _, conn in ipairs(self.Signals) do pcall(function() conn:Disconnect() end) end
	self.Signals = {}
	for _, cb in ipairs(State.OnUnloadCallbacks) do pcall(cb) end
	UserInputService.MouseIconEnabled = true
	if Refs.WindowScale then
		tween(Refs.WindowScale, 0.14, { Scale = 0.01 }).Completed:Once(function()
			if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
		end)
	elseif ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

--// Main Window Factory
function Library:CreateWindow(opts)
	opts = opts or {}
	local winTitle = opts.Title or "MONOBLOCK // OS"
	local winFooter = opts.Footer or "REV 4.0 // MODULAR"
	local winSerial = opts.Serial or "0x4A0F"
	if opts.ToggleKeybind then self.ToggleKeybind = opts.ToggleKeybind end
	if opts.NotifySide then self:SetNotifySide(opts.NotifySide) end
	if opts.ShowCustomCursor ~= nil then self:SetCustomCursor(opts.ShowCustomCursor) end

	setupOverlays()

	-- Top-Left HUD Toggle
	local hudToggle = createBlockButton({
		Parent = ScreenGui, Name = "HudToggle", Size = UDim2.fromOffset(164, 40),
		Position = UDim2.fromOffset(16, 14), ShadowOffset = 4,
		Text = "  MENU // [ " .. self.ToggleKeybind.Name .. " ]", FontFace = FONT_MONO, TextSize = 13,
		Align = Enum.TextXAlignment.Left, Sfx = "Toggle",
		OnClick = function() self:Toggle() end
	})
	Refs.HudToggle = hudToggle

	local dot = Instance.new("Frame")
	dot.BorderSizePixel = 0
	dot.Size = UDim2.fromOffset(8, 8)
	dot.Position = UDim2.new(0, 11, 0.5, -4)
	dot.ZIndex = 6
	dot.Parent = hudToggle.Button()
	Refs.HudPulseDot = dot
	registerTheme(function(t) dot.BackgroundColor3 = t.Accent end)

	-- Main Wrapper & Scale
	local MainWrapper = Instance.new("Frame")
	MainWrapper.Name = "MainWrapper"
	MainWrapper.BackgroundTransparency = 1
	MainWrapper.AnchorPoint = Vector2.new(0.5, 0.5)
	MainWrapper.Position = UDim2.fromScale(0.5, 0.5)
	MainWrapper.Size = opts.Size or UDim2.fromOffset(780, 500)
	MainWrapper.Visible = (opts.AutoShow ~= false)
	State.IsMenuOpen = MainWrapper.Visible
	MainWrapper.Parent = ScreenGui
	Refs.MainWrapper = MainWrapper

	local WindowScale = Instance.new("UIScale")
	WindowScale.Parent = MainWrapper
	Refs.WindowScale = WindowScale

	Refs.UpdateWindowScale = function()
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		State.BaseViewportScale = math.clamp(math.min((vp.X - 40) / 780, (vp.Y - 60) / 500), 0.50, 1.05)
		if MainWrapper.Visible and not self.Unloaded then
			WindowScale.Scale = State.BaseViewportScale * self.DPIScale
		end
	end
	Refs.UpdateWindowScale()
	self:GiveSignal(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(Refs.UpdateWindowScale))
	if Workspace.CurrentCamera then
		self:GiveSignal(Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(Refs.UpdateWindowScale))
	end

	-- Corner Reticles
	for _, info in ipairs({
		{ ax = 0, ay = 0, sx = 0, sy = 0, ox = -7, oy = -7, hDir = 1, vDir = 1 },
		{ ax = 1, ay = 0, sx = 1, sy = 0, ox = 7,  oy = -7, hDir = -1, vDir = 1 },
		{ ax = 0, ay = 1, sx = 0, sy = 1, ox = -7, oy = 7,  hDir = 1, vDir = -1 },
		{ ax = 1, ay = 1, sx = 1, sy = 1, ox = 7,  oy = 7,  hDir = -1, vDir = -1 },
	}) do
		local holder = Instance.new("Frame")
		holder.BackgroundTransparency = 1
		holder.Size = UDim2.fromOffset(16, 16)
		holder.AnchorPoint = Vector2.new(info.ax, info.ay)
		holder.Position = UDim2.new(info.sx, info.ox, info.sy, info.oy)
		holder.ZIndex = 1
		holder.Parent = MainWrapper

		local hb = Instance.new("Frame")
		hb.BorderSizePixel = 0
		hb.Size = UDim2.fromOffset(16, 2)
		hb.Position = UDim2.fromOffset(0, info.vDir == 1 and 0 or 14)
		hb.Parent = holder

		local vb = Instance.new("Frame")
		vb.BorderSizePixel = 0
		vb.Size = UDim2.fromOffset(2, 16)
		vb.Position = UDim2.fromOffset(info.hDir == 1 and 0 or 14, 0)
		vb.Parent = holder
		table.insert(Refs.Reticles, { Holder = holder, Info = info, H = hb, V = vb })
	end
	registerTheme(function(t)
		for _, r in ipairs(Refs.Reticles) do r.H.BackgroundColor3 = t.BorderMuted r.V.BackgroundColor3 = t.BorderMuted end
	end)

	local shadow = Instance.new("Frame")
	shadow.BorderSizePixel = 0
	shadow.Size = UDim2.fromScale(1, 1)
	shadow.Position = UDim2.fromOffset(10, 10)
	shadow.ZIndex = 1
	shadow.Parent = MainWrapper
	local sSt = addStroke(shadow, 2)

	local MainWin = Instance.new("Frame")
	MainWin.BorderSizePixel = 0
	MainWin.BackgroundColor3 = Color3.new(1, 1, 1)
	MainWin.Size = UDim2.fromScale(1, 1)
	MainWin.ClipsDescendants = true
	MainWin.ZIndex = 2
	MainWin.Parent = MainWrapper
	Refs.MainWindow = MainWin

	local mSt = addStroke(MainWin, 3)
	local mGrad = addShadedGradient(MainWin, Color3.new(1, 1, 1), Color3.new(0.5, 0.5, 0.5), Color3.new(0.1, 0.1, 0.1), 135)
	addBevelShading(MainWin, 2)

	registerTheme(function(t)
		shadow.BackgroundColor3 = t.Shadow
		sSt.Color = t.BorderMuted
		mSt.Color = t.Border
		mGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, t.BgTop),
			ColorSequenceKeypoint.new(0.45, t.BgMid),
			ColorSequenceKeypoint.new(1, t.BgBot),
		})
	end)

	-- Scanlines
	local Scan = Instance.new("Frame")
	Scan.BackgroundTransparency = 1
	Scan.Size = UDim2.fromScale(1, 1)
	Scan.Visible = (opts.Scanlines ~= false)
	Scan.ZIndex = 50
	Scan.Parent = MainWin
	Refs.ScanlineOverlay = Scan

	local scanBars = {}
	for y = 0, 500, 4 do
		local b = Instance.new("Frame")
		b.BorderSizePixel = 0
		b.Size = UDim2.new(1, 0, 0, 1)
		b.Position = UDim2.fromOffset(0, y)
		b.ZIndex = 50
		b.Parent = Scan
		table.insert(scanBars, b)
	end
	registerTheme(function(t)
		for _, b in ipairs(scanBars) do
			b.BackgroundColor3 = t.ScanlineColor
			b.BackgroundTransparency = t.ScanlineTrans
		end
	end)

	-- TitleBar
	local TitleBar = Instance.new("Frame")
	TitleBar.BorderSizePixel = 0
	TitleBar.BackgroundColor3 = Color3.new(1, 1, 1)
	TitleBar.Size = UDim2.new(1, 0, 0, 48)
	TitleBar.ZIndex = 5
	TitleBar.Parent = MainWin
	Refs.TitleBar = TitleBar

	local tGrad = addShadedGradient(TitleBar, Color3.new(1, 1, 1), nil, Color3.new(0.8, 0.8, 0.8), 90)
	local tDiv = Instance.new("Frame")
	tDiv.BorderSizePixel = 0
	tDiv.Size = UDim2.new(1, 0, 0, 3)
	tDiv.Position = UDim2.new(0, 0, 1, -3)
	tDiv.ZIndex = 6
	tDiv.Parent = TitleBar

	for r = 1, 3 do
		for c = 1, 3 do
			local cell = Instance.new("Frame")
			cell.BorderSizePixel = 0
			cell.Size = UDim2.fromOffset(6, 6)
			cell.Position = UDim2.fromOffset(14 + (c - 1) * 8, 12 + (r - 1) * 8)
			cell.ZIndex = 6
			cell.Parent = TitleBar
			table.insert(Refs.TitleMatrixCells, cell)
		end
	end

	local tLbl = Instance.new("TextLabel")
	tLbl.BackgroundTransparency = 1
	tLbl.Position = UDim2.fromOffset(48, 0)
	tLbl.Size = UDim2.new(0, 220, 1, -3)
	tLbl.FontFace = FONT_TITLE
	tLbl.TextSize = 18
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Text = string.upper(winTitle)
	tLbl.ZIndex = 6
	tLbl.Parent = TitleBar
	Refs.TitleLabel = tLbl

	local vLbl = Instance.new("TextLabel")
	vLbl.BackgroundTransparency = 1
	vLbl.Position = UDim2.fromOffset(238, 0)
	vLbl.Size = UDim2.new(0, 180, 1, -3)
	vLbl.FontFace = FONT_MONO
	vLbl.TextSize = 11
	vLbl.TextXAlignment = Enum.TextXAlignment.Left
	vLbl.Text = "[ " .. string.upper(winFooter) .. " ]"
	vLbl.ZIndex = 6
	vLbl.Parent = TitleBar
	Refs.SubtitleLabel = vLbl

	local bBars, bx = {}, 515
	for i, w in ipairs({ 2, 1, 3, 1, 1, 2, 4, 1, 2, 1, 3, 2, 1, 2 }) do
		local bar = Instance.new("Frame")
		bar.BorderSizePixel = 0
		bar.Size = UDim2.fromOffset(w, 20)
		bar.Position = UDim2.fromOffset(bx, 13)
		bar.ZIndex = 6
		bar.Parent = TitleBar
		table.insert(bBars, bar)
		bx += w + ((i % 2 == 0) and 3 or 2)
	end

	local sLbl = Instance.new("TextLabel")
	sLbl.BackgroundTransparency = 1
	sLbl.Position = UDim2.fromOffset(588, 0)
	sLbl.Size = UDim2.new(0, 68, 1, -3)
	sLbl.FontFace = FONT_MONO
	sLbl.TextSize = 11
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.Text = winSerial
	sLbl.ZIndex = 6
	sLbl.Parent = TitleBar

	registerTheme(function(t)
		tGrad.Color = ColorSequence.new(t.HeaderTop, t.HeaderBot)
		tDiv.BackgroundColor3 = t.Border
		tLbl.TextColor3 = t.HeaderText
		vLbl.TextColor3 = t.HeaderText
		sLbl.TextColor3 = t.HeaderText
		for i, bar in ipairs(bBars) do
			local sh = t.IsLight and (250 - (i % 3) * 35) or (12 + (i % 3) * 35)
			bar.BackgroundColor3 = Color3.fromRGB(sh, sh, sh)
		end
	end)

	local pingBtn = createBlockButton({
		Parent = TitleBar, Size = UDim2.fromOffset(56, 30), Position = UDim2.new(1, -54, 0.5, -1),
		AnchorPoint = Vector2.new(1, 0.5), ShadowOffset = 3, Text = "PING", FontFace = FONT_MONO,
		TextSize = 11, Sfx = "Ping", HoverHint = "> DIAGNOSTIC AUDIO PING",
		OnClick = function() Library:Notify("SYSTEM PING", "Audio & UI bus operational.", 2.0) end
	})
	pingBtn.Wrapper().ZIndex = 8
	pingBtn.Button().MouseEnter:Connect(function() State.IsHoveringTitleBtns = true end)
	pingBtn.Button().MouseLeave:Connect(function() State.IsHoveringTitleBtns = false end)

	local closeBtn = createBlockButton({
		Parent = TitleBar, Size = UDim2.fromOffset(36, 30), Position = UDim2.new(1, -10, 0.5, -1),
		AnchorPoint = Vector2.new(1, 0.5), ShadowOffset = 3, Text = "X", FontFace = FONT_TITLE,
		TextSize = 14, Sfx = "Back", HoverHint = "> MINIMIZE WINDOW",
		OnClick = function() Library:Toggle(false) end
	})
	closeBtn.Wrapper().ZIndex = 8
	closeBtn.Button().MouseEnter:Connect(function() State.IsHoveringTitleBtns = true end)
	closeBtn.Button().MouseLeave:Connect(function() State.IsHoveringTitleBtns = false end)

	-- Footer
	local Footer = Instance.new("Frame")
	Footer.BackgroundTransparency = 1
	Footer.Size = UDim2.new(1, 0, 0, 32)
	Footer.Position = UDim2.new(0, 0, 1, -32)
	Footer.ZIndex = 5
	Footer.Parent = MainWin

	local fDiv = Instance.new("Frame")
	fDiv.BorderSizePixel = 0
	fDiv.Size = UDim2.new(1, 0, 0, 2)
	fDiv.ZIndex = 6
	fDiv.Parent = Footer

	local fStat = Instance.new("TextLabel")
	fStat.BackgroundTransparency = 1
	fStat.Size = UDim2.new(1, -330, 1, -2)
	fStat.Position = UDim2.fromOffset(14, 2)
	fStat.FontFace = FONT_MONO
	fStat.TextSize = 12
	fStat.TextXAlignment = Enum.TextXAlignment.Left
	fStat.TextTruncate = Enum.TextTruncate.AtEnd
	fStat.Text = "> KERNEL ONLINE_"
	fStat.ZIndex = 6
	fStat.Parent = Footer
	Refs.FooterStatus = fStat

	local fUp = Instance.new("TextLabel")
	fUp.BackgroundTransparency = 1
	fUp.Size = UDim2.new(0, 100, 1, -2)
	fUp.Position = UDim2.new(1, -212, 0, 2)
	fUp.AnchorPoint = Vector2.new(1, 0)
	fUp.FontFace = FONT_MONO
	fUp.TextSize = 11
	fUp.TextXAlignment = Enum.TextXAlignment.Right
	fUp.Text = "UP 00:00"
	fUp.ZIndex = 6
	fUp.Parent = Footer
	Refs.FooterUptime = fUp

	local fSfx = Instance.new("TextButton")
	fSfx.BorderSizePixel = 0
	fSfx.AutoButtonColor = false
	fSfx.Size = UDim2.fromOffset(72, 20)
	fSfx.Position = UDim2.new(1, -130, 0.5, 1)
	fSfx.AnchorPoint = Vector2.new(1, 0.5)
	fSfx.FontFace = FONT_MONO
	fSfx.TextSize = 11
	fSfx.ZIndex = 6
	fSfx.Parent = Footer
	local fSfxSt = addStroke(fSfx, 1)
	Refs.FooterSfxBtn = fSfx

	local fHint = Instance.new("TextLabel")
	fHint.BackgroundTransparency = 1
	fHint.Size = UDim2.new(0, 114, 1, -2)
	fHint.Position = UDim2.new(1, -12, 0, 2)
	fHint.AnchorPoint = Vector2.new(1, 0)
	fHint.FontFace = FONT_MONO
	fHint.TextSize = 11
	fHint.TextXAlignment = Enum.TextXAlignment.Right
	fHint.Text = "[" .. self.ToggleKeybind.Name .. "] TOGGLE"
	fHint.ZIndex = 6
	fHint.Parent = Footer
	Refs.FooterHint = fHint

	Refs.RefreshFooterSfx = function()
		local t = getTheme()
		fSfx.Text = Library.SfxEnabled and "SFX: ON" or "SFX: OFF"
		fSfx.BackgroundColor3 = Library.SfxEnabled and t.SlotBg or t.CardBot
		fSfx.TextColor3 = Library.SfxEnabled and t.TextPrimary or t.TextSecondary
		fSfxSt.Color = t.BorderMuted
	end
	registerTheme(function(t)
		fDiv.BackgroundColor3 = t.BorderMuted
		fStat.TextColor3 = t.TextPrimary
		fUp.TextColor3 = t.TextSecondary
		fHint.TextColor3 = t.TextSecondary
		Refs.RefreshFooterSfx()
	end)

	fSfx.MouseButton1Click:Connect(function()
		Library.SfxEnabled = not Library.SfxEnabled
		Refs.RefreshFooterSfx()
		if Library.Toggles["__MB_SFX"] then Library.Toggles["__MB_SFX"]:SetValue(Library.SfxEnabled, true) end
		if Library.SfxEnabled then Library:PlaySfx("Toggle", 1.1, 0.5) end
		Refs.SetFooterStatus(Library.SfxEnabled and "> AUDIO ENGINE ENABLED" or "> AUDIO ENGINE MUTED")
	end)

	Refs.SetFooterStatus = function(msg)
		State.FooterWriteToken += 1
		local tk = State.FooterWriteToken
		task.spawn(function()
			local len = #msg
			local step = len > 32 and 2 or 1
			for i = 1, len, step do
				if State.FooterWriteToken ~= tk or Library.Unloaded then return end
				fStat.Text = string.sub(msg, 1, i) .. "_"
				task.wait(0.012)
			end
			if State.FooterWriteToken == tk and not Library.Unloaded then fStat.Text = msg end
		end)
	end

	-- Body + Sidebar + Content
	local Body = Instance.new("Frame")
	Body.BackgroundTransparency = 1
	Body.Position = UDim2.fromOffset(0, 48)
	Body.Size = UDim2.new(1, 0, 1, -80)
	Body.ZIndex = 3
	Body.Parent = MainWin

	local Sidebar = Instance.new("Frame")
	Sidebar.BackgroundTransparency = 1
	Sidebar.Size = UDim2.new(0, 196, 1, 0)
	Sidebar.ZIndex = 3
	Sidebar.Parent = Body

	local sDiv = Instance.new("Frame")
	sDiv.BorderSizePixel = 0
	sDiv.Position = UDim2.fromOffset(196, 0)
	sDiv.Size = UDim2.new(0, 3, 1, 0)
	sDiv.ZIndex = 5
	sDiv.Parent = Body
	registerTheme(function(t) sDiv.BackgroundColor3 = t.BorderMuted end)

	-- Sidebar Profile Card
	local prof = createBlockCard({
		Parent = Sidebar, Name = "ProfileCard", Size = UDim2.fromOffset(174, 134),
		Position = UDim2.fromOffset(12, 12), ShadowOffset = 4, Crosshairs = true,
	})

	local slot = Instance.new("Frame")
	slot.BorderSizePixel = 0
	slot.Size = UDim2.fromOffset(56, 58)
	slot.Position = UDim2.fromOffset(10, 12)
	slot.ZIndex = 3
	slot.ClipsDescendants = true
	slot.Parent = prof.Face
	local slotSt = addStroke(slot, 2)

	local cSpr, cPix = drawPixelSprite(slot, 4, {
		"....111....", "..1155511..", ".155554441.", "14155444131",
		"14311411221", "14333122221", "13333122221", "13332122221",
		".132212221.", "..1121211..", "....111....",
	})
	cSpr.Position = UDim2.fromOffset(6, 7)
	Refs.CubeSprite = cSpr
	Refs.CubePixels = cPix

	local uDisp = Instance.new("TextLabel")
	uDisp.BackgroundTransparency = 1
	uDisp.Position = UDim2.fromOffset(74, 13)
	uDisp.Size = UDim2.fromOffset(88, 18)
	uDisp.FontFace = FONT_BOLD
	uDisp.TextSize = 13
	uDisp.TextXAlignment = Enum.TextXAlignment.Left
	uDisp.TextTruncate = Enum.TextTruncate.AtEnd
	uDisp.Text = string.upper(LocalPlayer.DisplayName)
	uDisp.ZIndex = 5
	uDisp.Parent = prof.Face

	local uHand = Instance.new("TextLabel")
	uHand.BackgroundTransparency = 1
	uHand.Position = UDim2.fromOffset(74, 31)
	uHand.Size = UDim2.fromOffset(88, 15)
	uHand.FontFace = FONT_MONO
	uHand.TextSize = 11
	uHand.TextXAlignment = Enum.TextXAlignment.Left
	uHand.TextTruncate = Enum.TextTruncate.AtEnd
	uHand.Text = "@" .. LocalPlayer.Name
	uHand.ZIndex = 5
	uHand.Parent = prof.Face

	local uid = Instance.new("TextLabel")
	uid.BackgroundTransparency = 1
	uid.Position = UDim2.fromOffset(74, 48)
	uid.Size = UDim2.fromOffset(88, 14)
	uid.FontFace = FONT_MONO
	uid.TextSize = 10
	uid.TextXAlignment = Enum.TextXAlignment.Left
	uid.Text = "ID:" .. string.sub(tostring(LocalPlayer.UserId), -4)
	uid.ZIndex = 5
	uid.Parent = prof.Face

	local sBlocks = {}
	for i = 1, 9 do
		local seg = Instance.new("Frame")
		seg.BorderSizePixel = 0
		seg.Size = UDim2.fromOffset(14, 11)
		seg.Position = UDim2.fromOffset(10 + (i - 1) * 17, 102)
		seg.ZIndex = 4
		seg.Parent = prof.Face
		table.insert(sBlocks, seg)
	end

	local syncLbl = Instance.new("TextLabel")
	syncLbl.BackgroundTransparency = 1
	syncLbl.Position = UDim2.fromOffset(10, 82)
	syncLbl.Size = UDim2.fromOffset(150, 14)
	syncLbl.FontFace = FONT_MONO
	syncLbl.TextSize = 10
	syncLbl.TextXAlignment = Enum.TextXAlignment.Left
	syncLbl.Text = "SHADER SYNC // 100%"
	syncLbl.ZIndex = 5
	syncLbl.Parent = prof.Face

	registerTheme(function(t)
		slot.BackgroundColor3 = t.SlotBg
		slotSt.Color = t.BorderMuted
		uDisp.TextColor3 = t.TextPrimary
		uHand.TextColor3 = t.TextSecondary
		uid.TextColor3 = t.TextSecondary
		syncLbl.TextColor3 = t.TextSecondary
		for i, seg in ipairs(sBlocks) do
			local r = i / 9
			local v = t.IsLight and math.floor(170 - r * 155) or math.floor(80 + r * 175)
			seg.BackgroundColor3 = Color3.fromRGB(v, v, v)
		end
	end)

	-- Scrollable Sidebar Tabs
	local NavCont = Instance.new("ScrollingFrame")
	NavCont.BackgroundTransparency = 1
	NavCont.BorderSizePixel = 0
	NavCont.Position = UDim2.fromOffset(12, 154)
	NavCont.Size = UDim2.fromOffset(174, 198)
	NavCont.CanvasSize = UDim2.new(0, 0, 0, 0)
	NavCont.AutomaticCanvasSize = Enum.AutomaticSize.Y
	NavCont.ScrollBarThickness = 3
	NavCont.Parent = Sidebar
	Refs.NavContainer = NavCont
	registerTheme(function(t) NavCont.ScrollBarImageColor3 = t.Accent end)

	local nList = Instance.new("UIListLayout")
	nList.Padding = UDim.new(0, 6)
	nList.SortOrder = Enum.SortOrder.LayoutOrder
	nList.Parent = NavCont

	-- Audio Equalizer Card
	local eqCard = createBlockCard({
		Parent = Sidebar, Name = "EqCard", Size = UDim2.fromOffset(174, 48),
		Position = UDim2.new(0, 12, 1, -12), AnchorPoint = Vector2.new(0, 1),
		ShadowOffset = 4, MutedBorder = true,
	})
	local eqTxt = Instance.new("TextLabel")
	eqTxt.BackgroundTransparency = 1
	eqTxt.Position = UDim2.fromOffset(10, 0)
	eqTxt.Size = UDim2.new(0, 74, 1, 0)
	eqTxt.FontFace = FONT_MONO
	eqTxt.TextSize = 11
	eqTxt.TextXAlignment = Enum.TextXAlignment.Left
	eqTxt.Text = "BUS: LIVE"
	eqTxt.ZIndex = 5
	eqTxt.Parent = eqCard.Face

	for i = 1, 6 do
		local b = Instance.new("Frame")
		b.BorderSizePixel = 0
		b.AnchorPoint = Vector2.new(0, 1)
		b.Size = UDim2.fromOffset(8, 16)
		b.Position = UDim2.new(0, 92 + (i - 1) * 12, 1, -10)
		b.ZIndex = 5
		b.Parent = eqCard.Face
		table.insert(Refs.EqBars, b)
	end
	registerTheme(function(t)
		eqTxt.TextColor3 = t.TextPrimary
		for _, b in ipairs(Refs.EqBars) do b.BackgroundColor3 = t.Accent end
	end)

	local ContentArea = Instance.new("Frame")
	ContentArea.BackgroundTransparency = 1
	ContentArea.Position = UDim2.fromOffset(199, 0)
	ContentArea.Size = UDim2.new(1, -199, 1, 0)
	ContentArea.ClipsDescendants = true
	ContentArea.ZIndex = 3
	ContentArea.Parent = Body
	Refs.ContentArea = ContentArea

	-- Runtime Connections
	local dragWin, dragMouse, dragPos = false, nil, nil
	self:GiveSignal(TitleBar.InputBegan:Connect(function(inp)
		if State.IsHoveringTitleBtns then return end
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragWin = true
			dragMouse = inp.Position
			dragPos = MainWrapper.Position
			Library:PlaySfx("Tick", 1.1)
		end
	end))

	self:GiveSignal(UserInputService.InputChanged:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
			if dragWin and dragMouse then
				local d = inp.Position - dragMouse
				MainWrapper.Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset + d.X, dragPos.Y.Scale, dragPos.Y.Offset + d.Y)
			elseif State.ActiveSliderDrag then
				State.ActiveSliderDrag.Update(inp.Position)
			end
		end
	end))

	self:GiveSignal(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragWin = false
			if State.ActiveSliderDrag then
				State.ActiveSliderDrag.Release()
				State.ActiveSliderDrag = nil
			end
		end
		if inp.UserInputType == Enum.UserInputType.Keyboard then
			for _, kb in ipairs(Library.Keybinds) do
				if kb.KeyCode == inp.KeyCode and kb.Mode == "Hold" then
					kb._Trigger(false)
				end
			end
		end
	end))

	self:GiveSignal(UserInputService.InputBegan:Connect(function(inp, gp)
		if Library.Unloaded then return end
		if State.ListeningKeybind then
			if inp.UserInputType == Enum.UserInputType.Keyboard then
				local cb = State.ListeningKeybind
				State.ListeningKeybind = nil
				if inp.KeyCode == Enum.KeyCode.Escape then
					Library:PlaySfx("Back", 1.0)
					cb(nil)
				elseif inp.KeyCode ~= Enum.KeyCode.Unknown then
					Library:PlaySfx("Ping", 1.1, 0.5)
					cb(inp.KeyCode)
				end
			end
			return
		end
		if gp then return end
		if inp.KeyCode == Library.ToggleKeybind then
			Library:PlaySfx("Toggle", State.IsMenuOpen and 0.9 or 1.1)
			Library:Toggle()
		end
		for _, kb in ipairs(Library.Keybinds) do
			if kb.KeyCode == inp.KeyCode then
				kb._Trigger(true)
			end
		end
	end))

	-- Live Telemetry & Animations Loop
	local fpsSmooth, uiTick, animTimer, startClock = 60, 0, 0, os.clock()
	self:GiveSignal(RunService.RenderStepped:Connect(function(dt)
		if Library.Unloaded then return end
		if Library.ShowCustomCursor and Refs.CustomCursor then
			local mPos = UserInputService:GetMouseLocation()
			local inset = GuiService:GetGuiInset()
			Refs.CustomCursor.Position = UDim2.fromOffset(mPos.X - inset.X, mPos.Y - inset.Y)
		end

		fpsSmooth = fpsSmooth * 0.9 + (1 / math.max(dt, 0.001)) * 0.1
		uiTick += dt
		animTimer += dt
		State.ClickEnergy = math.max(State.ClickEnergy - dt * 2.8, 0)

		if uiTick >= 0.10 then
			uiTick = 0
			local fpsR = math.floor(fpsSmooth + 0.5)
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local spd = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
			local okP, rawP = pcall(function() return LocalPlayer:GetNetworkPing() end)
			local pingMs = okP and math.max(0, math.round(rawP * 1000)) or 0

			if not State.CustomWatermark then
				Refs.WatermarkText.Text = string.format("FPS:%d | SPD:%.0f | %dMS", fpsR, spd, pingMs)
			end
			local elapsed = math.floor(os.clock() - startClock)
			Refs.FooterUptime.Text = string.format("UP %02d:%02d", math.floor(elapsed / 60), elapsed % 60)

			local boost = State.ClickEnergy * 18
			for i, b in ipairs(Refs.EqBars) do
				local h = math.clamp(math.floor((math.cos(animTimer * 6.5 + i * 1.1) * 0.5 + 0.5) * 16 + 5 + boost * 0.6), 5, 30)
				b.Size = UDim2.fromOffset(8, h)
			end

			local t = getTheme()
			local stepIdx = math.floor(animTimer * 8) % 9 + 1
			for idx, mCell in ipairs(Refs.TitleMatrixCells) do
				local act = (idx == stepIdx) or ((idx + 4) % 9 + 1 == stepIdx)
				if t.IsLight then
					mCell.BackgroundColor3 = act and Color3.fromRGB(245, 245, 245) or Color3.fromRGB(75, 75, 75)
				else
					mCell.BackgroundColor3 = act and Color3.fromRGB(10, 10, 10) or Color3.fromRGB(155, 155, 155)
				end
			end

			local bobY = math.round(math.sin(animTimer * 3.4) * 2)
			Refs.CubeSprite.Position = UDim2.fromOffset(6, 7 + bobY)
			if Refs.CubePixels[2] and Refs.CubePixels[2][5] then
				local glint = (math.floor(animTimer * 4) % 4 == 0)
				Refs.CubePixels[2][5].BackgroundColor3 = glint and Color3.new(1, 1, 1) or PIXEL_PALETTE["4"]
			end
		end
	end))

	task.spawn(function()
		while not Library.Unloaded and ScreenGui.Parent do
			dot.Visible = not dot.Visible
			task.wait(0.5)
		end
	end)

	-- Tab Switcher
	local tabCount = 0
	local function switchTab(key)
		if State.ActiveTabKey == key then return end
		State.ActiveTabKey = key
		for k, pg in pairs(Refs.Pages) do
			if k == key then
				pg.Visible = true
				pg.Position = UDim2.fromOffset(16, 0)
				tween(pg, 0.16, { Position = UDim2.fromOffset(0, 0) })
			else
				pg.Visible = false
			end
		end
		for k, btn in pairs(Refs.TabButtons) do btn.SetSelected(k == key) end
		Refs.SetFooterStatus("> TAB // " .. string.upper(key))
	end

	-- Bootloader Sequence
	local function runBootSequence()
		State.BootToken += 1
		local tk = State.BootToken
		if Refs.CurrentBootOverlay and Refs.CurrentBootOverlay.Parent then Refs.CurrentBootOverlay:Destroy() end

		local t = getTheme()
		local overlay = Instance.new("Frame")
		overlay.BorderSizePixel = 0
		overlay.BackgroundColor3 = t.BgBot
		overlay.Size = UDim2.fromScale(1, 1)
		overlay.ZIndex = 42
		overlay.Parent = MainWin
		Refs.CurrentBootOverlay = overlay

		local box = Instance.new("Frame")
		box.BorderSizePixel = 0
		box.BackgroundColor3 = t.CardBot
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.Position = UDim2.fromScale(0.5, 0.5)
		box.Size = UDim2.fromOffset(440, 214)
		box.ZIndex = 43
		box.Parent = overlay
		addStroke(box, 3, t.Border)
		addBevelShading(box, 2)

		local header = Instance.new("Frame")
		header.BorderSizePixel = 0
		header.BackgroundColor3 = t.HeaderTop
		header.Size = UDim2.new(1, 0, 0, 32)
		header.ZIndex = 44
		header.Parent = box

		local hTxt = Instance.new("TextLabel")
		hTxt.BackgroundTransparency = 1
		hTxt.Position = UDim2.fromOffset(12, 0)
		hTxt.Size = UDim2.new(1, -80, 1, 0)
		hTxt.FontFace = FONT_TITLE
		hTxt.TextSize = 14
		hTxt.TextXAlignment = Enum.TextXAlignment.Left
		hTxt.TextColor3 = t.HeaderText
		hTxt.Text = string.upper(winTitle) .. " // BIOS"
		hTxt.ZIndex = 45
		hTxt.Parent = header

		local skip = Instance.new("TextButton")
		skip.BorderSizePixel = 0
		skip.AutoButtonColor = false
		skip.BackgroundColor3 = t.BgBot
		skip.TextColor3 = t.TextPrimary
		skip.FontFace = FONT_MONO
		skip.TextSize = 11
		skip.Text = "[ SKIP ]"
		skip.Size = UDim2.fromOffset(64, 22)
		skip.Position = UDim2.new(1, -6, 0.5, 0)
		skip.AnchorPoint = Vector2.new(1, 0.5)
		skip.ZIndex = 46
		skip.Parent = header

		local bLog = Instance.new("TextLabel")
		bLog.BackgroundTransparency = 1
		bLog.Position = UDim2.fromOffset(16, 44)
		bLog.Size = UDim2.new(1, -32, 0, 96)
		bLog.FontFace = FONT_MONO
		bLog.TextSize = 12
		bLog.TextColor3 = t.TextPrimary
		bLog.TextXAlignment = Enum.TextXAlignment.Left
		bLog.TextYAlignment = Enum.TextYAlignment.Top
		bLog.Text = ""
		bLog.ZIndex = 45
		bLog.Parent = box

		local barTrack = Instance.new("Frame")
		barTrack.BorderSizePixel = 0
		barTrack.BackgroundColor3 = t.SlotBg
		barTrack.Position = UDim2.fromOffset(16, 160)
		barTrack.Size = UDim2.new(1, -32, 0, 26)
		barTrack.ZIndex = 45
		barTrack.Parent = box
		addStroke(barTrack, 2, t.BorderMuted)

		local segs = {}
		for i = 1, 16 do
			local s = Instance.new("Frame")
			s.BorderSizePixel = 0
			s.BackgroundColor3 = t.Accent
			s.Visible = false
			s.Size = UDim2.fromOffset(21, 18)
			s.Position = UDim2.fromOffset(6 + (i - 1) * 24.5, 4)
			s.ZIndex = 46
			s.Parent = barTrack
			table.insert(segs, s)
		end

		local function closeBoot()
			State.BootToken += 1
			tween(overlay, 0.18, { Position = UDim2.fromScale(0, -1) }).Completed:Once(function()
				if overlay and overlay.Parent then overlay:Destroy() end
			end)
		end
		skip.MouseButton1Click:Connect(function() Library:PlaySfx("Click", 1.1) closeBoot() end)

		local lines = {
			"> INIT MITER_GEOMETRY.............. [OK]",
			"> MOUNT SHADED GROUPBOXES.......... [OK]",
			"> LINK TOGGLES & OPTIONS REGISTRY.. [OK]",
			"> LAUNCH INTERFACE................. [READY]",
		}
		task.spawn(function()
			local acc = ""
			for step = 1, 16 do
				if State.BootToken ~= tk or Library.Unloaded or not overlay.Parent then return end
				segs[step].Visible = true
				if step % 4 == 1 then
					local idx = math.floor((step - 1) / 4) + 1
					acc = acc .. (idx > 1 and "\n" or "") .. lines[idx]
					bLog.Text = acc
				end
				Library:PlaySfx("Tick", 0.8 + (step / 16) * 0.55, 0.3)
				task.wait(0.028)
			end
			if State.BootToken ~= tk or Library.Unloaded or not overlay.Parent then return end
			Library:PlaySfx("Ping", 1.0, 0.9)
			task.wait(0.12)
			if State.BootToken == tk and not Library.Unloaded and overlay.Parent then closeBoot() end
		end)
	end
	Refs.RunBootSequence = runBootSequence

	-- Window Public API
	local Window = {}

	function Window:RunBootSequence()
		runBootSequence()
	end

	function Window:AddTab(name, iconName)
		tabCount += 1
		local key = name
		local prefix = string.format("[%02d] ", tabCount)

		Refs.TabButtons[key] = createBlockButton({
			Parent = NavCont, Name = "Tab_" .. key, Size = UDim2.fromOffset(174, 36),
			ShadowOffset = 4, Text = prefix .. string.upper(name), FontFace = FONT_MONO, TextSize = 12,
			Align = Enum.TextXAlignment.Left, LayoutOrder = tabCount, ShowPip = true,
			Sfx = "ClickHeavy", HoverHint = "> OPEN " .. string.upper(name),
			OnClick = function() switchTab(key) end
		})

		local Page = Instance.new("ScrollingFrame")
		Page.Name = "Tab_" .. key
		Page.BackgroundTransparency = 1
		Page.BorderSizePixel = 0
		Page.Size = UDim2.fromScale(1, 1)
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.ScrollBarThickness = 5
		Page.Visible = false
		Page.Parent = ContentArea
		Refs.Pages[key] = Page
		registerTheme(function(t) Page.ScrollBarImageColor3 = t.Accent end)

		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 12)
		pad.PaddingBottom = UDim.new(0, 12)
		pad.PaddingLeft = UDim.new(0, 12)
		pad.PaddingRight = UDim.new(0, 16)
		pad.Parent = Page

		local leftCol = Instance.new("Frame")
		leftCol.BackgroundTransparency = 1
		leftCol.Size = UDim2.new(0.5, -5, 0, 0)
		leftCol.AutomaticSize = Enum.AutomaticSize.Y
		leftCol.Parent = Page
		local lList = Instance.new("UIListLayout")
		lList.Padding = UDim.new(0, 10)
		lList.SortOrder = Enum.SortOrder.LayoutOrder
		lList.Parent = leftCol

		local rightCol = Instance.new("Frame")
		rightCol.BackgroundTransparency = 1
		rightCol.Size = UDim2.new(0.5, -5, 0, 0)
		rightCol.Position = UDim2.new(0.5, 5, 0, 0)
		rightCol.AutomaticSize = Enum.AutomaticSize.Y
		rightCol.Parent = Page
		local rList = Instance.new("UIListLayout")
		rList.Padding = UDim.new(0, 10)
		rList.SortOrder = Enum.SortOrder.LayoutOrder
		rList.Parent = rightCol

		local function updateCanvas()
			Page.CanvasSize = UDim2.fromOffset(0, math.max(lList.AbsoluteContentSize.Y, rList.AbsoluteContentSize.Y) + 24)
		end
		lList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)
		rList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)

		if tabCount == 1 then switchTab(key) end

		local Tab = {}
		function Tab:AddLeftGroupbox(title, icon, tag)
			return createGroupbox(leftCol, title, tag, icon or iconName)
		end
		function Tab:AddRightGroupbox(title, icon, tag)
			return createGroupbox(rightCol, title, tag, icon or iconName)
		end
		return Tab
	end

	-- Utility helper for creating standard Library Settings section inside any Tab
	function Window:AddMenuSettingsGroup(tab, side)
		local grp = (side == "Right")
			and tab:AddRightGroupbox("Menu & System", "Settings", "[SYS]")
			or tab:AddLeftGroupbox("Menu & System", "Settings", "[SYS]")

		grp:AddToggle("__MB_KeybindHUD", {
			Text = "KEYBIND OVERLAY LIST", Default = true,
			Callback = function(v) Library:SetKeybindVisibility(v) end
		})
		grp:AddToggle("__MB_Watermark", {
			Text = "HUD TELEMETRY BADGE", Default = true,
			Callback = function(v) Library:SetWatermarkVisibility(v) end
		})
		grp:AddToggle("__MB_Cursor", {
			Text = "BLOCKY CROSSHAIR CURSOR", Default = Library.ShowCustomCursor,
			Callback = function(v) Library:SetCustomCursor(v) end
		})
		grp:AddToggle("__MB_Scanlines", {
			Text = "SCANLINE SHADING", Default = (opts.Scanlines ~= false),
			Callback = function(v) Library:SetScanlines(v) end
		})
		grp:AddToggle("__MB_SFX", {
			Text = "UI SOUND EFFECTS", Default = Library.SfxEnabled,
			Callback = function(v) Library.SfxEnabled = v Refs.RefreshFooterSfx() end
		})
		grp:AddSlider("__MB_Volume", {
			Text = "SFX MASTER VOLUME", Min = 0, Max = 100, Default = math.round(Library.SfxVolume * 100), Suffix = "%",
			Callback = function(v) Library.SfxVolume = v / 100 end
		})
		grp:AddSlider("__MB_DPIScale", {
			Text = "DPI / UI SCALE", Min = 75, Max = 125, Default = 100, Suffix = "%",
			Callback = function(v) Library:SetDPIScale(v) end
		})
		grp:AddKeyPicker("__MB_MenuKey", {
			Text = "MENU TOGGLE KEY", Default = Library.ToggleKeybind, NoUI = true,
			Callback = function(k) Library:SetToggleKey(k) end
		})
		grp:AddDropdown("__MB_NotifySide", {
			Text = "NOTIFICATION SIDE", Values = { "TopRight", "BottomRight" }, Default = "TopRight",
			Callback = function(v) Library:SetNotifySide(v) end
		})
		grp:AddDivider("LIFECYCLE")
		grp:AddButton({
			Text = "REBOOT BIOS", Sfx = "ClickHeavy",
			Func = function() Window:RunBootSequence() end
		}):AddButton({
			Text = "UNLOAD UI", Sfx = "Back",
			Func = function()
				Library:ShowConfirm(
					"UNLOAD INTERFACE?",
					"Disconnects all signals and removes the MonoBlock UI cleanly.",
					"UNLOAD",
					function() Library:Unload() end
				)
			end
		})
		return grp
	end

	applyThemeToAll()
	if opts.BootSequence ~= false and MainWrapper.Visible then
		runBootSequence()
	end
	return Window
end

return Library

2. addons/ThemeManager.lua (Upload to addons/ThemeManager.lua)

--// ============================================================================
--// MONOBLOCK // OS - THEME MANAGER ADDON (GITHUB EDITION)
--// Handles Monochrome Theme Presets, Custom Theme Registration & Inversion
--// ============================================================================

local ThemeManager = {
	Folder = "MonoBlockOS",
	Library = nil,
}

function ThemeManager:SetLibrary(lib)
	self.Library = lib
end

function ThemeManager:SetFolder(folder)
	self.Folder = folder
end

function ThemeManager:RegisterTheme(name, themeTable)
	if not self.Library then return end
	themeTable.Name = name
	self.Library.Themes[name] = themeTable
end

function ThemeManager:GetThemeList()
	local list = {}
	if not self.Library then return list end
	for k in pairs(self.Library.Themes) do
		table.insert(list, k)
	end
	table.sort(list)
	return list
end

function ThemeManager:ApplyTheme(name, noWipe)
	if not self.Library or not self.Library.Themes[name] then return end
	self.Library:SetTheme(name, noWipe)
	if self.Library.Options["ThemeManager_ThemeList"] then
		self.Library.Options["ThemeManager_ThemeList"]:SetValue(name, true)
	end
end

function ThemeManager:ApplyToGroupbox(groupbox)
	local Library = self.Library
	assert(Library, "[ThemeManager] Call ThemeManager:SetLibrary(Library) first!")

	local themeList = self:GetThemeList()
	local drop = groupbox:AddDropdown("ThemeManager_ThemeList", {
		Text = "MONOCHROME PRESET",
		Values = themeList,
		Default = "Obsidian (Dark)",
		Callback = function(val)
			Library:SetTheme(val)
			Library:Notify("THEME APPLIED", val, 2.0)
		end
	})

	groupbox:AddButton({
		Text = "[ QUICK INVERT DARK/LIGHT ]",
		Sfx = "Toggle",
		Tooltip = "> FLIP BETWEEN OBSIDIAN DARK & PAPER LIGHT",
		Func = function()
			local current = drop.Value
			local nextTheme = (current == "Paper (Light)") and "Obsidian (Dark)" or "Paper (Light)"
			drop:SetValue(nextTheme, false)
		end
	})

	return groupbox
end

function ThemeManager:ApplyToTab(tab)
	assert(self.Library, "[ThemeManager] Call ThemeManager:SetLibrary(Library) first!")
	local grp = tab:AddLeftGroupbox("Themes // Monochrome", "Theme", "[THEME]")
	return self:ApplyToGroupbox(grp)
end

return ThemeManager

3. addons/SaveManager.lua (Upload to addons/SaveManager.lua)

--// ============================================================================
--// MONOBLOCK // OS - SAVE MANAGER ADDON (GITHUB EDITION)
--// Automatically saves/loads ALL Toggles, Sliders, Dropdowns, Inputs & Keys
--// Works both via writefile/readfile AND natively in Roblox Studio Attributes
--// ============================================================================

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local SaveManager = {
	Folder = "MonoBlockOS",
	Library = nil,
	IgnoreIndexes = {},
	AutoloadName = "",
	Cache = {},
}

local hasFileApi = (type(writefile) == "function")
	and (type(readfile) == "function")
	and (type(isfolder) == "function")
	and (type(makefolder) == "function")
	and (type(listfiles) == "function")
	and (type(delfile) == "function")

SaveManager.StorageMode = hasFileApi and "DISK FILE" or "STUDIO ATTR"

function SaveManager:SetLibrary(lib)
	self.Library = lib
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
end

function SaveManager:SetIgnoreIndexes(list)
	for _, k in ipairs(list) do
		self.IgnoreIndexes[k] = true
	end
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({
		"ThemeManager_ThemeList",
		"SaveManager_ConfigName",
		"SaveManager_ConfigList",
		"SaveManager_JSONBox",
	})
end

function SaveManager:BuildFolderTree()
	if not hasFileApi then return end
	pcall(function()
		if not isfolder(self.Folder) then makefolder(self.Folder) end
		if not isfolder(self.Folder .. "/configs") then makefolder(self.Folder .. "/configs") end
	end)
end

function SaveManager:_ReadStore()
	local lp = Players.LocalPlayer
	if hasFileApi then
		self:BuildFolderTree()
		local out = {}
		pcall(function()
			for _, path in ipairs(listfiles(self.Folder .. "/configs")) do
				local name = path:match("([^/\\]+)%.json$")
				if name then
					local ok, dec = pcall(HttpService.JSONDecode, HttpService, readfile(path))
					if ok and type(dec) == "table" then out[name] = dec end
				end
			end
			local autoPath = self.Folder .. "/configs/autoload.txt"
			if type(isfile) == "function" and isfile(autoPath) then
				self.AutoloadName = readfile(autoPath) or ""
			end
		end)
		self.Cache = out
		return
	end

	if lp then
		local raw = lp:GetAttribute("MonoBlock_SaveConfigs")
		if type(raw) == "string" and #raw > 2 then
			local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
			if ok and type(dec) == "table" then self.Cache = dec end
		end
		local auto = lp:GetAttribute("MonoBlock_Autoload")
		if type(auto) == "string" then self.AutoloadName = auto end
	end
end

function SaveManager:_WriteAttr()
	local lp = Players.LocalPlayer
	if not lp then return end
	local ok, enc = pcall(HttpService.JSONEncode, HttpService, self.Cache)
	if ok then lp:SetAttribute("MonoBlock_SaveConfigs", enc) end
	lp:SetAttribute("MonoBlock_Autoload", self.AutoloadName)
end

function SaveManager:SerializeCurrent()
	local lib = self.Library
	assert(lib, "[SaveManager] Call SaveManager:SetLibrary(Library) first!")
	local data = { objects = {} }

	for idx, toggle in pairs(lib.Toggles) do
		if not self.IgnoreIndexes[idx] then
			table.insert(data.objects, { type = "Toggle", idx = idx, value = toggle.Value })
		end
	end

	for idx, opt in pairs(lib.Options) do
		if not self.IgnoreIndexes[idx] then
			if opt.Type == "Slider" or opt.Type == "Dropdown" or opt.Type == "Input" then
				table.insert(data.objects, { type = opt.Type, idx = idx, value = opt.Value })
			elseif opt.Type == "KeyPicker" then
				table.insert(data.objects, { type = "KeyPicker", idx = idx, key = opt.Value, mode = opt.Mode })
			end
		end
	end
	return data
end

function SaveManager:ApplyData(data, silent)
	local lib = self.Library
	if type(data) ~= "table" or type(data.objects) ~= "table" then
		return false, "Invalid config format"
	end

	for _, item in ipairs(data.objects) do
		local idx = item.idx
		if not self.IgnoreIndexes[idx] then
			if item.type == "Toggle" and lib.Toggles[idx] then
				lib.Toggles[idx]:SetValue(item.value == true, silent)
			elseif item.type == "Slider" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "Dropdown" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "Input" and lib.Options[idx] then
				lib.Options[idx]:SetValue(item.value, silent)
			elseif item.type == "KeyPicker" and lib.Options[idx] then
				lib.Options[idx]:SetValue({ item.key, item.mode })
			end
		end
	end
	return true
end

function SaveManager:Save(name)
	local clean = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if clean == "" then return false, "Enter a config name" end
	local data = self:SerializeCurrent()
	self.Cache[clean] = data

	if hasFileApi then
		self:BuildFolderTree()
		local ok, enc = pcall(HttpService.JSONEncode, HttpService, data)
		if not ok then return false, "JSON encode error" end
		pcall(writefile, self.Folder .. "/configs/" .. clean .. ".json", enc)
	else
		self:_WriteAttr()
	end
	return true
end

function SaveManager:Load(name, silent)
	if not name or name == "" then return false, "Select a config" end
	self:_ReadStore()
	local data = self.Cache[name]
	if not data then return false, "Config not found" end
	return self:ApplyData(data, silent)
end

function SaveManager:Delete(name)
	if not name or not self.Cache[name] then return false, "Config not found" end
	self.Cache[name] = nil
	if self.AutoloadName == name then self.AutoloadName = "" end
	if hasFileApi then
		pcall(delfile, self.Folder .. "/configs/" .. name .. ".json")
		if self.AutoloadName == "" and type(isfile) == "function" and isfile(self.Folder .. "/configs/autoload.txt") then
			pcall(delfile, self.Folder .. "/configs/autoload.txt")
		end
	else
		self:_WriteAttr()
	end
	return true
end

function SaveManager:RefreshConfigList()
	self:_ReadStore()
	local names = {}
	for k in pairs(self.Cache) do table.insert(names, k) end
	table.sort(names)
	return names
end

function SaveManager:LoadAutoloadConfig()
	self:_ReadStore()
	if self.AutoloadName ~= "" then
		local ok = self:Load(self.AutoloadName, true)
		if ok and self.Library then
			self.Library:Notify("AUTOLOAD", "Loaded '" .. self.AutoloadName .. "'", 2.5)
		end
	end
end

function SaveManager:BuildConfigSection(tab)
	local Library = self.Library
	assert(Library, "[SaveManager] Call SaveManager:SetLibrary(Library) first!")

	local grp = tab:AddRightGroupbox("Configuration", "Save", "[CFG]")
	local nameInput = grp:AddInput("SaveManager_ConfigName", { Text = "CONFIG NAME", Placeholder = "MY_SETUP" })
	local listDrop = grp:AddDropdown("SaveManager_ConfigList", {
		Text = "CONFIG LIST", Values = self:RefreshConfigList(), AllowNull = true,
	})

	local autoLbl
	local function updateAutoText()
		if autoLbl then
			local nm = (self.AutoloadName ~= "") and self.AutoloadName or "NONE"
			autoLbl:SetText("AUTOLOAD : " .. nm)
		end
	end

	grp:AddButton({
		Text = "[ CREATE CONFIG ]", Sfx = "Ping",
		Func = function()
			local nm = nameInput.Value
			local ok, err = self:Save(nm)
			if ok then
				listDrop:SetValues(self:RefreshConfigList())
				listDrop:SetValue(nm, true)
				nameInput:SetValue("", true)
				Library:Notify("SAVED", "Created '" .. nm .. "'", 2.2)
			else
				Library:Notify("SAVE ERROR", err, 2.2)
			end
		end
	})

	grp:AddDivider("PROFILES")
	grp:AddButton({
		Text = "LOAD CFG", Sfx = "Toggle",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Load(sel, false)
			Library:Notify(ok and "LOADED" or "ERROR", ok and ("Applied '" .. sel .. "'") or err, 2.2)
		end
	}):AddButton({
		Text = "OVERWRITE", Sfx = "ClickHeavy",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Save(sel)
			Library:Notify(ok and "OVERWRITTEN" or "ERROR", ok and ("Updated '" .. sel .. "'") or err, 2.2)
		end
	})

	grp:AddButton({
		Text = "DELETE CFG", Sfx = "Back",
		Func = function()
			local sel = listDrop.Value
			local ok, err = self:Delete(sel)
			if ok then
				listDrop:SetValues(self:RefreshConfigList())
				updateAutoText()
			end
			Library:Notify(ok and "DELETED" or "ERROR", ok and ("Removed '" .. sel .. "'") or err, 2.2)
		end
	}):AddButton({
		Text = "REFRESH",
		Func = function()
			listDrop:SetValues(self:RefreshConfigList())
			updateAutoText()
			Library:Notify("REFRESHED", "Config list updated.", 1.8)
		end
	})

	grp:AddDivider("AUTOLOAD & JSON")
	grp:AddButton({
		Text = "SET AUTOLOAD", Sfx = "Ping",
		Func = function()
			local sel = listDrop.Value
			if not sel or not self.Cache[sel] then Library:Notify("ERROR", "Select a config first.", 2.0) return end
			self.AutoloadName = sel
			if hasFileApi then
				self:BuildFolderTree()
				pcall(writefile, self.Folder .. "/configs/autoload.txt", sel)
			else
				self:_WriteAttr()
			end
			updateAutoText()
			Library:Notify("AUTOLOAD SET", "Will boot with '" .. sel .. "'", 2.2)
		end
	}):AddButton({
		Text = "CLR AUTOLOAD", Sfx = "Back",
		Func = function()
			self.AutoloadName = ""
			if hasFileApi and type(isfile) == "function" and isfile(self.Folder .. "/configs/autoload.txt") then
				pcall(delfile, self.Folder .. "/configs/autoload.txt")
			else
				self:_WriteAttr()
			end
			updateAutoText()
			Library:Notify("CLEARED", "Autoload disabled.", 2.0)
		end
	})

	autoLbl = grp:AddLabel({ Text = "AUTOLOAD : NONE", Muted = false })
	grp:AddLabel({ Text = "STORAGE  : " .. self.StorageMode, Muted = true })
	updateAutoText()

	local jsonBox = grp:AddInput("SaveManager_JSONBox", { Text = "CONFIG JSON", Placeholder = "PASTE OR EXPORT..." })
	grp:AddButton({
		Text = "EXPORT JSON",
		Func = function()
			local ok, enc = pcall(HttpService.JSONEncode, HttpService, self:SerializeCurrent())
			if ok then
				jsonBox:SetValue(enc, true)
				Library:Notify("EXPORTED", "Config JSON placed in box.", 2.2)
			end
		end
	}):AddButton({
		Text = "IMPORT JSON", Sfx = "Ping",
		Func = function()
			local ok, dec = pcall(HttpService.JSONDecode, HttpService, jsonBox.Value)
			if ok then
				self:ApplyData(dec, false)
				Library:Notify("IMPORTED", "Config applied from JSON!", 2.2)
			else
				Library:Notify("ERROR", "Invalid JSON string.", 2.2)
			end
		end
	})
end

return SaveManager

4. Example.lua (Your Customizable Menu Template)

This shows how you load your GitHub repository and add your own features
cleanly—just like Obsidian:

--// ============================================================================
--// MONOBLOCK // OS - CUSTOM SCRIPT TEMPLATE
--// Replace YOUR_USER/MonoBlockUI with your GitHub username & repository name!
--// ============================================================================

local repo = "https://raw.githubusercontent.com/YOUR_USER/MonoBlockUI/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

-- NOTE: If testing locally in Roblox Studio before uploading to GitHub,
-- place Library, ThemeManager, and SaveManager as ModuleScripts in
-- ReplicatedStorage and replace the 3 lines above with:
-- local Library = require(game.ReplicatedStorage.Library)
-- local ThemeManager = require(game.ReplicatedStorage.ThemeManager)
-- local SaveManager = require(game.ReplicatedStorage.SaveManager)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

--// 1. Create the Main Window
local Window = Library:CreateWindow({
	Title = "MONOBLOCK // HUB",
	Footer = "CUSTOM v1.0",
	Serial = "0x9001",
	ToggleKeybind = Enum.KeyCode.M,
	AutoShow = true,
	BootSequence = true,
	Scanlines = true,
	NotifySide = "TopRight",
})

--// 2. Add Custom Tabs (Icons: Home, Modules, Combat, Visuals, Lab, Settings, Save, Theme, Info)
local Tabs = {
	Main     = Window:AddTab("Main", "Home"),
	Movement = Window:AddTab("Movement", "Modules"),
	Settings = Window:AddTab("Settings", "Settings"),
}

--// 3. Example Tab 1: Main (Left & Right Obsidian Groupboxes)
local LeftMain = Tabs.Main:AddLeftGroupbox("General Features", "Home", "[MAIN-1]")
local RightMain = Tabs.Main:AddRightGroupbox("Information & Logs", "Info", "[MAIN-2]")

-- Toggle with chained Rebindable KeyPicker
local godToggle = LeftMain:AddToggle("GodModeExample", {
	Text = "Demo Feature Toggle",
	Default = false,
	Tooltip = "Shows how to create a toggle + keybind + callback",
	Callback = function(value)
		Library:Notify("FEATURE", "Demo Feature is now " .. (value and "ON" or "OFF"), 2.0)
	end
})

godToggle:AddKeyPicker("GodModeKey", {
	Default = "G",
	Mode = "Toggle", -- Toggle | Hold | Always
	Text = "Demo Feature",
	SyncToggleState = true,
})

-- DependencyBox (Only shows controls below when Demo Feature Toggle is ON!)
local DepBox = LeftMain:AddDependencyBox()
DepBox:AddSlider("DemoStrength", {
	Text = "Feature Intensity",
	Min = 1, Max = 100, Default = 50, Suffix = "%",
})
DepBox:AddDropdown("DemoMode", {
	Text = "Execution Mode",
	Values = { "FAST", "SAFE", "STEALTH" },
	Default = "SAFE",
})
DepBox:SetupDependencies({
	{ Library.Toggles.GodModeExample, true }
})

RightMain:AddLabel({ Text = "Welcome! Edit Example.lua on GitHub to add your own features.", DoesWrap = true })
RightMain:AddDivider("ACTIONS")
RightMain:AddButton({
	Text = "SEND TOAST", Sfx = "Ping",
	Func = function()
		Library:Notify("HELLO", "Triggered from custom button!", 2.5)
	end
}):AddButton({
	Text = "PLAY PING", Sfx = "Ping",
	Func = function()
		Library:PlaySfx("Ping", 1.15, 1.0)
	end
})

--// 4. Example Tab 2: Movement (Demonstrates real game scripting with Toggles & Options)
local MoveLeft = Tabs.Movement:AddLeftGroupbox("Character Tuning", "Combat", "[MOV-1]")
local MoveRight = Tabs.Movement:AddRightGroupbox("Camera & Visuals", "Visuals", "[MOV-2]")

local function updateSpeed()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	local enabled = Library.Toggles.SpeedToggle and Library.Toggles.SpeedToggle.Value
	local target = Library.Options.WalkSpeedSlider and Library.Options.WalkSpeedSlider.Value or 16
	hum.WalkSpeed = enabled and target or 16
end

MoveLeft:AddToggle("SpeedToggle", {
	Text = "Enable Speed Boost",
	Default = false,
	Callback = updateSpeed,
}):AddKeyPicker("SpeedKey", {
	Default = "F",
	Mode = "Toggle",
	Text = "Speed Boost",
	SyncToggleState = true,
})

MoveLeft:AddSlider("WalkSpeedSlider", {
	Text = "Walk Speed",
	Min = 16, Max = 80, Default = 32, Suffix = " WS",
	Callback = updateSpeed,
})

MoveLeft:AddSlider("JumpSlider", {
	Text = "Jump Power",
	Min = 50, Max = 150, Default = 50,
	Callback = function(v)
		local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = v
		end
	end
})

-- Automatically restore speed on respawn & cleanup on Unload
Library:GiveSignal(LocalPlayer.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid", 5)
	task.wait(0.1)
	updateSpeed()
end))

Library:OnUnload(function()
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = 16
		hum.JumpPower = 50
	end
	if Workspace.CurrentCamera then
		Workspace.CurrentCamera.FieldOfView = 70
	end
end)

MoveRight:AddSlider("CameraFOV", {
	Text = "Field of View",
	Min = 50, Max = 110, Default = 70, Suffix = "°",
	Callback = function(v)
		if Workspace.CurrentCamera then
			Workspace.CurrentCamera.FieldOfView = v
		end
	end
})

--// 5. Settings Tab (Built-in System + ThemeManager + SaveManager)
Window:AddMenuSettingsGroup(Tabs.Settings, "Left")

ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("MonoBlockOS")
ThemeManager:ApplyToTab(Tabs.Settings)

SaveManager:SetLibrary(Library)
SaveManager:SetFolder("MonoBlockOS")
SaveManager:IgnoreThemeSettings()
SaveManager:BuildConfigSection(Tabs.Settings)
SaveManager:LoadAutoloadConfig()
