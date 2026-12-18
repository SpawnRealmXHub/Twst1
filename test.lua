--// RealmUI Module (Delta Look + Moving Border Lines + SpawnRealm Features)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local TWEEN_INFO = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local RealmUI = {}
RealmUI.__index = RealmUI

local Theme = {
	Shell      = Color3.fromRGB(11, 12, 16),
	Rail       = Color3.fromRGB(15, 17, 22),
	Surface    = Color3.fromRGB(21, 24, 31),
	SurfaceAlt = Color3.fromRGB(29, 33, 43),
	Accent     = Color3.fromRGB(155, 220, 255),
	AccentSoft = Color3.fromRGB(68, 125, 165),
	Border     = Color3.fromRGB(44, 52, 66),
	Text       = Color3.fromRGB(242, 246, 252),
	Muted      = Color3.fromRGB(132, 142, 158),
	ToggleOn   = Color3.fromRGB(46, 204, 113),
	ToggleOff  = Color3.fromRGB(45, 45, 52),
}

local LucideIcons = {
	["home"] = "rbxassetid://10734949856",
	["settings"] = "rbxassetid://10734950309",
	["user"] = "rbxassetid://10735031441",
	["users"] = "rbxassetid://10735031601",
	["search"] = "rbxassetid://10735005431",
	["searchicon"] = "rbxassetid://132302594577680",
	["searchlisticon"] = "rbxassetid://140204894888200",
	["menu"] = "rbxassetid://10734978184",
	["grid"] = "rbxassetid://10734941926",
	["list"] = "rbxassetid://10734974026",
	["folder"] = "rbxassetid://10734928173",
	["star"] = "rbxassetid://10735016335",
	["heart"] = "rbxassetid://10734944967",
	["shield"] = "rbxassetid://10709791437",
	["sword"] = "rbxassetid://10747371351",
	["combat"] = "rbxassetid://10747371351",
	["crosshair"] = "rbxassetid://10734885564",
	["zap"] = "rbxassetid://10735034606",
	["flame"] = "rbxassetid://10734927237",
	["skull"] = "rbxassetid://10735008064",
	["lock"] = "rbxassetid://10734975736",
	["unlock"] = "rbxassetid://10735027877",
	["key"] = "rbxassetid://10734963503",
	["cpu"] = "rbxassetid://10734885834",
	["terminal"] = "rbxassetid://10735024403",
	["code"] = "rbxassetid://10734884242",
	["refresh"] = "rbxassetid://10734998706",
	["trash"] = "rbxassetid://10735026916",
	["download"] = "rbxassetid://10734914175",
	["upload"] = "rbxassetid://10735028475",
	["play"] = "rbxassetid://10734992435",
	["pause"] = "rbxassetid://10734983059",
	["chevronright"] = "rbxassetid://10734886616",
}

local function getIconAsset(input)
	if not input then return "" end
	local str = tostring(input)
	if str:match("^rbxassetid://") or str:match("^http") then
		return str
	end
	local formatted = str:lower():gsub("[^a-z]", "")
	return LucideIcons[formatted] or str
end

local function getExecutorName()
	local success, name = pcall(function()
		return identifyexecutor and identifyexecutor()
			or (syn and "Synapse")
			or (KRNL_LOADED and "Krnl")
			or (fluxus and "Fluxus")
			or "Delta"
	end)
	return success and name or "Delta"
end

local function formatNumber(value)
	if not value then return "0" end
	if value >= 1e12 then
		return string.format("%.1fT", value / 1e12)
	elseif value >= 1e9 then
		return string.format("%.1fB", value / 1e9)
	elseif value >= 1e6 then
		return string.format("%.1fM", value / 1e6)
	elseif value >= 1e3 then
		return string.format("%.1fK", value / 1e3)
	else
		return tostring(value)
	end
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
	if not enabled or not soundId then return end
	pcall(function()
		local sound = Instance.new("Sound")
		sound.SoundId = soundId
		sound.Volume = volume or 1.5
		sound.Parent = getProtectedParent(false)
		sound:Play()
		sound.Ended:Connect(function()
			sound:Destroy()
		end)
	end)
end

local function makeDraggable(handle, object)
	local dragging, dragInput, dragStart, startPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = object.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local function attachMovingStroke(target, thickness, color)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 2.4
	stroke.Color = color or Color3.fromRGB(255, 255, 255)
	stroke.Parent = target

	local grad = Instance.new("UIGradient")
	grad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.15, 0.1),
		NumberSequenceKeypoint.new(0.35, 0.9),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(0.65, 0.9),
		NumberSequenceKeypoint.new(0.85, 0.1),
		NumberSequenceKeypoint.new(1, 0),
	})
	grad.Parent = stroke

	task.spawn(function()
		while grad and grad.Parent do
			TweenService:Create(grad, TweenInfo.new(2.8, Enum.EasingStyle.Linear), {
				Rotation = grad.Rotation + 360,
			}):Play()
			task.wait(2.8)
		end
	end)

	return stroke, grad
end

function RealmUI.CreateWindow(config)
	config = config or {}
	local titleText = config.name or config.Name or "REALM UI"
	local subText = config.subtitle or config.Subtitle or "Delta Edition"
	local iconId = getIconAsset(config.UIicon or config.UiIcon or "shield")
	local soundEnabled = (config.SoundButtons ~= false)
	local userConfig = config.User or nil
	local searchBarEnabled = (config.UiSearchBar == true)

	local pillUIWavesEnabled = (config.PillUIWaves == true)
	local pillUIFPSEnabled = (config.PillUIFPS == true)

	local loadingCfg = type(config.LoadingXUI) == "table" and config.LoadingXUI or {}
	local loadingXUIEnabled = (config.LoadingXUI == true) or (type(config.LoadingXUI) == "table" and loadingCfg.Enabled ~= false)
	local loadingTitleText = config.LoadingTitle or config.loadingTitle or loadingCfg.LoadingTitle or loadingCfg.Title or titleText
	local loadingSubtitleText = config.LoadingSubtitle or config.loadingSubtitle or loadingCfg.LoadingSubtitle or loadingCfg.Subtitle or subText

	getProtectedParent(true)

	local window = {}
	local searchFilterCallback = nil

	local ScreenGui = Instance.new("ScreenGui")
	ScreenGui.Name = "SR_MainGui"
	ScreenGui.Parent = getProtectedParent(false)
	ScreenGui.ResetOnSpawn = false
	ScreenGui.IgnoreGuiInset = true
	ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local targetWidth = 682
	local targetHeight = 330

	-- Delta-styled floating shell
	local Main = Instance.new("Frame")
	Main.Name = "Main"
	Main.Size = UDim2.new(0, 0, 0, 0)
	Main.Position = UDim2.new(0.5, 0, 0.45, 0)
	Main.BackgroundColor3 = Theme.Shell
	Main.BackgroundTransparency = loadingXUIEnabled and 1 or 0.04
	Main.BorderSizePixel = 0
	Main.ClipsDescendants = true
	Main.Visible = not loadingXUIEnabled
	Main.Parent = ScreenGui

	local MainCorner = Instance.new("UICorner")
	MainCorner.CornerRadius = UDim.new(0, 18)
	MainCorner.Parent = Main

	local MainGrad = Instance.new("UIGradient")
	MainGrad.Color = ColorSequence.new(Color3.fromRGB(22, 26, 35), Color3.fromRGB(10, 11, 15))
	MainGrad.Rotation = 135
	MainGrad.Parent = Main

	-- Kept moving UI corner/border stroke animation
	attachMovingStroke(Main, 2.6, Theme.Accent)

	-- Subtle sheen sweep
	local ShinyClip = Instance.new("Frame")
	ShinyClip.Size = UDim2.new(1, 0, 1, 0)
	ShinyClip.BackgroundTransparency = 1
	ShinyClip.ClipsDescendants = true
	ShinyClip.ZIndex = 2
	ShinyClip.Parent = Main

	local MainShiny = Instance.new("Frame")
	MainShiny.Size = UDim2.new(0, 110, 2, 0)
	MainShiny.Position = UDim2.new(-0.5, 0, -0.5, 0)
	MainShiny.Rotation = 30
	MainShiny.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	MainShiny.BackgroundTransparency = 0.93
	MainShiny.BorderSizePixel = 0
	MainShiny.Parent = ShinyClip

	local MainShinyGrad = Instance.new("UIGradient")
	MainShinyGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.6),
		NumberSequenceKeypoint.new(1, 1),
	})
	MainShinyGrad.Parent = MainShiny

	task.spawn(function()
		while Main and Main.Parent do
			MainShiny.Position = UDim2.new(-0.5, 0, -0.5, 0)
			TweenService:Create(MainShiny, TweenInfo.new(3.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Position = UDim2.new(1.3, 0, -0.5, 0),
			}):Play()
			task.wait(7)
		end
	end)

	local WavesStatsFrame = nil
	local StatsFrame = nil

	if loadingXUIEnabled then
		local MainFrame = Instance.new("Frame")
		MainFrame.Name = "MainFrame"
		MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		MainFrame.Size = UDim2.new(1, 160, 1, 160)
		MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		MainFrame.BackgroundTransparency = 0.1
		MainFrame.BorderSizePixel = 0
		MainFrame.ZIndex = 100
		MainFrame.Parent = ScreenGui

		local AmbientGlow = Instance.new("ImageLabel")
		AmbientGlow.AnchorPoint = Vector2.new(0.5, 0.5)
		AmbientGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
		AmbientGlow.Size = UDim2.new(0.8, 0, 0.8, 0)
		AmbientGlow.BackgroundTransparency = 1
		AmbientGlow.Image = "rbxassetid://5028857484"
		AmbientGlow.ImageColor3 = Color3.fromRGB(255, 255, 255)
		AmbientGlow.ImageTransparency = 0.92
		AmbientGlow.ZIndex = 100
		AmbientGlow.Parent = MainFrame

		local CRTScanlines = Instance.new("ImageLabel")
		CRTScanlines.Size = UDim2.new(1, 0, 1, 0)
		CRTScanlines.BackgroundTransparency = 1
		CRTScanlines.Image = "rbxassetid://2151741365"
		CRTScanlines.ImageColor3 = Color3.fromRGB(255, 255, 255)
		CRTScanlines.ImageTransparency = 0.93
		CRTScanlines.ScaleType = Enum.ScaleType.Tile
		CRTScanlines.TileSize = UDim2.new(0, 100, 0, 4)
		CRTScanlines.ZIndex = 100
		CRTScanlines.Parent = MainFrame

		local Container = Instance.new("Frame")
		Container.AnchorPoint = Vector2.new(0.5, 0.5)
		Container.Position = UDim2.new(0.5, 0, 0.55, 0)
		Container.Size = UDim2.new(0.38, 0, 0.38, 0)
		Container.BackgroundColor3 = Color3.fromRGB(6, 6, 6)
		Container.BackgroundTransparency = 1
		Container.ClipsDescendants = true
		Container.ZIndex = 101
		Container.Parent = MainFrame

		local SizeConstraint = Instance.new("UISizeConstraint")
		SizeConstraint.MinSize = Vector2.new(380, 220)
		SizeConstraint.MaxSize = Vector2.new(520, 300)
		SizeConstraint.Parent = Container

		local ContainerCorner = Instance.new("UICorner")
		ContainerCorner.CornerRadius = UDim.new(0, 12)
		ContainerCorner.Parent = Container

		local OuterStroke = Instance.new("UIStroke")
		OuterStroke.Color = Color3.fromRGB(255, 255, 255)
		OuterStroke.Thickness = 1.5
		OuterStroke.Transparency = 1
		OuterStroke.Parent = Container

		local TopAccent = Instance.new("Frame")
		TopAccent.Size = UDim2.new(1, 0, 0, 1)
		TopAccent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TopAccent.BackgroundTransparency = 1
		TopAccent.BorderSizePixel = 0
		TopAccent.ZIndex = 102
		TopAccent.Parent = Container

		local SmoothScanner = Instance.new("Frame")
		SmoothScanner.Size = UDim2.new(1, 0, 0, 2)
		SmoothScanner.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SmoothScanner.BackgroundTransparency = 1
		SmoothScanner.BorderSizePixel = 0
		SmoothScanner.ZIndex = 103
		SmoothScanner.Parent = Container

		local HubTitle = Instance.new("TextLabel")
		HubTitle.Size = UDim2.new(1, 0, 0, 28)
		HubTitle.Position = UDim2.new(0, 0, 0, 20)
		HubTitle.BackgroundTransparency = 1
		HubTitle.ZIndex = 104
		HubTitle.Font = Enum.Font.GothamBold
		HubTitle.Text = loadingTitleText
		HubTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		HubTitle.TextScaled = true
		HubTitle.TextTransparency = 1
		HubTitle.Parent = Container

		local Subtitle = Instance.new("TextLabel")
		Subtitle.Size = UDim2.new(1, 0, 0, 16)
		Subtitle.Position = UDim2.new(0, 0, 0, 50)
		Subtitle.BackgroundTransparency = 1
		Subtitle.ZIndex = 104
		Subtitle.Font = Enum.Font.Code
		Subtitle.Text = loadingSubtitleText
		Subtitle.TextColor3 = Color3.fromRGB(150, 150, 150)
		Subtitle.TextScaled = true
		Subtitle.TextTransparency = 1
		Subtitle.Parent = Container

		local ConsoleBox = Instance.new("Frame")
		ConsoleBox.AnchorPoint = Vector2.new(0.5, 0)
		ConsoleBox.Position = UDim2.new(0.5, 0, 0, 80)
		ConsoleBox.Size = UDim2.new(0.88, 0, 0, 55)
		ConsoleBox.BackgroundColor3 = Color3.fromRGB(3, 3, 3)
		ConsoleBox.BackgroundTransparency = 1
		ConsoleBox.ZIndex = 104
		ConsoleBox.Parent = Container

		local ConsoleCorner = Instance.new("UICorner")
		ConsoleCorner.CornerRadius = UDim.new(0, 8)
		ConsoleCorner.Parent = ConsoleBox

		local ConsoleText = Instance.new("TextLabel")
		ConsoleText.Size = UDim2.new(1, -24, 1, 0)
		ConsoleText.Position = UDim2.new(0, 12, 0, 0)
		ConsoleText.BackgroundTransparency = 1
		ConsoleText.ZIndex = 105
		ConsoleText.Font = Enum.Font.Code
		ConsoleText.Text = "> Initializing SpawnRealm neural cores..."
		ConsoleText.TextColor3 = Color3.fromRGB(240, 240, 240)
		ConsoleText.TextScaled = true
		ConsoleText.TextXAlignment = Enum.TextXAlignment.Left
		ConsoleText.TextTransparency = 1
		ConsoleText.Parent = ConsoleBox

		local BarTrack = Instance.new("Frame")
		BarTrack.AnchorPoint = Vector2.new(0.5, 0)
		BarTrack.Position = UDim2.new(0.5, 0, 0, 150)
		BarTrack.Size = UDim2.new(0.88, 0, 0, 6)
		BarTrack.BackgroundColor3 = Color3.fromRGB(14, 14, 14)
		BarTrack.BackgroundTransparency = 1
		BarTrack.ZIndex = 104
		BarTrack.Parent = Container

		local TrackCorner = Instance.new("UICorner")
		TrackCorner.CornerRadius = UDim.new(1, 0)
		TrackCorner.Parent = BarTrack

		local BarFill = Instance.new("Frame")
		BarFill.Size = UDim2.new(0, 0, 1, 0)
		BarFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		BarFill.ZIndex = 104
		BarFill.Parent = BarTrack

		local FillCorner = Instance.new("UICorner")
		FillCorner.CornerRadius = UDim.new(1, 0)
		FillCorner.Parent = BarFill

		local PercentLabel = Instance.new("TextLabel")
		PercentLabel.Size = UDim2.new(0.5, 0, 0, 18)
		PercentLabel.Position = UDim2.new(0.06, 0, 0, 168)
		PercentLabel.BackgroundTransparency = 1
		PercentLabel.ZIndex = 104
		PercentLabel.Font = Enum.Font.Code
		PercentLabel.Text = "0%"
		PercentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		PercentLabel.TextSize = 12
		PercentLabel.TextXAlignment = Enum.TextXAlignment.Left
		PercentLabel.TextTransparency = 1
		PercentLabel.Parent = Container

		local StateLabel = Instance.new("TextLabel")
		StateLabel.Size = UDim2.new(0.5, 0, 0, 18)
		StateLabel.Position = UDim2.new(0.44, 0, 0, 168)
		StateLabel.BackgroundTransparency = 1
		StateLabel.ZIndex = 104
		StateLabel.Font = Enum.Font.Code
		StateLabel.Text = "STANDBY"
		StateLabel.TextColor3 = Color3.fromRGB(140, 140, 140)
		StateLabel.TextSize = 11
		StateLabel.TextXAlignment = Enum.TextXAlignment.Right
		StateLabel.TextTransparency = 1
		StateLabel.Parent = Container

		task.spawn(function()
			local running = true
			task.spawn(function()
				local t = 0
				while running do
					t = t + RunService.RenderStepped:Wait()
					SmoothScanner.Position = UDim2.new(0, 0, 0, math.sin(t * 3.2) * 90 + 115)
				end
			end)

			local introInfo = TweenInfo.new(0.75, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			for _, obj in ipairs({ Container, OuterStroke, TopAccent, SmoothScanner, HubTitle, Subtitle, ConsoleBox, ConsoleText, BarTrack, PercentLabel, StateLabel }) do
				if obj:IsA("TextLabel") then
					TweenService:Create(obj, introInfo, { TextTransparency = 0 }):Play()
				elseif obj:IsA("UIStroke") then
					TweenService:Create(obj, introInfo, { Transparency = 0.12 }):Play()
				else
					TweenService:Create(obj, introInfo, { BackgroundTransparency = (obj == Container and 0.02 or 0) }):Play()
				end
			end

			task.wait(0.8)

			local BootSequence = {
				{ Progress = 0.20, Text = "> Synchronizing workspace memory registers..." },
				{ Progress = 0.45, Text = "> Mounting RealmUI dependency modules..." },
				{ Progress = 0.75, Text = "> Injecting tactile UI drawing primitives..." },
				{ Progress = 1.00, Text = "> Core fully synchronized. Launching hub." },
			}

			local currentPercent = 0
			for _, phase in ipairs(BootSequence) do
				local targetPercent = math.floor(phase.Progress * 100)
				ConsoleText.Text = phase.Text
				TweenService:Create(BarFill, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Size = UDim2.new(phase.Progress, 0, 1, 0) }):Play()
				while currentPercent < targetPercent do
					currentPercent += 1
					PercentLabel.Text = currentPercent .. "%"
					task.wait(0.008)
				end
				task.wait(0.18)
			end

			StateLabel.Text = "ONLINE"
			task.wait(0.4)
			running = false

			local outroInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			for _, obj in ipairs(Container:GetDescendants()) do
				if obj:IsA("GuiObject") and obj.BackgroundTransparency < 1 then
					TweenService:Create(obj, outroInfo, { BackgroundTransparency = 1 }):Play()
				end
				if obj:IsA("TextLabel") then
					TweenService:Create(obj, outroInfo, { TextTransparency = 1 }):Play()
				end
				if obj:IsA("UIStroke") then
					TweenService:Create(obj, outroInfo, { Transparency = 1 }):Play()
				end
			end
			TweenService:Create(Container, outroInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(MainFrame, outroInfo, { BackgroundTransparency = 1 }):Play()
			TweenService:Create(AmbientGlow, outroInfo, { ImageTransparency = 1 }):Play()
			TweenService:Create(CRTScanlines, outroInfo, { ImageTransparency = 1 }):Play()

			task.wait(0.55)
			MainFrame:Destroy()

			Main.Visible = true
			Main.Size = UDim2.new(0, 0, 0, 0)
			Main.Position = UDim2.new(0.5, 0, 0.45, 0)
			Main.BackgroundTransparency = 1
			TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, targetWidth, 0, targetHeight),
				Position = UDim2.new(0.5, -targetWidth / 2, 0.45, -targetHeight / 2),
				BackgroundTransparency = 0.04,
			}):Play()

			if WavesStatsFrame then
				WavesStatsFrame.Visible = true
				TweenService:Create(WavesStatsFrame, TweenInfo.new(0.3), { BackgroundTransparency = 0.05 }):Play()
			end
			if StatsFrame then
				StatsFrame.Visible = true
				TweenService:Create(StatsFrame, TweenInfo.new(0.3), { BackgroundTransparency = 0.05 }):Play()
			end
		end)
	else
		task.spawn(function()
			task.wait(0.05)
			TweenService:Create(Main, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, targetWidth, 0, targetHeight),
				Position = UDim2.new(0.5, -targetWidth / 2, 0.45, -targetHeight / 2),
				BackgroundTransparency = 0.04,
			}):Play()
		end)
	end

	-- Delta-style floating minimized pill with moving border stroke
	local ToggleBtnOuter = Instance.new("Frame")
	ToggleBtnOuter.Name = "ToggleBtnOuter"
	ToggleBtnOuter.Size = UDim2.new(0, 118, 0, 40)
	ToggleBtnOuter.Position = UDim2.new(0, 24, 0.5, -20)
	ToggleBtnOuter.BackgroundColor3 = Theme.Shell
	ToggleBtnOuter.BackgroundTransparency = 0.05
	ToggleBtnOuter.BorderSizePixel = 0
	ToggleBtnOuter.Visible = false
	ToggleBtnOuter.ZIndex = 60
	ToggleBtnOuter.Parent = ScreenGui

	local TBtnOuterCorner = Instance.new("UICorner")
	TBtnOuterCorner.CornerRadius = UDim.new(1, 0)
	TBtnOuterCorner.Parent = ToggleBtnOuter
	attachMovingStroke(ToggleBtnOuter, 2.2, Theme.Accent)

	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Size = UDim2.new(1, 0, 1, 0)
	ToggleBtn.BackgroundTransparency = 1
	ToggleBtn.Text = ""
	ToggleBtn.ZIndex = 61
	ToggleBtn.Parent = ToggleBtnOuter

	local PillIcon = Instance.new("ImageLabel")
	PillIcon.Size = UDim2.new(0, 16, 0, 16)
	PillIcon.Position = UDim2.new(0, 12, 0.5, -8)
	PillIcon.BackgroundTransparency = 1
	PillIcon.Image = iconId
	PillIcon.ImageColor3 = Theme.Accent
	PillIcon.ZIndex = 62
	PillIcon.Parent = ToggleBtn

	local PillTitle = Instance.new("TextLabel")
	PillTitle.Size = UDim2.new(1, -34, 1, 0)
	PillTitle.Position = UDim2.new(0, 32, 0, 0)
	PillTitle.BackgroundTransparency = 1
	PillTitle.Text = titleText
	PillTitle.TextColor3 = Theme.Text
	PillTitle.TextSize = 12
	PillTitle.Font = Enum.Font.GothamBold
	PillTitle.TextXAlignment = Enum.TextXAlignment.Left
	PillTitle.ZIndex = 62
	PillTitle.Parent = ToggleBtn

	makeDraggable(ToggleBtnOuter, ToggleBtnOuter)
	makeDraggable(ToggleBtn, ToggleBtnOuter)

	ToggleBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		Main.Visible = true
		Main.Size = UDim2.new(0, 0, 0, 0)
		Main.Position = UDim2.new(0.5, 0, 0.45, 0)
		Main.BackgroundTransparency = 1
		TweenService:Create(Main, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetWidth, 0, targetHeight),
			Position = UDim2.new(0.5, -targetWidth / 2, 0.45, -targetHeight / 2),
			BackgroundTransparency = 0.04,
		}):Play()
		ToggleBtnOuter.Visible = false
	end)

	-- Delta-style Left Navigation Rail
	local Rail = Instance.new("Frame")
	Rail.Name = "Rail"
	Rail.Size = UDim2.new(0, 168, 1, -20)
	Rail.Position = UDim2.new(0, 10, 0, 10)
	Rail.BackgroundColor3 = Theme.Rail
	Rail.BackgroundTransparency = 0.15
	Rail.ZIndex = 4
	Rail.Parent = Main

	local RailCorner = Instance.new("UICorner")
	RailCorner.CornerRadius = UDim.new(0, 12)
	RailCorner.Parent = Rail

	local RailStroke = Instance.new("UIStroke")
	RailStroke.Color = Theme.Border
	RailStroke.Thickness = 1
	RailStroke.Transparency = 0.45
	RailStroke.Parent = Rail

	-- Brand Header inside Rail
	local Topbar = Instance.new("Frame")
	Topbar.Name = "Topbar"
	Topbar.Size = UDim2.new(1, -16, 0, 48)
	Topbar.Position = UDim2.new(0, 8, 0, 8)
	Topbar.BackgroundColor3 = Theme.Surface
	Topbar.BackgroundTransparency = 0.35
	Topbar.ZIndex = 5
	Topbar.Parent = Rail

	local TopCorner = Instance.new("UICorner")
	TopCorner.CornerRadius = UDim.new(0, 10)
	TopCorner.Parent = Topbar

	local WindowIcon = Instance.new("ImageLabel")
	WindowIcon.Size = UDim2.new(0, 22, 0, 22)
	WindowIcon.Position = UDim2.new(0, 10, 0.5, -11)
	WindowIcon.BackgroundTransparency = 1
	WindowIcon.Image = iconId
	WindowIcon.ImageColor3 = Theme.Accent
	WindowIcon.ZIndex = 6
	WindowIcon.Parent = Topbar

	local TitleLabel = Instance.new("TextLabel")
	TitleLabel.Size = UDim2.new(1, -40, 0, 18)
	TitleLabel.Position = UDim2.new(0, 38, 0, 6)
	TitleLabel.BackgroundTransparency = 1
	TitleLabel.Text = titleText
	TitleLabel.TextColor3 = Theme.Accent
	TitleLabel.TextSize = 13
	TitleLabel.Font = Enum.Font.GothamBlack
	TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	TitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	TitleLabel.ZIndex = 6
	TitleLabel.Parent = Topbar

	local SubTitleLabel = Instance.new("TextLabel")
	SubTitleLabel.Size = UDim2.new(1, -40, 0, 14)
	SubTitleLabel.Position = UDim2.new(0, 38, 0, 24)
	SubTitleLabel.BackgroundTransparency = 1
	SubTitleLabel.Text = subText
	SubTitleLabel.TextColor3 = Theme.Muted
	SubTitleLabel.TextSize = 10
	SubTitleLabel.Font = Enum.Font.GothamMedium
	SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
	SubTitleLabel.TextTruncate = Enum.TextTruncate.AtEnd
	SubTitleLabel.ZIndex = 6
	SubTitleLabel.Parent = Topbar

	makeDraggable(Topbar, Main)

	-- Delta-style Header Strip (Tags + Min/Close)
	local HeaderStrip = Instance.new("Frame")
	HeaderStrip.Size = UDim2.new(1, -198, 0, 44)
	HeaderStrip.Position = UDim2.new(0, 188, 0, 10)
	HeaderStrip.BackgroundColor3 = Theme.Rail
	HeaderStrip.BackgroundTransparency = 0.25
	HeaderStrip.ZIndex = 4
	HeaderStrip.Parent = Main

	local HeaderCorner = Instance.new("UICorner")
	HeaderCorner.CornerRadius = UDim.new(0, 12)
	HeaderCorner.Parent = HeaderStrip

	local WindowTagsContainer = Instance.new("Frame")
	WindowTagsContainer.Size = UDim2.new(1, -76, 1, 0)
	WindowTagsContainer.Position = UDim2.new(0, 12, 0, 0)
	WindowTagsContainer.BackgroundTransparency = 1
	WindowTagsContainer.ZIndex = 6
	WindowTagsContainer.Parent = HeaderStrip

	local WindowTagsLayout = Instance.new("UIListLayout")
	WindowTagsLayout.FillDirection = Enum.FillDirection.Horizontal
	WindowTagsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	WindowTagsLayout.Padding = UDim.new(0, 6)
	WindowTagsLayout.Parent = WindowTagsContainer

	function window:Tag(tagConfig)
		tagConfig = tagConfig or {}
		local tText = tagConfig.Title or tagConfig.title or "Tag"
		local tIcon = getIconAsset(tagConfig.Icon or tagConfig.icon)
		local tTextColor = tagConfig.TextColor or tagConfig.textColor or Color3.fromRGB(255, 255, 255)
		local tBgColor = tagConfig.BackgroundColor or tagConfig.backgroundColor or Color3.fromRGB(45, 45, 55)

		pcall(function()
			local tagPill = Instance.new("Frame")
			tagPill.Size = UDim2.new(0, 0, 0, 22)
			tagPill.AutomaticSize = Enum.AutomaticSize.X
			tagPill.BackgroundColor3 = tBgColor
			tagPill.BorderSizePixel = 0
			tagPill.ZIndex = 7
			tagPill.Parent = WindowTagsContainer

			Instance.new("UICorner", tagPill).CornerRadius = UDim.new(1, 0)
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, tIcon ~= "" and 6 or 10)
			pad.PaddingRight = UDim.new(0, 10)
			pad.Parent = tagPill

			local layout = Instance.new("UIListLayout")
			layout.FillDirection = Enum.FillDirection.Horizontal
			layout.VerticalAlignment = Enum.VerticalAlignment.Center
			layout.Padding = UDim.new(0, 4)
			layout.Parent = tagPill

			if tIcon ~= "" then
				local img = Instance.new("ImageLabel")
				img.Size = UDim2.new(0, 12, 0, 12)
				img.BackgroundTransparency = 1
				img.Image = tIcon
				img.ImageColor3 = tTextColor
				img.ZIndex = 8
				img.Parent = tagPill
			end

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0, 0, 1, 0)
			lbl.AutomaticSize = Enum.AutomaticSize.X
			lbl.BackgroundTransparency = 1
			lbl.Text = tText
			lbl.TextColor3 = tTextColor
			lbl.TextSize = 10
			lbl.Font = Enum.Font.GothamBold
			lbl.ZIndex = 8
			lbl.Parent = tagPill
		end)
	end

	local CloseBtn = Instance.new("TextButton")
	CloseBtn.Size = UDim2.new(0, 26, 0, 26)
	CloseBtn.Position = UDim2.new(1, -34, 0.5, -13)
	CloseBtn.BackgroundColor3 = Theme.Surface
	CloseBtn.Text = "×"
	CloseBtn.TextColor3 = Theme.Text
	CloseBtn.TextSize = 15
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.ZIndex = 7
	CloseBtn.Parent = HeaderStrip
	Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 8)

	CloseBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			BackgroundTransparency = 1,
		}):Play()
		task.wait(0.25)
		pcall(function() getProtectedParent(false):Destroy() end)
	end)

	local MinBtn = Instance.new("TextButton")
	MinBtn.Size = UDim2.new(0, 26, 0, 26)
	MinBtn.Position = UDim2.new(1, -64, 0.5, -13)
	MinBtn.BackgroundColor3 = Theme.Surface
	MinBtn.Text = "—"
	MinBtn.TextColor3 = Theme.Accent
	MinBtn.TextSize = 14
	MinBtn.Font = Enum.Font.GothamBold
	MinBtn.ZIndex = 7
	MinBtn.Parent = HeaderStrip
	Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 8)

	MinBtn.MouseButton1Click:Connect(function()
		playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
		TweenService:Create(Main, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0.5, 0, 0.45, 0),
			BackgroundTransparency = 1,
		}):Play()
		task.wait(0.25)
		Main.Visible = false
		ToggleBtnOuter.Visible = true
	end)

	makeDraggable(HeaderStrip, Main)

	-- Resize Handle
	local ResizeHandle = Instance.new("TextButton")
	ResizeHandle.Size = UDim2.new(0, 22, 0, 22)
	ResizeHandle.Position = UDim2.new(1, -22, 1, -22)
	ResizeHandle.BackgroundTransparency = 1
	ResizeHandle.Text = ""
	ResizeHandle.AutoButtonColor = false
	ResizeHandle.ZIndex = 30
	ResizeHandle.Parent = Main

	local resizing, resizeStart, startSize = false, nil, nil
	ResizeHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStart = input.Position
			startSize = Main.AbsoluteSize
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then resizing = false end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - resizeStart
			Main.Size = UDim2.new(0, math.clamp(startSize.X + delta.X, 500, 1200), 0, math.clamp(startSize.Y + delta.Y, 240, 800))
		end
	end)

	-- Search Bar inside Rail
	local SearchBox = nil
	local railTopOffset = 62
	if searchBarEnabled then
		local SearchContainer = Instance.new("Frame")
		SearchContainer.Size = UDim2.new(1, -16, 0, 28)
		SearchContainer.Position = UDim2.new(0, 8, 0, railTopOffset)
		SearchContainer.BackgroundColor3 = Theme.Surface
		SearchContainer.BorderSizePixel = 0
		SearchContainer.ZIndex = 5
		SearchContainer.Parent = Rail
		Instance.new("UICorner", SearchContainer).CornerRadius = UDim.new(1, 0)

		local SearchIcon = Instance.new("ImageLabel")
		SearchIcon.Size = UDim2.new(0, 13, 0, 13)
		SearchIcon.Position = UDim2.new(0, 10, 0.5, -6.5)
		SearchIcon.BackgroundTransparency = 1
		SearchIcon.Image = getIconAsset("searchlisticon")
		SearchIcon.ImageColor3 = Theme.Muted
		SearchIcon.ZIndex = 6
		SearchIcon.Parent = SearchContainer

		SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -30, 1, 0)
		SearchBox.Position = UDim2.new(0, 28, 0, 0)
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
			if searchFilterCallback then
				pcall(searchFilterCallback, SearchBox.Text:lower())
			end
		end)
		railTopOffset += 34
	end

	local hasUserCard = (userConfig and userConfig.Enabled ~= false)
	local userCardHeight = hasUserCard and 64 or 8

	local TabContainer = Instance.new("ScrollingFrame")
	TabContainer.Size = UDim2.new(1, -16, 1, -(railTopOffset + userCardHeight))
	TabContainer.Position = UDim2.new(0, 8, 0, railTopOffset)
	TabContainer.BackgroundTransparency = 1
	TabContainer.ScrollBarThickness = 3
	TabContainer.ScrollBarImageColor3 = Theme.AccentSoft
	TabContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
	TabContainer.ZIndex = 5
	TabContainer.Parent = Rail

	local TabList = Instance.new("UIListLayout")
	TabList.Padding = UDim.new(0, 6)
	TabList.SortOrder = Enum.SortOrder.LayoutOrder
	TabList.Parent = TabContainer

	if hasUserCard then
		local isAnonymous = (userConfig.Anonymous == true)
		local ProfileCard = Instance.new("TextButton")
		ProfileCard.Size = UDim2.new(1, -16, 0, 52)
		ProfileCard.Position = UDim2.new(0, 8, 1, -60)
		ProfileCard.BackgroundColor3 = Theme.Surface
		ProfileCard.AutoButtonColor = false
		ProfileCard.Text = ""
		ProfileCard.ZIndex = 6
		ProfileCard.Parent = Rail
		Instance.new("UICorner", ProfileCard).CornerRadius = UDim.new(0, 12)

		local AvatarImg = Instance.new("ImageLabel")
		AvatarImg.Size = UDim2.new(0, 34, 0, 34)
		AvatarImg.Position = UDim2.new(0, 9, 0.5, -17)
		AvatarImg.BackgroundColor3 = Theme.SurfaceAlt
		AvatarImg.ZIndex = 7
		AvatarImg.Parent = ProfileCard
		Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

		if isAnonymous then
			AvatarImg.Image = getIconAsset("user")
		else
			task.spawn(function()
				pcall(function()
					AvatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId)
				end)
			end)
		end

		local NameLbl = Instance.new("TextLabel")
		NameLbl.Size = UDim2.new(1, -50, 0, 16)
		NameLbl.Position = UDim2.new(0, 48, 0, 9)
		NameLbl.BackgroundTransparency = 1
		NameLbl.Text = isAnonymous and "Anonymous" or LocalPlayer.Name
		NameLbl.TextColor3 = Theme.Text
		NameLbl.TextSize = 10.5
		NameLbl.Font = Enum.Font.GothamBold
		NameLbl.TextXAlignment = Enum.TextXAlignment.Left
		NameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		NameLbl.ZIndex = 7
		NameLbl.Parent = ProfileCard

		local HandleLbl = Instance.new("TextLabel")
		HandleLbl.Size = UDim2.new(1, -50, 0, 14)
		HandleLbl.Position = UDim2.new(0, 48, 0, 26)
		HandleLbl.BackgroundTransparency = 1
		HandleLbl.Text = isAnonymous and "Hidden" or ("@" .. LocalPlayer.Name)
		HandleLbl.TextColor3 = Theme.Muted
		HandleLbl.TextSize = 8.5
		HandleLbl.Font = Enum.Font.GothamMedium
		HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
		HandleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		HandleLbl.ZIndex = 7
		HandleLbl.Parent = ProfileCard

		ProfileCard.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			if userConfig.Callback then pcall(userConfig.Callback) end
		end)
	end

	-- Pages Holder
	local PagesHolder = Instance.new("Frame")
	PagesHolder.Size = UDim2.new(1, -198, 1, -74)
	PagesHolder.Position = UDim2.new(0, 188, 0, 62)
	PagesHolder.BackgroundColor3 = Theme.Rail
	PagesHolder.BackgroundTransparency = 0.35
	PagesHolder.ZIndex = 4
	PagesHolder.Parent = Main
	Instance.new("UICorner", PagesHolder).CornerRadius = UDim.new(0, 12)

	-- Pills (PillUIWaves & PillUIFPS) with moving border lines
	local OnlineCardLbl, FpsCardLbl, PingCardLbl, PlrCardLbl = nil, nil, nil, nil
	local waveBar1, waveBar2, waveBar3 = nil, nil, nil
	local PingLabel, FpsLabel, PlayersLabel = nil, nil, nil

	if pillUIWavesEnabled then
		WavesStatsFrame = Instance.new("TextButton")
		WavesStatsFrame.Name = "WavesStatsFrame"
		WavesStatsFrame.Size = UDim2.new(0, 185, 0, 34)
		WavesStatsFrame.Position = UDim2.new(0.5, -92, 0, 8)
		WavesStatsFrame.BackgroundColor3 = Theme.Shell
		WavesStatsFrame.BackgroundTransparency = loadingXUIEnabled and 1 or 0.05
		WavesStatsFrame.BorderSizePixel = 0
		WavesStatsFrame.AutoButtonColor = false
		WavesStatsFrame.Text = ""
		WavesStatsFrame.ClipsDescendants = true
		WavesStatsFrame.ZIndex = 50
		WavesStatsFrame.Parent = ScreenGui
		Instance.new("UICorner", WavesStatsFrame).CornerRadius = UDim.new(0, 18)
		attachMovingStroke(WavesStatsFrame, 2.2, Theme.Accent)

		local CollapsedContainer = Instance.new("Frame")
		CollapsedContainer.Size = UDim2.new(1, 0, 0, 34)
		CollapsedContainer.BackgroundTransparency = 1
		CollapsedContainer.ZIndex = 51
		CollapsedContainer.Parent = WavesStatsFrame

		local RadarContainer = Instance.new("Frame")
		RadarContainer.Size = UDim2.new(0, 20, 0, 20)
		RadarContainer.Position = UDim2.new(0, 8, 0.5, -10)
		RadarContainer.BackgroundTransparency = 1
		RadarContainer.ZIndex = 52
		RadarContainer.Parent = CollapsedContainer

		local PingDot = Instance.new("Frame")
		PingDot.Size = UDim2.new(0, 8, 0, 8)
		PingDot.Position = UDim2.new(0.5, -4, 0.5, -4)
		PingDot.BackgroundColor3 = Theme.ToggleOn
		PingDot.BorderSizePixel = 0
		PingDot.ZIndex = 53
		PingDot.Parent = RadarContainer
		Instance.new("UICorner", PingDot).CornerRadius = UDim.new(1, 0)

		task.spawn(function()
			while WavesStatsFrame and WavesStatsFrame.Parent do
				pcall(function()
					local ring = Instance.new("Frame")
					ring.Size = UDim2.new(0, 8, 0, 8)
					ring.Position = UDim2.new(0.5, -4, 0.5, -4)
					ring.BackgroundColor3 = PingDot.BackgroundColor3
					ring.BackgroundTransparency = 0.2
					ring.BorderSizePixel = 0
					ring.ZIndex = 52
					ring.Parent = RadarContainer
					Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
					TweenService:Create(ring, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
						Size = UDim2.new(0, 24, 0, 24),
						Position = UDim2.new(0.5, -12, 0.5, -12),
						BackgroundTransparency = 1,
					}):Play()
					task.delay(0.9, function() if ring then ring:Destroy() end end)
				end)
				task.wait(1.0)
			end
		end)

		local CenterIcon = Instance.new("ImageLabel")
		CenterIcon.Size = UDim2.new(0, 13, 0, 13)
		CenterIcon.Position = UDim2.new(0, 30, 0.5, -6.5)
		CenterIcon.BackgroundTransparency = 1
		CenterIcon.Image = iconId
		CenterIcon.ImageColor3 = Theme.Accent
		CenterIcon.ZIndex = 53
		CenterIcon.Parent = CollapsedContainer

		local CenterTitle = Instance.new("TextLabel")
		CenterTitle.Size = UDim2.new(1, -74, 1, 0)
		CenterTitle.Position = UDim2.new(0, 46, 0, 0)
		CenterTitle.BackgroundTransparency = 1
		CenterTitle.Text = titleText
		CenterTitle.TextColor3 = Theme.Text
		CenterTitle.TextSize = 10
		CenterTitle.Font = Enum.Font.GothamBold
		CenterTitle.TextXAlignment = Enum.TextXAlignment.Left
		CenterTitle.ZIndex = 53
		CenterTitle.Parent = CollapsedContainer

		local WaveContainer = Instance.new("Frame")
		WaveContainer.Size = UDim2.new(0, 22, 0, 16)
		WaveContainer.Position = UDim2.new(1, -26, 0.5, -8)
		WaveContainer.BackgroundTransparency = 1
		WaveContainer.ZIndex = 52
		WaveContainer.Parent = CollapsedContainer

		local WaveLayout = Instance.new("UIListLayout")
		WaveLayout.FillDirection = Enum.FillDirection.Horizontal
		WaveLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		WaveLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
		WaveLayout.Padding = UDim.new(0, 2)
		WaveLayout.Parent = WaveContainer

		local function createWaveBar()
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 4, 0, 8)
			bar.BackgroundColor3 = Theme.ToggleOn
			bar.BorderSizePixel = 0
			bar.ZIndex = 53
			bar.Parent = WaveContainer
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
			return bar
		end
		waveBar1, waveBar2, waveBar3 = createWaveBar(), createWaveBar(), createWaveBar()

		local ExpandedContainer = Instance.new("Frame")
		ExpandedContainer.Size = UDim2.new(1, 0, 0, 136)
		ExpandedContainer.Position = UDim2.new(0, 0, 0, 34)
		ExpandedContainer.BackgroundColor3 = Theme.Rail
		ExpandedContainer.BackgroundTransparency = 0.05
		ExpandedContainer.Visible = false
		ExpandedContainer.ZIndex = 51
		ExpandedContainer.Parent = WavesStatsFrame
		Instance.new("UICorner", ExpandedContainer).CornerRadius = UDim.new(0, 16)
		attachMovingStroke(ExpandedContainer, 2.0, Theme.Accent)

		local AvatarImg = Instance.new("ImageLabel")
		AvatarImg.Size = UDim2.new(0, 34, 0, 34)
		AvatarImg.Position = UDim2.new(0, 12, 0, 8)
		AvatarImg.BackgroundColor3 = Theme.SurfaceAlt
		AvatarImg.ZIndex = 52
		AvatarImg.Parent = ExpandedContainer
		Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)
		task.spawn(function()
			pcall(function() AvatarImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId) end)
		end)

		local DisplayNameLbl = Instance.new("TextLabel")
		DisplayNameLbl.Size = UDim2.new(1, -125, 0, 16)
		DisplayNameLbl.Position = UDim2.new(0, 54, 0, 8)
		DisplayNameLbl.BackgroundTransparency = 1
		DisplayNameLbl.Text = LocalPlayer.DisplayName
		DisplayNameLbl.TextColor3 = Theme.Text
		DisplayNameLbl.TextSize = 11
		DisplayNameLbl.Font = Enum.Font.GothamBold
		DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		DisplayNameLbl.ZIndex = 52
		DisplayNameLbl.Parent = ExpandedContainer

		local execName = getExecutorName()
		local gameName = "Just a baseplate"
		pcall(function()
			local info = MarketplaceService:GetProductInfo(game.PlaceId)
			if info and info.Name then gameName = info.Name end
		end)

		local SubInfoLbl = Instance.new("TextLabel")
		SubInfoLbl.Size = UDim2.new(1, -125, 0, 20)
		SubInfoLbl.Position = UDim2.new(0, 54, 0, 24)
		SubInfoLbl.BackgroundTransparency = 1
		SubInfoLbl.Text = "@" .. LocalPlayer.Name .. " • " .. execName .. "\n" .. gameName
		SubInfoLbl.TextColor3 = Theme.Muted
		SubInfoLbl.TextSize = 8.5
		SubInfoLbl.Font = Enum.Font.GothamMedium
		SubInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
		SubInfoLbl.ZIndex = 52
		SubInfoLbl.Parent = ExpandedContainer

		local TimerPill = Instance.new("Frame")
		TimerPill.Size = UDim2.new(0, 60, 0, 20)
		TimerPill.Position = UDim2.new(1, -70, 0, 10)
		TimerPill.BackgroundColor3 = Theme.Surface
		TimerPill.ZIndex = 52
		TimerPill.Parent = ExpandedContainer
		Instance.new("UICorner", TimerPill).CornerRadius = UDim.new(0, 10)

		local TimerLbl = Instance.new("TextLabel")
		TimerLbl.Size = UDim2.new(1, 0, 1, 0)
		TimerLbl.BackgroundTransparency = 1
		TimerLbl.Text = "0m 0s"
		TimerLbl.TextColor3 = Theme.Text
		TimerLbl.TextSize = 8.5
		TimerLbl.Font = Enum.Font.GothamBold
		TimerLbl.ZIndex = 53
		TimerLbl.Parent = TimerPill

		local startTime = tick()
		task.spawn(function()
			while true do
				task.wait(1)
				local elapsed = math.floor(tick() - startTime)
				TimerLbl.Text = string.format("%dm %ds", math.floor(elapsed / 60), elapsed % 60)
			end
		end)

		local CardsHolder = Instance.new("Frame")
		CardsHolder.Size = UDim2.new(1, -16, 0, 58)
		CardsHolder.Position = UDim2.new(0, 8, 0, 48)
		CardsHolder.BackgroundTransparency = 1
		CardsHolder.ZIndex = 52
		CardsHolder.Parent = ExpandedContainer

		local function createStatCard(posX, iconName, labelName, defaultVal)
			local card = Instance.new("Frame")
			card.Size = UDim2.new(0.5, -4, 0, 26)
			card.Position = posX
			card.BackgroundColor3 = Theme.Surface
			card.ZIndex = 53
			card.Parent = CardsHolder
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.new(0, 11, 0, 11)
			icon.Position = UDim2.new(0, 6, 0.5, -5.5)
			icon.BackgroundTransparency = 1
			icon.Image = getIconAsset(iconName)
			icon.ImageColor3 = Theme.Accent
			icon.ZIndex = 54
			icon.Parent = card

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -22, 1, 0)
			lbl.Position = UDim2.new(0, 22, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = labelName .. " " .. defaultVal
			lbl.TextColor3 = Theme.Text
			lbl.TextSize = 9.5
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 54
			lbl.Parent = card
			return lbl
		end

		FpsCardLbl = createStatCard(UDim2.new(0, 0, 0, 0), "cpu", "FPS", "60")
		PingCardLbl = createStatCard(UDim2.new(0.5, 4, 0, 0), "zap", "Ping", "35 ms")
		PlrCardLbl = createStatCard(UDim2.new(0, 0, 0, 30), "users", "Players", "4")
		OnlineCardLbl = createStatCard(UDim2.new(0.5, 4, 0, 30), "users", "Active", "0")

		task.spawn(function()
			while true do
				pcall(function()
					local activeCount = #Players:GetPlayers() * 12
					local ok, result = pcall(function()
						return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId)))
					end)
					if ok and result and result.data and result.data[1] and result.data[1].playing then
						activeCount = result.data[1].playing
					end
					OnlineCardLbl.Text = "Active " .. formatNumber(activeCount)
				end)
				task.wait(10)
			end
		end)

		local RestoreBtn = Instance.new("TextButton")
		RestoreBtn.Size = UDim2.new(1, -16, 0, 26)
		RestoreBtn.Position = UDim2.new(0, 8, 0, 110)
		RestoreBtn.BackgroundColor3 = Theme.SurfaceAlt
		RestoreBtn.AutoButtonColor = false
		RestoreBtn.Text = "> Restore Window"
		RestoreBtn.TextColor3 = Theme.Accent
		RestoreBtn.TextSize = 9.5
		RestoreBtn.Font = Enum.Font.GothamBold
		RestoreBtn.ZIndex = 53
		RestoreBtn.Parent = ExpandedContainer
		Instance.new("UICorner", RestoreBtn).CornerRadius = UDim.new(0, 8)

		local isExpanded = false
		local function collapsePill()
			if not isExpanded then return end
			isExpanded = false
			ExpandedContainer.Visible = false
			CollapsedContainer.Visible = true
			TweenService:Create(WavesStatsFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 185, 0, 34),
			}):Play()
		end

		local function expandPill()
			if isExpanded then return end
			isExpanded = true
			CollapsedContainer.Visible = false
			ExpandedContainer.Visible = true
			TweenService:Create(WavesStatsFrame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Size = UDim2.new(0, 260, 0, 174),
			}):Play()
		end

		WavesStatsFrame.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
			if isExpanded then collapsePill() else expandPill() end
		end)

		RestoreBtn.MouseButton1Click:Connect(function()
			playSound("rbxassetid://122966251252708", soundEnabled, 2.0)
			collapsePill()
			Main.Visible = true
			Main.Size = UDim2.new(0, targetWidth, 0, targetHeight)
			Main.Position = UDim2.new(0.5, -targetWidth / 2, 0.45, -targetHeight / 2)
			Main.BackgroundTransparency = 0.04
			ToggleBtnOuter.Visible = false
		end)

		makeDraggable(WavesStatsFrame, WavesStatsFrame)
	end

	if pillUIFPSEnabled then
		StatsFrame = Instance.new("Frame")
		StatsFrame.Name = "StatsFrame"
		StatsFrame.Size = UDim2.new(0, 230, 0, 32)
		StatsFrame.Position = UDim2.new(1, -242, 0, 8)
		StatsFrame.BackgroundColor3 = Theme.Shell
		StatsFrame.BackgroundTransparency = loadingXUIEnabled and 1 or 0.05
		StatsFrame.BorderSizePixel = 0
		StatsFrame.ZIndex = 50
		StatsFrame.Parent = ScreenGui
		Instance.new("UICorner", StatsFrame).CornerRadius = UDim.new(1, 0)
		attachMovingStroke(StatsFrame, 2.2, Theme.Accent)

		local HeadshotImg = Instance.new("ImageLabel")
		HeadshotImg.Size = UDim2.new(0, 20, 0, 20)
		HeadshotImg.Position = UDim2.new(0, 8, 0.5, -10)
		HeadshotImg.BackgroundColor3 = Theme.SurfaceAlt
		HeadshotImg.ZIndex = 51
		HeadshotImg.Parent = StatsFrame
		Instance.new("UICorner", HeadshotImg).CornerRadius = UDim.new(1, 0)
		task.spawn(function()
			pcall(function() HeadshotImg.Image = string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150", LocalPlayer.UserId) end)
		end)

		local StatsContainer = Instance.new("Frame")
		StatsContainer.Size = UDim2.new(1, -30, 1, 0)
		StatsContainer.Position = UDim2.new(0, 30, 0, 0)
		StatsContainer.BackgroundTransparency = 1
		StatsContainer.ZIndex = 51
		StatsContainer.Parent = StatsFrame

		local StatsLayout = Instance.new("UIListLayout")
		StatsLayout.FillDirection = Enum.FillDirection.Horizontal
		StatsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		StatsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		StatsLayout.Padding = UDim.new(0, 4)
		StatsLayout.Parent = StatsContainer

		local function createStatBadge(iconName, labelName, defaultVal)
			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(0, 62, 1, 0)
			holder.BackgroundTransparency = 1
			holder.ZIndex = 51
			holder.Parent = StatsContainer

			local icon = Instance.new("ImageLabel")
			icon.Size = UDim2.new(0, 11, 0, 11)
			icon.Position = UDim2.new(0, 0, 0.5, -5.5)
			icon.BackgroundTransparency = 1
			icon.Image = getIconAsset(iconName)
			icon.ImageColor3 = Theme.Accent
			icon.ZIndex = 52
			icon.Parent = holder

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -13, 1, 0)
			lbl.Position = UDim2.new(0, 13, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = defaultVal .. " " .. labelName
			lbl.TextColor3 = Theme.Text
			lbl.TextSize = 8
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.ZIndex = 52
			lbl.Parent = holder
			return lbl
		end

		PingLabel = createStatBadge("zap", "MS", "32")
		FpsLabel = createStatBadge("cpu", "FPS", "60")
		PlayersLabel = createStatBadge("users", "PLAYERS", "12")

		makeDraggable(StatsFrame, StatsFrame)
	end

	local frameCount, fpsTimer, currentFps = 0, 0, 60
	RunService.RenderStepped:Connect(function(dt)
		pcall(function()
			fpsTimer += dt
			frameCount += 1
			if fpsTimer >= 0.5 then
				currentFps = math.floor((frameCount / fpsTimer) + 0.5)
				frameCount = 0
				fpsTimer = 0
			end

			local ping = 0
			pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)

			if FpsLabel then FpsLabel.Text = currentFps .. " FPS" end
			if PingLabel then PingLabel.Text = ping .. " MS" end
			if PlayersLabel then PlayersLabel.Text = #Players:GetPlayers() .. " PLAYERS" end

			if FpsCardLbl then FpsCardLbl.Text = "FPS " .. currentFps end
			if PingCardLbl then PingCardLbl.Text = "Ping " .. ping .. " ms" end
			if PlrCardLbl then PlrCardLbl.Text = "Players " .. #Players:GetPlayers() end

			if waveBar1 and waveBar2 and waveBar3 then
				local t = tick() * 6
				waveBar1.Size = UDim2.new(0, 4, 0, math.clamp(math.floor(8 + math.sin(t) * 5), 4, 16))
				waveBar2.Size = UDim2.new(0, 4, 0, math.clamp(math.floor(8 + math.cos(t * 1.2) * 6), 4, 16))
				waveBar3.Size = UDim2.new(0, 4, 0, math.clamp(math.floor(8 + math.sin(t * 0.8) * 5), 4, 16))
			end
		end)
	end)

	local tabs = {}
	local activeTabObject = nil
	local searchableItems = {}

	searchFilterCallback = function(query)
		for _, item in pairs(searchableItems) do
			if item and item.Parent then
				if query == "" then
					item.Visible = true
				else
					local matchName = item:GetAttribute("SearchName") or ""
					item.Visible = matchName:lower():find(query) ~= nil
				end
			end
		end
	end

	function window:CreateTab(tabConfig)
		local tabObj = {}
		local TabBtn, Page, FlashlightBeam, GlowLine, DotContainer
		local hasTag = false
		local activeEmberTask = nil

		pcall(function()
			if type(tabConfig) == "string" then
				tabConfig = { name = tabConfig }
			end
			local tabName = tabConfig.name or tabConfig.Name or "Tab"
			local tabIconId = getIconAsset(tabConfig.icon or tabConfig.Icon)

			TabBtn = Instance.new("TextButton")
			TabBtn.Size = UDim2.new(1, 0, 0, 34)
			TabBtn.BackgroundColor3 = Theme.Surface
			TabBtn.Text = ""
			TabBtn.ClipsDescendants = true
			TabBtn.ZIndex = 6
			TabBtn.Parent = TabContainer
			Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 9)

			FlashlightBeam = Instance.new("Frame")
			FlashlightBeam.Size = UDim2.new(1, 0, 1, 0)
			FlashlightBeam.BackgroundColor3 = Theme.Accent
			FlashlightBeam.BackgroundTransparency = 1
			FlashlightBeam.BorderSizePixel = 0
			FlashlightBeam.ZIndex = 7
			FlashlightBeam.Parent = TabBtn

			local BeamGrad = Instance.new("UIGradient")
			BeamGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.55),
				NumberSequenceKeypoint.new(0.4, 0.85),
				NumberSequenceKeypoint.new(1, 1),
			})
			BeamGrad.Parent = FlashlightBeam

			GlowLine = Instance.new("Frame")
			GlowLine.Size = UDim2.new(0, 3, 0, 18)
			GlowLine.Position = UDim2.new(0, 4, 0.5, -9)
			GlowLine.BackgroundColor3 = Theme.Accent
			GlowLine.BackgroundTransparency = 1
			GlowLine.BorderSizePixel = 0
			GlowLine.ZIndex = 8
			GlowLine.Parent = TabBtn
			Instance.new("UICorner", GlowLine).CornerRadius = UDim.new(1, 0)

			DotContainer = Instance.new("Frame")
			DotContainer.Size = UDim2.new(1, 0, 1, 0)
			DotContainer.BackgroundTransparency = 1
			DotContainer.ZIndex = 9
			DotContainer.Parent = TabBtn

			if tabIconId ~= "" then
				local TIcon = Instance.new("ImageLabel")
				TIcon.Size = UDim2.new(0, 15, 0, 15)
				TIcon.Position = UDim2.new(0, 12, 0.5, -7.5)
				TIcon.BackgroundTransparency = 1
				TIcon.Image = tabIconId
				TIcon.ImageColor3 = Theme.Accent
				TIcon.ZIndex = 10
				TIcon.Parent = TabBtn
			end

			local TabText = Instance.new("TextLabel")
			TabText.Size = UDim2.new(1, tabIconId ~= "" and -48 or -24, 1, 0)
			TabText.Position = UDim2.new(0, tabIconId ~= "" and 32 or 14, 0, 0)
			TabText.BackgroundTransparency = 1
			TabText.Text = tostring(tabName)
			TabText.TextColor3 = Theme.Muted
			TabText.Font = Enum.Font.GothamMedium
			TabText.TextSize = 12
			TabText.TextXAlignment = Enum.TextXAlignment.Left
			TabText.TextTruncate = Enum.TextTruncate.AtEnd
			TabText.ZIndex = 10
			TabText.Parent = TabBtn

			local TabTagsHolder = Instance.new("Frame")
			TabTagsHolder.Size = UDim2.new(0, 50, 1, 0)
			TabTagsHolder.Position = UDim2.new(1, -55, 0, 0)
			TabTagsHolder.BackgroundTransparency = 1
			TabTagsHolder.ZIndex = 11
			TabTagsHolder.Parent = TabBtn

			local TabTagsLayout = Instance.new("UIListLayout")
			TabTagsLayout.FillDirection = Enum.FillDirection.Horizontal
			TabTagsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
			TabTagsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			TabTagsLayout.Padding = UDim.new(0, 4)
			TabTagsLayout.Parent = TabTagsHolder

			function tabObj:Tag(tagConfig)
				if hasTag then return end
				tagConfig = tagConfig or {}
				local tText = tagConfig.Title or tagConfig.title or "Beta"
				local tIcon = getIconAsset(tagConfig.Icon or tagConfig.icon)
				local tTextColor = tagConfig.TextColor or tagConfig.textColor or Color3.fromRGB(255, 255, 255)
				local tBgColor = tagConfig.BackgroundColor or tagConfig.backgroundColor or Color3.fromRGB(0, 162, 255)

				pcall(function()
					local tPill = Instance.new("Frame")
					tPill.Size = UDim2.new(0, 0, 0, 18)
					tPill.AutomaticSize = Enum.AutomaticSize.X
					tPill.BackgroundColor3 = tBgColor
					tPill.BorderSizePixel = 0
					tPill.ZIndex = 12
					tPill.Parent = TabTagsHolder
					Instance.new("UICorner", tPill).CornerRadius = UDim.new(1, 0)

					local pad = Instance.new("UIPadding")
					pad.PaddingLeft = UDim.new(0, tIcon ~= "" and 4 or 6)
					pad.PaddingRight = UDim.new(0, 6)
					pad.Parent = tPill

					local l = Instance.new("UIListLayout")
					l.FillDirection = Enum.FillDirection.Horizontal
					l.VerticalAlignment = Enum.VerticalAlignment.Center
					l.Padding = UDim.new(0, 3)
					l.Parent = tPill

					if tIcon ~= "" then
						local img = Instance.new("ImageLabel")
						img.Size = UDim2.new(0, 10, 0, 10)
						img.BackgroundTransparency = 1
						img.Image = tIcon
						img.ImageColor3 = tTextColor
						img.ZIndex = 13
						img.Parent = tPill
					end

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(0, 0, 1, 0)
					lbl.AutomaticSize = Enum.AutomaticSize.X
					lbl.BackgroundTransparency = 1
					lbl.Text = tText
					lbl.TextColor3 = tTextColor
					lbl.TextSize = 9
					lbl.Font = Enum.Font.GothamBold
					lbl.ZIndex = 13
					lbl.Parent = tPill
					hasTag = true
				end)
			end

			Page = Instance.new("ScrollingFrame")
			Page.Name = tostring(tabName) .. "Page"
			Page.Size = UDim2.new(1, -16, 1, -14)
			Page.Position = UDim2.new(0, 8, 0, 7)
			Page.BackgroundTransparency = 1
			Page.ScrollBarThickness = 3
			Page.ScrollBarImageColor3 = Theme.AccentSoft
			Page.CanvasSize = UDim2.new(0, 0, 0, 0)
			Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
			Page.Visible = false
			Page.ZIndex = 5
			Page.Parent = PagesHolder

			local LeftCol = Instance.new("Frame")
			LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
			LeftCol.BackgroundTransparency = 1
			LeftCol.Parent = Page
			local LeftLayout = Instance.new("UIListLayout")
			LeftLayout.Padding = UDim.new(0, 8)
			LeftLayout.Parent = LeftCol

			local RightCol = Instance.new("Frame")
			RightCol.Size = UDim2.new(0.5, -6, 0, 0)
			RightCol.Position = UDim2.new(0.5, 6, 0, 0)
			RightCol.BackgroundTransparency = 1
			RightCol.Parent = Page
			local RightLayout = Instance.new("UIListLayout")
			RightLayout.Padding = UDim.new(0, 8)
			RightLayout.Parent = RightCol

			local function syncCanvas()
				LeftCol.Size = UDim2.new(0.5, -6, 0, LeftLayout.AbsoluteContentSize.Y)
				RightCol.Size = UDim2.new(0.5, -6, 0, RightLayout.AbsoluteContentSize.Y)
				Page.CanvasSize = UDim2.new(0, 0, 0, math.max(LeftLayout.AbsoluteContentSize.Y, RightLayout.AbsoluteContentSize.Y) + 16)
			end
			LeftLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas)
			RightLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(syncCanvas)

			local function startEmberLoop()
				if activeEmberTask then task.cancel(activeEmberTask) end
				activeEmberTask = task.spawn(function()
					while tabObj.Active and TabBtn and TabBtn.Parent do
						pcall(function()
							local btnWidth = TabBtn.AbsoluteSize.X
							local particle = Instance.new("Frame")
							local startX = math.random(15, math.max(20, btnWidth - 15))
							particle.Size = UDim2.new(0, math.random(3, 5), 0, math.random(3, 5))
							particle.Position = UDim2.new(0, startX, 1, -2)
							particle.BackgroundColor3 = Theme.Accent
							particle.BackgroundTransparency = 0.15
							particle.BorderSizePixel = 0
							particle.ZIndex = 12
							particle.Parent = DotContainer
							Instance.new("UICorner", particle).CornerRadius = UDim.new(1, 0)

							TweenService:Create(particle, TweenInfo.new(math.random(35, 55) / 100, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								Position = UDim2.new(0, startX + math.random(-28, 28), 0, math.random(4, 12)),
								Size = UDim2.new(0, 1, 0, 1),
								BackgroundTransparency = 1,
							}):Play()
							task.delay(0.55, function() if particle then particle:Destroy() end end)
						end)
						task.wait(0.08)
					end
				end)
			end

			local function switchToThisTab()
				playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
				for _, t in pairs(tabs) do
					pcall(function()
						t.Page.Visible = false
						t.Active = false
						if t.StopEmberLoop then t.StopEmberLoop() end
						TweenService:Create(t.Button, TWEEN_INFO, { BackgroundColor3 = Theme.Surface }):Play()
						TweenService:Create(t.Label, TWEEN_INFO, { TextColor3 = Theme.Muted }):Play()
						if t.Beam then TweenService:Create(t.Beam, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play() end
						if t.Glow then TweenService:Create(t.Glow, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play() end
					end)
				end

				Page.Visible = true
				tabObj.Active = true
				activeTabObject = tabObj
				TweenService:Create(TabBtn, TWEEN_INFO, { BackgroundColor3 = Theme.SurfaceAlt }):Play()
				TweenService:Create(TabText, TWEEN_INFO, { TextColor3 = Theme.Accent }):Play()
				TweenService:Create(FlashlightBeam, TweenInfo.new(0.3), { BackgroundTransparency = 0.72 }):Play()
				TweenService:Create(GlowLine, TweenInfo.new(0.3), { BackgroundTransparency = 0.1 }):Play()
				startEmberLoop()
			end

			tabObj.StopEmberLoop = function()
				tabObj.Active = false
				if activeEmberTask then
					task.cancel(activeEmberTask)
					activeEmberTask = nil
				end
				pcall(function()
					for _, child in pairs(DotContainer:GetChildren()) do child:Destroy() end
				end)
			end

			TabBtn.MouseButton1Click:Connect(switchToThisTab)

			tabObj.Button = TabBtn
			tabObj.Label = TabText
			tabObj.Page = Page
			tabObj.Beam = FlashlightBeam
			tabObj.Glow = GlowLine
			tabObj.Active = false

			if not activeTabObject then
				Page.Visible = true
				TabBtn.BackgroundColor3 = Theme.SurfaceAlt
				TabText.TextColor3 = Theme.Accent
				FlashlightBeam.BackgroundTransparency = 0.72
				GlowLine.BackgroundTransparency = 0.1
				tabObj.Active = true
				activeTabObject = tabObj
				startEmberLoop()
			end

			table.insert(tabs, tabObj)
			function tabObj:JumpTo() switchToThisTab() end

			function tabObj:CreateSection(columnSide, sectionTitle)
				local section = {}
				pcall(function()
					local targetCol = (tostring(columnSide):lower() == "right") and RightCol or LeftCol
					local SectionFrame = Instance.new("Frame")
					SectionFrame.Size = UDim2.new(1, 0, 0, 40)
					SectionFrame.BackgroundColor3 = Theme.Surface
					SectionFrame.BackgroundTransparency = 0.15
					SectionFrame.BorderSizePixel = 0
					SectionFrame.ZIndex = 6
					SectionFrame.Parent = targetCol
					Instance.new("UICorner", SectionFrame).CornerRadius = UDim.new(0, 12)

					local SecTitle = Instance.new("TextLabel")
					SecTitle.Size = UDim2.new(1, -20, 0, 26)
					SecTitle.Position = UDim2.new(0, 14, 0, 0)
					SecTitle.BackgroundTransparency = 1
					SecTitle.Text = tostring(sectionTitle)
					SecTitle.TextColor3 = Theme.Accent
					SecTitle.TextSize = 11.5
					SecTitle.Font = Enum.Font.GothamBold
					SecTitle.TextXAlignment = Enum.TextXAlignment.Left
					SecTitle.ZIndex = 7
					SecTitle.Parent = SectionFrame

					local InnerList = Instance.new("UIListLayout")
					InnerList.Padding = UDim.new(0, 5)
					InnerList.HorizontalAlignment = Enum.HorizontalAlignment.Center
					InnerList.Parent = SectionFrame

					InnerList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
						SectionFrame.Size = UDim2.new(1, 0, 0, InnerList.AbsoluteContentSize.Y + 14)
					end)

					function section:CreateToggle(name, desc, default, callback)
						pcall(function()
							local state = default or false
							local ToggleItem = Instance.new("Frame")
							ToggleItem.Size = UDim2.new(1, -16, 0, desc and 38 or 28)
							ToggleItem.BackgroundTransparency = 1
							ToggleItem:SetAttribute("SearchName", tostring(name) .. " " .. tostring(desc or ""))
							table.insert(searchableItems, ToggleItem)
							ToggleItem.Parent = SectionFrame

							local Label = Instance.new("TextLabel")
							Label.Size = UDim2.new(1, -50, 0, 16)
							Label.Position = UDim2.new(0, 4, 0, desc and 2 or 6)
							Label.BackgroundTransparency = 1
							Label.Text = tostring(name)
							Label.TextColor3 = Theme.Text
							Label.TextSize = 11
							Label.Font = Enum.Font.GothamMedium
							Label.TextXAlignment = Enum.TextXAlignment.Left
							Label.ZIndex = 7
							Label.Parent = ToggleItem

							if desc then
								local DescLabel = Instance.new("TextLabel")
								DescLabel.Size = UDim2.new(1, -50, 0, 12)
								DescLabel.Position = UDim2.new(0, 4, 0, 18)
								DescLabel.BackgroundTransparency = 1
								DescLabel.Text = tostring(desc)
								DescLabel.TextColor3 = Theme.Muted
								DescLabel.TextSize = 9
								DescLabel.Font = Enum.Font.Gotham
								DescLabel.TextXAlignment = Enum.TextXAlignment.Left
								DescLabel.ZIndex = 7
								DescLabel.Parent = ToggleItem
							end

							local TBtn = Instance.new("TextButton")
							TBtn.Size = UDim2.new(0, 34, 0, 18)
							TBtn.Position = UDim2.new(1, -38, 0.5, -9)
							TBtn.BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff
							TBtn.Text = ""
							TBtn.ZIndex = 7
							TBtn.Parent = ToggleItem
							Instance.new("UICorner", TBtn).CornerRadius = UDim.new(1, 0)

							local Circle = Instance.new("Frame")
							Circle.Size = UDim2.new(0, 12, 0, 12)
							Circle.Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6)
							Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							Circle.ZIndex = 8
							Circle.Parent = TBtn
							Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

							TBtn.MouseButton1Click:Connect(function()
								playSound("rbxassetid://75698187458888", soundEnabled, 2.0)
								state = not state
								TweenService:Create(Circle, TWEEN_INFO, { Position = state and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }):Play()
								TweenService:Create(TBtn, TWEEN_INFO, { BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff }):Play()
								if callback then pcall(callback, state) end
							end)
						end)
					end

					function section:CreateButton(name, callback)
						pcall(function()
							local Btn = Instance.new("TextButton")
							Btn.Size = UDim2.new(1, -16, 0, 28)
							Btn.BackgroundColor3 = Theme.SurfaceAlt
							Btn.Text = "  " .. tostring(name)
							Btn.TextColor3 = Theme.Text
							Btn.Font = Enum.Font.GothamMedium
							Btn.TextSize = 11
							Btn.TextXAlignment = Enum.TextXAlignment.Left
							Btn.ZIndex = 7
							Btn:SetAttribute("SearchName", tostring(name))
							table.insert(searchableItems, Btn)
							Btn.Parent = SectionFrame
							Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 9)

							Btn.MouseButton1Click:Connect(function()
								playSound("rbxassetid://122966251252708", soundEnabled, 1.5)
								if callback then pcall(callback) end
							end)
						end)
					end

					function section:CreateSlider(name, min, max, default, callback)
						pcall(function()
							min = min or 0
							max = max or 100
							default = default or min
							local value = default

							local SliderItem = Instance.new("Frame")
							SliderItem.Size = UDim2.new(1, -16, 0, 42)
							SliderItem.BackgroundTransparency = 1
							SliderItem:SetAttribute("SearchName", tostring(name))
							table.insert(searchableItems, SliderItem)
							SliderItem.Parent = SectionFrame

							local Label = Instance.new("TextLabel")
							Label.Size = UDim2.new(1, 0, 0, 16)
							Label.Position = UDim2.new(0, 4, 0, 2)
							Label.BackgroundTransparency = 1
							Label.Text = tostring(name)
							Label.TextColor3 = Theme.Text
							Label.TextSize = 11
							Label.Font = Enum.Font.GothamMedium
							Label.TextXAlignment = Enum.TextXAlignment.Left
							Label.ZIndex = 7
							Label.Parent = SliderItem

							local ValLabel = Instance.new("TextLabel")
							ValLabel.Size = UDim2.new(0, 50, 0, 16)
							ValLabel.Position = UDim2.new(1, -54, 0, 2)
							ValLabel.BackgroundTransparency = 1
							ValLabel.Text = tostring(default)
							ValLabel.TextColor3 = Theme.Accent
							ValLabel.TextSize = 11
							ValLabel.Font = Enum.Font.GothamBold
							ValLabel.TextXAlignment = Enum.TextXAlignment.Right
							ValLabel.ZIndex = 7
							ValLabel.Parent = SliderItem

							local SliderBar = Instance.new("Frame")
							SliderBar.Size = UDim2.new(1, -8, 0, 6)
							SliderBar.Position = UDim2.new(0, 4, 0, 26)
							SliderBar.BackgroundColor3 = Theme.ToggleOff
							SliderBar.BorderSizePixel = 0
							SliderBar.ZIndex = 7
							SliderBar.Parent = SliderItem
							Instance.new("UICorner", SliderBar).CornerRadius = UDim.new(1, 0)

							local SliderFill = Instance.new("Frame")
							SliderFill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
							SliderFill.BackgroundColor3 = Theme.Accent
							SliderFill.BorderSizePixel = 0
							SliderFill.ZIndex = 8
							SliderFill.Parent = SliderBar
							Instance.new("UICorner", SliderFill).CornerRadius = UDim.new(1, 0)

							local SliderKnob = Instance.new("Frame")
							SliderKnob.Size = UDim2.new(0, 12, 0, 12)
							SliderKnob.Position = UDim2.new(1, -6, 0.5, -6)
							SliderKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
							SliderKnob.BorderSizePixel = 0
							SliderKnob.ZIndex = 9
							SliderKnob.Parent = SliderFill
							Instance.new("UICorner", SliderKnob).CornerRadius = UDim.new(1, 0)

							local draggingSlider = false
							local function updateSlider(input)
								local pos = math.clamp((input.Position.X - SliderBar.AbsolutePosition.X) / SliderBar.AbsoluteSize.X, 0, 1)
								value = math.floor(min + ((max - min) * pos))
								SliderFill.Size = UDim2.new(pos, 0, 1, 0)
								ValLabel.Text = tostring(value)
								if callback then pcall(callback, value) end
							end

							SliderBar.InputBegan:Connect(function(input)
								if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
									draggingSlider = true
									updateSlider(input)
								end
							end)
							UserInputService.InputEnded:Connect(function(input)
								if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
									draggingSlider = false
								end
							end)
							UserInputService.InputChanged:Connect(function(input)
								if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
									updateSlider(input)
								end
							end)
						end)
					end
				end)
				return section
			end
		end)
		return tabObj
	end

	return window
end

return RealmUI