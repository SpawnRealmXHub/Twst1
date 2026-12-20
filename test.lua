--// RealmUI Module (Inline WarnUI, Nested IgnoreCheckbox + ConfigurationSaving, Smooth Outside _| Resize Grip, Theme-Synced Expanded Pill Card)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")

local LocalPlayer = Players.LocalPlayer
local TWEEN_INFO = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local RealmUI = {}
RealmUI.__index = RealmUI

local LucideIcons = {
	["home"] = "rbxassetid://10734949856",
	["settings"] = "rbxassetid://10734950309",
	["user"] = "rbxassetid://10735031441",
	["users"] = "rbxassetid://10735031601",
	["search"] = "rbxassetid://10735005431",
	["searchicon"] = "rbxassetid://132302594577680",
	["searchlisticon"] = "rbxassetid://140204894888200",
	["shield"] = "rbxassetid://10709791437",
	["realm"] = "rbxassetid://104743041312277",
	["realmicon"] = "rbxassetid://104743041312277",
	["infinity"] = "rbxassetid://10734950309",
	["zap"] = "rbxassetid://10735034606",
	["cpu"] = "rbxassetid://10734885834",
	["sparkles"] = "rbxassetid://10735016335",
	["arrowleft"] = "rbxassetid://10709767827",
	["roblox"] = "rbxassetid://7641125882",
	["warn"] = "rbxassetid://83610207246939",
	["warning"] = "rbxassetid://83610207246939",
	["alert"] = "rbxassetid://83610207246939",
}

local MUGSHOT_ASSET = "rbxthumb://type=AvatarHeadShot&id=1&w=150&h=150"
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

local MemorySettingsCache = {}
local MemoryConfigCache = {}
local SETTINGS_FILE = "SpawnRealmX_Settings.json"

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
	local raw = nil
	pcall(function()
		if isfile and isfile(SETTINGS_FILE) then
			raw = readfile(SETTINGS_FILE)
		end
	end)
	if not raw and MemorySettingsCache[SETTINGS_FILE] then
		raw = MemorySettingsCache[SETTINGS_FILE]
	end
	if type(raw) == "string" and #raw > 0 then
		local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(decoded) == "table" then
			for k, v in pairs(decoded) do defaults[k] = v end
		end
	end
	return defaults
end

local function saveSettings(tbl)
	local encoded = nil
	pcall(function() encoded = HttpService:JSONEncode(tbl) end)
	if not encoded then return end
	MemorySettingsCache[SETTINGS_FILE] = encoded
	pcall(function()
		if writefile then writefile(SETTINGS_FILE, encoded) end
	end)
end

local function loadElementConfigStore()
	local fileName = getConfigFileName()
	local raw = nil
	pcall(function()
		if isfile and isfile(fileName) then
			raw = readfile(fileName)
		end
	end)
	if not raw and MemoryConfigCache[fileName] then
		raw = MemoryConfigCache[fileName]
	end
	if type(raw) == "string" and #raw > 0 then
		local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
		if ok and type(decoded) == "table" then
			return decoded
		end
	end
	return {}
end

local function saveElementConfigStore(store)
	local fileName = getConfigFileName()
	local encoded = nil
	pcall(function() encoded = HttpService:JSONEncode(store) end)
	if not encoded then return end
	MemoryConfigCache[fileName] = encoded
	pcall(function()
		if writefile then writefile(fileName, encoded) end
	end)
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
	if h > 0 then
		return string.format("%dh %02dm", h, m)
	end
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

local function attachDrag(targetObject, handles, ignoreHandles, onTap)
	local dragging = false
	local moved = false
	local activeInput = nil
	local dragStart = Vector2.zero
	local startPos = Vector2.zero
	local activeTween = nil

	local function insideGui(gui, pos2D)
		if not gui or not gui.Parent then return false end
		if gui:IsA("GuiObject") and not gui.Visible then return false end
		local ap = gui.AbsolutePosition
		local as = gui.AbsoluteSize
		return pos2D.X >= ap.X and pos2D.X <= ap.X + as.X
			and pos2D.Y >= ap.Y and pos2D.Y <= ap.Y + as.Y
	end

	local function isIgnored(pos2D)
		if type(ignoreHandles) ~= "table" then return false end
		for _, g in ipairs(ignoreHandles) do
			if insideGui(g, pos2D) then return true end
		end
		return false
	end

	local function pointInside(pos2D)
		if not targetObject or not targetObject.Parent or not targetObject.Visible then return false end
		if isIgnored(pos2D) then return false end
		if type(handles) == "table" and #handles > 0 then
			for _, h in ipairs(handles) do
				if insideGui(h, pos2D) then return true end
			end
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
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local pos2D = Vector2.new(input.Position.X, input.Position.Y)
		if not pointInside(pos2D) then return end

		activeInput = input
		dragging = true
		moved = false
		dragStart = pos2D
		startPos = getCurrentOffsetPos()
		if activeTween then activeTween:Cancel() end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then
			return
		end
		local pos2D = Vector2.new(input.Position.X, input.Position.Y)
		local delta = pos2D - dragStart
		if delta.Magnitude > 6 then moved = true end
		targetObject.Position = UDim2.fromOffset(startPos.X + delta.X, startPos.Y + delta.Y)
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not dragging or input ~= activeInput then return end
		local wasTap = not moved
		dragging = false
		activeInput = nil
		if wasTap and onTap then
			task.defer(onTap)
		end
	end)

	return function(newPos, animate)
		dragging = false
		activeInput = nil
		moved = false
		if activeTween then activeTween:Cancel() end
		if not targetObject or not targetObject.Parent then return end
		if animate then
			activeTween = TweenService:Create(targetObject, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Position = newPos,
			})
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
		local ok = pcall(function()
			if not target.Parent or not gradA.Parent or not gradB.Parent then error("disposed") end
			rotA = (rotA + dt * 135) % 360
			rotB = (rotB - dt * 112) % 360
			gradA.Rotation = rotA
			gradB.Rotation = rotB
		end)
		if not ok and conn then conn:Disconnect() end
	end)

	return strokeA, strokeB
end

local function attachThemeDecor(parentFrame, theme, zIndex)
	local decor = Instance.new("Frame")
	decor.Name = "ThemeDecor"
	decor.Size = UDim2.new(1, 0, 1, 0)
	decor.BackgroundTransparency = 1
	decor.ClipsDescendants = true
	decor.ZIndex = zIndex or 2
	decor.Parent = parentFrame

	if theme.Style == "Infinity" then
		local halo = Instance.new("Frame")
		halo.Size = UDim2.new(0, 190, 0, 190)
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.new(0.72, 0, 0.55, 0)
		halo.BackgroundTransparency = 1
		halo.ZIndex = decor.ZIndex
		halo.Parent = decor
		Instance.new("UICorner", halo).CornerRadius = UDim.new(1, 0)
		local haloStroke = Instance.new("UIStroke")
		haloStroke.Thickness = 1.5
		haloStroke.Color = Color3.fromRGB(125, 232, 255)
		haloStroke.Transparency = 0.72
		haloStroke.Parent = halo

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

		local badge = Instance.new("TextLabel")
		badge.Size = UDim2.new(0, 86, 0, 22)
		badge.Position = UDim2.new(0, 8, 1, -30)
		badge.BackgroundColor3 = Color3.fromRGB(14, 28, 74)
		badge.BackgroundTransparency = 0.25
		badge.Text = "∞ LIMITLESS"
		badge.TextColor3 = Color3.fromRGB(130, 236, 255)
		badge.TextSize = 9.5
		badge.Font = Enum.Font.GothamBold
		badge.ZIndex = decor.ZIndex + 1
		badge.Parent = decor
		Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
		local bStroke = Instance.new("UIStroke")
		bStroke.Thickness = 1
		bStroke.Color = Color3.fromRGB(156, 92, 255)
		bStroke.Transparency = 0.45
		bStroke.Parent = badge

		task.spawn(function()
			local t = 0
			while halo and halo.Parent do
				local dt = RunService.RenderStepped:Wait()
				t += dt
				halo.Rotation = (t * 28) % 360
				haloStroke.Transparency = 0.65 + math.sin(t * 2.4) * 0.18
			end
		end)
	elseif theme.Style == "Christmas" then
		local bl = Instance.new("TextLabel")
		bl.Size = UDim2.new(0, 78, 0, 26)
		bl.Position = UDim2.new(0, 8, 1, -32)
		bl.BackgroundColor3 = Color3.fromRGB(14, 68, 48)
		bl.BackgroundTransparency = 0.2
		bl.Text = "🎄 ✨"
		bl.TextColor3 = Color3.fromRGB(255, 232, 166)
		bl.TextSize = 12
		bl.Font = Enum.Font.GothamBold
		bl.ZIndex = decor.ZIndex + 1
		bl.Parent = decor
		Instance.new("UICorner", bl).CornerRadius = UDim.new(1, 0)

		local tr = Instance.new("TextLabel")
		tr.Size = UDim2.new(0, 74, 0, 24)
		tr.Position = UDim2.new(1, -82, 0, 8)
		tr.BackgroundColor3 = Color3.fromRGB(148, 20, 34)
		tr.BackgroundTransparency = 0.2
		tr.Text = "❄️ 🎁"
		tr.TextColor3 = Color3.fromRGB(255, 240, 200)
		tr.TextSize = 11
		tr.Font = Enum.Font.GothamBold
		tr.ZIndex = decor.ZIndex + 1
		tr.Parent = decor
		Instance.new("UICorner", tr).CornerRadius = UDim.new(1, 0)
	end

	if theme.SnowEnabled then
		local rng = Random.new()
		for i = 1, 16 do
			local flake = Instance.new("Frame")
			local size = rng:NextInteger(2, 4)
			flake.Size = UDim2.new(0, size, 0, size)
			flake.Position = UDim2.new(rng:NextNumber(0.02, 0.98), 0, rng:NextNumber(-0.2, 0.9), 0)
			flake.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 224, 130) or Color3.fromRGB(240, 250, 255)
			flake.BackgroundTransparency = rng:NextNumber(0.2, 0.6)
			flake.BorderSizePixel = 0
			flake.ZIndex = decor.ZIndex
			flake.Parent = decor
			Instance.new("UICorner", flake).CornerRadius = UDim.new(1, 0)

			task.spawn(function()
				task.wait(rng:NextNumber(0, 1.5))
				while flake and flake.Parent do
					local startX = rng:NextNumber(0.02, 0.98)
					local driftX = math.clamp(startX + rng:NextNumber(-0.08, 0.08), 0.02, 0.98)
					local dur = rng:NextNumber(3.4, 6.2)
					flake.Position = UDim2.new(startX, 0, -0.06, 0)
					flake.BackgroundTransparency = rng:NextNumber(0.2, 0.55)
					local tw = TweenService:Create(flake, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
						Position = UDim2.new(driftX, 0, 1.06, 0),
						BackgroundTransparency = 0.92,
					})
					tw:Play()
					tw.Completed:Wait()
				end
			end)
		end
	end
end

local function createPillTagUI(parentContainer, tagConfig, theme, onDestroy)
	if type(tagConfig) == "string" then tagConfig = { Title = tagConfig } end
	if type(tagConfig) ~= "table" then return nil end

	local tText = hasText(tagConfig.Title or tagConfig.title or tagConfig.Text or tagConfig.text)
		and tostring(tagConfig.Title or tagConfig.title or tagConfig.Text or tagConfig.text) or nil
	if not tText then return nil end

	local tIcon = getIconAsset(tagConfig.Icon or tagConfig.icon)
	local tBgColor = tagConfig.Color or tagConfig.color or tagConfig.BackgroundColor or tagConfig.backgroundColor or theme.SurfaceAlt
	local tTextColor = tagConfig.TextColor or tagConfig.textColor or theme.Text

	local tagPill = Instance.new("Frame")
	tagPill.Size = UDim2.new(0, 0, 0, 22)
	tagPill.AutomaticSize = Enum.AutomaticSize.X
	tagPill.BackgroundColor3 = tBgColor
	tagPill.BorderSizePixel = 0
	tagPill.ZIndex = 8
	tagPill.Parent = parentContainer
	Instance.new("UICorner", tagPill).CornerRadius = UDim.new(1, 0)

	local pillStroke = Instance.new("UIStroke")
	pillStroke.Thickness = 1
	pillStroke.Transparency = 0.65
	pillStroke.Color = tTextColor
	pillStroke.Parent = tagPill

	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, tIcon ~= "" and 7 or 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.Parent = tagPill

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 4)
	layout.Parent = tagPill

	local img = nil
	if tIcon ~= "" then
		img = Instance.new("ImageLabel")
		img.Size = UDim2.new(0, 11, 0, 11)
		img.BackgroundTransparency = 1
		img.Image = tIcon
		img.ImageColor3 = tTextColor
		img.ZIndex = 9
		img.Parent = tagPill
	end

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0, 0, 1, 0)
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.BackgroundTransparency = 1
	lbl.Text = tText
	lbl.TextColor3 = tTextColor
	lbl.TextSize = 9.5
	lbl.Font = Enum.Font.GothamBold
	lbl.ZIndex = 9
	lbl.Parent = tagPill

	local destroyed = false
	local api = {}
	function api:SetText(newText)
		if not destroyed and hasText(newText) then lbl.Text = tostring(newText) end
	end
	function api:SetColor(newBg, newTextColor)
		if destroyed then return end
		if typeof(newBg) == "Color3" then tagPill.BackgroundColor3 = newBg end
		if typeof(newTextColor) == "Color3" then
			lbl.TextColor3 = newTextColor
			pillStroke.Color = newTextColor
			if img then img.ImageColor3 = newTextColor end
		end
	end
	function api:Destroy()
		if destroyed then return end
		destroyed = true
		if tagPill and tagPill.Parent then tagPill:Destroy() end
		if onDestroy then pcall(onDestroy) end
	end
	return api
end

local function escapePattern(s)
	return tostring(s):gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
end

local function getIgnoreConfig(opts)
	local raw = opts and opts.IgnoreCheckbox
	if type(raw) == "table" then
		local enabled = (raw.Enabled == true) or (raw.Visible == true)
		local saving = (raw.ConfigurationSaving == true)
		return enabled, saving
	end
	if raw == true then
		return true, false
	end
	return false, false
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

	local titleStr = hasText(opts.Title) and tostring(opts.Title) or "Confirmation"
	local subtitleStr = hasText(opts.Subtitle) and tostring(opts.Subtitle) or "ACTION CONFIRMATION"
	local descStr = hasText(opts.Description) and tostring(opts.Description) or ""

	local showIgnoreCheckbox = getIgnoreConfig(opts)
	local ignoreChecked = false

	local buttons = type(opts.Buttons) == "table" and opts.Buttons or {}
	local buttonCount = math.clamp(#buttons, 1, 4)

	local backdrop = Instance.new("TextButton")
	backdrop.Name = "SR_WarnBackdrop"
	backdrop.Size = UDim2.new(1, 0, 1, 0)
	backdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	backdrop.BackgroundTransparency = 0.55
	backdrop.AutoButtonColor = false
	backdrop.Text = ""
	backdrop.ZIndex = 120
	backdrop.Parent = parentGui

	local cardHeight = showIgnoreCheckbox and 242 or 206

	local card = Instance.new("Frame")
	card.Name = "SR_WarnCard"
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.Size = UDim2.new(0, 0, 0, 0)
	card.BackgroundColor3 = bgColor
	card.BackgroundTransparency = 0.04
	card.ClipsDescendants = true
	card.ZIndex = 121
	card.Parent = backdrop
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)

	local cardStroke = Instance.new("UIStroke")
	cardStroke.Thickness = 1.8
	cardStroke.Color = borderColor
	cardStroke.Transparency = 0.35
	cardStroke.Parent = card

	local iconBox = Instance.new("Frame")
	iconBox.Size = UDim2.new(0, 44, 0, 44)
	iconBox.Position = UDim2.new(0, 20, 0, 22)
	iconBox.BackgroundColor3 = theme.Surface
	iconBox.ZIndex = 122
	iconBox.Parent = card
	Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 10)
	local iconStroke = Instance.new("UIStroke")
	iconStroke.Thickness = 1.2
	iconStroke.Color = iconColor
	iconStroke.Transparency = 0.45
	iconStroke.Parent = iconBox

	local iconImg = Instance.new("ImageLabel")
	iconImg.AnchorPoint = Vector2.new(0.5, 0.5)
	iconImg.Position = UDim2.new(0.5, 0, 0.5, 0)
	iconImg.Size = UDim2.new(1, -12, 1, -12)
	iconImg.BackgroundTransparency = 1
	iconImg.Image = iconAsset
	iconImg.ImageColor3 = iconColor
	iconImg.ScaleType = Enum.ScaleType.Fit
	iconImg.ZIndex = 123
	iconImg.Parent = iconBox
	Instance.new("UIAspectRatioConstraint", iconImg).AspectRatio = 1

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(1, -92, 0, 14)
	subLbl.Position = UDim2.new(0, 76, 0, 20)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitleStr:upper()
	subLbl.TextColor3 = subtitleColor
	subLbl.TextSize = 9.5
	subLbl.Font = Enum.Font.GothamBold
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 122
	subLbl.Parent = card

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -92, 0, 24)
	titleLbl.Position = UDim2.new(0, 76, 0, 35)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = titleStr
	titleLbl.TextColor3 = textColor
	titleLbl.TextSize = 16.5
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
	titleLbl.ZIndex = 122
	titleLbl.Parent = card

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -40, 0, 56)
	descLbl.Position = UDim2.new(0, 20, 0, 74)
	descLbl.BackgroundTransparency = 1
	descLbl.Text = descStr
	descLbl.TextColor3 = mutedColor
	descLbl.TextSize = 11.5
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextWrapped = true
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	descLbl.ZIndex = 122
	descLbl.Parent = card

	if showIgnoreCheckbox then
		local checkRow = Instance.new("TextButton")
		checkRow.Name = "IgnoreMeRow"
		checkRow.Size = UDim2.new(1, -40, 0, 24)
		checkRow.Position = UDim2.new(0, 20, 1, -90)
		checkRow.BackgroundColor3 = theme.Surface
		checkRow.BackgroundTransparency = 0.45
		checkRow.AutoButtonColor = false
		checkRow.Text = ""
		checkRow.ZIndex = 125
		checkRow.Parent = card
		Instance.new("UICorner", checkRow).CornerRadius = UDim.new(0, 6)

		local box = Instance.new("Frame")
		box.Size = UDim2.new(0, 16, 0, 16)
		box.Position = UDim2.new(0, 6, 0.5, -8)
		box.BackgroundColor3 = theme.SurfaceAlt
		box.ZIndex = 126
		box.Parent = checkRow
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)
		local boxStroke = Instance.new("UIStroke")
		boxStroke.Thickness = 1.2
		boxStroke.Color = borderColor
		boxStroke.Transparency = 0.35
		boxStroke.Parent = box

		local checkMark = Instance.new("TextLabel")
		checkMark.Size = UDim2.new(1, 0, 1, 0)
		checkMark.BackgroundTransparency = 1
		checkMark.Text = "✓"
		checkMark.TextColor3 = theme.ToggleThumbOn
		checkMark.TextSize = 12
		checkMark.Font = Enum.Font.GothamBold
		checkMark.Visible = false
		checkMark.ZIndex = 127
		checkMark.Parent = box

		local checkLbl = Instance.new("TextLabel")
		checkLbl.Size = UDim2.new(1, -30, 1, 0)
		checkLbl.Position = UDim2.new(0, 28, 0, 0)
		checkLbl.BackgroundTransparency = 1
		checkLbl.Text = "Ignore Me"
		checkLbl.TextColor3 = textColor
		checkLbl.TextSize = 11
		checkLbl.Font = Enum.Font.GothamMedium
		checkLbl.TextXAlignment = Enum.TextXAlignment.Left
		checkLbl.ZIndex = 126
		checkLbl.Parent = checkRow

		checkRow.MouseButton1Click:Connect(function()
			playSound("rbxassetid://75698187458888", soundEnabled, 1.8)
			ignoreChecked = not ignoreChecked
			checkMark.Visible = ignoreChecked
			box.BackgroundColor3 = ignoreChecked and theme.Accent or theme.SurfaceAlt
		end)
	end

	local btnHolder = Instance.new("Frame")
	btnHolder.Size = UDim2.new(1, -40, 0, 38)
	btnHolder.Position = UDim2.new(0, 20, 1, -56)
	btnHolder.BackgroundTransparency = 1
	btnHolder.ZIndex = 122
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
		local tw = TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
		})
		tw:Play()
		tw.Completed:Connect(function()
			if backdrop and backdrop.Parent then backdrop:Destroy() end
		end)
	end

	local gap = 8 * (buttonCount - 1)
	for i = 1, buttonCount do
		local bCfg = type(buttons[i]) == "table" and buttons[i] or {}
		local bText = hasText(bCfg.Text or bCfg.Title) and tostring(bCfg.Text or bCfg.Title) or ("Option " .. i)
		local bBg = bCfg.Color or bCfg.BackgroundColor or (i == buttonCount and theme.Accent or theme.SurfaceAlt)
		local bTxtColor = bCfg.TextColor or (i == buttonCount and theme.ToggleThumbOn or textColor)

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1 / buttonCount, -gap / buttonCount, 1, 0)
		btn.BackgroundColor3 = bBg
		btn.Text = bText
		btn.TextColor3 = bTxtColor
		btn.TextSize = 11.5
		btn.Font = Enum.Font.GothamBold
		btn.ZIndex = 123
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
		Size = UDim2.new(0, 420, 0, cardHeight),
	}):Play()

	return {
		Close = closeModal,
		Instance = backdrop,
	}
end

local function runWithWarnUI(parentGui, theme, soundEnabled, opts, warnKey, onConfirm, onCancel)
	if type(opts) ~= "table" then
		if onConfirm then pcall(onConfirm) end
		return
	end

	local ignoreEnabled, ignoreSavingEnabled = getIgnoreConfig(opts)
	local storageKey = "warn_ignore:" .. tostring(warnKey or opts.Title or "default")

	if not ignoreEnabled or not ignoreSavingEnabled then
		print("[SpawnRealmX WarnUI] the configuration was off")
	end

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
		local isConfirm = b.Confirm
		if isConfirm == nil then
			isConfirm = (i == count and count > 1)
		end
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
	local savedCfg = loadSavedSettings()

	local windowConfigSaving = (config.ConfigurationSaving == true)

	local hasTitle = hasText(config.name or config.Name)
	local titleText = hasTitle and tostring(config.name or config.Name) or "REALM UI"
	local subText = hasText(config.subtitle or config.Subtitle) and tostring(config.subtitle or config.Subtitle) or nil
	local currentIconAsset = getIconAsset(config.UIicon or config.UiIcon)
	if currentIconAsset == "" then currentIconAsset = LucideIcons.realm end

	local soundEnabled = (config.SoundButtons ~= false)
	local userConfig = type(config.User) == "table" and config.User or nil
	local searchBarEnabled = (config.UiSearchBar == true)
	local pillUIWavesEnabled = (config.PillUIWaves == true)
	local pillUIFPSEnabled = (config.PillUIFPS == true)

	local loadingCfg = type(config.LoadingXUI) == "table" and config.LoadingXUI or nil
	local loadingXUIEnabled = (config.LoadingXUI == true)
		or (loadingCfg ~= nil and loadingCfg.Enabled == true)
	local loadingTitleText = hasText(config.LoadingTitle or config.loadingTitle or (loadingCfg and loadingCfg.Title))
		and tostring(config.LoadingTitle or config.loadingTitle or (loadingCfg and loadingCfg.Title)) or titleText
	local loadingSubtitleText = hasText(config.LoadingSubtitle or config.loadingSubtitle or (loadingCfg and loadingCfg.Subtitle))
		and tostring(config.LoadingSubtitle or config.loadingSubtitle or (loadingCfg and loadingCfg.Subtitle)) or (subText or "Loading...")

	getProtectedParent(true)

	local window = {}
	local searchFilterCallback = nil
	local positionResetters = {}
	local windowTagCount = 0
	local MAX_WINDOW_TAGS = 3
	local MAX_TAB_TAGS = 2

	local focusedBlurEnabled = (savedCfg.FocusedBlur ~= false)
	local blurStrength = math.clamp(tonumber(savedCfg.BlurSize) or 26, 8, 56)
	local themeSoundsEnabled = (savedCfg.ThemeSounds ~= false)
	local lastSoundVolume = math.clamp(tonumber(savedCfg.SoundVolume) or (Theme.SoundVolume or 0.45), 0.05, 1)
	local streamerModeEnabled = (savedCfg.StreamerMode == true)

	local originalTexts = setmetatable({}, { __mode = "k" })
	local originalImages = setmetatable({}, { __mode = "k" })
	local originalNametags = setmetatable({}, { __mode = "k" })
	local originalDisplayDist = setmetatable({}, { __mode = "k" })
	local guardedInstances = setmetatable({}, { __mode = "k" })
	local knownPlayerNames = {}
	local streamerConns = {}
	local streamerLoopRunning = false
	local clearingChatNow = false
	local onStreamerStateChanged = nil

	local function registerPlayerNames(plr)
		if not plr then return end
		if plr.Name and plr.Name ~= "" then knownPlayerNames[plr.Name] = true end
		if plr.DisplayName and plr.DisplayName ~= "" then knownPlayerNames[plr.DisplayName] = true end
	end

	for _, plr in ipairs(Players:GetPlayers()) do registerPlayerNames(plr) end
	if LocalPlayer then registerPlayerNames(LocalPlayer) end

	local function persistSettings()
		saveSettings({
			FocusedBlur = focusedBlurEnabled,
			BlurSize = blurStrength,
			ThemeSounds = themeSoundsEnabled,
			SoundVolume = lastSoundVolume,
			StreamerMode = streamerModeEnabled,
		})
	end

	local function isAvatarAsset(img)
		if type(img) ~= "string" or img == "" then return false end
		if img == MUGSHOT_ASSET then return false end
		local lower = img:lower()
		if lower:find("id=1&", 1, true) then return false end
		return lower:find("avatarheadshot", 1, true) ~= nil
			or lower:find("type=avatar", 1, true) ~= nil
			or lower:find("rbxthumb://type=avatar", 1, true) ~= nil
	end

	local function textContainsAnyPlayerName(txt)
		if type(txt) ~= "string" or #txt == 0 then return false end
		for nameKey in pairs(knownPlayerNames) do
			if nameKey ~= "" and txt:find(nameKey, 1, true) then
				return true
			end
		end
		return false
	end

	local function maskPlayerNamesInString(txt)
		local masked = txt
		for nameKey in pairs(knownPlayerNames) do
			if nameKey ~= "" then
				masked = masked:gsub("@" .. escapePattern(nameKey), "@Player")
				masked = masked:gsub(escapePattern(nameKey), "Player")
			end
		end
		return masked
	end

	local function clearChatHistory()
		if clearingChatNow then return end
		clearingChatNow = true

		for _, root in ipairs({ CoreGui, LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui") }) do
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					local pathLower = d:GetFullName():lower()
					local isChatHistoryContainer = pathLower:find("experiencechat", 1, true) ~= nil
						or pathLower:find("textchat", 1, true) ~= nil
						or pathLower:find("chat.frame", 1, true) ~= nil
					local isBubble = pathLower:find("bubblechat", 1, true) ~= nil or d.Name:lower():find("bubble", 1, true) ~= nil
					if isChatHistoryContainer and not isBubble then
						if d:IsA("ScrollingFrame") then
							for _, child in ipairs(d:GetChildren()) do
								if child:IsA("Frame") or child:IsA("TextLabel") or child:IsA("TextButton") then
									local cName = child.Name:lower()
									if cName:find("message", 1, true) or cName:find("msg", 1, true) or child:IsA("Frame") then
										pcall(function() child:Destroy() end)
									end
								end
							end
							d.CanvasSize = UDim2.new(0, 0, 0, 0)
						end
					end
				end
			end
		end

		pcall(function()
			StarterGui:SetCore("ChatMakeSystemMessage", { Text = "[/clear] Chat history cleared." })
		end)

		task.delay(0.2, function() clearingChatNow = false end)
	end

	local function isBubbleGui(inst)
		local cur = inst
		while cur and cur ~= game do
			local n = cur.Name:lower()
			if n:find("bubble", 1, true) or n:find("chatadorn", 1, true) then
				return true
			end
			cur = cur.Parent
		end
		return false
	end

	if LocalPlayer then
		LocalPlayer.Chatted:Connect(function(msg)
			if type(msg) == "string" and msg:lower():match("^%s*/clear%s*$") then
				task.defer(clearChatHistory)
			end
		end)
	end
	pcall(function()
		local cmd = TextChatService:FindFirstChild("SR_ClearCommand")
		if not cmd then
			cmd = Instance.new("TextChatCommand")
			cmd.Name = "SR_ClearCommand"
			cmd.PrimaryAlias = "/clear"
			cmd.Parent = TextChatService
			cmd.Triggered:Connect(function()
				task.defer(clearChatHistory)
			end)
		end
	end)

	local function maskHumanoidNametag(hum)
		if not streamerModeEnabled or not hum or not hum.Parent then return end
		if not hum:IsA("Humanoid") then return end
		if Players:GetPlayerFromCharacter(hum.Parent) then
			if originalDisplayDist[hum] == nil then
				originalDisplayDist[hum] = hum.DisplayDistanceType
			end
			if hum.DisplayDistanceType ~= Enum.HumanoidDisplayDistanceType.None then
				hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			end
		end
	end

	local function maskNametagInstance(inst)
		if not streamerModeEnabled or not inst or not inst.Parent then return end
		if inst:IsA("Humanoid") then
			maskHumanoidNametag(inst)
			return
		end
		if isBubbleGui(inst) then return end
		if inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
			local adornee = inst.Adornee
			local ancestorModel = inst:FindFirstAncestorOfClass("Model")
			local isPlayerTag = false
			for _, plr in ipairs(Players:GetPlayers()) do
				local char = plr.Character
				if char and (ancestorModel == char or (adornee and adornee:IsDescendantOf(char))) then
					isPlayerTag = true
					break
				end
				if inst.Name:find(plr.Name, 1, true) or (plr.DisplayName ~= "" and inst.Name:find(plr.DisplayName, 1, true)) then
					isPlayerTag = true
					break
				end
			end
			if isPlayerTag then
				if originalNametags[inst] == nil then originalNametags[inst] = inst.Enabled end
				inst.Enabled = false
			end
		end
	end

	local function maskTextInstance(inst)
		if not streamerModeEnabled or not inst or not inst.Parent then return end
		if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
		local txt = inst.Text
		if type(txt) ~= "string" or #txt == 0 then return end
		if not textContainsAnyPlayerName(txt) then return end

		if originalTexts[inst] == nil then originalTexts[inst] = txt end
		local masked = maskPlayerNamesInString(txt)
		if inst.Text ~= masked then inst.Text = masked end
	end

	local function maskImageInstance(inst)
		if not streamerModeEnabled or not inst or not inst.Parent then return end
		if not (inst:IsA("ImageLabel") or inst:IsA("ImageButton")) then return end
		if isAvatarAsset(inst.Image) then
			if originalImages[inst] == nil then originalImages[inst] = inst.Image end
			if inst.Image ~= MUGSHOT_ASSET then inst.Image = MUGSHOT_ASSET end
		end
	end

	local function hookInstanceForStreamer(inst)
		if not inst or guardedInstances[inst] then return end
		guardedInstances[inst] = true
		pcall(maskNametagInstance, inst)
		pcall(maskTextInstance, inst)
		pcall(maskImageInstance, inst)

		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			table.insert(streamerConns, inst:GetPropertyChangedSignal("Text"):Connect(function()
				if streamerModeEnabled then pcall(maskTextInstance, inst) end
			end))
		elseif inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
			table.insert(streamerConns, inst:GetPropertyChangedSignal("Image"):Connect(function()
				if streamerModeEnabled then pcall(maskImageInstance, inst) end
			end))
		elseif inst:IsA("Humanoid") then
			table.insert(streamerConns, inst:GetPropertyChangedSignal("DisplayDistanceType"):Connect(function()
				if streamerModeEnabled then pcall(maskHumanoidNametag, inst) end
			end))
		elseif inst:IsA("BillboardGui") or inst:IsA("SurfaceGui") then
			table.insert(streamerConns, inst:GetPropertyChangedSignal("Enabled"):Connect(function()
				if streamerModeEnabled then pcall(maskNametagInstance, inst) end
			end))
		end
	end

	local function sweepAllForStreamer()
		for _, plr in ipairs(Players:GetPlayers()) do
			registerPlayerNames(plr)
			local char = plr.Character
			if char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then pcall(maskHumanoidNametag, hum) end
			end
		end
		for _, root in ipairs({ CoreGui, LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"), workspace }) do
			if root then
				for _, d in ipairs(root:GetDescendants()) do
					if not streamerModeEnabled then break end
					if d:IsA("Humanoid") or d:IsA("BillboardGui") or d:IsA("SurfaceGui") then
						pcall(maskNametagInstance, d)
					elseif d:IsA("TextLabel") or d:IsA("TextButton") then
						pcall(maskTextInstance, d)
					elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
						pcall(maskImageInstance, d)
					end
				end
			end
		end
	end

	local function setStreamerMode(enabled)
		streamerModeEnabled = enabled
		for _, c in ipairs(streamerConns) do pcall(function() c:Disconnect() end) end
		table.clear(streamerConns)
		table.clear(guardedInstances)

		if enabled then
			local roots = { CoreGui, LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui"), workspace }
			for _, root in ipairs(roots) do
				if root then
					for _, d in ipairs(root:GetDescendants()) do hookInstanceForStreamer(d) end
					table.insert(streamerConns, root.DescendantAdded:Connect(function(d)
						task.defer(function()
							if streamerModeEnabled then hookInstanceForStreamer(d) end
						end)
					end))
				end
			end

			table.insert(streamerConns, Players.PlayerAdded:Connect(function(plr)
				registerPlayerNames(plr)
				if streamerModeEnabled then sweepAllForStreamer() end
				table.insert(streamerConns, plr.CharacterAdded:Connect(function(char)
					if streamerModeEnabled then
						local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
						if hum then maskHumanoidNametag(hum) end
						sweepAllForStreamer()
					end
				end))
			end))

			for _, plr in ipairs(Players:GetPlayers()) do
				table.insert(streamerConns, plr.CharacterAdded:Connect(function(char)
					if streamerModeEnabled then
						local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
						if hum then maskHumanoidNametag(hum) end
					end
				end))
			end

			if not streamerLoopRunning then
				streamerLoopRunning = true
				task.spawn(function()
					while streamerModeEnabled do
						pcall(sweepAllForStreamer)
						task.wait(0.8)
					end
					streamerLoopRunning = false
				end)
			end
		else
			for inst, orig in pairs(originalTexts) do
				pcall(function() if inst and inst.Parent then inst.Text = orig end end)
			end
			for inst, orig in pairs(originalImages) do
				pcall(function() if inst and inst.Parent then inst.Image = orig end end)
			end
			for inst, orig in pairs(originalNametags) do
				pcall(function() if inst and inst.Parent then inst.Enabled = orig end end)
			end
			for hum, orig in pairs(originalDisplayDist) do
				pcall(function() if hum and hum.Parent then hum.DisplayDistanceType = orig end end)
			end
			table.clear(originalTexts)
			table.clear(originalImages)
			table.clear(originalNametags)
			table.clear(originalDisplayDist)
		end

		if onStreamerStateChanged then pcall(onStreamerStateChanged, enabled) end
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
			TweenService:Create(blurEffect, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = targetSize,
			}):Play()
		end
	end

	local themeSound = nil
	local soundTween = nil
	local soundFadeToken = 0
	if hasText(Theme.SoundId) then
		themeSound = Instance.new("Sound")
		themeSound.Name = "SR_ThemeAudio"
		themeSound.SoundId = Theme.SoundId
		themeSound.Looped = true
		themeSound.Volume = lastSoundVolume
		themeSound.Parent = getProtectedParent(false)
	end

	local function setThemeSoundActive(active, instant)
		if not themeSound then return end
		soundFadeToken += 1
		local token = soundFadeToken
		if soundTween then soundTween:Cancel() end

		if active and themeSoundsEnabled then
			local targetVol = lastSoundVolume
			if themeSound.Volume <= 0.01 then themeSound.Volume = targetVol end
			if not themeSound.IsPlaying then
				themeSound:Resume()
				if not themeSound.IsPlaying then themeSound:Play() end
			end
			if instant then
				themeSound.Volume = targetVol
			else
				soundTween = TweenService:Create(themeSound, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
					Volume = targetVol,
				})
				soundTween:Play()
			end
		else
			if themeSound.Volume > 0.01 then lastSoundVolume = themeSound.Volume end
			if instant then
				themeSound:Pause()
			else
				soundTween = TweenService:Create(themeSound, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
					Volume = math.max(0.01, lastSoundVolume * 0.05),
				})
				soundTween:Play()
				soundTween.Completed:Connect(function(state)
					if token == soundFadeToken and state == Enum.PlaybackState.Completed then
						themeSound:Pause()
					end
				end)
			end
		end
	end

	local targetWidth = DEFAULT_WINDOW_WIDTH
	local targetHeight = DEFAULT_WINDOW_HEIGHT
	local Main = nil
	local resetWindowSize = nil

	local function resetAllPositions(animate)
		if resetWindowSize then pcall(resetWindowSize, animate) end
		for _, fn in ipairs(positionResetters) do pcall(fn, animate) end
	end

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "SR_MainGui"
	ScreenGui.Parent = getProtectedParent(false)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	ScreenGui.Destroying:Connect(function()
		pcall(function()
			setStreamerMode(false)
			if blurEffect and blurEffect.Parent then blurEffect:Destroy() end
			if themeSound and themeSound.Parent then themeSound:Destroy() end
		end)
	end)

	Main = Instance.new("Frame")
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

	-- Smooth outside bottom-right resize grip (_|), white at 0.6 transparency
	local ResizeGrip = Instance.new("TextButton")
	ResizeGrip.Name = "SR_ResizeGrip"
	ResizeGrip.Size = UDim2.new(0, 20, 0, 20)
	ResizeGrip.BackgroundTransparency = 1
	ResizeGrip.AutoButtonColor = false
	ResizeGrip.Text = ""
	ResizeGrip.Visible = false
	ResizeGrip.ZIndex = 65
	ResizeGrip.Parent = ScreenGui

	local resizeBase = Instance.new("Frame")
	resizeBase.Size = UDim2.new(1, 0, 0, 2.5)
	resizeBase.Position = UDim2.new(0, 0, 1, -2.5)
	resizeBase.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	resizeBase.BackgroundTransparency = 0.6
	resizeBase.BorderSizePixel = 0
	resizeBase.ZIndex = 66
	resizeBase.Parent = ResizeGrip
	Instance.new("UICorner", resizeBase).CornerRadius = UDim.new(1, 0)

	local resizeSide = Instance.new("Frame")
	resizeSide.Size = UDim2.new(0, 2.5, 1, 0)
	resizeSide.Position = UDim2.new(1, -2.5, 0, 0)
	resizeSide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	resizeSide.BackgroundTransparency = 0.6
	resizeSide.BorderSizePixel = 0
	resizeSide.ZIndex = 66
	resizeSide.Parent = ResizeGrip
	Instance.new("UICorner", resizeSide).CornerRadius = UDim.new(1, 0)

	local resizing = false
	local resizeInput = nil
	local resizeStartPos = Vector2.zero
	local resizeStartSize = Vector2.new(targetWidth, targetHeight)
	local desiredSize = Vector2.new(targetWidth, targetHeight)

	local function setGripHover(active)
		local targetTransp = active and 0.15 or 0.6
		local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(resizeBase, info, { BackgroundTransparency = targetTransp }):Play()
		TweenService:Create(resizeSide, info, { BackgroundTransparency = targetTransp }):Play()
	end

	resetWindowSize = function(animate)
		resizing = false
		resizeInput = nil
		targetWidth = DEFAULT_WINDOW_WIDTH
		targetHeight = DEFAULT_WINDOW_HEIGHT
		desiredSize = Vector2.new(targetWidth, targetHeight)
		if animate and Main.Visible then
			TweenService:Create(Main, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, targetWidth, 0, targetHeight),
			}):Play()
		else
			Main.Size = UDim2.new(0, targetWidth, 0, targetHeight)
		end
	end

	ResizeGrip.MouseEnter:Connect(function()
		if not resizing then setGripHover(true) end
	end)
	ResizeGrip.MouseLeave:Connect(function()
		if not resizing then setGripHover(false) end
	end)

	ResizeGrip.InputBegan:Connect(function(input)
		if resizing then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeInput = input
			resizeStartPos = Vector2.new(input.Position.X, input.Position.Y)
			resizeStartSize = Vector2.new(targetWidth, targetHeight)
			desiredSize = resizeStartSize
			setGripHover(true)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not resizing or input ~= resizeInput then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - resizeStartPos
			desiredSize = Vector2.new(
				math.clamp(resizeStartSize.X + delta.X, 420, 960),
				math.clamp(resizeStartSize.Y + delta.Y, 240, 640)
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if resizing and input == resizeInput then
			resizing = false
			resizeInput = nil
			targetWidth = desiredSize.X
			targetHeight = desiredSize.Y
			setGripHover(false)
		end
	end)

	RunService.RenderStepped:Connect(function(dt)
		if not ResizeGrip or not ResizeGrip.Parent then return end
		if resizing then
			local alpha = math.clamp(dt * 22, 0, 1)
			targetWidth += (desiredSize.X - targetWidth) * alpha
			targetHeight += (desiredSize.Y - targetHeight) * alpha
			Main.Size = UDim2.new(0, targetWidth, 0, targetHeight)
		end

		local show = Main.Visible and Main.AbsoluteSize.X > 140 and Main.AbsoluteSize.Y > 120
		ResizeGrip.Visible = show
		if show then
			local x = Main.AbsolutePosition.X + Main.AbsoluteSize.X - 4
			local y = Main.AbsolutePosition.Y + Main.AbsoluteSize.Y - 4
			ResizeGrip.Position = UDim2.fromOffset(x, y)
		end
	end)

	local ToggleBtnOuter = Instance.new("Frame")
	ToggleBtnOuter.Name = "ToggleBtnOuter"
	ToggleBtnOuter.AnchorPoint = Vector2.new(0.5, 0.5)
	ToggleBtnOuter.Size = UDim2.new(0, 48, 0, 48)
	ToggleBtnOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
	ToggleBtnOuter.BackgroundColor3 = Theme.Shell
	ToggleBtnOuter.BackgroundTransparency = 0.08
	ToggleBtnOuter.BorderSizePixel = 0
	ToggleBtnOuter.Active = true
	ToggleBtnOuter.Visible = false
	ToggleBtnOuter.ZIndex = 60
	ToggleBtnOuter.Parent = ScreenGui
	Instance.new("UICorner", ToggleBtnOuter).CornerRadius = UDim.new(1, 0)
	attachDualMovingBorders(ToggleBtnOuter, Theme, 2.2)

	local ToggleIcon = Instance.new("ImageLabel")
	ToggleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	ToggleIcon.Size = UDim2.new(0, 26, 0, 26)
	ToggleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	ToggleIcon.Rotation = 0
	ToggleIcon.BackgroundTransparency = 1
	ToggleIcon.Image = STUDIO_ICON
	ToggleIcon.ImageColor3 = Color3.fromRGB(77, 166, 255)
	ToggleIcon.ScaleType = Enum.ScaleType.Fit
	ToggleIcon.ZIndex = 61
	ToggleIcon.Parent = ToggleBtnOuter

	local setMainPos = nil

	local function openWindow()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		ToggleBtnOuter.Visible = false
		Main.Visible = true
		if setMainPos then setMainPos(UDim2.new(0.5, 0, 0.5, 0), false) end
		Main.Size = UDim2.new(0, 0, 0, 0)
		Main.Position = UDim2.new(0.5, 0, 0.5, 0)
		Main.BackgroundTransparency = 1
		TweenService:Create(Main, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetWidth, 0, targetHeight),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 0.04,
		}):Play()
		setFocusedBlur(true, false)
		setThemeSoundActive(true, false)
	end

	local setTogglePos = attachDrag(ToggleBtnOuter, { ToggleBtnOuter, ToggleIcon }, nil, openWindow)
	table.insert(positionResetters, function(animate)
		setTogglePos(UDim2.new(0.5, 0, 0.5, 0), animate)
	end)

	local WavesStatsFrame, StatsFrame, RightHeadshot = nil, nil, nil

	local function runLoader(afterDone)
		local MainFrame = Instance.new("Frame")
		MainFrame.Size = UDim2.new(1, 0, 1, 0)
		MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		MainFrame.BackgroundTransparency = 0.25
		MainFrame.ZIndex = 100
		MainFrame.Parent = ScreenGui

		local Container = Instance.new("Frame")
		Container.AnchorPoint = Vector2.new(0.5, 0.5)
		Container.Position = UDim2.new(0.5, 0, 0.5, 0)
		Container.Size = UDim2.new(0, 0, 0, 0)
		Container.BackgroundColor3 = Theme.Shell
		Container.ClipsDescendants = true
		Container.ZIndex = 101
		Container.Parent = MainFrame
		Instance.new("UICorner", Container).CornerRadius = UDim.new(0, 16)
		local cGrad = Instance.new("UIGradient")
		cGrad.Color = ColorSequence.new(Theme.GradA, Theme.GradB)
		cGrad.Rotation = 135
		cGrad.Parent = Container
		attachDualMovingBorders(Container, Theme, 2.5)
		attachThemeDecor(Container, Theme, 101)

		local HubTitle = Instance.new("TextLabel")
		HubTitle.Size = UDim2.new(1, -24, 0, 28)
		HubTitle.Position = UDim2.new(0, 12, 0, 22)
		HubTitle.BackgroundTransparency = 1
		HubTitle.Font = Enum.Font.GothamBlack
		HubTitle.Text = loadingTitleText
		HubTitle.TextColor3 = Theme.Text
		HubTitle.TextSize = 19
		HubTitle.ZIndex = 103
		HubTitle.Parent = Container

		local Subtitle = Instance.new("TextLabel")
		Subtitle.Size = UDim2.new(1, -24, 0, 16)
		Subtitle.Position = UDim2.new(0, 12, 0, 50)
		Subtitle.BackgroundTransparency = 1
		Subtitle.Font = Enum.Font.Code
		Subtitle.Text = loadingSubtitleText
		Subtitle.TextColor3 = Theme.Muted
		Subtitle.TextSize = 11
		Subtitle.Visible = hasText(loadingSubtitleText)
		Subtitle.ZIndex = 103
		Subtitle.Parent = Container

		local BarTrack = Instance.new("Frame")
		BarTrack.Size = UDim2.new(1, -56, 0, 7)
		BarTrack.Position = UDim2.new(0, 28, 0, 112)
		BarTrack.BackgroundColor3 = Theme.Surface
		BarTrack.ZIndex = 103
		BarTrack.Parent = Container
		Instance.new("UICorner", BarTrack).CornerRadius = UDim.new(1, 0)

		local BarFill = Instance.new("Frame")
		BarFill.Size = UDim2.new(0, 0, 1, 0)
		BarFill.BackgroundColor3 = Theme.Accent
		BarFill.ZIndex = 104
		BarTrack.Parent = Container
		BarFill.Parent = BarTrack
		Instance.new("UICorner", BarFill).CornerRadius = UDim.new(1, 0)

		local PctLbl = Instance.new("TextLabel")
		PctLbl.Size = UDim2.new(1, -48, 0, 20)
		PctLbl.Position = UDim2.new(0, 24, 0, 130)
		PctLbl.BackgroundTransparency = 1
		PctLbl.Font = Enum.Font.Code
		PctLbl.Text = "0%"
		PctLbl.TextColor3 = Theme.Text
		PctLbl.TextSize = 12
		PctLbl.ZIndex = 103
		PctLbl.Parent = Container

		TweenService:Create(Container, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 400, 0, 190),
		}):Play()
		setFocusedBlur(true, false)

		task.spawn(function()
			task.wait(0.2)
			for _, step in ipairs({ { 0.34, "34%" }, { 0.71, "71%" }, { 1, "100%" } }) do
				TweenService:Create(BarFill, TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
					Size = UDim2.new(step[1], 0, 1, 0),
				}):Play()
				PctLbl.Text = step[2]
				task.wait(0.35)
			end
			local fadeOut = TweenService:Create(Container, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Size = UDim2.new(0, 0, 0, 0),
			})
			fadeOut:Play()
			fadeOut.Completed:Wait()
			MainFrame:Destroy()
			if afterDone then afterDone() end
		end)
	end

	local function finishStartup()
		openWindow()
		if WavesStatsFrame then WavesStatsFrame.Visible = true end
		if StatsFrame then StatsFrame.Visible = true end
		if streamerModeEnabled then task.defer(function() setStreamerMode(true) end) end
	end

	if loadingXUIEnabled then
		task.defer(function() runLoader(finishStartup) end)
	else
		task.defer(finishStartup)
	end

	local Rail = Instance.new("Frame")
	Rail.Name = "Rail"
	Rail.Size = UDim2.new(0, 152, 1, -16)
	Rail.Position = UDim2.new(0, 8, 0, 8)
	Rail.BackgroundColor3 = Theme.Rail
	Rail.BackgroundTransparency = 0.2
	Rail.ZIndex = 4
	Rail.Parent = Main
	Instance.new("UICorner", Rail).CornerRadius = UDim.new(0, 12)

	local Topbar = Instance.new("Frame")
	Topbar.Name = "Topbar"
	Topbar.Size = UDim2.new(1, -12, 0, subText and 46 or 36)
	Topbar.Position = UDim2.new(0, 6, 0, 6)
	Topbar.BackgroundColor3 = Theme.Surface
	Topbar.BackgroundTransparency = 0.3
	Topbar.ZIndex = 5
	Topbar.Parent = Rail
	Instance.new("UICorner", Topbar).CornerRadius = UDim.new(0, 10)

	local WindowIcon = Instance.new("ImageLabel")
	WindowIcon.Size = UDim2.new(0, 20, 0, 20)
	WindowIcon.Position = UDim2.new(0, 9, 0.5, -10)
	WindowIcon.BackgroundTransparency = 1
	WindowIcon.Image = currentIconAsset
	WindowIcon.ImageColor3 = Theme.IconTint
	WindowIcon.ZIndex = 6
	WindowIcon.Parent = Topbar
	Instance.new("UICorner", WindowIcon).CornerRadius = UDim.new(1, 0)

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(1, -40, 0, 18)
	TitleLabel.Position = UDim2.new(0, 35, 0, subText and 6 or 9)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = titleText
	TitleLabel.TextColor3 = Theme.Text
	TitleLabel.TextSize = 12.5
	TitleLabel.Font = Enum.Font.GothamBlack
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLabel.ZIndex = 6
	TitleLabel.Parent = Topbar

	if subText then
		local SubTitleLabel = Instance.new("TextLabel")
		SubTitleLabel.Size = UDim2.new(1, -40, 0, 13)
		SubTitleLabel.Position = UDim2.new(0, 35, 0, 24)
		SubTitleLabel.BackgroundTransparency = 1
		SubTitleLabel.Text = subText
		SubTitleLabel.TextColor3 = Theme.Muted
		SubTitleLabel.TextSize = 9.5
		SubTitleLabel.Font = Enum.Font.GothamMedium
		SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
		SubTitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
		SubTitleLabel.ZIndex = 6
		SubTitleLabel.Parent = Topbar
	end

	local HeaderStrip = Instance.new("Frame")
	HeaderStrip.Size = UDim2.new(1, -174, 0, 40)
	HeaderStrip.Position = UDim2.new(0, 166, 0, 8)
	HeaderStrip.BackgroundColor3 = Theme.Rail
	HeaderStrip.BackgroundTransparency = 0.25
	HeaderStrip.Active = true
	HeaderStrip.ZIndex = 4
	HeaderStrip.Parent = Main
	Instance.new("UICorner", HeaderStrip).CornerRadius = UDim.new(0, 11)

	local WindowTagsContainer = Instance.new("ScrollingFrame")
	WindowTagsContainer.Size = UDim2.new(1, -118, 1, 0)
	WindowTagsContainer.Position = UDim2.new(0, 8, 0, 0)
	WindowTagsContainer.BackgroundTransparency = 1
	WindowTagsContainer.ScrollBarThickness = 0
	WindowTagsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	WindowTagsContainer.AutomaticCanvasSize = Enum.AutomaticSize.X
	WindowTagsContainer.Active = true
	WindowTagsContainer.ZIndex = 6
	WindowTagsContainer.Parent = HeaderStrip

	local WindowTagsLayout = Instance.new("UIListLayout")
	WindowTagsLayout.FillDirection = Enum.FillDirection.Horizontal
	WindowTagsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	WindowTagsLayout.Padding = UDim.new(0, 6)
	WindowTagsLayout.Parent = WindowTagsContainer

	function window:Tag(tagConfig)
		if windowTagCount >= MAX_WINDOW_TAGS then return nil end
		local tagApi = createPillTagUI(WindowTagsContainer, tagConfig, Theme, function()
			windowTagCount = math.max(0, windowTagCount - 1)
		end)
		if tagApi then windowTagCount += 1 end
		return tagApi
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
	SettingsBtn.Size = UDim2.new(0, 20, 0, 20)
	SettingsBtn.Position = UDim2.new(1, -104, 0.5, -10)
	SettingsBtn.BackgroundColor3 = Theme.Surface
	SettingsBtn.Image = LucideIcons.settings
	SettingsBtn.ImageColor3 = Theme.IconTint
	SettingsBtn.ScaleType = Enum.ScaleType.Fit
	SettingsBtn.ZIndex = 8
	SettingsBtn.Parent = HeaderStrip
	Instance.new("UICorner", SettingsBtn).CornerRadius = UDim.new(0, 6)

	setMainPos = attachDrag(Main, { Topbar, HeaderStrip }, { CloseBtn, MinBtn, SettingsBtn }, nil)
	table.insert(positionResetters, function(animate)
		setMainPos(UDim2.new(0.5, 0, 0.5, 0), animate)
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		local desc = windowConfigSaving
			and ("Are you sure you want to close " .. titleText .. "? The UI will close and your saved configuration will be kept.")
			or ("Are you sure you want to unload " .. titleText .. "? All active features, keybinds, and visual interfaces will be permanently destroyed.")

		createWarnModal(ScreenGui, Theme, soundEnabled, {
			Title = "Unload " .. titleText .. "?",
			Subtitle = "ACTION CONFIRMATION",
			Description = desc,
			Icon = WARN_ICON,
			IconColor = Theme.Accent,
			Buttons = {
				{
					Text = "Cancel",
					Color = Theme.SurfaceAlt,
					TextColor = Theme.Text,
				},
				{
					Text = windowConfigSaving and "Close" or "Unload",
					Color = Theme.Accent,
					TextColor = Theme.ToggleThumbOn,
					Callback = function()
						setFocusedBlur(false, true)
						pcall(function() getProtectedParent(false):Destroy() end)
					end,
				},
			},
		})
	end)

	local minimizing = false
	MinBtn.MouseButton1Click:Connect(function()
		if minimizing then return end
		minimizing = true
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		setFocusedBlur(false, false)
		setThemeSoundActive(false, false)
		local tw = TweenService:Create(Main, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
		})
		tw:Play()
		tw.Completed:Wait()
		Main.Visible = false
		ToggleBtnOuter.Visible = true
		minimizing = false
	end)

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
		SearchBox.Size = UDim2.new(1, -16, 1, 0)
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

		SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			if searchFilterCallback then pcall(searchFilterCallback, SearchBox.Text:lower()) end
		end)
		railTop += 32
	end

	local hasUserCard = (userConfig and userConfig.Enabled ~= false)
	local TabContainer = Instance.new("ScrollingFrame")
	TabContainer.Size = UDim2.new(1, -12, 1, -(railTop + (hasUserCard and 60 or 8)))
	TabContainer.Position = UDim2.new(0, 6, 0, railTop)
	TabContainer.BackgroundTransparency = 1
	TabContainer.ScrollBarThickness = 2
	TabContainer.ScrollBarImageColor3 = Theme.AccentSoft
	TabContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabContainer.ZIndex = 5
	TabContainer.Parent = Rail

	local TabList = Instance.new("UIListLayout")
	TabList.Padding = UDim.new(0, 5)
	TabList.SortOrder = Enum.SortOrder.LayoutOrder
	TabList.Parent = TabContainer

	local refreshProfileCard = nil
	if hasUserCard then
		local isAnonymous = (userConfig.Anonymous == true)
		local ProfileCard = Instance.new("TextButton")
		ProfileCard.Size = UDim2.new(1, -12, 0, 48)
		ProfileCard.Position = UDim2.new(0, 6, 1, -54)
		ProfileCard.BackgroundColor3 = Theme.Surface
		ProfileCard.AutoButtonColor = false
		ProfileCard.Text = ""
		ProfileCard.ZIndex = 6
		ProfileCard.Parent = Rail
		Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 10)

		local AvatarImg = Instance.new("ImageLabel")
		AvatarImg.Size = UDim2.new(0, 30, 0, 30)
		AvatarImg.Position = UDim2.new(0, 8, 0.5, -15)
		AvatarImg.BackgroundColor3 = Theme.SurfaceAlt
		AvatarImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
		AvatarImg.ZIndex = 7
		AvatarImg.Parent = ProfileCard
		Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

		local NameLbl = Instance.new("TextLabel")
		NameLbl.Size = UDim2.new(1, -44, 0, 15)
		NameLbl.Position = UDim2.new(0, 42, 0, 8)
		NameLbl.BackgroundTransparency = 1
		NameLbl.TextColor3 = Theme.Text
		NameLbl.TextSize = 10
		NameLbl.Font = Enum.Font.GothamBold
		NameLbl.TextXAlignment = Enum.TextXAlignment.Left
		NameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		NameLbl.ZIndex = 7
		NameLbl.Parent = ProfileCard

		local HandleLbl = Instance.new("TextLabel")
		HandleLbl.Size = UDim2.new(1, -44, 0, 13)
		HandleLbl.Position = UDim2.new(0, 42, 0, 24)
		HandleLbl.BackgroundTransparency = 1
		HandleLbl.TextColor3 = Theme.Muted
		HandleLbl.TextSize = 8.5
		HandleLbl.Font = Enum.Font.GothamMedium
		HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
		HandleLbl.ZIndex = 7
		HandleLbl.Parent = ProfileCard

		refreshProfileCard = function()
			local hide = isAnonymous or streamerModeEnabled
			if hide then
				AvatarImg.Image = MUGSHOT_ASSET
				NameLbl.Text = "Player"
				HandleLbl.Text = streamerModeEnabled and "Streamer Mode" or "Player"
			else
				NameLbl.Text = LocalPlayer.Name
				HandleLbl.Text = "@" .. LocalPlayer.Name
				task.spawn(function()
					pcall(function()
						if not (isAnonymous or streamerModeEnabled) then
							AvatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
						end
					end)
				end)
			end
		end
		refreshProfileCard()

		ProfileCard.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			if userConfig.Callback then pcall(userConfig.Callback) end
		end)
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
	TabsView.Position = UDim2.new(0, 0, 0, 0)
	TabsView.BackgroundTransparency = 1
	TabsView.ZIndex = 5
	TabsView.Parent = PagesHolder

	local SettingsView = Instance.new("ScrollingFrame")
	SettingsView.Size = UDim2.new(1, 0, 1, 0)
	SettingsView.Position = UDim2.new(1, 0, 0, 0)
	SettingsView.BackgroundTransparency = 1
	SettingsView.ScrollBarThickness = 2
	SettingsView.AutomaticCanvasSize = Enum.AutomaticSize.Y
	SettingsView.CanvasSize = UDim2.new(0, 0, 0, 0)
	SettingsView.Visible = false
	SettingsView.ZIndex = 5
	SettingsView.Parent = PagesHolder

	local SettingsHeader = Instance.new("Frame")
	SettingsHeader.Size = UDim2.new(1, -16, 0, 34)
	SettingsHeader.Position = UDim2.new(0, 8, 0, 6)
	SettingsHeader.BackgroundColor3 = Theme.Surface
	SettingsHeader.ZIndex = 6
	SettingsHeader.Parent = SettingsView
	Instance.new("UICorner", SettingsHeader).CornerRadius = UDim.new(0, 9)

	local BackBtn = Instance.new("ImageButton")
	BackBtn.Size = UDim2.new(0, 22, 0, 22)
	BackBtn.Position = UDim2.new(0, 6, 0.5, -11)
	BackBtn.BackgroundColor3 = Theme.SurfaceAlt
	BackBtn.Image = LucideIcons.arrowleft
	BackBtn.ImageColor3 = Theme.IconTint
	BackBtn.ScaleType = Enum.ScaleType.Fit
	BackBtn.ZIndex = 7
	BackBtn.Parent = SettingsHeader
	Instance.new("UICorner", BackBtn).CornerRadius = UDim.new(0, 6)

	local SettingsIcon = Instance.new("ImageLabel")
	SettingsIcon.Size = UDim2.new(0, 15, 0, 15)
	SettingsIcon.Position = UDim2.new(0, 35, 0.5, -7.5)
	SettingsIcon.BackgroundTransparency = 1
	SettingsIcon.Image = LucideIcons.settings
	SettingsIcon.ImageColor3 = Theme.IconTint
	SettingsIcon.ZIndex = 7
	SettingsIcon.Parent = SettingsHeader

	local SettingsTitle = Instance.new("TextLabel")
	SettingsTitle.Size = UDim2.new(1, -60, 1, 0)
	SettingsTitle.Position = UDim2.new(0, 56, 0, 0)
	SettingsTitle.BackgroundTransparency = 1
	SettingsTitle.Text = "Settings (Auto-Saved)"
	SettingsTitle.TextColor3 = Theme.Text
	SettingsTitle.TextSize = 11.5
	SettingsTitle.Font = Enum.Font.GothamBold
	SettingsTitle.TextXAlignment = Enum.TextXAlignment.Left
	SettingsTitle.ZIndex = 7
	SettingsTitle.Parent = SettingsHeader

	local SettingsCard = Instance.new("Frame")
	SettingsCard.Size = UDim2.new(1, -16, 0, 222)
	SettingsCard.Position = UDim2.new(0, 8, 0, 46)
	SettingsCard.BackgroundColor3 = Theme.Surface
	SettingsCard.ZIndex = 6
	SettingsCard.Parent = SettingsView
	Instance.new("UICorner", SettingsCard).CornerRadius = UDim.new(0, 10)

	local function makeSettingsToggle(yPos, labelText, descText, initialState, onToggle)
		local state = (initialState == true)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -20, 0, 34)
		row.Position = UDim2.new(0, 10, 0, yPos)
		row.BackgroundTransparency = 1
		row.ZIndex = 7
		row.Parent = SettingsCard

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -52, 0, 15)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 10.5
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 8
		lbl.Parent = row

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, -52, 0, 13)
		desc.Position = UDim2.new(0, 0, 0, 17)
		desc.BackgroundTransparency = 1
		desc.Text = descText
		desc.TextColor3 = Theme.Muted
		desc.TextSize = 8.5
		desc.Font = Enum.Font.Gotham
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.ZIndex = 8
		desc.Parent = row

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(0, 34, 0, 18)
		btn.Position = UDim2.new(1, -36, 0.5, -9)
		btn.BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff
		btn.Text = ""
		btn.ZIndex = 8
		btn.Parent = row
		Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
		knob.BackgroundColor3 = state and Theme.ToggleThumbOn or Theme.Text
		knob.ZIndex = 9
		knob.Parent = btn
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function applyState(newState)
			state = newState
			TweenService:Create(knob, TWEEN_INFO, {
				Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
				BackgroundColor3 = state and Theme.ToggleThumbOn or Theme.Text,
			}):Play()
			TweenService:Create(btn, TWEEN_INFO, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }):Play()
		end

		btn.MouseButton1Click:Connect(function()
			playSound("rbxassetid://75698187458888", soundEnabled, 2.0)
			applyState(not state)
			if onToggle then onToggle(state) end
		end)
		return applyState
	end

	local function makeSettingsSlider(yPos, labelText, minV, maxV, initialV, onChange)
		local val = math.clamp(initialV, minV, maxV)
		local span = math.max(1, maxV - minV)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -20, 0, 34)
		row.Position = UDim2.new(0, 10, 0, yPos)
		row.BackgroundTransparency = 1
		row.ZIndex = 7
		row.Parent = SettingsCard

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -54, 0, 14)
		lbl.BackgroundTransparency = 1
		lbl.Text = labelText
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 10
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 8
		lbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0, 46, 0, 14)
		valLbl.Position = UDim2.new(1, -46, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = tostring(val)
		valLbl.TextColor3 = Theme.Accent
		valLbl.TextSize = 10
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.ZIndex = 8
		valLbl.Parent = row

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, 0, 0, 6)
		bar.Position = UDim2.new(0, 0, 0, 22)
		bar.BackgroundColor3 = Theme.ToggleOff
		bar.ZIndex = 8
		bar.Parent = row
		Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new((val - minV) / span, 0, 1, 0)
		fill.BackgroundColor3 = Theme.Accent
		fill.ZIndex = 9
		fill.Parent = bar
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local dragging = false
		local function setValue(input)
			local pct = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
			val = math.floor(minV + (maxV - minV) * pct + 0.5)
			fill.Size = UDim2.new((val - minV) / span, 0, 1, 0)
			valLbl.Text = tostring(val)
			if onChange then onChange(val) end
		end

		bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				setValue(input)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				setValue(input)
			end
		end)
	end

	local setBlurToggleUI = makeSettingsToggle(8, "Enable Focused Blur", "Strong blur on open; off on minimize", focusedBlurEnabled, function(val)
		focusedBlurEnabled = val
		persistSettings()
		if Main.Visible then setFocusedBlur(val, false) end
	end)

	local setSoundToggleUI = makeSettingsToggle(46, "Enable Themes Sounds", "Pause/resume theme audio on minimize", themeSoundsEnabled, function(val)
		themeSoundsEnabled = val
		persistSettings()
		setThemeSoundActive(val and Main.Visible, false)
	end)

	makeSettingsSlider(86, "Focused Blur Strength", 8, 56, blurStrength, function(val)
		blurStrength = val
		persistSettings()
		if Main.Visible and focusedBlurEnabled then setFocusedBlur(true, true) end
	end)

	makeSettingsSlider(122, "Theme Audio %", 5, 100, math.floor(lastSoundVolume * 100 + 0.5), function(val)
		lastSoundVolume = val / 100
		persistSettings()
		if themeSound and themeSoundsEnabled and themeSound.IsPlaying then
			themeSound.Volume = lastSoundVolume
		end
	end)

	local setStreamerToggleUI = makeSettingsToggle(158, "Streamer Mode", "Instant join mask, /clear cmd, ID 1", streamerModeEnabled, function(val)
		setStreamerMode(val)
		persistSettings()
	end)

	local ResetCfgBtn = Instance.new("TextButton")
	ResetCfgBtn.Size = UDim2.new(1, -20, 0, 22)
	ResetCfgBtn.Position = UDim2.new(0, 10, 0, 196)
	ResetCfgBtn.BackgroundColor3 = Theme.SurfaceAlt
	ResetCfgBtn.Text = "Reset Saved Settings"
	ResetCfgBtn.TextColor3 = Theme.Text
	ResetCfgBtn.TextSize = 9.5
	ResetCfgBtn.Font = Enum.Font.GothamBold
	ResetCfgBtn.ZIndex = 8
	ResetCfgBtn.Parent = SettingsCard
	Instance.new("UICorner", ResetCfgBtn).CornerRadius = UDim.new(0, 7)

	ResetCfgBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		focusedBlurEnabled = true
		blurStrength = 26
		themeSoundsEnabled = true
		lastSoundVolume = Theme.SoundVolume or 0.45
		streamerModeEnabled = false
		persistSettings()
		setBlurToggleUI(true)
		setSoundToggleUI(true)
		setStreamerToggleUI(false)
		setStreamerMode(false)
		setFocusedBlur(true, false)
		setThemeSoundActive(true, false)
	end)

	local settingsOpen = false
	local function toggleSettingsView(open)
		settingsOpen = open
		if open then
			SettingsView.Visible = true
			SettingsView.Position = UDim2.new(1, 0, 0, 0)
			TweenService:Create(TabsView, TWEEN_INFO, { Position = UDim2.new(-1, 0, 0, 0) }):Play()
			local tw = TweenService:Create(SettingsView, TWEEN_INFO, { Position = UDim2.new(0, 0, 0, 0) })
			tw:Play()
			tw.Completed:Connect(function()
				if settingsOpen then TabsView.Visible = false end
			end)
		else
			TabsView.Visible = true
			TweenService:Create(SettingsView, TWEEN_INFO, { Position = UDim2.new(1, 0, 0, 0) }):Play()
			local tw = TweenService:Create(SettingsView, TWEEN_INFO, { Position = UDim2.new(0, 0, 0, 0) })
			tw:Play()
			tw.Completed:Connect(function()
				if not settingsOpen then SettingsView.Visible = false end
			end)
		end
	end

	SettingsBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		toggleSettingsView(not settingsOpen)
	end)

	BackBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		toggleSettingsView(false)
	end)

	local OnlineCardLbl, FpsCardLbl, PingCardLbl, PlrCardLbl = nil, nil, nil, nil
	local PillAvatarImg, PillNameLbl, PillSubLbl, PillTimerLbl = nil, nil, nil, nil
	local waveBar1, waveBar2, waveBar3 = nil, nil, nil
	local PingLabel, FpsLabel, PlayersLabel = nil, nil, nil
	local RadarDot = nil
	local currentRadarColor = getFpsRadarColor(60)
	local isPillExpanded = false

	if pillUIWavesEnabled then
		WavesStatsFrame = Instance.new("TextButton")
		WavesStatsFrame.Name = "WavesStatsFrame"
		WavesStatsFrame.Size = UDim2.new(0, 206, 0, 34)
		WavesStatsFrame.Position = UDim2.new(0.5, -103, 0, 8)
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
		local wavesGrad = Instance.new("UIGradient")
		wavesGrad.Color = ColorSequence.new(Theme.GradA, Theme.GradB)
		wavesGrad.Rotation = 135
		wavesGrad.Parent = WavesStatsFrame
		attachDualMovingBorders(WavesStatsFrame, Theme, 2.2)

		local CollapsedContainer = Instance.new("Frame")
		CollapsedContainer.Size = UDim2.new(1, 0, 0, 34)
		CollapsedContainer.BackgroundTransparency = 1
		CollapsedContainer.ZIndex = 51
		CollapsedContainer.Parent = WavesStatsFrame

		local RadarPulseHolder = Instance.new("Frame")
		RadarPulseHolder.Size = UDim2.new(0, 24, 0, 24)
		RadarPulseHolder.Position = UDim2.new(0, 5, 0.5, -12)
		RadarPulseHolder.BackgroundTransparency = 1
		RadarPulseHolder.ZIndex = 52
		RadarPulseHolder.Parent = CollapsedContainer

		RadarDot = Instance.new("Frame")
		RadarDot.AnchorPoint = Vector2.new(0.5, 0.5)
		RadarDot.Size = UDim2.new(0, 8, 0, 8)
		RadarDot.Position = UDim2.new(0.5, 0, 0.5, 0)
		RadarDot.BackgroundColor3 = currentRadarColor
		RadarDot.BorderSizePixel = 0
		RadarDot.ZIndex = 54
		RadarDot.Parent = RadarPulseHolder
		Instance.new("UICorner", RadarDot).CornerRadius = UDim.new(1, 0)

		local CenterIcon = Instance.new("ImageLabel")
		CenterIcon.Size = UDim2.new(0, 16, 0, 16)
		CenterIcon.Position = UDim2.new(0, 37, 0.5, -8)
		CenterIcon.BackgroundTransparency = 1
		CenterIcon.Image = (Theme.Style == "Infinity") and LucideIcons.infinity or currentIconAsset
		CenterIcon.ImageColor3 = Theme.IconTint
		CenterIcon.ZIndex = 52
		CenterIcon.Parent = CollapsedContainer
		Instance.new("UICorner", CenterIcon).CornerRadius = UDim.new(1, 0)

		local CenterTitle = Instance.new("TextLabel")
		CenterTitle.Size = UDim2.new(1, -98, 1, 0)
		CenterTitle.Position = UDim2.new(0, 60, 0, 0)
		CenterTitle.BackgroundTransparency = 1
		CenterTitle.Text = titleText
		CenterTitle.TextColor3 = Theme.Text
		CenterTitle.TextSize = 10
		CenterTitle.Font = Enum.Font.GothamBold
		CenterTitle.TextXAlignment = Enum.TextXAlignment.Left
		CenterTitle.TextTruncate = Enum.TextTruncate.AtEnd
		CenterTitle.ZIndex = 52
		CenterTitle.Parent = CollapsedContainer

		local WaveContainer = Instance.new("Frame")
		WaveContainer.Size = UDim2.new(0, 22, 0, 16)
		WaveContainer.Position = UDim2.new(1, -30, 0.5, -8)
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
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 4, 0, 8)
			bar.BackgroundColor3 = currentRadarColor
			bar.BorderSizePixel = 0
			bar.ZIndex = 53
			bar.Parent = WaveContainer
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
			return bar
		end
		waveBar1, waveBar2, waveBar3 = makeWaveBar(), makeWaveBar(), makeWaveBar()

		local ExpandedContainer = Instance.new("Frame")
		ExpandedContainer.Size = UDim2.new(1, -16, 0, 186)
		ExpandedContainer.Position = UDim2.new(0, 8, 0, 38)
		ExpandedContainer.BackgroundTransparency = 1
		ExpandedContainer.Visible = false
		ExpandedContainer.ZIndex = 51
		ExpandedContainer.Parent = WavesStatsFrame

		local execName = getExecutorName()
		local gameName = "Roblox Experience"
		local playingCountText = "—"
		local sessionStartClock = os.clock()

		local HeaderCard = Instance.new("Frame")
		HeaderCard.Size = UDim2.new(1, 0, 0, 62)
		HeaderCard.BackgroundColor3 = Theme.Surface
		HeaderCard.BackgroundTransparency = 0.25
		HeaderCard.ZIndex = 52
		HeaderCard.Parent = ExpandedContainer
		Instance.new("UICorner", HeaderCard).CornerRadius = UDim.new(0, 12)
		local hcStroke = Instance.new("UIStroke")
		hcStroke.Thickness = 1
		hcStroke.Color = Theme.Border
		hcStroke.Transparency = 0.82
		hcStroke.Parent = HeaderCard

		PillAvatarImg = Instance.new("ImageLabel")
		PillAvatarImg.Size = UDim2.new(0, 44, 0, 44)
		PillAvatarImg.Position = UDim2.new(0, 9, 0.5, -22)
		PillAvatarImg.BackgroundColor3 = Theme.SurfaceAlt
		PillAvatarImg.Image = MUGSHOT_ASSET
		PillAvatarImg.ZIndex = 53
		PillAvatarImg.Parent = HeaderCard
		Instance.new("UICorner", PillAvatarImg).CornerRadius = UDim.new(0, 10)

		PillTimerLbl = Instance.new("TextLabel")
		PillTimerLbl.Size = UDim2.new(0, 62, 0, 22)
		PillTimerLbl.Position = UDim2.new(1, -71, 0, 9)
		PillTimerLbl.BackgroundColor3 = Theme.SurfaceAlt
		PillTimerLbl.BackgroundTransparency = 0.2
		PillTimerLbl.Text = "0m 00s"
		PillTimerLbl.TextColor3 = Theme.Accent
		PillTimerLbl.TextSize = 9.5
		PillTimerLbl.Font = Enum.Font.GothamBold
		PillTimerLbl.ZIndex = 53
		PillTimerLbl.Parent = HeaderCard
		Instance.new("UICorner", PillTimerLbl).CornerRadius = UDim.new(0, 7)

		PillNameLbl = Instance.new("TextLabel")
		PillNameLbl.Size = UDim2.new(1, -134, 0, 16)
		PillNameLbl.Position = UDim2.new(0, 61, 0, 8)
		PillNameLbl.BackgroundTransparency = 1
		PillNameLbl.Text = LocalPlayer.DisplayName
		PillNameLbl.TextColor3 = Theme.Text
		PillNameLbl.TextSize = 11.5
		PillNameLbl.Font = Enum.Font.GothamBold
		PillNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		PillNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		PillNameLbl.ZIndex = 53
		PillNameLbl.Parent = HeaderCard

		PillSubLbl = Instance.new("TextLabel")
		PillSubLbl.Size = UDim2.new(1, -72, 0, 28)
		PillSubLbl.Position = UDim2.new(0, 61, 0, 25)
		PillSubLbl.BackgroundTransparency = 1
		PillSubLbl.Text = "@" .. LocalPlayer.Name .. " · " .. execName .. "\n" .. gameName
		PillSubLbl.TextColor3 = Theme.Muted
		PillSubLbl.TextSize = 9
		PillSubLbl.Font = Enum.Font.GothamMedium
		PillSubLbl.TextWrapped = true
		PillSubLbl.TextXAlignment = Enum.TextXAlignment.Left
		PillSubLbl.TextYAlignment = Enum.TextYAlignment.Top
		PillSubLbl.ZIndex = 53
		PillSubLbl.Parent = HeaderCard

		local function refreshPillIdentity()
			if streamerModeEnabled then
				PillAvatarImg.Image = MUGSHOT_ASSET
				PillNameLbl.Text = "Player"
				PillSubLbl.Text = "@Player · " .. execName .. "\n" .. gameName
			else
				PillNameLbl.Text = LocalPlayer.DisplayName
				PillSubLbl.Text = "@" .. LocalPlayer.Name .. " · " .. execName .. "\n" .. gameName
				task.spawn(function()
					pcall(function()
						if not streamerModeEnabled then
							PillAvatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
						end
					end)
				end)
			end
		end
		refreshPillIdentity()

		task.spawn(function()
			pcall(function()
				local info = MarketplaceService:GetProductInfo(game.PlaceId)
				if info and info.Name then
					gameName = info.Name
					refreshPillIdentity()
				end
			end)
			local ok, body = pcall(function()
				local req = (syn and syn.request) or (http and http.request) or request or http_request
				if req then
					local res = req({
						Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId),
						Method = "GET",
					})
					return res and res.Body
				end
				return game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId))
			end)
			if ok and type(body) == "string" then
				local decoded = HttpService:JSONDecode(body)
				local entry = decoded and decoded.data and decoded.data[1]
				if entry and type(entry.playing) == "number" then
					playingCountText = formatCount(entry.playing)
				end
			end
		end)

		local GridHolder = Instance.new("Frame")
		GridHolder.Size = UDim2.new(1, 0, 0, 74)
		GridHolder.Position = UDim2.new(0, 0, 0, 68)
		GridHolder.BackgroundTransparency = 1
		GridHolder.ZIndex = 52
		GridHolder.Parent = ExpandedContainer

		local function makeStatTile(colIndex, rowIndex, labelText)
			local tile = Instance.new("Frame")
			tile.Size = UDim2.new(0.5, -4, 0, 34)
			tile.Position = UDim2.new(colIndex == 0 and 0 or 0.5, colIndex == 0 and 0 or 4, 0, rowIndex == 0 and 0 or 40)
			tile.BackgroundColor3 = Theme.Surface
			tile.BackgroundTransparency = 0.25
			tile.ZIndex = 53
			tile.Parent = GridHolder
			Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 10)
			local tStroke = Instance.new("UIStroke")
			tStroke.Thickness = 1
			tStroke.Color = Theme.Border
			tStroke.Transparency = 0.85
			tStroke.Parent = tile

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -18, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = labelText
			lbl.TextColor3 = Theme.Text
			lbl.TextSize = 10
			lbl.Font = Enum.Font.GothamBold
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 54
			lbl.Parent = tile
			return lbl
		end

		FpsCardLbl = makeStatTile(0, 0, "FPS 60")
		PingCardLbl = makeStatTile(1, 0, "Ping 0 ms")
		PlrCardLbl = makeStatTile(0, 1, "Players 1")
		OnlineCardLbl = makeStatTile(1, 1, "Playing —")

		local RestoreBtn = Instance.new("TextButton")
		RestoreBtn.Size = UDim2.new(1, 0, 0, 34)
		RestoreBtn.Position = UDim2.new(0, 0, 0, 148)
		RestoreBtn.BackgroundColor3 = Theme.SurfaceAlt
		RestoreBtn.BackgroundTransparency = 0.15
		RestoreBtn.Text = ">  Restore Window"
		RestoreBtn.TextColor3 = Theme.Text
		RestoreBtn.TextSize = 10.5
		RestoreBtn.Font = Enum.Font.GothamBold
		RestoreBtn.ZIndex = 53
		RestoreBtn.Parent = ExpandedContainer
		Instance.new("UICorner", RestoreBtn).CornerRadius = UDim.new(0, 10)
		local rStroke = Instance.new("UIStroke")
		rStroke.Thickness = 1
		rStroke.Color = Theme.Accent
		rStroke.Transparency = 0.65
		rStroke.Parent = RestoreBtn

		local function setExpanded(state)
			isPillExpanded = state
			ExpandedContainer.Visible = isPillExpanded
			TweenService:Create(WavesCorner, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				CornerRadius = isPillExpanded and UDim.new(0, 16) or UDim.new(1, 0),
			}):Play()
			TweenService:Create(WavesStatsFrame, TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
				Size = isPillExpanded and UDim2.new(0, 356, 0, 232) or UDim2.new(0, 206, 0, 34),
			}):Play()
		end

		local setWavesPos = attachDrag(WavesStatsFrame, { WavesStatsFrame }, { RestoreBtn }, function()
			setExpanded(not isPillExpanded)
		end)

		RestoreBtn.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			setExpanded(false)
			resetAllPositions(true)
			openWindow()
		end)

		table.insert(positionResetters, function(animate)
			setExpanded(false)
			setWavesPos(UDim2.new(0.5, -103, 0, 8), animate)
		end)

		local prevStreamerHook = onStreamerStateChanged
		onStreamerStateChanged = function(enabled)
			if prevStreamerHook then pcall(prevStreamerHook, enabled) end
			refreshPillIdentity()
		end

		task.spawn(function()
			while WavesStatsFrame and WavesStatsFrame.Parent do
				if PillTimerLbl then
					PillTimerLbl.Text = formatElapsed(os.clock() - sessionStartClock)
				end
				if OnlineCardLbl then
					OnlineCardLbl.Text = "Playing " .. playingCountText
				end
				task.wait(1)
			end
		end)
	end

	local refreshTopRightMugshot = nil
	if pillUIFPSEnabled then
		StatsFrame = Instance.new("Frame")
		StatsFrame.Name = "StatsFrame"
		StatsFrame.Size = UDim2.new(0, 236, 0, 32)
		StatsFrame.Position = UDim2.new(1, -248, 0, 8)
		StatsFrame.BackgroundColor3 = Theme.Shell
		StatsFrame.BackgroundTransparency = 0.05
		StatsFrame.Visible = false
		StatsFrame.ZIndex = 50
		StatsFrame.Parent = ScreenGui
		Instance.new("UICorner", StatsFrame).CornerRadius = UDim.new(1, 0)
		attachDualMovingBorders(StatsFrame, Theme, 2.2)

		RightHeadshot = Instance.new("ImageLabel")
		RightHeadshot.Size = UDim2.new(0, 24, 0, 24)
		RightHeadshot.Position = UDim2.new(0, 5, 0.5, -12)
		RightHeadshot.BackgroundColor3 = Theme.SurfaceAlt
		RightHeadshot.ImageColor3 = Color3.fromRGB(255, 255, 255)
		RightHeadshot.ZIndex = 52
		RightHeadshot.Parent = StatsFrame
		Instance.new("UICorner", RightHeadshot).CornerRadius = UDim.new(1, 0)

		refreshTopRightMugshot = function()
			if streamerModeEnabled then
				RightHeadshot.Image = MUGSHOT_ASSET
			else
				task.spawn(function()
					pcall(function()
						if not streamerModeEnabled then
							RightHeadshot.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
						end
					end)
				end)
			end
		end
		refreshTopRightMugshot()

		local BadgeHolder = Instance.new("Frame")
		BadgeHolder.Size = UDim2.new(1, -35, 1, 0)
		BadgeHolder.Position = UDim2.new(0, 32, 0, 0)
		BadgeHolder.BackgroundTransparency = 1
		BadgeHolder.ZIndex = 51
		BadgeHolder.Parent = StatsFrame

		local StatsLayout = Instance.new("UIListLayout")
		StatsLayout.FillDirection = Enum.FillDirection.Horizontal
		StatsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		StatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		StatsLayout.Padding = UDim.new(0, 4)
		StatsLayout.Parent = BadgeHolder

		local function makeBadge(txt)
			local l = Instance.new("TextLabel")
			l.Size = UDim2.new(0, 62, 1, 0)
			l.BackgroundTransparency = 1
			l.Text = txt
			l.TextColor3 = Theme.Text
			l.TextSize = 8.5
			l.Font = Enum.Font.GothamBold
			l.ZIndex = 52
			l.Parent = BadgeHolder
			return l
		end
		PingLabel = makeBadge("0 MS")
		FpsLabel = makeBadge("60 FPS")
		PlayersLabel = makeBadge("1 PLR")
		local setStatsPos = attachDrag(StatsFrame, { StatsFrame }, nil, nil)
		table.insert(positionResetters, function(animate) setStatsPos(UDim2.new(1, -248, 0, 8), animate) end)
	end

	local prevStreamerHook2 = onStreamerStateChanged
	onStreamerStateChanged = function(enabled)
		if prevStreamerHook2 then pcall(prevStreamerHook2, enabled) end
		if refreshProfileCard then pcall(refreshProfileCard) end
		if refreshTopRightMugshot then pcall(refreshTopRightMugshot) end
	end

	local frameCount, fpsTimer, currentFps = 0, 0, 60
	local smoothH1, smoothH2, smoothH3 = 8, 10, 8
	RunService.RenderStepped:Connect(function(dt)
		pcall(function()
			fpsTimer += dt
			frameCount += 1
			if fpsTimer >= 0.5 then
				currentFps = math.floor((frameCount / fpsTimer) + 0.5)
				frameCount = 0
				fpsTimer = 0
				currentRadarColor = getFpsRadarColor(currentFps)
			end
			local ping = math.floor(LocalPlayer:GetNetworkPing() * 1000)
			local plrCount = #Players:GetPlayers()
			if FpsLabel then FpsLabel.Text = currentFps .. " FPS" end
			if PingLabel then PingLabel.Text = ping .. " MS" end
			if PlayersLabel then PlayersLabel.Text = plrCount .. " PLR" end
			if FpsCardLbl then FpsCardLbl.Text = "FPS " .. currentFps end
			if PingCardLbl then PingCardLbl.Text = "Ping " .. ping .. " ms" end
			if PlrCardLbl then PlrCardLbl.Text = "Players " .. plrCount end
			if RadarDot then RadarDot.BackgroundColor3 = currentRadarColor end
			if waveBar1 and waveBar2 and waveBar3 then
				local t = os.clock() * 4.5
				local alpha = math.clamp(dt * 12, 0, 1)
				smoothH1 += (math.clamp(10 + math.sin(t) * 5, 5, 16) - smoothH1) * alpha
				smoothH2 += (math.clamp(10 + math.sin(t + 1.1) * 5.5, 5, 16) - smoothH2) * alpha
				smoothH3 += (math.clamp(10 + math.sin(t + 2.2) * 5, 5, 16) - smoothH3) * alpha
				waveBar1.Size = UDim2.new(0, 4, 0, math.floor(smoothH1))
				waveBar2.Size = UDim2.new(0, 4, 0, math.floor(smoothH2))
				waveBar3.Size = UDim2.new(0, 4, 0, math.floor(smoothH3))
				waveBar1.BackgroundColor3 = currentRadarColor
				waveBar2.BackgroundColor3 = currentRadarColor
				waveBar3.BackgroundColor3 = currentRadarColor
			end
		end)
	end)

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
		tabConfig = type(tabConfig) == "table" and tabConfig or {}
		local tabName = hasText(tabConfig.name or tabConfig.Name) and tostring(tabConfig.name or tabConfig.Name) or "Tab"
		local tabIconId = getIconAsset(tabConfig.icon or tabConfig.Icon)

		local TabBtn = Instance.new("TextButton")
		TabBtn.Size = UDim2.new(1, 0, 0, 32)
		TabBtn.BackgroundColor3 = Theme.Surface
		TabBtn.Text = ""
		TabBtn.ClipsDescendants = true
		TabBtn.ZIndex = 6
		TabBtn.Parent = TabContainer
		Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 9)

		local GlowLine = Instance.new("Frame")
		GlowLine.Size = UDim2.new(0, 3, 0, 16)
		GlowLine.Position = UDim2.new(0, 4, 0.5, -8)
		GlowLine.BackgroundColor3 = Theme.Accent
		GlowLine.BackgroundTransparency = 1
		GlowLine.BorderSizePixel = 0
		GlowLine.ZIndex = 7
		GlowLine.Parent = TabBtn
		Instance.new("UICorner", GlowLine).CornerRadius = UDim.new(1, 0)

		if tabIconId ~= "" then
			local TIcon = Instance.new("ImageLabel")
			TIcon.Size = UDim2.new(0, 14, 0, 14)
			TIcon.Position = UDim2.new(0, 12, 0.5, -7)
			TIcon.BackgroundTransparency = 1
			TIcon.Image = tabIconId
			TIcon.ImageColor3 = Theme.IconTint
			TIcon.ZIndex = 8
			TIcon.Parent = TabBtn
		end

		local TabText = Instance.new("TextLabel")
		TabText.Size = UDim2.new(1, tabIconId ~= "" and -36 or -18, 1, 0)
		TabText.Position = UDim2.new(0, tabIconId ~= "" and 30 or 12, 0, 0)
		TabText.BackgroundTransparency = 1
		TabText.Text = tabName
		TabText.TextColor3 = Theme.Muted
		TabText.Font = Enum.Font.GothamMedium
		TabText.TextSize = 11.5
		TabText.TextXAlignment = Enum.TextXAlignment.Left
		TabText.TextTruncate = Enum.TextTruncate.AtEnd
		TabText.ZIndex = 8
		TabText.Parent = TabBtn

		local TabTagStrip = Instance.new("Frame")
		TabTagStrip.Size = UDim2.new(0, 74, 1, 0)
		TabTagStrip.Position = UDim2.new(1, -78, 0, 0)
		TabTagStrip.BackgroundTransparency = 1
		TabTagStrip.ZIndex = 8
		TabTagStrip.Parent = TabBtn

		local TabTagLayout = Instance.new("UIListLayout")
		TabTagLayout.FillDirection = Enum.FillDirection.Horizontal
		TabTagLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		TabTagLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		TabTagLayout.Padding = UDim.new(0, 3)
		TabTagLayout.Parent = TabTagStrip

		local Page = Instance.new("ScrollingFrame")
		Page.Size = UDim2.new(1, -12, 1, -10)
		Page.Position = UDim2.new(0, 6, 0, 5)
		Page.BackgroundTransparency = 1
		Page.ScrollBarThickness = 2
		Page.ScrollBarImageColor3 = Theme.AccentSoft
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
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			if settingsOpen then toggleSettingsView(false) end
			for _, t in ipairs(tabs) do
				t.Page.Visible = false
				TweenService:Create(t.Button, TWEEN_INFO, { BackgroundColor3 = Theme.Surface }):Play()
				TweenService:Create(t.Label, TWEEN_INFO, { TextColor3 = Theme.Muted }):Play()
				TweenService:Create(t.Glow, TWEEN_INFO, { BackgroundTransparency = 1 }):Play()
			end
			Page.Visible = true
			activeTabObject = tabObj
			TweenService:Create(TabBtn, TWEEN_INFO, { BackgroundColor3 = Theme.SurfaceAlt }):Play()
			TweenService:Create(TabText, TWEEN_INFO, { TextColor3 = Theme.Text }):Play()
			TweenService:Create(GlowLine, TWEEN_INFO, { BackgroundTransparency = 0 }):Play()
		end

		TabBtn.MouseButton1Click:Connect(selectTab)
		tabObj.Button, tabObj.Label, tabObj.Page, tabObj.Glow = TabBtn, TabText, Page, GlowLine
		tabObj.tagCount = 0
		table.insert(tabs, tabObj)
		if not activeTabObject then selectTab() end

		function tabObj:JumpTo() selectTab() end
		function tabObj:Tag(tagConfig)
			if tabObj.tagCount >= MAX_TAB_TAGS then return nil end
			local tagApi = createPillTagUI(TabTagStrip, tagConfig, Theme, function()
				tabObj.tagCount = math.max(0, tabObj.tagCount - 1)
			end)
			if tagApi then tabObj.tagCount += 1 end
			return tagApi
		end

		function tabObj:CreateSection(columnSide, sectionTitle)
			local section = {}
			local targetCol = (tostring(columnSide):lower() == "right") and RightCol or LeftCol
			local SectionFrame = Instance.new("Frame")
			SectionFrame.Size = UDim2.new(1, 0, 0, 36)
			SectionFrame.BackgroundColor3 = Theme.Surface
			SectionFrame.BackgroundTransparency = 0.15
			SectionFrame.BorderSizePixel = 0
			SectionFrame.ZIndex = 6
			SectionFrame.Parent = targetCol
			Instance.new("UICorner", SectionFrame).CornerRadius = UDim.new(0, 10)

			local SecTitle = Instance.new("TextLabel")
			SecTitle.Size = UDim2.new(1, -16, 0, 24)
			SecTitle.Position = UDim2.new(0, 10, 0, 0)
			SecTitle.BackgroundTransparency = 1
			SecTitle.Text = hasText(sectionTitle) and tostring(sectionTitle) or "Section"
			SecTitle.TextColor3 = Theme.Text
			SecTitle.TextSize = 11
			SecTitle.Font = Enum.Font.GothamBold
			SecTitle.TextXAlignment = Enum.TextXAlignment.Left
			SecTitle.ZIndex = 7
			SecTitle.Parent = SectionFrame

			local InnerList = Instance.new("UIListLayout")
			InnerList.Padding = UDim.new(0, 5)
			InnerList.HorizontalAlignment = Enum.HorizontalAlignment.Center
			InnerList.Parent = SectionFrame

			InnerList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				SectionFrame.Size = UDim2.new(1, 0, 0, InnerList.AbsoluteContentSize.Y + 12)
			end)

			local function isItemSavingEnabled(itemCfg)
				if windowConfigSaving then
					return true
				end
				return type(itemCfg) == "table" and itemCfg.ConfigurationSaving == true
			end

			function section:CreateToggle(name, desc, default, callback, itemConfig)
				if type(callback) == "table" and itemConfig == nil then
					itemConfig = callback
					callback = nil
				end
				local saveThis = isItemSavingEnabled(itemConfig)
				local key = "toggle:" .. tabName .. ":" .. tostring(sectionTitle) .. ":" .. tostring(name or "Toggle")
				local state = (default == true)
				if saveThis then
					local store = loadElementConfigStore()
					if store[key] ~= nil then state = (store[key] == true) end
				end

				local hasDesc = hasText(desc)
				local ToggleItem = Instance.new("Frame")
				ToggleItem.Size = UDim2.new(1, -14, 0, hasDesc and 36 or 26)
				ToggleItem.BackgroundTransparency = 1
				ToggleItem:SetAttribute("SearchName", tostring(name or "") .. " " .. tostring(desc or ""))
				table.insert(searchableItems, ToggleItem)
				ToggleItem.Parent = SectionFrame

				local Label = Instance.new("TextLabel")
				Label.Size = UDim2.new(1, -48, 0, 15)
				Label.Position = UDim2.new(0, 4, 0, hasDesc and 2 or 5)
				Label.BackgroundTransparency = 1
				Label.Text = tostring(name or "Toggle")
				Label.TextColor3 = Theme.Text
				Label.TextSize = 10.5
				Label.Font = Enum.Font.GothamMedium
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.ZIndex = 7
				Label.Parent = ToggleItem

				if hasDesc then
					local DescLabel = Instance.new("TextLabel")
					DescLabel.Size = UDim2.new(1, -48, 0, 12)
					DescLabel.Position = UDim2.new(0, 4, 0, 18)
					DescLabel.BackgroundTransparency = 1
					DescLabel.Text = tostring(desc)
					DescLabel.TextColor3 = Theme.Muted
					DescLabel.TextSize = 8.5
					DescLabel.Font = Enum.Font.Gotham
					DescLabel.TextXAlignment = Enum.TextXAlignment.Left
					DescLabel.ZIndex = 7
					DescLabel.Parent = ToggleItem
				end

				local TBtn = Instance.new("TextButton")
				TBtn.Size = UDim2.new(0, 34, 0, 18)
				TBtn.Position = UDim2.new(1, -36, 0.5, -9)
				TBtn.BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff
				TBtn.Text = ""
				TBtn.ZIndex = 7
				TBtn.Parent = ToggleItem
				Instance.new("UICorner", TBtn).CornerRadius = UDim.new(1, 0)

				local Circle = Instance.new("Frame")
				Circle.Size = UDim2.new(0, 12, 0, 12)
				Circle.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
				Circle.BackgroundColor3 = state and Theme.ToggleThumbOn or Theme.Text
				Circle.ZIndex = 8
				Circle.Parent = TBtn
				Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

				if saveThis and state then
					task.defer(function() pcall(callback, state) end)
				end

				TBtn.MouseButton1Click:Connect(function()
					playSound("rbxassetid://75698187458888", soundEnabled, 2.0)
					local nextState = not state
					local function applyToggle()
						state = nextState
						TweenService:Create(Circle, TWEEN_INFO, {
							Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
							BackgroundColor3 = state and Theme.ToggleThumbOn or Theme.Text,
						}):Play()
						TweenService:Create(TBtn, TWEEN_INFO, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }):Play()
						if saveThis then
							local store = loadElementConfigStore()
							store[key] = state
							saveElementConfigStore(store)
						end
						if callback then pcall(callback, state) end
					end

					local warnCfg = type(itemConfig) == "table" and itemConfig.WarnUI or nil
					if warnCfg then
						runWithWarnUI(ScreenGui, Theme, soundEnabled, warnCfg, key, applyToggle, nil)
					else
						applyToggle()
					end
				end)
			end

			function section:CreateButton(name, callback, itemConfig)
				if type(callback) == "table" and itemConfig == nil then
					itemConfig = callback
					callback = nil
				end
				local saveThis = isItemSavingEnabled(itemConfig)
				local key = "button:" .. tabName .. ":" .. tostring(sectionTitle) .. ":" .. tostring(name or "Button")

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

				if saveThis then
					local store = loadElementConfigStore()
					if store[key] == true then
						Btn.Text = "  " .. tostring(name or "Button") .. "  [Saved]"
					end
				end

				Btn.MouseButton1Click:Connect(function()
					playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
					local function executeBtn()
						if saveThis then
							local store = loadElementConfigStore()
							store[key] = true
							saveElementConfigStore(store)
							Btn.Text = "  " .. tostring(name or "Button") .. "  [Saved]"
						end
						if callback then pcall(callback) end
					end

					local warnCfg = type(itemConfig) == "table" and itemConfig.WarnUI or nil
					if warnCfg then
						runWithWarnUI(ScreenGui, Theme, soundEnabled, warnCfg, key, executeBtn, nil)
					else
						executeBtn()
					end
				end)
			end

			function section:CreateSlider(name, min, max, default, callback, itemConfig)
				if type(callback) == "table" and itemConfig == nil then
					itemConfig = callback
					callback = nil
				end
				min = tonumber(min) or 0
				max = tonumber(max) or 100
				local saveThis = isItemSavingEnabled(itemConfig)
				local key = "slider:" .. tabName .. ":" .. tostring(sectionTitle) .. ":" .. tostring(name or "Slider")
				local value = math.clamp(tonumber(default) or min, min, max)
				if saveThis then
					local store = loadElementConfigStore()
					if type(store[key]) == "number" then
						value = math.clamp(store[key], min, max)
					end
				end
				local span = (max == min) and 1 or (max - min)

				local SliderItem = Instance.new("Frame")
				SliderItem.Size = UDim2.new(1, -14, 0, 38)
				SliderItem.BackgroundTransparency = 1
				SliderItem:SetAttribute("SearchName", tostring(name or ""))
				table.insert(searchableItems, SliderItem)
				SliderItem.Parent = SectionFrame

				local Label = Instance.new("TextLabel")
				Label.Size = UDim2.new(1, -54, 0, 15)
				Label.Position = UDim2.new(0, 4, 0, 2)
				Label.BackgroundTransparency = 1
				Label.Text = tostring(name or "Slider")
				Label.TextColor3 = Theme.Text
				Label.TextSize = 10.5
				Label.Font = Enum.Font.GothamMedium
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.ZIndex = 7
				Label.Parent = SliderItem

				local ValLabel = Instance.new("TextLabel")
				ValLabel.Size = UDim2.new(0, 48, 0, 15)
				ValLabel.Position = UDim2.new(1, -50, 0, 2)
				ValLabel.BackgroundTransparency = 1
				ValLabel.Text = tostring(value)
				ValLabel.TextColor3 = Theme.Text
				ValLabel.TextSize = 10.5
				ValLabel.Font = Enum.Font.GothamBold
				ValLabel.TextXAlignment = Enum.TextXAlignment.Right
				ValLabel.ZIndex = 7
				ValLabel.Parent = SliderItem

				local SliderBar = Instance.new("Frame")
				SliderBar.Size = UDim2.new(1, -8, 0, 6)
				SliderBar.Position = UDim2.new(0, 4, 0, 24)
				SliderBar.BackgroundColor3 = Theme.ToggleOff
				SliderBar.BorderSizePixel = 0
				SliderBar.ZIndex = 7
				SliderBar.Parent = SliderItem
				Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(1, 0)

				local SliderFill = Instance.new("Frame")
				SliderFill.Size = UDim2.new((value - min) / span, 0, 1, 0)
				SliderFill.BackgroundColor3 = Theme.Accent
				SliderFill.BorderSizePixel = 0
				SliderFill.ZIndex = 8
				SliderFill.Parent = SliderBar
				Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

				if saveThis then
					task.defer(function() pcall(callback, value) end)
				end

				local function commitSliderValue(newVal)
					value = newVal
					local pct = (value - min) / span
					SliderFill.Size = UDim2.new(pct, 0, 1, 0)
					ValLabel.Text = tostring(value)
					if saveThis then
						local store = loadElementConfigStore()
						store[key] = value
						saveElementConfigStore(store)
					end
					if callback then pcall(callback, value) end
				end

				local dragging = false
				local lastInput = nil
				local function updateSlider(input, finalize)
					if not input then return end
					local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / math.max(1, SliderBar.AbsoluteSize.X), 0, 1)
					local candidate = math.floor(min + (max - min) * pos)
					local warnCfg = type(itemConfig) == "table" and itemConfig.WarnUI or nil
					if warnCfg and finalize and candidate ~= value then
						runWithWarnUI(ScreenGui, Theme, soundEnabled, warnCfg, key, function()
							commitSliderValue(candidate)
						end, function()
							local curPct = (value - min) / span
							SliderFill.Size = UDim2.new(curPct, 0, 1, 0)
							ValLabel.Text = tostring(value)
						end)
					elseif not warnCfg then
						commitSliderValue(candidate)
					else
						SliderFill.Size = UDim2.new(pos, 0, 1, 0)
						ValLabel.Text = tostring(candidate)
					end
				end

				SliderBar.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						dragging = true
						lastInput = input
						updateSlider(input, false)
					end
				end)
				UserInputService.InputEnded:Connect(function(input)
					if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
						dragging = false
						updateSlider(lastInput or input, true)
						lastInput = nil
					end
				end)
				UserInputService.InputChanged:Connect(function(input)
					if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
						lastInput = input
						updateSlider(input, false)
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
