--// RealmUI Module (Restored User Profile Card, Full Settings Controls, Top-Right PillUIFPS, Compact Waves Pill, Persistent Admin Panel hiding Owner 8956081384)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local RealmUI = {}
RealmUI.__index = RealmUI

--// Built-in Admin Panel Configuration
local ADMIN_OWNER_ID = 8956081384
local ADMIN_DB_FILE = "SpawnRealmX_AdminUsers.json"
local SETTINGS_FILE = "SpawnRealmX_Settings.json"

local DEFAULT_ADMIN_CONFIG = {
	OwnerId = ADMIN_OWNER_ID,
	KickWarnUI = {
		Title = "Kick Player?",
		Subtitle = "ADMIN ACTION",
		Description = "This player will be notified and must accept to unload the script.",
	},
	BanWarnUI = {
		Title = "Ban Player?",
		Subtitle = "PERMANENT BAN",
		Description = "This player will see Accept or Appeal immediately.",
		AppealDescription = "Write why your ban should be reviewed by the owner.",
	},
	BulkWarnUI = {
		Title = "Bulk Moderation",
		Subtitle = "MULTI-SELECT",
		Description = "Choose Kick or Ban for all selected players.",
	},
}

local LucideIcons = {
	["home"] = "rbxassetid://10734949856",
	["settings"] = "rbxassetid://10734950309",
	["user"] = "rbxassetid://10735031441",
	["users"] = "rbxassetid://10735031601",
	["search"] = "rbxassetid://10735005431",
	["shield"] = "rbxassetid://10709791437",
	["realm"] = "rbxassetid://104743041312277",
	["infinity"] = "rbxassetid://10734950309",
	["zap"] = "rbxassetid://10735034606",
	["cpu"] = "rbxassetid://10734885834",
	["sparkles"] = "rbxassetid://10735016335",
	["arrowleft"] = "rbxassetid://10709767827",
	["roblox"] = "rbxassetid://7641125882",
	["warn"] = "rbxassetid://83610207246939",
	["warning"] = "rbxassetid://83610207246939",
	["alert"] = "rbxassetid://83610207246939",
	["mail"] = "rbxassetid://10734884548",
}

local STUDIO_ICON = "rbxassetid://11570895459"
local WARN_ICON = "rbxassetid://83610207246939"
local DEFAULT_WINDOW_WIDTH = 560
local DEFAULT_WINDOW_HEIGHT = 280

local Themes = {
	Default = {
		Shell = Color3.fromRGB(0, 0, 0),
		Rail = Color3.fromRGB(8, 8, 8),
		Surface = Color3.fromRGB(14, 14, 14),
		SurfaceAlt = Color3.fromRGB(24, 24, 24),
		GradA = Color3.fromRGB(18, 18, 18),
		GradB = Color3.fromRGB(0, 0, 0),
		Accent = Color3.fromRGB(255, 255, 255),
		AccentSoft = Color3.fromRGB(220, 220, 220),
		Border = Color3.fromRGB(255, 255, 255),
		LineA = Color3.fromRGB(255, 255, 255),
		LineB = Color3.fromRGB(190, 190, 190),
		LineC = Color3.fromRGB(255, 255, 255),
		ShimmerA = Color3.fromRGB(145, 145, 145),
		ShimmerB = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(255, 255, 255),
		Muted = Color3.fromRGB(155, 155, 155),
		ToggleOn = Color3.fromRGB(255, 255, 255),
		ToggleOff = Color3.fromRGB(36, 36, 36),
		ToggleThumbOn = Color3.fromRGB(0, 0, 0),
		IconTint = Color3.fromRGB(255, 255, 255),
		SnowEnabled = false,
		Style = "Default",
		SoundId = nil,
		SoundVolume = 0.45,
	},
	Infinity = {
		Shell = Color3.fromRGB(5, 10, 28),
		Rail = Color3.fromRGB(9, 17, 46),
		Surface = Color3.fromRGB(16, 31, 82),
		SurfaceAlt = Color3.fromRGB(76, 44, 198),
		GradA = Color3.fromRGB(24, 118, 228),
		GradB = Color3.fromRGB(6, 8, 24),
		Accent = Color3.fromRGB(125, 232, 255),
		AccentSoft = Color3.fromRGB(196, 214, 255),
		Border = Color3.fromRGB(130, 236, 255),
		LineA = Color3.fromRGB(64, 224, 255),
		LineB = Color3.fromRGB(156, 92, 255),
		LineC = Color3.fromRGB(236, 248, 255),
		ShimmerA = Color3.fromRGB(90, 140, 255),
		ShimmerB = Color3.fromRGB(185, 250, 255),
		Text = Color3.fromRGB(242, 250, 255),
		Muted = Color3.fromRGB(158, 188, 238),
		ToggleOn = Color3.fromRGB(56, 198, 255),
		ToggleOff = Color3.fromRGB(14, 24, 62),
		ToggleThumbOn = Color3.fromRGB(6, 12, 32),
		IconTint = Color3.fromRGB(156, 236, 255),
		SnowEnabled = false,
		Style = "Infinity",
		SoundId = "rbxassetid://98434998274423",
		SoundVolume = 0.45,
	},
	Christmas = {
		Shell = Color3.fromRGB(6, 24, 19),
		Rail = Color3.fromRGB(9, 36, 29),
		Surface = Color3.fromRGB(14, 54, 42),
		SurfaceAlt = Color3.fromRGB(164, 22, 34),
		GradA = Color3.fromRGB(18, 78, 58),
		GradB = Color3.fromRGB(66, 9, 16),
		Accent = Color3.fromRGB(255, 214, 88),
		AccentSoft = Color3.fromRGB(218, 248, 230),
		Border = Color3.fromRGB(255, 234, 158),
		LineA = Color3.fromRGB(255, 56, 72),
		LineB = Color3.fromRGB(34, 218, 112),
		LineC = Color3.fromRGB(255, 214, 88),
		ShimmerA = Color3.fromRGB(70, 210, 145),
		ShimmerB = Color3.fromRGB(255, 232, 130),
		Text = Color3.fromRGB(248, 253, 250),
		Muted = Color3.fromRGB(186, 226, 208),
		ToggleOn = Color3.fromRGB(232, 34, 48),
		ToggleOff = Color3.fromRGB(14, 52, 41),
		ToggleThumbOn = Color3.fromRGB(255, 247, 220),
		IconTint = Color3.fromRGB(255, 236, 170),
		SnowEnabled = true,
		Style = "Christmas",
		SoundId = "rbxassetid://1838667764",
		SoundVolume = 0.45,
	},
}

-- Shared runtime bus + persistent disk DB for Admin Panel
local MemorySettingsCache = {}
local MemoryConfigCache = {}

local function readJsonFile(path)
	local raw = nil
	pcall(function()
		if isfile and isfile(path) then raw = readfile(path) end
	end)
	if raw and #raw > 0 then
		local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(decoded) == "table" then return decoded end
	end
	return nil
end

local function writeJsonFile(path, tbl)
	local ok, encoded = pcall(function() return HttpService:JSONEncode(tbl) end)
	if not ok or not encoded then return end
	pcall(function() if writefile then writefile(path, encoded) end end)
end

local RealmRuntimeBus = _G.__SpawnRealmX_Bus
if type(RealmRuntimeBus) ~= "table" then
	RealmRuntimeBus = {
		Sessions = {},
		Executes = {},
		Banned = {},
		Appeals = {},
		AppealListeners = {},
		SessionListeners = {},
		ReloadCallback = nil,
	}
	_G.__SpawnRealmX_Bus = RealmRuntimeBus
end

local function loadAdminDatabase()
	local saved = readJsonFile(ADMIN_DB_FILE)
	if type(saved) == "table" then
		for uidStr, rec in pairs(saved) do
			local uid = tonumber(uidStr)
			if uid and uid ~= ADMIN_OWNER_ID and type(rec) == "table" then
				RealmRuntimeBus.Executes[uid] = math.max(RealmRuntimeBus.Executes[uid] or 0, tonumber(rec.ScriptExecutes) or 0)
				if not RealmRuntimeBus.Sessions[uid] then
					RealmRuntimeBus.Sessions[uid] = {
						UserId = uid,
						Name = rec.Name or ("Player" .. uid),
						DisplayName = rec.DisplayName or rec.Name or ("Player" .. uid),
						Executor = rec.Executor or "Delta",
						StartClock = os.clock(),
						AccumulatedSeconds = tonumber(rec.AccumulatedSeconds) or 0,
						Active = false,
						ScriptExecutes = RealmRuntimeBus.Executes[uid],
						KickHandler = nil,
						BanHandler = nil,
						UnbanHandler = nil,
					}
				end
			end
		end
	end
end

local function saveAdminDatabase()
	local out = {}
	for uid, s in pairs(RealmRuntimeBus.Sessions) do
		if uid ~= ADMIN_OWNER_ID then
			out[tostring(uid)] = {
				UserId = uid,
				Name = s.Name,
				DisplayName = s.DisplayName,
				Executor = s.Executor,
				AccumulatedSeconds = s.Active and (s.AccumulatedSeconds + (os.clock() - s.StartClock)) or (s.AccumulatedSeconds or 0),
				ScriptExecutes = s.ScriptExecutes or 0,
			}
		end
	end
	writeJsonFile(ADMIN_DB_FILE, out)
end

loadAdminDatabase()

local function emitBus(list, payload)
	for _, fn in ipairs(list) do
		task.spawn(pcall, fn, payload)
	end
end

local function getConfigFileName()
	return "SpawnRealmX_Config_" .. tostring(game.PlaceId or 0) .. ".json"
end

local function loadSavedSettings()
	local defaults = {
		FocusedBlur = true,
		BlurSize = 26,
		ThemeSounds = true,
		SoundVolume = 0.45,
		StreamerMode = false,
	}
	local decoded = readJsonFile(SETTINGS_FILE)
	if not decoded and MemorySettingsCache[SETTINGS_FILE] then
		local ok, m = pcall(function() return HttpService:JSONDecode(MemorySettingsCache[SETTINGS_FILE]) end)
		if ok and type(m) == "table" then decoded = m end
	end
	if type(decoded) == "table" then
		for k, v in pairs(decoded) do defaults[k] = v end
	end
	return defaults
end

local function saveSettings(tbl)
	local ok, encoded = pcall(function() return HttpService:JSONEncode(tbl) end)
	if not ok or not encoded then return end
	MemorySettingsCache[SETTINGS_FILE] = encoded
	writeJsonFile(SETTINGS_FILE, tbl)
end

local function loadElementConfigStore()
	local decoded = readJsonFile(getConfigFileName())
	if decoded then return decoded end
	local raw = MemoryConfigCache[getConfigFileName()]
	if raw then
		local ok, m = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(m) == "table" then return m end
	end
	return {}
end

local function saveElementConfigStore(store)
	local ok, encoded = pcall(function() return HttpService:JSONEncode(store) end)
	if not ok or not encoded then return end
	MemoryConfigCache[getConfigFileName()] = encoded
	writeJsonFile(getConfigFileName(), store)
end

local function getFpsRadarColor(fps)
	if fps >= 50 then return Color3.fromRGB(46, 224, 122)
	elseif fps >= 30 then return Color3.fromRGB(250, 204, 21)
	else return Color3.fromRGB(239, 68, 68) end
end

local function resolveTheme(name)
	if type(name) == "table" then
		local base = table.clone(Themes.Default)
		for k, v in pairs(name) do base[k] = v end
		return base
	end
	if type(name) == "string" then
		for key, tbl in pairs(Themes) do
			if key:lower() == name:lower() then return tbl end
		end
	end
	return Themes.Default
end

local function hasText(val)
	return type(val) == "string" and val:match("%S") ~= nil
end

local function getIconAsset(input)
	if input == nil then return "" end
	if type(input) == "number" then return "rbxassetid://" .. tostring(input) end
	local str = tostring(input)
	if not hasText(str) then return "" end
	if str:match("^%d+$") then return "rbxassetid://" .. str end
	if str:match("^rbxassetid://") or str:match("^http") or str:match("^rbxthumb://") then return str end
	local formatted = str:lower():gsub("[^a-z0-9]", "")
	return LucideIcons[formatted] or str
end

local function getExecutorName()
	local ok, name = pcall(function()
		return identifyexecutor and identifyexecutor()
			or (syn and "Synapse")
			or (KRNL_LOADED and "Krnl")
			or (fluxus and "Fluxus")
			or "Delta"
	end)
	return ok and name or "Delta"
end

local function formatCount(n)
	n = tonumber(n)
	if not n or n <= 0 then return "—" end
	if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
	if n >= 1000 then return string.format("%.1fK", n / 1000) end
	return tostring(math.floor(n))
end

local function formatElapsed(sec)
	sec = math.max(0, math.floor(sec))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	if h > 0 then return string.format("%dh %02dm", h, m) end
	return string.format("%dm %02ds", m, s)
end

local function getProtectedParent(resetExisting)
	local base
	if gethui then
		base = gethui()
	elseif syn and syn.protect_gui then
		base = Instance.new("Folder")
		syn.protect_gui(base)
		base.Parent = CoreGui
	else
		base = CoreGui
	end
	local folder = base:FindFirstChild("SR_DedicatedFolder")
	if resetExisting and folder then
		folder:Destroy()
		folder = nil
	end
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "SR_DedicatedFolder"
		folder.Parent = base
	end
	return folder
end

local function playSound(soundId, enabled, volume)
	if not enabled or not hasText(soundId) then return end
	pcall(function()
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = volume or 1.5
		sound.Parent = getProtectedParent(false)
		sound:Play()
		sound.Ended:Connect(function() sound:Destroy() end)
	end)
end

local function attachTextShimmer(label, theme)
	if not label or not label:IsA("TextLabel") then return end
	local grad = label:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.ShimmerA),
		ColorSequenceKeypoint.new(0.45, theme.ShimmerB),
		ColorSequenceKeypoint.new(0.55, theme.Text),
		ColorSequenceKeypoint.new(1, theme.ShimmerA),
	})
	grad.Parent = label
	local offset = -1
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not label.Parent or not grad.Parent then
			if conn then conn:Disconnect() end
			return
		end
		offset += dt * 0.85
		if offset > 1.2 then offset = -1.2 end
		grad.Offset = Vector2.new(offset, 0)
	end)
end

local function attachDrag(targetObject, handles, ignoreHandles, onTap)
	local dragging, moved, activeInput = false, false, nil
	local dragStart, startPos, activeTween = Vector2.zero, Vector2.zero, nil

	local function insideGui(gui, pos2D)
		if not gui or not gui.Parent then return false end
		if gui:IsA("GuiObject") and not gui.Visible then return false end
		local ap, as = gui.AbsolutePosition, gui.AbsoluteSize
		return pos2D.X >= ap.X and pos2D.X <= ap.X + as.X and pos2D.Y >= ap.Y and pos2D.Y <= ap.Y + as.Y
	end

	local function isIgnored(pos2D)
		if type(ignoreHandles) ~= "table" then return false end
		for _, g in ipairs(ignoreHandles) do if insideGui(g, pos2D) then return true end end
		return false
	end

	local function pointInside(pos2D)
		if not targetObject or not targetObject.Parent or not targetObject.Visible then return false end
		if isIgnored(pos2D) then return false end
		if type(handles) == "table" and #handles > 0 then
			for _, h in ipairs(handles) do if insideGui(h, pos2D) then return true end end
			return false
		end
		return insideGui(targetObject, pos2D)
	end

	local function getCurrentOffsetPos()
		local parent = targetObject.Parent
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
		local pw = (parent and parent:IsA("GuiObject")) and parent.AbsoluteSize.X or vp.X
		local ph = (parent and parent:IsA("GuiObject")) and parent.AbsoluteSize.Y or vp.Y
		local pos = targetObject.Position
		return Vector2.new(pos.X.Scale * pw + pos.X.Offset, pos.Y.Scale * ph + pos.Y.Offset)
	end

	UserInputService.InputBegan:Connect(function(input)
		if dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local pos2D = Vector2.new(input.Position.X, input.Position.Y)
		if not pointInside(pos2D) then return end
		activeInput, dragging, moved = input, true, false
		dragStart = pos2D
		startPos = getCurrentOffsetPos()
		if activeTween then activeTween:Cancel() end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
		if delta.Magnitude > 6 then moved = true end
		targetObject.Position = UDim2.fromOffset(startPos.X + delta.X, startPos.Y + delta.Y)
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		local wasTap = not moved
		dragging, activeInput = false, nil
		if wasTap and onTap then task.defer(onTap) end
	end)

	return function(newPos, animate)
		dragging, activeInput, moved = false, nil, false
		if activeTween then activeTween:Cancel() end
		if not targetObject or not targetObject.Parent then return end
		if animate then
			activeTween = TweenService:Create(targetObject, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = newPos })
			activeTween:Play()
		else
			targetObject.Position = newPos
		end
	end
end

local function attachDualMovingBorders(target, theme, thickness)
	if not target then return end
	local strokeA = Instance.new("UIStroke")
	strokeA.Thickness = thickness or 2.4
	strokeA.Color = Color3.fromRGB(255, 255, 255)
	strokeA.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeA.Parent = target
	local gradA = Instance.new("UIGradient")
	gradA.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.LineA),
		ColorSequenceKeypoint.new(0.35, theme.LineC or theme.LineB),
		ColorSequenceKeypoint.new(0.7, theme.LineB),
		ColorSequenceKeypoint.new(1, theme.LineA),
	})
	gradA.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.18, 0.08),
		NumberSequenceKeypoint.new(0.45, 0.92),
		NumberSequenceKeypoint.new(0.72, 0.08),
		NumberSequenceKeypoint.new(1, 0),
	})
	gradA.Parent = strokeA

	local strokeB = Instance.new("UIStroke")
	strokeB.Thickness = math.max(1.2, (thickness or 2.4) * 0.65)
	strokeB.Color = Color3.fromRGB(255, 255, 255)
	strokeB.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	strokeB.Parent = target
	local gradB = Instance.new("UIGradient")
	gradB.Rotation = 180
	gradB.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, theme.LineB),
		ColorSequenceKeypoint.new(0.5, theme.LineC or theme.LineA),
		ColorSequenceKeypoint.new(1, theme.LineB),
	})
	gradB.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.85),
		NumberSequenceKeypoint.new(0.25, 0),
		NumberSequenceKeypoint.new(0.55, 0.95),
		NumberSequenceKeypoint.new(0.85, 0),
		NumberSequenceKeypoint.new(1, 0.85),
	})
	gradB.Parent = strokeB

	local rotA, rotB = 0, 180
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not target.Parent or not gradA.Parent or not gradB.Parent then
			if conn then conn:Disconnect() end
			return
		end
		rotA = (rotA + dt * 135) % 360
		rotB = (rotB - dt * 112) % 360
		gradA.Rotation = rotA
		gradB.Rotation = rotB
	end)
end

local function attachThemeDecor(parentFrame, theme, zIndex)
	local decor = Instance.new("Frame")
	decor.Size = UDim2.new(1, 0, 1, 0)
	decor.BackgroundTransparency = 1
	decor.ClipsDescendants = true
	decor.ZIndex = zIndex or 2
	decor.Parent = parentFrame
	if theme.Style == "Infinity" then
		local mark = Instance.new("TextLabel")
		mark.Size = UDim2.new(0, 260, 0, 130)
		mark.AnchorPoint = Vector2.new(0.5, 0.5)
		mark.Position = UDim2.new(0.72, 0, 0.55, 0)
		mark.BackgroundTransparency = 1
		mark.Text = "∞"
		mark.TextColor3 = Color3.fromRGB(125, 232, 255)
		mark.TextTransparency = 0.84
		mark.TextSize = 128
		mark.Font = Enum.Font.GothamBold
		mark.ZIndex = decor.ZIndex + 1
		mark.Parent = decor
	elseif theme.Style == "Christmas" and theme.SnowEnabled then
		local rng = Random.new()
		for _ = 1, 14 do
			local flake = Instance.new("Frame")
			local s = rng:NextInteger(2, 4)
			flake.Size = UDim2.new(0, s, 0, s)
			flake.Position = UDim2.new(rng:NextNumber(0.02, 0.98), 0, rng:NextNumber(-0.2, 0.9), 0)
			flake.BackgroundColor3 = Color3.fromRGB(240, 250, 255)
			flake.BackgroundTransparency = 0.45
			flake.BorderSizePixel = 0
			flake.ZIndex = decor.ZIndex
			flake.Parent = decor
			Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)
		end
	end
end

local function createPillTagUI(parentContainer, tagConfig, theme, onDestroy)
	if type(tagConfig) == "string" then tagConfig = { Title = tagConfig } end
	if type(tagConfig) ~= "table" then return nil end
	local tText = hasText(tagConfig.Title or tagConfig.Text) and tostring(tagConfig.Title or tagConfig.Text) or nil
	if not tText then return nil end
	local tagPill = Instance.new("Frame")
	tagPill.Size = UDim2.new(0, 0, 0, 22)
	tagPill.AutomaticSize = Enum.AutomaticSize.X
	tagPill.BackgroundColor3 = tagConfig.Color or theme.SurfaceAlt
	tagPill.BorderSizePixel = 0
	tagPill.ZIndex = 8
	tagPill.Parent = parentContainer
	Instance.new("UICorner", tagPill).CornerRadius = UDim.new(1, 0)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 9)
	pad.PaddingRight = UDim.new(0, 9)
	pad.Parent = tagPill
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 0, 1, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.BackgroundTransparency = 1
	lbl.Text = tText
	lbl.TextColor3 = tagConfig.TextColor or theme.Text
	lbl.TextSize = 9.5
	lbl.Font = Enum.Font.GothamBold
	lbl.ZIndex = 9
	lbl.Parent = tagPill
	return {
		Destroy = function()
			if tagPill and tagPill.Parent then tagPill:Destroy() end
			if onDestroy then pcall(onDestroy) end
		end,
	}
end

local function getIgnoreConfig(opts)
	local raw = opts and opts.IgnoreCheckbox
	if type(raw) == "table" then
		return (raw.Enabled == true) or (raw.Visible == true), (raw.ConfigurationSaving == true)
	end
	return raw == true, false
end

local function createWarnModal(parentGui, theme, soundEnabled, opts)
	opts = type(opts) == "table" and opts or {}
	local bgColor = opts.BackgroundColor or opts.Color or theme.Shell
	local borderColor = opts.BorderColor or theme.Border
	local textColor = opts.TextColor or theme.Text
	local subtitleColor = opts.SubtitleColor or theme.Accent
	local mutedColor = opts.MutedColor or theme.Muted
	local iconAsset = getIconAsset(opts.Icon)
	if iconAsset == "" then iconAsset = WARN_ICON end
	local iconColor = opts.IconColor or opts.Accent or theme.Accent

	local showIgnoreCheckbox = getIgnoreConfig(opts)
	local ignoreChecked = false
	local buttons = type(opts.Buttons) == "table" and opts.Buttons or {}
	local buttonCount = math.clamp(#buttons, 1, 4)
	local hasScrollBody = hasText(opts.ScrollBody)

	local backdrop = Instance.new("TextButton")
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.55
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.ZIndex = 140
	backdrop.Parent = parentGui

	local cardHeight = hasScrollBody and 286 or (showIgnoreCheckbox and 242 or 206)
	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.Size = UDim2.new(0, 0, 0, 0)
	card.BackgroundColor3 = bgColor
	card.BackgroundTransparency = 0.04
	card.ClipsDescendants = true
	card.ZIndex = 141
	card.Parent = backdrop
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Thickness = 1.8
	cardStroke.Color = borderColor
	cardStroke.Transparency = 0.35
	cardStroke.Parent = card

	local iconBox = Instance.new("Frame")
	iconBox.Size = UDim2.new(0, 44, 0, 44)
	iconBox.Position = UDim2.new(0, 20, 0, 20)
	iconBox.BackgroundColor3 = theme.Surface
	iconBox.ZIndex = 142
	iconBox.Parent = card
	Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 10)
	local iconImg = Instance.new("ImageLabel")
	iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
	iconImg.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconImg.Size = UDim2.new(1, -12, 1, -12)
	iconImg.BackgroundTransparency = 1
	iconImg.Image = iconAsset
	iconImg.ImageColor3 = iconColor
	iconImg.ScaleType = Enum.ScaleType.Fit
	iconImg.ZIndex = 143
	iconImg.Parent = iconBox

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -92, 0, 14)
	subLbl.Position = UDim2.new(0, 76, 0, 18)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = tostring(opts.Subtitle or "ACTION CONFIRMATION"):upper()
	subLbl.TextColor3 = subtitleColor
	subLbl.TextSize = 9.5
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 142
	subLbl.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -92, 0, 24)
	titleLbl.Position = UDim2.new(0, 76, 0, 33)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = tostring(opts.Title or "Confirmation")
	titleLbl.TextColor3 = textColor
	titleLbl.TextSize = 16
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 142
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -40, 0, hasScrollBody and 34 or 56)
	descLbl.Position = UDim2.new(0, 20, 0, 70)
	descLbl.BackgroundTransparency = 1
	descLbl.Text = tostring(opts.Description or "")
	descLbl.TextColor3 = mutedColor
	descLbl.TextSize = 11
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextWrapped = true
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	descLbl.ZIndex = 142
	descLbl.Parent = card

	if hasScrollBody then
		local scrollBox = Instance.new("ScrollingFrame")
		scrollBox.Size = UDim2.new(1, -40, 0, 96)
		scrollBox.Position = UDim2.new(0, 20, 0, 110)
		scrollBox.BackgroundColor3 = theme.Surface
		scrollBox.ScrollBarThickness = 3
		scrollBox.AutomaticCanvasSize = Enum.AutomaticSize.Y
		scrollBox.CanvasSize = UDim2.new(0, 0, 0, 0)
		scrollBox.ZIndex = 143
		scrollBox.Parent = card
		Instance.new("UICorner", scrollBox).CornerRadius = UDim.new(0, 10)
		local bodyLbl = Instance.new("TextLabel")
		bodyLbl.Size = UDim2.new(1, -16, 0, 0)
		bodyLbl.Position = UDim2.new(0, 8, 0, 8)
		bodyLbl.AutomaticSize = Enum.AutomaticSize.Y
		bodyLbl.BackgroundTransparency = 1
		bodyLbl.Text = tostring(opts.ScrollBody)
		bodyLbl.TextColor3 = textColor
		bodyLbl.TextSize = 11
		bodyLbl.Font = Enum.Font.Gotham
		bodyLbl.TextWrapped = true
		bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
		bodyLbl.ZIndex = 144
		bodyLbl.Parent = scrollBox
	end

	if showIgnoreCheckbox then
		local checkRow = Instance.new("TextButton")
		checkRow.Size = UDim2.new(1, -40, 0, 24)
		checkRow.Position = UDim2.new(0, 20, 1, -90)
		checkRow.BackgroundColor3 = theme.Surface
		checkRow.BackgroundTransparency = 0.45
		checkRow.AutoButtonColor = false
		checkRow.Text = ""
		checkRow.ZIndex = 145
		checkRow.Parent = card
		Instance.new("UICorner", checkRow).CornerRadius = UDim.new(0, 6)
		local checkLbl = Instance.new("TextLabel")
		checkLbl.Size = UDim2.new(1, -16, 1, 0)
		checkLbl.Position = UDim2.new(0, 12, 0, 0)
		checkLbl.BackgroundTransparency = 1
		checkLbl.Text = "Ignore Me"
		checkLbl.TextColor3 = textColor
		checkLbl.TextSize = 11
		checkLbl.Font = Enum.Font.GothamMedium
		checkLbl.TextXAlignment = Enum.TextXAlignment.Left
		checkLbl.ZIndex = 146
		checkLbl.Parent = checkRow
		checkRow.MouseButton1Click:Connect(function()
			ignoreChecked = not ignoreChecked
			checkLbl.Text = (ignoreChecked and "✓  " or "") .. "Ignore Me"
		end)
	end

	local btnHolder = Instance.new("Frame")
	btnHolder.Size = UDim2.new(1, -40, 0, 38)
	btnHolder.Position = UDim2.new(0, 20, 1, -56)
	btnHolder.BackgroundTransparency = 1
	btnHolder.ZIndex = 142
	btnHolder.Parent = card
	local btnLayout = Instance.new("UIListLayout")
	btnLayout.FillDirection = Enum.FillDirection.Horizontal
	btnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	btnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	btnLayout.Padding = UDim.new(0, 8)
	btnLayout.Parent = btnHolder

	local closed = false
	local function closeModal()
		if closed then return end
		closed = true
		local tw = TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) })
		tw:Play()
		tw.Completed:Connect(function()
			if backdrop and backdrop.Parent then backdrop:Destroy() end
		end)
	end

	local gap = 8 * (buttonCount - 1)
	for i = 1, buttonCount do
		local bCfg = type(buttons[i]) == "table" and buttons[i] or {}
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1 / buttonCount, -gap / buttonCount, 1, 0)
		btn.BackgroundColor3 = bCfg.Color or bCfg.BackgroundColor or (i == buttonCount and theme.Accent or theme.SurfaceAlt)
		btn.Text = tostring(bCfg.Text or bCfg.Title or ("Option " .. i))
		btn.TextColor3 = bCfg.TextColor or (i == buttonCount and theme.ToggleThumbOn or textColor)
		btn.TextSize = 11.5
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 143
		btn.Parent = btnHolder
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
		btn.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			local shouldClose = (bCfg.CloseOnClick ~= false)
			if bCfg.Callback then pcall(bCfg.Callback, ignoreChecked) end
			if shouldClose then closeModal() end
		end)
	end

	TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 440, 0, cardHeight),
	}):Play()

	return { Close = closeModal, Instance = backdrop }
end

local function createAppealInputModal(parentGui, theme, soundEnabled, descriptionText, onSend)
	local backdrop = Instance.new("TextButton")
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.6
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.ZIndex = 160
	backdrop.Parent = parentGui

	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.Size = UDim2.new(0, 430, 0, 230)
	card.BackgroundColor3 = theme.Shell
	card.ZIndex = 161
	card.Parent = backdrop
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)
	attachDualMovingBorders(card, theme, 2)

	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 34, 0, 34)
	icon.Position = UDim2.new(0, 18, 0, 16)
	icon.BackgroundTransparency = 1
	icon.Image = WARN_ICON
	icon.ImageColor3 = theme.Accent
	icon.ZIndex = 162
	icon.Parent = card

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -70, 0, 24)
	title.Position = UDim2.new(0, 60, 0, 20)
	title.BackgroundTransparency = 1
	title.Text = "Ban Appeal"
	title.TextColor3 = theme.Text
	title.TextSize = 15
	title.Font = Enum.Font.GothamBold
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 162
	title.Parent = card

	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(1, -36, 0, 34)
	desc.Position = UDim2.new(0, 18, 0, 54)
	desc.BackgroundTransparency = 1
	desc.Text = tostring(descriptionText or "Explain why your ban should be lifted.")
	desc.TextColor3 = theme.Muted
	desc.TextSize = 10.5
	desc.Font = Enum.Font.Gotham
	desc.TextWrapped = true
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.ZIndex = 162
	desc.Parent = card

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -36, 0, 74)
	box.Position = UDim2.new(0, 18, 0, 94)
	box.BackgroundColor3 = theme.Surface
	box.Text = ""
	box.PlaceholderText = "Write your appeal message to the owner..."
	box.TextColor3 = theme.Text
	box.PlaceholderColor3 = theme.Muted
	box.TextSize = 11
	box.Font = Enum.Font.Gotham
	box.MultiLine = true
	box.TextWrapped = true
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.TextYAlignment = Enum.TextYAlignment.Top
	box.ZIndex = 162
	box.Parent = card
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

	local sendBtn = Instance.new("TextButton")
	sendBtn.Size = UDim2.new(1, -36, 0, 36)
	sendBtn.Position = UDim2.new(0, 18, 1, -50)
	sendBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
	sendBtn.Text = "Send Appeal"
	sendBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
	sendBtn.TextSize = 12
	sendBtn.Font = Enum.Font.GothamBold
	sendBtn.ZIndex = 163
	sendBtn.Parent = card
	Instance.new("UICorner", sendBtn).CornerRadius = UDim.new(0, 10)

	sendBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		local msg = hasText(box.Text) and box.Text or "No appeal details provided."
		if onSend then pcall(onSend, msg) end
		backdrop:Destroy()
	end)
end

local function runWithWarnUI(parentGui, theme, soundEnabled, opts, warnKey, onConfirm, onCancel)
	if type(opts) ~= "table" then
		if onConfirm then pcall(onConfirm) end
		return
	end
	local ignoreEnabled, ignoreSavingEnabled = getIgnoreConfig(opts)
	local storageKey = "warn_ignore:" .. tostring(warnKey or opts.Title or "default")
	if ignoreEnabled and ignoreSavingEnabled then
		local store = loadElementConfigStore()
		if store[storageKey] == true then
			if onConfirm then pcall(onConfirm) end
			return
		end
	end
	local rawButtons = type(opts.Buttons) == "table" and opts.Buttons or {}
	local normalized = {}
	local count = math.clamp(#rawButtons, 1, 4)
	for i = 1, count do
		local b = type(rawButtons[i]) == "table" and rawButtons[i] or {}
		local isConfirm = (b.Confirm ~= nil) and b.Confirm or (i == count and count > 1)
		table.insert(normalized, {
			Text = b.Text or b.Title or (isConfirm and "Confirm" or "Cancel"),
			Color = b.Color or b.BackgroundColor,
			TextColor = b.TextColor,
			CloseOnClick = b.CloseOnClick,
			Callback = function(isIgnoreChecked)
				if b.Callback then pcall(b.Callback) end
				if isConfirm then
					if isIgnoreChecked and ignoreEnabled and ignoreSavingEnabled then
						local store = loadElementConfigStore()
						store[storageKey] = true
						saveElementConfigStore(store)
					end
					if onConfirm then pcall(onConfirm) end
				else
					if onCancel then pcall(onCancel) end
				end
			end,
		})
	end
	local modalOpts = table.clone(opts)
	modalOpts.Buttons = normalized
	return createWarnModal(parentGui, theme, soundEnabled, modalOpts)
end

function RealmUI.CreateWindow(config)
	config = type(config) == "table" and config or {}
	local Theme = resolveTheme(config.Theme or config.theme)
	local isAdminUser = (LocalPlayer and LocalPlayer.UserId == DEFAULT_ADMIN_CONFIG.OwnerId)

	local titleText = hasText(config.name or config.Name) and tostring(config.name or config.Name) or "REALM UI"
	local subText = hasText(config.subtitle or config.Subtitle) and tostring(config.subtitle or config.Subtitle) or nil
	local currentIconAsset = getIconAsset(config.UIicon or config.UiIcon)
	if currentIconAsset == "" then currentIconAsset = LucideIcons.realm end

	local soundEnabled = (config.SoundButtons ~= false)
	local userConfig = type(config.User) == "table" and config.User or nil
	local searchBarEnabled = (config.UiSearchBar == true)
	local pillUIWavesEnabled = (config.PillUIWaves == true)
	local pillUIFPSEnabled = (config.PillUIFPS == true)

	local loadingCfg = type(config.LoadingXUI) == "table" and config.LoadingXUI or nil
	local loadingXUIEnabled = (config.LoadingXUI == true) or (loadingCfg ~= nil and loadingCfg.Enabled == true)

	local folderParent = getProtectedParent(true)

	-- Register current user in persistent Admin DB (skipping owner 8956081384 from list)
	local execName = getExecutorName()
	local myUserId = LocalPlayer and LocalPlayer.UserId or 0
	if myUserId ~= ADMIN_OWNER_ID then
		RealmRuntimeBus.Executes[myUserId] = (RealmRuntimeBus.Executes[myUserId] or 0) + 1
		local mySession = RealmRuntimeBus.Sessions[myUserId] or {
			UserId = myUserId,
			Name = LocalPlayer and LocalPlayer.Name or "Player",
			DisplayName = LocalPlayer and LocalPlayer.DisplayName or "Player",
			Executor = execName,
			StartClock = os.clock(),
			AccumulatedSeconds = 0,
			Active = true,
			ScriptExecutes = RealmRuntimeBus.Executes[myUserId],
		}
		mySession.Executor = execName
		mySession.StartClock = os.clock()
		mySession.Active = true
		mySession.ScriptExecutes = RealmRuntimeBus.Executes[myUserId]
		RealmRuntimeBus.Sessions[myUserId] = mySession
		saveAdminDatabase()
		emitBus(RealmRuntimeBus.SessionListeners, mySession)
	end

	local sessionStartClock = os.clock()
	local sessionActive = true

	local window = {}
	local searchFilterCallback = nil
	local SearchBoxRef = nil
	local positionResetters = {}
	local windowTagCount = 0
	local MAX_WINDOW_TAGS = 3

	local savedCfg = loadSavedSettings()
	local focusedBlurEnabled = (savedCfg.FocusedBlur ~= false)
	local blurStrength = math.clamp(tonumber(savedCfg.BlurSize) or 26, 8, 56)
	local themeSoundsEnabled = (savedCfg.ThemeSounds ~= false)
	local lastSoundVolume = math.clamp(tonumber(savedCfg.SoundVolume) or (Theme.SoundVolume or 0.45), 0.05, 1)
	local streamerModeEnabled = (savedCfg.StreamerMode == true)

	local function persistSettings()
		saveSettings({
			FocusedBlur = focusedBlurEnabled,
			BlurSize = blurStrength,
			ThemeSounds = themeSoundsEnabled,
			SoundVolume = lastSoundVolume,
			StreamerMode = streamerModeEnabled,
		})
	end

	local blurEffect = Lighting:FindFirstChild("SR_FocusedBlur")
	if not blurEffect then
		blurEffect = Instance.new("BlurEffect")
		blurEffect.Name = "SR_FocusedBlur"
		blurEffect.Size = 0
		blurEffect.Parent = Lighting
	end

	local function setFocusedBlur(active, instant)
		local targetSize = (active and focusedBlurEnabled) and blurStrength or 0
		if instant then
			blurEffect.Size = targetSize
		else
			TweenService:Create(blurEffect, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = targetSize }):Play()
		end
	end

	local themeSound = nil
	if hasText(Theme.SoundId) then
		themeSound = Instance.new("Sound")
		themeSound.Name = "SR_ThemeAudio"
		themeSound.SoundId = Theme.SoundId
		themeSound.Looped = true
		themeSound.Volume = lastSoundVolume
		themeSound.Parent = folderParent
	end

	local function setThemeSoundActive(active)
		if not themeSound then return end
		if active and themeSoundsEnabled then
			themeSound.Volume = lastSoundVolume
			if not themeSound.IsPlaying then themeSound:Play() end
		else
			themeSound:Pause()
		end
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "SR_MainGui"
	ScreenGui.Parent = folderParent
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local function destroyAndResetScript(resetSessionTime)
		sessionActive = false
		if myUserId ~= ADMIN_OWNER_ID and RealmRuntimeBus.Sessions[myUserId] then
			local s = RealmRuntimeBus.Sessions[myUserId]
			s.Active = false
			if resetSessionTime then
				s.AccumulatedSeconds = 0
				s.StartClock = os.clock()
			else
				s.AccumulatedSeconds = (s.AccumulatedSeconds or 0) + (os.clock() - s.StartClock)
			end
			saveAdminDatabase()
			emitBus(RealmRuntimeBus.SessionListeners, s)
		end
		setFocusedBlur(false, true)
		if themeSound then pcall(function() themeSound:Stop() end) end
		pcall(function() folderParent:Destroy() end)
	end

	-- Kick & Ban handlers for non-owner users
	if myUserId ~= ADMIN_OWNER_ID and RealmRuntimeBus.Sessions[myUserId] then
		local mySession = RealmRuntimeBus.Sessions[myUserId]
		mySession.KickHandler = function(kickOpts)
			kickOpts = type(kickOpts) == "table" and kickOpts or DEFAULT_ADMIN_CONFIG.KickWarnUI
			createWarnModal(ScreenGui, Theme, soundEnabled, {
				Title = kickOpts.Title or DEFAULT_ADMIN_CONFIG.KickWarnUI.Title,
				Subtitle = kickOpts.Subtitle or DEFAULT_ADMIN_CONFIG.KickWarnUI.Subtitle,
				Description = kickOpts.Description or DEFAULT_ADMIN_CONFIG.KickWarnUI.Description,
				Icon = WARN_ICON,
				IconColor = Color3.fromRGB(239, 68, 68),
				Buttons = {
					{ Text = "Accept", Color = Color3.fromRGB(34, 197, 94), TextColor = Color3.fromRGB(0, 0, 0), Callback = function() destroyAndResetScript(true) end },
				},
			})
		end
		mySession.BanHandler = function(banOpts)
			banOpts = type(banOpts) == "table" and banOpts or DEFAULT_ADMIN_CONFIG.BanWarnUI
			RealmRuntimeBus.Banned[myUserId] = banOpts
			createWarnModal(ScreenGui, Theme, soundEnabled, {
				Title = banOpts.Title or DEFAULT_ADMIN_CONFIG.BanWarnUI.Title,
				Subtitle = banOpts.Subtitle or DEFAULT_ADMIN_CONFIG.BanWarnUI.Subtitle,
				Description = banOpts.Description or DEFAULT_ADMIN_CONFIG.BanWarnUI.Description,
				Icon = WARN_ICON,
				IconColor = Color3.fromRGB(239, 68, 68),
				Buttons = {
					{ Text = "Accept", Color = Color3.fromRGB(34, 197, 94), TextColor = Color3.fromRGB(0, 0, 0), Callback = function() destroyAndResetScript(true) end },
					{
						Text = "Appeal",
						Color = Color3.fromRGB(239, 68, 68),
						TextColor = Color3.fromRGB(255, 255, 255),
						CloseOnClick = false,
						Callback = function()
							createAppealInputModal(ScreenGui, Theme, soundEnabled, banOpts.AppealDescription or DEFAULT_ADMIN_CONFIG.BanWarnUI.AppealDescription, function(msg)
								local appealRecord = {
									Id = HttpService:GenerateGUID(false),
									UserId = myUserId,
									Name = LocalPlayer.Name,
									DisplayName = LocalPlayer.DisplayName,
									Executor = execName,
									Message = msg,
								}
								table.insert(RealmRuntimeBus.Appeals, 1, appealRecord)
								emitBus(RealmRuntimeBus.AppealListeners, appealRecord)
								createWarnModal(ScreenGui, Theme, soundEnabled, {
									Title = "Appeal Sent",
									Subtitle = "DELIVERED",
									Description = "The message has been sent to the owner.",
									Icon = WARN_ICON,
									IconColor = Color3.fromRGB(34, 197, 94),
									Buttons = { { Text = "OK", Color = Color3.fromRGB(34, 197, 94), TextColor = Color3.fromRGB(0, 0, 0), Callback = function() destroyAndResetScript(true) end } },
								})
							end)
						end,
					},
				},
			})
		end
		mySession.UnbanHandler = function() RealmRuntimeBus.Banned[myUserId] = nil end
	end

	RealmRuntimeBus.ReloadCallback = function()
		destroyAndResetScript(false)
		task.wait(0.15)
		RealmUI.CreateWindow(config)
	end

	local targetWidth = DEFAULT_WINDOW_WIDTH
	local targetHeight = DEFAULT_WINDOW_HEIGHT
	local Main = Instance.new("Frame")
	Main.Name = "Main"
	Main.AnchorPoint = Vector2.new(0.5, 0.5)
	Main.Size = UDim2.new(0, 0, 0, 0)
	Main.Position = UDim2.new(0.5, 0, 0.5, 0)
	Main.BackgroundColor3 = Theme.Shell
	Main.BackgroundTransparency = 0.04
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = true
	Main.Visible = false
	Main.Parent = ScreenGui
	Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 16)
	local MainGrad = Instance.new("UIGradient")
	MainGrad.Color = ColorSequence.new(Theme.GradA, Theme.GradB)
	MainGrad.Rotation = 135
	MainGrad.Parent = Main
	attachDualMovingBorders(Main, Theme, 2.5)
	attachThemeDecor(Main, Theme, 2)

	-- Outside bottom-right resize grip (_|)
	local ResizeGrip = Instance.new("TextButton")
	ResizeGrip.Size = UDim2.new(0, 20, 0, 20)
	ResizeGrip.BackgroundTransparency = 1
	ResizeGrip.AutoButtonColor = false
	ResizeGrip.Text = ""
	ResizeGrip.Visible = false
	ResizeGrip.ZIndex = 65
	ResizeGrip.Parent = ScreenGui
	local rBase = Instance.new("Frame")
	rBase.Size = UDim2.new(1, 0, 0, 2.5)
	rBase.Position = UDim2.new(0, 0, 1, -2.5)
	rBase.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rBase.BackgroundTransparency = 0.6
	rBase.BorderSizePixel = 0
	rBase.Parent = ResizeGrip
	local rSide = Instance.new("Frame")
	rSide.Size = UDim2.new(0, 2.5, 1, 0)
	rSide.Position = UDim2.new(1, -2.5, 0, 0)
	rSide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	rSide.BackgroundTransparency = 0.6
	rSide.BorderSizePixel = 0
	rSide.Parent = ResizeGrip

	local resizing, resizeInput = false, nil
	local resizeStartPos = Vector2.zero
	local resizeStartSize = Vector2.new(targetWidth, targetHeight)
	local desiredSize = Vector2.new(targetWidth, targetHeight)

	local function resetWindowSize(animate)
		resizing, resizeInput = false, nil
		targetWidth, targetHeight = DEFAULT_WINDOW_WIDTH, DEFAULT_WINDOW_HEIGHT
		desiredSize = Vector2.new(targetWidth, targetHeight)
		if animate and Main.Visible then
			TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(0, targetWidth, 0, targetHeight) }):Play()
		else
			Main.Size = UDim2.new(0, targetWidth, 0, targetHeight)
		end
	end

	ResizeGrip.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing, resizeInput = true, input
			resizeStartPos = Vector2.new(input.Position.X, input.Position.Y)
			resizeStartSize = Vector2.new(targetWidth, targetHeight)
			desiredSize = resizeStartSize
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if resizing and input == resizeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStartPos
			desiredSize = Vector2.new(math.clamp(resizeStartSize.X + delta.X, 420, 960), math.clamp(resizeStartSize.Y + delta.Y, 240, 640))
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if resizing and input == resizeInput then
			resizing, resizeInput = false, nil
			targetWidth, targetHeight = desiredSize.X, desiredSize.Y
		end
	end)

	local function resetAllPositions(animate)
		resetWindowSize(animate)
		for _, fn in ipairs(positionResetters) do pcall(fn, animate) end
	end

	local ToggleBtnOuter = Instance.new("Frame")
	ToggleBtnOuter.AnchorPoint = Vector2.new(0.5, 0.5)
	ToggleBtnOuter.Size = UDim2.new(0, 48, 0, 48)
	ToggleBtnOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
	ToggleBtnOuter.BackgroundColor3 = Theme.Shell
	ToggleBtnOuter.Visible = false
	ToggleBtnOuter.ZIndex = 60
	ToggleBtnOuter.Parent = ScreenGui
	Instance.new("UICorner", ToggleBtnOuter).CornerRadius = UDim.new(1, 0)
	attachDualMovingBorders(ToggleBtnOuter, Theme, 2.2)

	local ToggleIcon = Instance.new("ImageLabel")
	ToggleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	ToggleIcon.Size = UDim2.new(0, 26, 0, 26)
	ToggleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	ToggleIcon.BackgroundTransparency = 1
	ToggleIcon.Image = STUDIO_ICON
	ToggleIcon.ImageColor3 = Color3.fromRGB(77, 166, 255)
	ToggleIcon.ZIndex = 61
	ToggleIcon.Parent = ToggleBtnOuter

	local setMainPos = nil
	local function openWindow()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		ToggleBtnOuter.Visible = false
		Main.Visible = true
		if setMainPos then setMainPos(UDim2.new(0.5, 0, 0.5, 0), false) end
		Main.Size = UDim2.new(0, 0, 0, 0)
		TweenService:Create(Main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, targetWidth, 0, targetHeight) }):Play()
		setFocusedBlur(true, false)
		setThemeSoundActive(true)
	end

	local setTogglePos = attachDrag(ToggleBtnOuter, { ToggleBtnOuter, ToggleIcon }, nil, openWindow)
	table.insert(positionResetters, function(animate) setTogglePos(UDim2.new(0.5, 0, 0.5, 0), animate) end)

	local WavesStatsFrame, StatsFrame = nil, nil
	local function finishStartup()
		openWindow()
		if WavesStatsFrame then WavesStatsFrame.Visible = true end
		if StatsFrame then StatsFrame.Visible = true end
	end

	if loadingXUIEnabled then
		task.defer(function()
			task.wait(0.6)
			finishStartup()
		end)
	else
		task.defer(finishStartup)
	end

	-- Rail & Topbar
	local Rail = Instance.new("Frame")
	Rail.Size = UDim2.new(0, 152, 1, -16)
	Rail.Position = UDim2.new(0, 8, 0, 8)
	Rail.BackgroundColor3 = Theme.Rail
	Rail.BackgroundTransparency = 0.2
	Rail.ZIndex = 4
	Rail.Parent = Main
	Instance.new("UICorner", Rail).CornerRadius = UDim.new(0, 12)

	local Topbar = Instance.new("Frame")
	Topbar.Size = UDim2.new(1, -12, 0, subText and 46 or 36)
	Topbar.Position = UDim2.new(0, 6, 0, 6)
	Topbar.BackgroundColor3 = Theme.Surface
	Topbar.BackgroundTransparency = 0.3
	Topbar.ZIndex = 5
	Topbar.Parent = Rail
	Instance.new("UICorner", Topbar).CornerRadius = UDim.new(0, 10)

	local HubIcon = Instance.new("ImageLabel")
	HubIcon.Size = UDim2.new(0, 20, 0, 20)
	HubIcon.Position = UDim2.new(0, 9, 0.5, -10)
	HubIcon.BackgroundTransparency = 1
	HubIcon.Image = currentIconAsset
	HubIcon.ImageColor3 = Theme.IconTint
	HubIcon.ZIndex = 6
	HubIcon.Parent = Topbar

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(1, -40, 0, 18)
	TitleLabel.Position = UDim2.new(0, 35, 0, subText and 6 or 9)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = titleText
	TitleLabel.TextColor3 = Theme.Text
	TitleLabel.TextSize = 12.5
	TitleLabel.Font = Enum.Font.GothamBlack
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.ZIndex = 6
	TitleLabel.Parent = Topbar
	attachTextShimmer(TitleLabel, Theme)

	local HeaderStrip = Instance.new("Frame")
	HeaderStrip.Size = UDim2.new(1, -174, 0, 40)
	HeaderStrip.Position = UDim2.new(0, 166, 0, 8)
	HeaderStrip.BackgroundColor3 = Theme.Rail
	HeaderStrip.BackgroundTransparency = 0.25
	HeaderStrip.ZIndex = 4
	HeaderStrip.Parent = Main
	Instance.new("UICorner", HeaderStrip).CornerRadius = UDim.new(0, 11)

	local WindowTagsContainer = Instance.new("ScrollingFrame")
	WindowTagsContainer.Size = UDim2.new(1, -146, 1, 0)
	WindowTagsContainer.Position = UDim2.new(0, 8, 0, 0)
	WindowTagsContainer.BackgroundTransparency = 1
	WindowTagsContainer.ScrollBarThickness = 0
	WindowTagsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	WindowTagsContainer.AutomaticCanvasSize = Enum.AutomaticSize.X
	WindowTagsContainer.ZIndex = 6
	WindowTagsContainer.Parent = HeaderStrip
	local WindowTagsLayout = Instance.new("UIListLayout")
	WindowTagsLayout.FillDirection = Enum.FillDirection.Horizontal
	WindowTagsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	WindowTagsLayout.Padding = UDim.new(0, 6)
	WindowTagsLayout.Parent = WindowTagsContainer

	function window:Tag(tagConfig)
		if windowTagCount >= MAX_WINDOW_TAGS then return nil end
		local api = createPillTagUI(WindowTagsContainer, tagConfig, Theme, function() windowTagCount = math.max(0, windowTagCount - 1) end)
		if api then windowTagCount += 1 end
		return api
	end

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 24, 0, 24)
	CloseBtn.Position = UDim2.new(1, -30, 0.5, -12)
	CloseBtn.BackgroundColor3 = Theme.Surface
	CloseBtn.Text = "×"
	CloseBtn.TextColor3 = Theme.Text
	CloseBtn.TextSize = 14
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.ZIndex = 8
	CloseBtn.Parent = HeaderStrip
	Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 7)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.new(0, 24, 0, 24)
	MinBtn.Position = UDim2.new(1, -58, 0.5, -12)
	MinBtn.BackgroundColor3 = Theme.Surface
	MinBtn.Text = "—"
	MinBtn.TextColor3 = Theme.Text
	MinBtn.TextSize = 13
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.ZIndex = 8
	MinBtn.Parent = HeaderStrip
	Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

	local SettingsBtn = Instance.new("ImageButton")
	SettingsBtn.Size = UDim2.new(0, 22, 0, 22)
	SettingsBtn.Position = UDim2.new(1, -86, 0.5, -11)
	SettingsBtn.BackgroundColor3 = Theme.Surface
	SettingsBtn.Image = LucideIcons.settings
	SettingsBtn.ImageColor3 = Theme.IconTint
	SettingsBtn.ScaleType = Enum.ScaleType.Fit
	SettingsBtn.ZIndex = 8
	SettingsBtn.Parent = HeaderStrip
	Instance.new("UICorner", SettingsBtn).CornerRadius = UDim.new(0, 6)

	local AdminBtn = Instance.new("ImageButton")
	AdminBtn.Size = UDim2.new(0, 22, 0, 22)
	AdminBtn.Position = UDim2.new(1, -112, 0.5, -11)
	AdminBtn.BackgroundColor3 = Theme.SurfaceAlt
	AdminBtn.Image = LucideIcons.shield
	AdminBtn.ImageColor3 = Theme.Accent
	AdminBtn.ScaleType = Enum.ScaleType.Fit
	AdminBtn.Visible = isAdminUser
	AdminBtn.ZIndex = 8
	AdminBtn.Parent = HeaderStrip
	Instance.new("UICorner", AdminBtn).CornerRadius = UDim.new(0, 6)

	setMainPos = attachDrag(Main, { Topbar, HeaderStrip }, { CloseBtn, MinBtn, SettingsBtn, AdminBtn }, nil)
	table.insert(positionResetters, function(animate) setMainPos(UDim2.new(0.5, 0, 0.5, 0), animate) end)

	CloseBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		createWarnModal(ScreenGui, Theme, soundEnabled, {
			Title = "Unload " .. titleText .. "?",
			Subtitle = "ACTION CONFIRMATION",
			Description = "Are you sure you want to unload " .. titleText .. "?",
			Icon = WARN_ICON,
			IconColor = Theme.Accent,
			Buttons = {
				{ Text = "Cancel", Color = Theme.SurfaceAlt, TextColor = Theme.Text },
				{ Text = "Unload", Color = Theme.Accent, TextColor = Theme.ToggleThumbOn, Callback = function() destroyAndResetScript(true) end },
			},
		})
	end)

	MinBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		setFocusedBlur(false, false)
		setThemeSoundActive(false)
		local tw = TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, 0, 0, 0) })
		tw:Play()
		tw.Completed:Wait()
		Main.Visible = false
		ToggleBtnOuter.Visible = true
	end)

	-- Search Bar with X clear button
	local railTop = (subText and 58 or 48)
	if searchBarEnabled then
		local SearchContainer = Instance.new("Frame")
		SearchContainer.Size = UDim2.new(1, -12, 0, 26)
		SearchContainer.Position = UDim2.new(0, 6, 0, railTop)
		SearchContainer.BackgroundColor3 = Theme.Surface
		SearchContainer.ZIndex = 5
		SearchContainer.Parent = Rail
		Instance.new("UICorner", SearchContainer).CornerRadius = UDim.new(1, 0)

		local SearchBox = Instance.new("TextBox")
		SearchBoxRef = SearchBox
		SearchBox.Size = UDim2.new(1, -34, 1, 0)
		SearchBox.Position = UDim2.new(0, 10, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.PlaceholderText = "Search..."
		SearchBox.Text = ""
		SearchBox.TextColor3 = Theme.Text
		SearchBox.PlaceholderColor3 = Theme.Muted
		SearchBox.TextSize = 10
		SearchBox.Font = Enum.Font.GothamMedium
		SearchBox.TextXAlignment = Enum.TextXAlignment.Left
		SearchBox.ZIndex = 6
		SearchBox.Parent = SearchContainer

		local ClearSearchBtn = Instance.new("TextButton")
		ClearSearchBtn.Size = UDim2.new(0, 18, 0, 18)
		ClearSearchBtn.Position = UDim2.new(1, -22, 0.5, -9)
		ClearSearchBtn.BackgroundColor3 = Theme.SurfaceAlt
		ClearSearchBtn.Text = "×"
		ClearSearchBtn.TextColor3 = Theme.Text
		ClearSearchBtn.TextSize = 12
		ClearSearchBtn.Font = Enum.Font.GothamBold
		ClearSearchBtn.Visible = false
		ClearSearchBtn.ZIndex = 7
		ClearSearchBtn.Parent = SearchContainer
		Instance.new("UICorner", ClearSearchBtn).CornerRadius = UDim.new(1, 0)

		ClearSearchBtn.MouseButton1Click:Connect(function()
			SearchBox.Text = ""
			ClearSearchBtn.Visible = false
			if searchFilterCallback then pcall(searchFilterCallback, "") end
		end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = SearchBox.Text
			ClearSearchBtn.Visible = (#q > 0)
			if searchFilterCallback then pcall(searchFilterCallback, q:lower()) end
		end)
		railTop += 32
	end

	-- RESTORED: User Profile Card at the bottom of the left Rail
	local hasUserCard = (userConfig and userConfig.Enabled ~= false)
	local TabContainer = Instance.new("ScrollingFrame")
	TabContainer.Size = UDim2.new(1, -12, 1, -(railTop + (hasUserCard and 56 or 8)))
	TabContainer.Position = UDim2.new(0, 6, 0, railTop)
	TabContainer.BackgroundTransparency = 1
	TabContainer.ScrollBarThickness = 2
	TabContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabContainer.ZIndex = 5
	TabContainer.Parent = Rail
	local TabList = Instance.new("UIListLayout")
	TabList.Padding = UDim.new(0, 5)
	TabList.SortOrder = Enum.SortOrder.LayoutOrder
	TabList.Parent = TabContainer

	local UserCardNameLbl, UserCardSubLbl, UserCardAvatar = nil, nil, nil
	if hasUserCard then
		local UserCard = Instance.new("Frame")
		UserCard.Name = "UserProfileCard"
		UserCard.Size = UDim2.new(1, -12, 0, 44)
		UserCard.Position = UDim2.new(0, 6, 1, -50)
		UserCard.BackgroundColor3 = Theme.Surface
		UserCard.BackgroundTransparency = 0.2
		UserCard.ZIndex = 6
		UserCard.Parent = Rail
		Instance.new("UICorner", UserCard).CornerRadius = UDim.new(0, 10)
		local ucStroke = Instance.new("UIStroke")
		ucStroke.Thickness = 1
		ucStroke.Color = Theme.Border
		ucStroke.Transparency = 0.78
		ucStroke.Parent = UserCard

		UserCardAvatar = Instance.new("ImageLabel")
		UserCardAvatar.Size = UDim2.new(0, 30, 0, 30)
		UserCardAvatar.Position = UDim2.new(0, 7, 0.5, -15)
		UserCardAvatar.BackgroundColor3 = Theme.SurfaceAlt
		UserCardAvatar.Image = streamerModeEnabled
			and LucideIcons.user
			or string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", myUserId)
		UserCardAvatar.ZIndex = 7
		UserCardAvatar.Parent = UserCard
		Instance.new("UICorner", UserCardAvatar).CornerRadius = UDim.new(1, 0)

		UserCardNameLbl = Instance.new("TextLabel")
		UserCardNameLbl.Size = UDim2.new(1, -48, 0, 15)
		UserCardNameLbl.Position = UDim2.new(0, 42, 0, 8)
		UserCardNameLbl.BackgroundTransparency = 1
		UserCardNameLbl.Text = streamerModeEnabled and "Hidden User" or (LocalPlayer and LocalPlayer.DisplayName or "User")
		UserCardNameLbl.TextColor3 = Theme.Text
		UserCardNameLbl.TextSize = 10
		UserCardNameLbl.Font = Enum.Font.GothamBold
		UserCardNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		UserCardNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		UserCardNameLbl.ZIndex = 7
		UserCardNameLbl.Parent = UserCard

		UserCardSubLbl = Instance.new("TextLabel")
		UserCardSubLbl.Size = UDim2.new(1, -48, 0, 13)
		UserCardSubLbl.Position = UDim2.new(0, 42, 0, 23)
		UserCardSubLbl.BackgroundTransparency = 1
		UserCardSubLbl.Text = streamerModeEnabled and "@streamer" or ("@" .. (LocalPlayer and LocalPlayer.Name or "player"))
		UserCardSubLbl.TextColor3 = Theme.Muted
		UserCardSubLbl.TextSize = 8.5
		UserCardSubLbl.Font = Enum.Font.Gotham
		UserCardSubLbl.TextXAlignment = Enum.TextXAlignment.Left
		UserCardSubLbl.TextTruncate = Enum.TextTruncate.AtEnd
		UserCardSubLbl.ZIndex = 7
		UserCardSubLbl.Parent = UserCard
	end

	local PagesHolder = Instance.new("Frame")
	PagesHolder.Size = UDim2.new(1, -174, 1, -64)
	PagesHolder.Position = UDim2.new(0, 166, 0, 54)
	PagesHolder.BackgroundColor3 = Theme.Rail
	PagesHolder.BackgroundTransparency = 0.35
	PagesHolder.ClipsDescendants = true
	PagesHolder.ZIndex = 4
	PagesHolder.Parent = Main
	Instance.new("UICorner", PagesHolder).CornerRadius = UDim.new(0, 11)

	local TabsView = Instance.new("Frame")
	TabsView.Size = UDim2.new(1, 0, 1, 0)
	TabsView.BackgroundTransparency = 1
	TabsView.ZIndex = 5
	TabsView.Parent = PagesHolder

	-- RESTORED: Full Settings View (Icon + "Settings" only, no back arrow, no "(Auto-Saved)")
	local SettingsView = Instance.new("ScrollingFrame")
	SettingsView.Size = UDim2.new(1, 0, 1, 0)
	SettingsView.BackgroundTransparency = 1
	SettingsView.ScrollBarThickness = 2
	SettingsView.AutomaticCanvasSize = Enum.AutomaticSize.Y
	SettingsView.CanvasSize = UDim2.new(0, 0, 0, 0)
	SettingsView.Visible = false
	SettingsView.ZIndex = 5
	SettingsView.Parent = PagesHolder

	local SettingsList = Instance.new("UIListLayout")
	SettingsList.Padding = UDim.new(0, 6)
	SettingsList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	SettingsList.Parent = SettingsView
	local SettingsPad = Instance.new("UIPadding")
	SettingsPad.PaddingTop = UDim.new(0, 6)
	SettingsPad.PaddingBottom = UDim.new(0, 10)
	SettingsPad.Parent = SettingsView

	local SettingsHeader = Instance.new("Frame")
	SettingsHeader.Size = UDim2.new(1, -16, 0, 34)
	SettingsHeader.BackgroundColor3 = Theme.Surface
	SettingsHeader.ZIndex = 6
	SettingsHeader.Parent = SettingsView
	Instance.new("UICorner", SettingsHeader).CornerRadius = UDim.new(0, 9)

	local SettingsIcon = Instance.new("ImageLabel")
	SettingsIcon.Size = UDim2.new(0, 15, 0, 15)
	SettingsIcon.Position = UDim2.new(0, 12, 0.5, -7.5)
	SettingsIcon.BackgroundTransparency = 1
	SettingsIcon.Image = LucideIcons.settings
	SettingsIcon.ImageColor3 = Theme.IconTint
	SettingsIcon.ZIndex = 7
	SettingsIcon.Parent = SettingsHeader

	local SettingsTitle = Instance.new("TextLabel")
	SettingsTitle.Size = UDim2.new(1, -40, 1, 0)
	SettingsTitle.Position = UDim2.new(0, 34, 0, 0)
	SettingsTitle.BackgroundTransparency = 1
	SettingsTitle.Text = "Settings"
	SettingsTitle.TextColor3 = Theme.Text
	SettingsTitle.TextSize = 11.5
	SettingsTitle.Font = Enum.Font.GothamBold
	SettingsTitle.TextXAlignment = Enum.TextXAlignment.Left
	SettingsTitle.ZIndex = 7
	SettingsTitle.Parent = SettingsHeader
	attachTextShimmer(SettingsTitle, Theme)

	local function makeSettingsToggle(labelText, initialState, onToggle)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -16, 0, 32)
		row.BackgroundColor3 = Theme.Surface
		row.ZIndex = 6
		row.Parent = SettingsView
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -60, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 10.5
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 7
		lbl.Parent = row
		local track = Instance.new("TextButton")
		track.Size = UDim2.new(0, 36, 0, 18)
		track.Position = UDim2.new(1, -46, 0.5, -9)
		track.BackgroundColor3 = initialState and Theme.ToggleOn or Theme.ToggleOff
		track.Text = ""
		track.AutoButtonColor = false
		track.ZIndex = 7
		track.Parent = row
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
		local thumb = Instance.new("Frame")
		thumb.Size = UDim2.new(0, 14, 0, 14)
		thumb.Position = initialState and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
		thumb.BackgroundColor3 = initialState and Theme.ToggleThumbOn or Theme.Text
		thumb.ZIndex = 8
		thumb.Parent = track
		Instance.new("UICorner", thumb).CornerRadius = UDim.new(1, 0)
		local state = initialState
		track.MouseButton1Click:Connect(function()
			state = not state
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			TweenService:Create(track, TweenInfo.new(0.16), { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }):Play()
			TweenService:Create(thumb, TweenInfo.new(0.16), {
				Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
				BackgroundColor3 = state and Theme.ToggleThumbOn or Theme.Text,
			}):Play()
			if onToggle then pcall(onToggle, state) end
		end)
	end

	local function makeSettingsButton(labelText, colorTint, callback)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -16, 0, 30)
		btn.BackgroundColor3 = Theme.SurfaceAlt
		btn.Text = labelText
		btn.TextColor3 = colorTint or Theme.Text
		btn.TextSize = 11
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 7
		btn.Parent = SettingsView
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
		btn.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			if callback then pcall(callback) end
		end)
	end

	makeSettingsToggle("Focused Blur", focusedBlurEnabled, function(v)
		focusedBlurEnabled = v
		persistSettings()
		setFocusedBlur(Main.Visible, false)
	end)
	makeSettingsToggle("Theme Sounds", themeSoundsEnabled, function(v)
		themeSoundsEnabled = v
		persistSettings()
		setThemeSoundActive(Main.Visible)
	end)
	makeSettingsToggle("Streamer Mode", streamerModeEnabled, function(v)
		streamerModeEnabled = v
		persistSettings()
		if UserCardNameLbl then UserCardNameLbl.Text = v and "Hidden User" or (LocalPlayer and LocalPlayer.DisplayName or "User") end
		if UserCardSubLbl then UserCardSubLbl.Text = v and "@streamer" or ("@" .. (LocalPlayer and LocalPlayer.Name or "player")) end
		if UserCardAvatar then UserCardAvatar.Image = v and LucideIcons.user or string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", myUserId) end
	end)
	makeSettingsButton("Reset UI Positions", Theme.Text, function()
		resetAllPositions(true)
	end)
	makeSettingsButton("Reload Script", Theme.Accent, function()
		if RealmRuntimeBus.ReloadCallback then task.spawn(RealmRuntimeBus.ReloadCallback) end
	end)

	-- Admin Panel View (persistent players, owner 8956081384 excluded from list)
	local AdminView = Instance.new("Frame")
	AdminView.Size = UDim2.new(1, 0, 1, 0)
	AdminView.BackgroundTransparency = 1
	AdminView.Visible = false
	AdminView.ZIndex = 5
	AdminView.Parent = PagesHolder

	local AdminTopBar = Instance.new("Frame")
	AdminTopBar.Size = UDim2.new(1, -16, 0, 32)
	AdminTopBar.Position = UDim2.new(0, 8, 0, 6)
	AdminTopBar.BackgroundColor3 = Theme.Surface
	AdminTopBar.ZIndex = 6
	AdminTopBar.Parent = AdminView
	Instance.new("UICorner", AdminTopBar).CornerRadius = UDim.new(0, 9)

	local AdminTitle = Instance.new("TextLabel")
	AdminTitle.Size = UDim2.new(0.55, 0, 1, 0)
	AdminTitle.Position = UDim2.new(0, 10, 0, 0)
	AdminTitle.BackgroundTransparency = 1
	AdminTitle.Text = "Admin Panel"
	AdminTitle.TextColor3 = Theme.Text
	AdminTitle.TextSize = 11.5
	AdminTitle.Font = Enum.Font.GothamBold
	AdminTitle.TextXAlignment = Enum.TextXAlignment.Left
	AdminTitle.ZIndex = 7
	AdminTitle.Parent = AdminTopBar
	attachTextShimmer(AdminTitle, Theme)

	local MsgBtn = Instance.new("ImageButton")
	MsgBtn.Size = UDim2.new(0, 24, 0, 24)
	MsgBtn.Position = UDim2.new(1, -30, 0.5, -12)
	MsgBtn.BackgroundColor3 = Theme.SurfaceAlt
	MsgBtn.Image = LucideIcons.mail
	MsgBtn.ImageColor3 = Theme.Text
	MsgBtn.ScaleType = Enum.ScaleType.Fit
	MsgBtn.ZIndex = 8
	MsgBtn.Parent = AdminTopBar
	Instance.new("UICorner", MsgBtn).CornerRadius = UDim.new(0, 7)

	local MsgBadge = Instance.new("TextLabel")
	MsgBadge.Size = UDim2.new(0, 14, 0, 14)
	MsgBadge.Position = UDim2.new(1, -8, 0, -4)
	MsgBadge.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	MsgBadge.Text = "0"
	MsgBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
	MsgBadge.TextSize = 8.5
	MsgBadge.Font = Enum.Font.GothamBold
	MsgBadge.Visible = false
	MsgBadge.ZIndex = 12
	MsgBadge.Parent = MsgBtn
	Instance.new("UICorner", MsgBadge).CornerRadius = UDim.new(1, 0)

	local SelectBar = Instance.new("Frame")
	SelectBar.Size = UDim2.new(1, -16, 0, 26)
	SelectBar.Position = UDim2.new(0, 8, 0, 42)
	SelectBar.BackgroundColor3 = Theme.SurfaceAlt
	SelectBar.Visible = false
	SelectBar.ZIndex = 7
	SelectBar.Parent = AdminView
	Instance.new("UICorner", SelectBar).CornerRadius = UDim.new(0, 8)

	local SelectAllBox = Instance.new("TextButton")
	SelectAllBox.Size = UDim2.new(0, 18, 0, 18)
	SelectAllBox.Position = UDim2.new(0, 6, 0.5, -9)
	SelectAllBox.BackgroundColor3 = Theme.Surface
	SelectAllBox.Text = ""
	SelectAllBox.ZIndex = 8
	SelectAllBox.Parent = SelectBar
	Instance.new("UICorner", SelectAllBox).CornerRadius = UDim.new(0, 4)

	local SelectCountLbl = Instance.new("TextLabel")
	SelectCountLbl.Size = UDim2.new(0.6, 0, 1, 0)
	SelectCountLbl.Position = UDim2.new(0, 30, 0, 0)
	SelectCountLbl.BackgroundTransparency = 1
	SelectCountLbl.Text = "0/0 Players"
	SelectCountLbl.TextColor3 = Theme.Text
	SelectCountLbl.TextSize = 10
	SelectCountLbl.Font = Enum.Font.GothamBold
	SelectCountLbl.TextXAlignment = Enum.TextXAlignment.Left
	SelectCountLbl.ZIndex = 8
	SelectCountLbl.Parent = SelectBar

	local BulkActionBtn = Instance.new("TextButton")
	BulkActionBtn.Size = UDim2.new(0, 24, 0, 20)
	BulkActionBtn.Position = UDim2.new(1, -30, 0.5, -10)
	BulkActionBtn.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	BulkActionBtn.Text = "!"
	BulkActionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	BulkActionBtn.TextSize = 12
	BulkActionBtn.Font = Enum.Font.GothamBold
	BulkActionBtn.Visible = false
	BulkActionBtn.ZIndex = 9
	BulkActionBtn.Parent = SelectBar
	Instance.new("UICorner", BulkActionBtn).CornerRadius = UDim.new(0, 6)

	local AdminListScroll = Instance.new("ScrollingFrame")
	AdminListScroll.Size = UDim2.new(1, -16, 1, -46)
	AdminListScroll.Position = UDim2.new(0, 8, 0, 42)
	AdminListScroll.BackgroundTransparency = 1
	AdminListScroll.ScrollBarThickness = 3
	AdminListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	AdminListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	AdminListScroll.ZIndex = 6
	AdminListScroll.Parent = AdminView
	local AdminGrid = Instance.new("UIGridLayout")
	AdminGrid.CellSize = UDim2.new(0, 174, 0, 152)
	AdminGrid.CellPadding = UDim2.new(0, 8, 0, 8)
	AdminGrid.Parent = AdminListScroll

	local AppealsScroll = Instance.new("ScrollingFrame")
	AppealsScroll.Size = UDim2.new(1, -16, 1, -46)
	AppealsScroll.Position = UDim2.new(0, 8, 0, 42)
	AppealsScroll.BackgroundTransparency = 1
	AppealsScroll.ScrollBarThickness = 3
	AppealsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	AppealsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	AppealsScroll.Visible = false
	AppealsScroll.ZIndex = 6
	AppealsScroll.Parent = AdminView
	local AppealsLayout = Instance.new("UIListLayout")
	AppealsLayout.Padding = UDim.new(0, 8)
	AppealsLayout.Parent = AppealsScroll

	local selectedIds, selectionMode, viewingAppeals = {}, false, false

	local function refreshMsgBadge()
		local count = #RealmRuntimeBus.Appeals
		MsgBadge.Text = tostring(count)
		MsgBadge.Visible = (count > 0)
	end

	local function rebuildAdminCards()
		for _, c in ipairs(AdminListScroll:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		local sessions = {}
		for uid, s in pairs(RealmRuntimeBus.Sessions) do
			if uid ~= ADMIN_OWNER_ID then table.insert(sessions, s) end
		end
		local total, selCount = #sessions, 0
		for _, s in ipairs(sessions) do
			if selectedIds[s.UserId] then selCount += 1 end
		end
		SelectBar.Visible = selectionMode and not viewingAppeals
		AdminListScroll.Position = UDim2.new(0, 8, 0, SelectBar.Visible and 72 or 42)
		AdminListScroll.Size = UDim2.new(1, -16, 1, SelectBar.Visible and -76 or -46)
		SelectCountLbl.Text = string.format("%d/%d Players", selCount, total)
		SelectAllBox.Text = (total > 0 and selCount == total) and "✓" or ""
		BulkActionBtn.Visible = (selCount >= 2)

		for _, s in ipairs(sessions) do
			local isSel = selectedIds[s.UserId] == true
			local card = Instance.new("Frame")
			card.BackgroundColor3 = Theme.Surface
			card.ZIndex = 7
			card.Parent = AdminListScroll
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
			local stroke = Instance.new("UIStroke")
			stroke.Thickness = isSel and 2.2 or 1
			stroke.Color = isSel and Theme.Accent or Theme.Border
			stroke.Transparency = isSel and 0 or 0.8
			stroke.Parent = card

			local mug = Instance.new("ImageLabel")
			mug.Size = UDim2.new(0, 34, 0, 34)
			mug.Position = UDim2.new(0, 8, 0, 8)
			mug.BackgroundColor3 = Theme.SurfaceAlt
			mug.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", s.UserId)
			mug.ZIndex = 8
			mug.Parent = card
			Instance.new("UICorner", mug).CornerRadius = UDim.new(0, 8)

			local nick = Instance.new("TextLabel")
			nick.Size = UDim2.new(1, -98, 0, 15)
			nick.Position = UDim2.new(0, 47, 0, 8)
			nick.BackgroundTransparency = 1
			nick.Text = s.DisplayName
			nick.TextColor3 = Theme.Text
			nick.TextSize = 10
			nick.Font = Enum.Font.GothamBold
			nick.TextXAlignment = Enum.TextXAlignment.Left
			nick.TextTruncate = Enum.TextTruncate.AtEnd
			nick.ZIndex = 8
			nick.Parent = card

			local handle = Instance.new("TextLabel")
			handle.Size = UDim2.new(1, -54, 0, 13)
			handle.Position = UDim2.new(0, 47, 0, 23)
			handle.BackgroundTransparency = 1
			handle.Text = "@" .. s.Name
			handle.TextColor3 = Theme.Muted
			handle.TextSize = 8.5
			handle.Font = Enum.Font.Gotham
			handle.TextXAlignment = Enum.TextXAlignment.Left
			handle.ZIndex = 8
			handle.Parent = card

			local execPill = Instance.new("TextLabel")
			execPill.Size = UDim2.new(0, 46, 0, 16)
			execPill.Position = UDim2.new(1, -52, 0, 8)
			execPill.BackgroundColor3 = Theme.SurfaceAlt
			execPill.Text = s.Executor
			execPill.TextColor3 = Theme.Accent
			execPill.TextSize = 8
			execPill.Font = Enum.Font.GothamBold
			execPill.ZIndex = 8
			execPill.Parent = card
			Instance.new("UICorner", execPill).CornerRadius = UDim.new(0, 6)

			local elapsed = s.Active and ((s.AccumulatedSeconds or 0) + (os.clock() - s.StartClock)) or (s.AccumulatedSeconds or 0)
			local infoLbl = Instance.new("TextLabel")
			infoLbl.Size = UDim2.new(1, -16, 0, 52)
			infoLbl.Position = UDim2.new(0, 8, 0, 48)
			infoLbl.BackgroundTransparency = 1
			infoLbl.Text = string.format("Script Executes: %d\nTime: %s\nActive Status: %s", s.ScriptExecutes or 0, formatElapsed(elapsed), s.Active and "Online" or "Offline")
			infoLbl.TextColor3 = Theme.Text
			infoLbl.TextSize = 9
			infoLbl.Font = Enum.Font.GothamMedium
			infoLbl.TextXAlignment = Enum.TextXAlignment.Left
			infoLbl.TextYAlignment = Enum.TextYAlignment.Top
			infoLbl.ZIndex = 8
			infoLbl.Parent = card

			local kickBtn = Instance.new("TextButton")
			kickBtn.Size = UDim2.new(0.5, -10, 0, 26)
			kickBtn.Position = UDim2.new(0, 8, 1, -34)
			kickBtn.BackgroundColor3 = Theme.SurfaceAlt
			kickBtn.Text = "Kick"
			kickBtn.TextColor3 = Theme.Text
			kickBtn.TextSize = 9.5
			kickBtn.Font = Enum.Font.GothamBold
			kickBtn.ZIndex = 9
			kickBtn.Parent = card
			Instance.new("UICorner", kickBtn).CornerRadius = UDim.new(0, 7)

			local banBtn = Instance.new("TextButton")
			banBtn.Size = UDim2.new(0.5, -10, 0, 26)
			banBtn.Position = UDim2.new(0.5, 2, 1, -34)
			banBtn.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
			banBtn.Text = "Ban"
			banBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			banBtn.TextSize = 9.5
			banBtn.Font = Enum.Font.GothamBold
			banBtn.ZIndex = 9
			banBtn.Parent = card
			Instance.new("UICorner", banBtn).CornerRadius = UDim.new(0, 7)

			local tapHit = Instance.new("TextButton")
			tapHit.Size = UDim2.new(1, 0, 1, -40)
			tapHit.BackgroundTransparency = 1
			tapHit.Text = ""
			tapHit.ZIndex = 8
			tapHit.Parent = card
			local holdStart = 0
			tapHit.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					holdStart = os.clock()
					task.delay(0.55, function()
						if holdStart > 0 and (os.clock() - holdStart) >= 0.5 then
							selectionMode = true
							selectedIds[s.UserId] = not selectedIds[s.UserId]
							holdStart = 0
							rebuildAdminCards()
						end
					end)
				end
			end)
			tapHit.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					if holdStart > 0 then
						holdStart = 0
						if selectionMode then
							selectedIds[s.UserId] = not selectedIds[s.UserId]
							rebuildAdminCards()
						else
							createWarnModal(ScreenGui, Theme, soundEnabled, {
								Title = s.DisplayName .. " (@" .. s.Name .. ")",
								Subtitle = "USER ID " .. tostring(s.UserId) .. " · " .. s.Executor,
								Description = string.format("Script Executes: %d | Time: %s | Active Status: %s", s.ScriptExecutes or 0, formatElapsed(elapsed), s.Active and "Online" or "Offline"),
								Icon = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", s.UserId),
								IconColor = Color3.fromRGB(255, 255, 255),
								Buttons = { { Text = "Close", Color = Theme.Accent, TextColor = Theme.ToggleThumbOn } },
							})
						end
					end
				end
			end)

			kickBtn.MouseButton1Click:Connect(function()
				local kCfg = DEFAULT_ADMIN_CONFIG.KickWarnUI
				createWarnModal(ScreenGui, Theme, soundEnabled, {
					Title = kCfg.Title,
					Subtitle = kCfg.Subtitle,
					Description = kCfg.Description,
					Icon = WARN_ICON,
					IconColor = Theme.Accent,
					Buttons = {
						{ Text = "Cancel", Color = Theme.SurfaceAlt, TextColor = Theme.Text },
						{ Text = "Confirm Kick", Color = Color3.fromRGB(239, 68, 68), TextColor = Color3.fromRGB(255, 255, 255), Callback = function() if s.KickHandler then pcall(s.KickHandler, kCfg) end end },
					},
				})
			end)
			banBtn.MouseButton1Click:Connect(function()
				local bCfg = DEFAULT_ADMIN_CONFIG.BanWarnUI
				createWarnModal(ScreenGui, Theme, soundEnabled, {
					Title = bCfg.Title,
					Subtitle = bCfg.Subtitle,
					Description = bCfg.Description,
					Icon = WARN_ICON,
					IconColor = Theme.Accent,
					Buttons = {
						{ Text = "Cancel", Color = Theme.SurfaceAlt, TextColor = Theme.Text },
						{ Text = "Confirm Ban", Color = Color3.fromRGB(239, 68, 68), TextColor = Color3.fromRGB(255, 255, 255), Callback = function() if s.BanHandler then pcall(s.BanHandler, bCfg) end end },
					},
				})
			end)
		end
	end

	SelectAllBox.MouseButton1Click:Connect(function()
		local allSelected = true
		for uid in pairs(RealmRuntimeBus.Sessions) do
			if uid ~= ADMIN_OWNER_ID and not selectedIds[uid] then allSelected = false break end
		end
		table.clear(selectedIds)
		if not allSelected then
			for uid in pairs(RealmRuntimeBus.Sessions) do
				if uid ~= ADMIN_OWNER_ID then selectedIds[uid] = true end
			end
		end
		rebuildAdminCards()
	end)

	BulkActionBtn.MouseButton1Click:Connect(function()
		local bulkCfg = DEFAULT_ADMIN_CONFIG.BulkWarnUI
		createWarnModal(ScreenGui, Theme, soundEnabled, {
			Title = bulkCfg.Title,
			Subtitle = bulkCfg.Subtitle,
			Description = bulkCfg.Description,
			Icon = WARN_ICON,
			IconColor = Theme.Accent,
			Buttons = {
				{
					Text = "Kick",
					Color = Theme.SurfaceAlt,
					TextColor = Theme.Text,
					Callback = function()
						for uid in pairs(selectedIds) do
							local s = RealmRuntimeBus.Sessions[uid]
							if s and s.KickHandler then pcall(s.KickHandler, DEFAULT_ADMIN_CONFIG.KickWarnUI) end
						end
						table.clear(selectedIds)
						selectionMode = false
						rebuildAdminCards()
					end,
				},
				{
					Text = "Ban",
					Color = Color3.fromRGB(239, 68, 68),
					TextColor = Color3.fromRGB(255, 255, 255),
					Callback = function()
						for uid in pairs(selectedIds) do
							local s = RealmRuntimeBus.Sessions[uid]
							if s and s.BanHandler then pcall(s.BanHandler, DEFAULT_ADMIN_CONFIG.BanWarnUI) end
						end
						table.clear(selectedIds)
						selectionMode = false
						rebuildAdminCards()
					end,
				},
			},
		})
	end)

	local function rebuildAppeals()
		for _, c in ipairs(AppealsScroll:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		for idx, ap in ipairs(RealmRuntimeBus.Appeals) do
			local rect = Instance.new("Frame")
			rect.Size = UDim2.new(1, 0, 0, 74)
			rect.BackgroundColor3 = Theme.Surface
			rect.ZIndex = 7
			rect.Parent = AppealsScroll
			Instance.new("UICorner", rect).CornerRadius = UDim.new(0, 12)
			local mug = Instance.new("ImageLabel")
			mug.Size = UDim2.new(0, 40, 0, 40)
			mug.Position = UDim2.new(0, 10, 0, 10)
			mug.BackgroundColor3 = Theme.SurfaceAlt
			mug.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", ap.UserId)
			mug.ZIndex = 8
			mug.Parent = rect
			Instance.new("UICorner", mug).CornerRadius = UDim.new(0, 8)
			local nick = Instance.new("TextLabel")
			nick.Size = UDim2.new(0.45, 0, 0, 16)
			nick.Position = UDim2.new(0, 58, 0, 10)
			nick.BackgroundTransparency = 1
			nick.Text = ap.DisplayName
			nick.TextColor3 = Theme.Text
			nick.TextSize = 10.5
			nick.Font = Enum.Font.GothamBold
			nick.TextXAlignment = Enum.TextXAlignment.Left
			nick.ZIndex = 8
			nick.Parent = rect
			local sub = Instance.new("TextLabel")
			sub.Size = UDim2.new(0.45, 0, 0, 14)
			sub.Position = UDim2.new(0, 58, 0, 26)
			sub.BackgroundTransparency = 1
			sub.Text = "@" .. ap.Name
			sub.TextColor3 = Theme.Muted
			sub.TextSize = 9
			sub.Font = Enum.Font.Gotham
			sub.TextXAlignment = Enum.TextXAlignment.Left
			sub.ZIndex = 8
			sub.Parent = rect
			local preview = Instance.new("TextLabel")
			preview.Size = UDim2.new(0.35, -12, 0, 44)
			preview.Position = UDim2.new(0.55, 0, 0, 10)
			preview.BackgroundTransparency = 1
			preview.Text = ap.Message
			preview.TextColor3 = Theme.Text
			preview.TextSize = 9
			preview.Font = Enum.Font.Gotham
			preview.TextWrapped = true
			preview.TextXAlignment = Enum.TextXAlignment.Left
			preview.ZIndex = 8
			preview.Parent = rect
			local ignoreBtn = Instance.new("TextButton")
			ignoreBtn.Size = UDim2.new(0, 58, 0, 22)
			ignoreBtn.Position = UDim2.new(1, -128, 1, -28)
			ignoreBtn.BackgroundColor3 = Theme.SurfaceAlt
			ignoreBtn.Text = "Ignore"
			ignoreBtn.TextColor3 = Theme.Muted
			ignoreBtn.TextSize = 9
			ignoreBtn.Font = Enum.Font.GothamBold
			ignoreBtn.ZIndex = 10
			ignoreBtn.Parent = rect
			Instance.new("UICorner", ignoreBtn).CornerRadius = UDim.new(0, 6)
			local unbanBtn = Instance.new("TextButton")
			unbanBtn.Size = UDim2.new(0, 58, 0, 22)
			unbanBtn.Position = UDim2.new(1, -66, 1, -28)
			unbanBtn.BackgroundColor3 = Color3.fromRGB(34, 197, 94)
			unbanBtn.Text = "Unban"
			unbanBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
			unbanBtn.TextSize = 9
			unbanBtn.Font = Enum.Font.GothamBold
			unbanBtn.ZIndex = 10
			unbanBtn.Parent = rect
			Instance.new("UICorner", unbanBtn).CornerRadius = UDim.new(0, 6)
			ignoreBtn.MouseButton1Click:Connect(function()
				table.remove(RealmRuntimeBus.Appeals, idx)
				refreshMsgBadge()
				rebuildAppeals()
			end)
			unbanBtn.MouseButton1Click:Connect(function()
				RealmRuntimeBus.Banned[ap.UserId] = nil
				local s = RealmRuntimeBus.Sessions[ap.UserId]
				if s and s.UnbanHandler then pcall(s.UnbanHandler) end
				table.remove(RealmRuntimeBus.Appeals, idx)
				refreshMsgBadge()
				rebuildAppeals()
			end)
			local openFull = Instance.new("TextButton")
			openFull.Size = UDim2.new(1, -140, 1, 0)
			openFull.BackgroundTransparency = 1
			openFull.Text = ""
			openFull.ZIndex = 9
			openFull.Parent = rect
			openFull.MouseButton1Click:Connect(function()
				createWarnModal(ScreenGui, Theme, soundEnabled, {
					Title = ap.DisplayName .. " (@" .. ap.Name .. ")",
					Subtitle = "USER ID " .. tostring(ap.UserId) .. " · " .. tostring(ap.Executor),
					Description = "Appeal Message:",
					ScrollBody = ap.Message,
					Icon = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", ap.UserId),
					IconColor = Color3.fromRGB(255, 255, 255),
					Buttons = { { Text = "Close", Color = Theme.Accent, TextColor = Theme.ToggleThumbOn } },
				})
			end)
		end
	end

	MsgBtn.MouseButton1Click:Connect(function()
		viewingAppeals = not viewingAppeals
		AdminListScroll.Visible = not viewingAppeals
		AppealsScroll.Visible = viewingAppeals
		SelectBar.Visible = selectionMode and not viewingAppeals
		if viewingAppeals then rebuildAppeals() else rebuildAdminCards() end
	end)

	table.insert(RealmRuntimeBus.AppealListeners, function()
		refreshMsgBadge()
		if viewingAppeals then rebuildAppeals() end
	end)
	table.insert(RealmRuntimeBus.SessionListeners, function()
		if AdminView.Visible and not viewingAppeals then rebuildAdminCards() end
	end)
	refreshMsgBadge()

	local activeView, previousView, savedSearchText = "tabs", "tabs", ""
	local function showView(target)
		if target == activeView then return end
		if target == "settings" then
			previousView = (activeView == "settings") and "tabs" or activeView
			savedSearchText = SearchBoxRef and SearchBoxRef.Text or ""
		end
		activeView = target
		TabsView.Visible = (target == "tabs")
		SettingsView.Visible = (target == "settings")
		AdminView.Visible = (target == "admin")
		if target == "admin" and isAdminUser then
			viewingAppeals = false
			AdminListScroll.Visible = true
			AppealsScroll.Visible = false
			rebuildAdminCards()
		end
	end

	SettingsBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		if activeView == "settings" then
			showView(previousView or "tabs")
			if SearchBoxRef and savedSearchText ~= "" then
				SearchBoxRef.Text = savedSearchText
				if searchFilterCallback then pcall(searchFilterCallback, savedSearchText:lower()) end
			end
		else
			showView("settings")
		end
	end)
	AdminBtn.MouseButton1Click:Connect(function()
		if not isAdminUser then return end
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		showView(activeView == "admin" and "tabs" or "admin")
	end)

	-- RESTORED: Top-Right FPS/Ping/Players Pill (StatsFrame)
	local TopRightFpsLbl, TopRightPingLbl, TopRightPlrLbl = nil, nil, nil
	if pillUIFPSEnabled then
		StatsFrame = Instance.new("Frame")
		StatsFrame.Name = "StatsFrame"
		StatsFrame.Size = UDim2.new(0, 178, 0, 28)
		StatsFrame.Position = UDim2.new(1, -190, 0, 10)
		StatsFrame.BackgroundColor3 = Theme.Shell
		StatsFrame.BackgroundTransparency = 0.08
		StatsFrame.Visible = false
		StatsFrame.ZIndex = 50
		StatsFrame.Parent = ScreenGui
		Instance.new("UICorner", StatsFrame).CornerRadius = UDim.new(1, 0)
		attachDualMovingBorders(StatsFrame, Theme, 1.8)

		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Padding = UDim.new(0, 8)
		rowLayout.Parent = StatsFrame

		local function makeMiniStat(txt)
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(0, 0, 1, 0)
			l.AutomaticSize = Enum.AutomaticSize.X
			l.BackgroundTransparency = 1
			l.Text = txt
			l.TextColor3 = Theme.Text
			l.TextSize = 9.5
			l.Font = Enum.Font.GothamBold
			l.ZIndex = 51
			l.Parent = StatsFrame
			return l
		end
		TopRightFpsLbl = makeMiniStat("FPS 60")
		TopRightPingLbl = makeMiniStat("0ms")
		TopRightPlrLbl = makeMiniStat("1p")

		local setStatsPos = attachDrag(StatsFrame, { StatsFrame }, nil, nil)
		table.insert(positionResetters, function(animate)
			setStatsPos(UDim2.new(1, -190, 0, 10), animate)
		end)
	end

	-- Compact Top-Center Waves Pill UI with ">" icon and "Game Players"
	local OnlineCardLbl, FpsCardLbl, PingCardLbl, PlrCardLbl = nil, nil, nil, nil
	local PillTimerLbl, PillSubLbl = nil, nil
	local waveBar1, waveBar2, waveBar3 = nil, nil, nil
	local RadarDot = nil
	local currentRadarColor = getFpsRadarColor(60)
	local isPillExpanded = false

	if pillUIWavesEnabled then
		WavesStatsFrame = Instance.new("TextButton")
		WavesStatsFrame.Name = "WavesStatsFrame"
		WavesStatsFrame.Size = UDim2.new(0, 198, 0, 32)
		WavesStatsFrame.Position = UDim2.new(0.5, -99, 0, 8)
		WavesStatsFrame.BackgroundColor3 = Theme.Shell
		WavesStatsFrame.BackgroundTransparency = 0.05
		WavesStatsFrame.AutoButtonColor = false
		WavesStatsFrame.Text = ""
		WavesStatsFrame.ClipsDescendants = true
		WavesStatsFrame.Visible = false
		WavesStatsFrame.ZIndex = 50
		WavesStatsFrame.Parent = ScreenGui
		local WavesCorner = Instance.new("UICorner", WavesStatsFrame)
		WavesCorner.CornerRadius = UDim.new(1, 0)
		attachDualMovingBorders(WavesStatsFrame, Theme, 2.2)

		local CollapsedContainer = Instance.new("Frame")
		CollapsedContainer.Size = UDim2.new(1, 0, 0, 32)
		CollapsedContainer.BackgroundTransparency = 1
		CollapsedContainer.ZIndex = 51
		CollapsedContainer.Parent = WavesStatsFrame

		RadarDot = Instance.new("Frame")
		RadarDot.AnchorPoint = Vector2.new(0.5, 0.5)
		RadarDot.Size = UDim2.new(0, 8, 0, 8)
		RadarDot.Position = UDim2.new(0, 16, 0.5, 0)
		RadarDot.BackgroundColor3 = currentRadarColor
		RadarDot.BorderSizePixel = 0
		RadarDot.ZIndex = 54
		RadarDot.Parent = CollapsedContainer
		Instance.new("UICorner", RadarDot).CornerRadius = UDim.new(1, 0)

		local ChevronIcon = Instance.new("TextLabel")
		ChevronIcon.Size = UDim2.new(0, 14, 1, 0)
		ChevronIcon.Position = UDim2.new(0, 26, 0, 0)
		ChevronIcon.BackgroundTransparency = 1
		ChevronIcon.Text = ">"
		ChevronIcon.TextColor3 = Theme.Accent
		ChevronIcon.TextSize = 12
		ChevronIcon.Font = Enum.Font.GothamBold
		ChevronIcon.ZIndex = 53
		ChevronIcon.Parent = CollapsedContainer

		local CenterTitle = Instance.new("TextLabel")
		CenterTitle.Size = UDim2.new(1, -74, 1, 0)
		CenterTitle.Position = UDim2.new(0, 42, 0, 0)
		CenterTitle.BackgroundTransparency = 1
		CenterTitle.Text = titleText
		CenterTitle.TextColor3 = Theme.Text
		CenterTitle.TextSize = 10
		CenterTitle.Font = Enum.Font.GothamBold
		CenterTitle.TextXAlignment = Enum.TextXAlignment.Left
		CenterTitle.ZIndex = 52
		CenterTitle.Parent = CollapsedContainer
		attachTextShimmer(CenterTitle, Theme)

		local WaveContainer = Instance.new("Frame")
		WaveContainer.Size = UDim2.new(0, 20, 0, 15)
		WaveContainer.Position = UDim2.new(1, -28, 0.5, -7.5)
		WaveContainer.BackgroundTransparency = 1
		WaveContainer.ZIndex = 52
		WaveContainer.Parent = CollapsedContainer
		local WaveLayout = Instance.new("UIListLayout")
		WaveLayout.FillDirection = Enum.FillDirection.Horizontal
		WaveLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		WaveLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		WaveLayout.Padding = UDim.new(0, 2)
		WaveLayout.Parent = WaveContainer
		local function makeWaveBar()
			local b = Instance.new("Frame")
			b.Size = UDim2.new(0, 4, 0, 8)
			b.BackgroundColor3 = currentRadarColor
			b.BorderSizePixel = 0
			b.ZIndex = 53
			b.Parent = WaveContainer
			Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
			return b
		end
		waveBar1, waveBar2, waveBar3 = makeWaveBar(), makeWaveBar(), makeWaveBar()

		local ExpandedContainer = Instance.new("Frame")
		ExpandedContainer.Size = UDim2.new(1, -14, 0, 162)
		ExpandedContainer.Position = UDim2.new(0, 7, 0, 36)
		ExpandedContainer.BackgroundTransparency = 1
		ExpandedContainer.Visible = false
		ExpandedContainer.ZIndex = 51
		ExpandedContainer.Parent = WavesStatsFrame

		local gameName, playingCountText = "Roblox Experience", "—"
		local HeaderCard = Instance.new("Frame")
		HeaderCard.Size = UDim2.new(1, 0, 0, 54)
		HeaderCard.BackgroundColor3 = Theme.Surface
		HeaderCard.BackgroundTransparency = 0.25
		HeaderCard.ZIndex = 52
		HeaderCard.Parent = ExpandedContainer
		Instance.new("UICorner", HeaderCard).CornerRadius = UDim.new(0, 11)

		local PillAvatarImg = Instance.new("ImageLabel")
		PillAvatarImg.Size = UDim2.new(0, 40, 0, 40)
		PillAvatarImg.Position = UDim2.new(0, 8, 0.5, -20)
		PillAvatarImg.BackgroundColor3 = Theme.SurfaceAlt
		PillAvatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", myUserId)
		PillAvatarImg.ZIndex = 53
		PillAvatarImg.Parent = HeaderCard
		Instance.new("UICorner", PillAvatarImg).CornerRadius = UDim.new(0, 9)

		PillTimerLbl = Instance.new("TextLabel")
		PillTimerLbl.Size = UDim2.new(0, 58, 0, 20)
		PillTimerLbl.Position = UDim2.new(1, -66, 0, 8)
		PillTimerLbl.BackgroundColor3 = Theme.SurfaceAlt
		PillTimerLbl.Text = "0m 00s"
		PillTimerLbl.TextColor3 = Theme.Accent
		PillTimerLbl.TextSize = 9
		PillTimerLbl.Font = Enum.Font.GothamBold
		PillTimerLbl.ZIndex = 53
		PillTimerLbl.Parent = HeaderCard
		Instance.new("UICorner", PillTimerLbl).CornerRadius = UDim.new(0, 6)

		local PillNameLbl = Instance.new("TextLabel")
		PillNameLbl.Size = UDim2.new(1, -124, 0, 15)
		PillNameLbl.Position = UDim2.new(0, 54, 0, 7)
		PillNameLbl.BackgroundTransparency = 1
		PillNameLbl.Text = LocalPlayer.DisplayName
		PillNameLbl.TextColor3 = Theme.Text
		PillNameLbl.TextSize = 11
		PillNameLbl.Font = Enum.Font.GothamBold
		PillNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		PillNameLbl.ZIndex = 53
		PillNameLbl.Parent = HeaderCard

		PillSubLbl = Instance.new("TextLabel")
		PillSubLbl.Size = UDim2.new(1, -64, 0, 26)
		PillSubLbl.Position = UDim2.new(0, 54, 0, 22)
		PillSubLbl.BackgroundTransparency = 1
		PillSubLbl.Text = "@" .. LocalPlayer.Name .. " · " .. execName .. "\n" .. gameName
		PillSubLbl.TextColor3 = Theme.Muted
		PillSubLbl.TextSize = 8.5
		PillSubLbl.Font = Enum.Font.GothamMedium
		PillSubLbl.TextWrapped = true
		PillSubLbl.TextXAlignment = Enum.TextXAlignment.Left
		PillSubLbl.ZIndex = 53
		PillSubLbl.Parent = HeaderCard

		task.spawn(function()
			pcall(function()
				local info = MarketplaceService:GetProductInfo(game.PlaceId)
				if info and info.Name then
					gameName = info.Name
					PillSubLbl.Text = "@" .. LocalPlayer.Name .. " · " .. execName .. "\n" .. gameName
				end
			end)
			local ok, body = pcall(function()
				local req = (syn and syn.request) or (http and http.request) or request or http_request
				if req then
					local res = req({ Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId), Method = "GET" })
					return res and res.Body
				end
				return game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId))
			end)
			if ok and type(body) == "string" then
				local decoded = HttpService:JSONDecode(body)
				local entry = decoded and decoded.data and decoded.data[1]
				if entry and type(entry.playing) == "number" then playingCountText = formatCount(entry.playing) end
			end
		end)

		local GridHolder = Instance.new("Frame")
		GridHolder.Size = UDim2.new(1, 0, 0, 66)
		GridHolder.Position = UDim2.new(0, 0, 0, 60)
		GridHolder.BackgroundTransparency = 1
		GridHolder.ZIndex = 52
		GridHolder.Parent = ExpandedContainer

		local function makeStatTile(col, row, txt)
			local tile = Instance.new("Frame")
			tile.Size = UDim2.new(0.5, -4, 0, 30)
			tile.Position = UDim2.new(col == 0 and 0 or 0.5, col == 0 and 0 or 4, 0, row == 0 and 0 or 36)
			tile.BackgroundColor3 = Theme.Surface
			tile.ZIndex = 53
			tile.Parent = GridHolder
			Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 9)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -12, 1, 0)
			lbl.Position = UDim2.new(0, 10, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = txt
			lbl.TextColor3 = Theme.Text
			lbl.TextSize = 9.5
			lbl.Font = Enum.Font.GothamBold
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 54
			lbl.Parent = tile
			return lbl
		end
		FpsCardLbl = makeStatTile(0, 0, "FPS 60")
		PingCardLbl = makeStatTile(1, 0, "Ping 0 ms")
		PlrCardLbl = makeStatTile(0, 1, "Players 1")
		OnlineCardLbl = makeStatTile(1, 1, "Game Players —")

		local RestoreBtn = Instance.new("TextButton")
		RestoreBtn.Size = UDim2.new(1, 0, 0, 30)
		RestoreBtn.Position = UDim2.new(0, 0, 0, 132)
		RestoreBtn.BackgroundColor3 = Theme.SurfaceAlt
		RestoreBtn.Text = ">  Restore Window"
		RestoreBtn.TextColor3 = Theme.Text
		RestoreBtn.TextSize = 10
		RestoreBtn.Font = Enum.Font.GothamBold
		RestoreBtn.ZIndex = 53
		RestoreBtn.Parent = ExpandedContainer
		Instance.new("UICorner", RestoreBtn).CornerRadius = UDim.new(0, 9)

		local function setExpanded(state)
			isPillExpanded = state
			ExpandedContainer.Visible = isPillExpanded
			TweenService:Create(WavesCorner, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { CornerRadius = isPillExpanded and UDim.new(0, 15) or UDim.new(1, 0) }):Play()
			TweenService:Create(WavesStatsFrame, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = isPillExpanded and UDim2.new(0, 336, 0, 204) or UDim2.new(0, 198, 0, 32) }):Play()
		end
		local setWavesPos = attachDrag(WavesStatsFrame, { WavesStatsFrame }, { RestoreBtn }, function() setExpanded(not isPillExpanded) end)
		RestoreBtn.MouseButton1Click:Connect(function()
			setExpanded(false)
			resetAllPositions(true)
			openWindow()
		end)
		table.insert(positionResetters, function(animate)
			setExpanded(false)
			setWavesPos(UDim2.new(0.5, -99, 0, 8), animate)
		end)

		task.spawn(function()
			while WavesStatsFrame and WavesStatsFrame.Parent do
				local elapsed = sessionActive and (os.clock() - sessionStartClock) or 0
				PillTimerLbl.Text = formatElapsed(elapsed)
				OnlineCardLbl.Text = "Game Players " .. playingCountText
				task.wait(1)
			end
		end)
	end

	local frameCount, fpsTimer, currentFps = 0, 0, 60
	RunService.RenderStepped:Connect(function(dt)
		if resizing then
			local alpha = math.clamp(dt * 22, 0, 1)
			targetWidth += (desiredSize.X - targetWidth) * alpha
			targetHeight += (desiredSize.Y - targetHeight) * alpha
			Main.Size = UDim2.new(0, targetWidth, 0, targetHeight)
		end
		local showGrip = Main.Visible and Main.AbsoluteSize.X > 140 and Main.AbsoluteSize.Y > 120
		ResizeGrip.Visible = showGrip
		if showGrip then
			ResizeGrip.Position = UDim2.fromOffset(Main.AbsolutePosition.X + Main.AbsoluteSize.X - 4, Main.AbsolutePosition.Y + Main.AbsoluteSize.Y - 4)
		end
		fpsTimer += dt
		frameCount += 1
		if fpsTimer >= 0.5 then
			currentFps = math.floor((frameCount / fpsTimer) + 0.5)
			frameCount, fpsTimer = 0, 0
			currentRadarColor = getFpsRadarColor(currentFps)
		end
		local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
		local plrCount = #Players:GetPlayers()
		if FpsCardLbl then FpsCardLbl.Text = "FPS " .. currentFps end
		if PingCardLbl then PingCardLbl.Text = "Ping " .. ping .. " ms" end
		if PlrCardLbl then PlrCardLbl.Text = "Players " .. plrCount end
		if TopRightFpsLbl then TopRightFpsLbl.Text = "FPS " .. currentFps end
		if TopRightPingLbl then TopRightPingLbl.Text = ping .. "ms" end
		if TopRightPlrLbl then TopRightPlrLbl.Text = plrCount .. "p" end
		if RadarDot then RadarDot.BackgroundColor3 = currentRadarColor end
		if waveBar1 and waveBar2 and waveBar3 then
			local t = os.clock() * 4.5
			waveBar1.Size = UDim2.new(0, 4, 0, math.floor(math.clamp(10 + math.sin(t) * 5, 5, 15)))
			waveBar2.Size = UDim2.new(0, 4, 0, math.floor(math.clamp(10 + math.sin(t + 1.1) * 5.5, 5, 15)))
			waveBar3.Size = UDim2.new(0, 4, 0, math.floor(math.clamp(10 + math.sin(t + 2.2) * 5, 5, 15)))
			waveBar1.BackgroundColor3 = currentRadarColor
			waveBar2.BackgroundColor3 = currentRadarColor
			waveBar3.BackgroundColor3 = currentRadarColor
		end
	end)

	-- Tabs & Sections
	local tabs, activeTabObject, searchableItems = {}, nil, {}
	searchFilterCallback = function(query)
		for _, item in pairs(searchableItems) do
			if item and item.Parent then
				local matchName = item:GetAttribute("SearchName") or ""
				item.Visible = (query == "") or (matchName:lower():find(query) ~= nil)
			end
		end
	end

	function window:CreateTab(tabConfig)
		local tabObj = {}
		if type(tabConfig) == "string" then tabConfig = { name = tabConfig } end
		local tabName = hasText(tabConfig.name or tabConfig.Name) and tostring(tabConfig.name or tabConfig.Name) or "Tab"

		local TabBtn = Instance.new("TextButton")
		TabBtn.Size = UDim2.new(1, 0, 0, 32)
		TabBtn.BackgroundColor3 = Theme.Surface
		TabBtn.Text = ""
		TabBtn.ZIndex = 6
		TabBtn.Parent = TabContainer
		Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 9)

		local TabText = Instance.new("TextLabel")
		TabText.Size = UDim2.new(1, -34, 1, 0)
		TabText.Position = UDim2.new(0, 30, 0, 0)
		TabText.BackgroundTransparency = 1
		TabText.Text = tabName
		TabText.TextColor3 = Theme.Muted
		TabText.Font = Enum.Font.GothamMedium
		TabText.TextSize = 11.5
		TabText.TextXAlignment = Enum.TextXAlignment.Left
		TabText.ZIndex = 8
		TabText.Parent = TabBtn

		local Page = Instance.new("ScrollingFrame")
		Page.Size = UDim2.new(1, -12, 1, -10)
		Page.Position = UDim2.new(0, 6, 0, 5)
		Page.BackgroundTransparency = 1
		Page.ScrollBarThickness = 2
		Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.Visible = false
		Page.ZIndex = 5
		Page.Parent = TabsView

		local LeftCol = Instance.new("Frame")
		LeftCol.Size = UDim2.new(0.5, -4, 0, 0)
		LeftCol.BackgroundTransparency = 1
		LeftCol.Parent = Page
		local LeftLayout = Instance.new("UIListLayout")
		LeftLayout.Padding = UDim.new(0, 7)
		LeftLayout.Parent = LeftCol

		local RightCol = Instance.new("Frame")
		RightCol.Size = UDim2.new(0.5, -4, 0, 0)
		RightCol.Position = UDim2.new(0.5, 4, 0, 0)
		RightCol.BackgroundTransparency = 1
		RightCol.Parent = Page
		local RightLayout = Instance.new("UIListLayout")
		RightLayout.Padding = UDim.new(0, 7)
		RightLayout.Parent = RightCol

		local function syncCanvas()
			LeftCol.Size = UDim2.new(0.5, -4, 0, LeftLayout.AbsoluteContentSize.Y)
			RightCol.Size = UDim2.new(0.5, -4, 0, RightLayout.AbsoluteContentSize.Y)
			Page.CanvasSize = UDim2.new(0, 0, 0, math.max(LeftLayout.AbsoluteContentSize.Y, RightLayout.AbsoluteContentSize.Y) + 12)
		end
		LeftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas)
		RightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas)

		local function selectTab()
			showView("tabs")
			for _, t in ipairs(tabs) do
				t.Page.Visible = false
				t.Button.BackgroundColor3 = Theme.Surface
				t.Label.TextColor3 = Theme.Muted
			end
			Page.Visible = true
			activeTabObject = tabObj
			TabBtn.BackgroundColor3 = Theme.SurfaceAlt
			TabText.TextColor3 = Theme.Text
		end

		TabBtn.MouseButton1Click:Connect(selectTab)
		tabObj.Button, tabObj.Label, tabObj.Page = TabBtn, TabText, Page
		table.insert(tabs, tabObj)
		if not activeTabObject then selectTab() end

		function tabObj:CreateSection(columnSide, sectionTitle)
			local section = {}
			local targetCol = (tostring(columnSide):lower() == "right") and RightCol or LeftCol
			local SectionFrame = Instance.new("Frame")
			SectionFrame.Size = UDim2.new(1, 0, 0, 36)
			SectionFrame.BackgroundColor3 = Theme.Surface
			SectionFrame.ZIndex = 6
			SectionFrame.Parent = targetCol
			Instance.new("UICorner", SectionFrame).CornerRadius = UDim.new(0, 10)
			local InnerList = Instance.new("UIListLayout")
			InnerList.Padding = UDim.new(0, 5)
			InnerList.HorizontalAlignment = Enum.HorizontalAlignment.Center
			InnerList.Parent = SectionFrame
			InnerList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				SectionFrame.Size = UDim2.new(1, 0, 0, InnerList.AbsoluteContentSize.Y + 12)
			end)

			function section:CreateButton(name, callback, itemConfig)
				local Btn = Instance.new("TextButton")
				Btn.Size = UDim2.new(1, -14, 0, 26)
				Btn.BackgroundColor3 = Theme.SurfaceAlt
				Btn.Text = "  " .. tostring(name or "Button")
				Btn.TextColor3 = Theme.Text
				Btn.Font = Enum.Font.GothamMedium
				Btn.TextSize = 10.5
				Btn.TextXAlignment = Enum.TextXAlignment.Left
				Btn.ZIndex = 7
				Btn:SetAttribute("SearchName", tostring(name or ""))
				table.insert(searchableItems, Btn)
				Btn.Parent = SectionFrame
				Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)
				Btn.MouseButton1Click:Connect(function()
					local warnCfg = type(itemConfig) == "table" and itemConfig.WarnUI or nil
					if warnCfg then
						runWithWarnUI(ScreenGui, Theme, soundEnabled, warnCfg, tostring(name), callback, nil)
					elseif callback then
						pcall(callback)
					end
				end)
			end
			return section
		end
		return tabObj
	end

	return window
end

return RealmUI
