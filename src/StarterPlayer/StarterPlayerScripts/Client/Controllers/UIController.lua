--[[
	UIController — professional HUD with phase timer, role info, coins, and action bar.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI.UIKit)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local UIController = {}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local _gui: ScreenGui? = nil
local _labels: { [string]: TextLabel } = {}

--- Creates the full professional HUD.
function UIController:CreateHUD()
	local existing = playerGui:FindFirstChild("SuspiciousHUD")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SuspiciousHUD"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.IgnoreGuiInset = true
	screenGui.Parent = playerGui
	_gui = screenGui

	-- Top bar
	local topBar = UIKit.createPanel({
		Name = "TopBar",
		Size = UDim2.new(1, 0, 0, 52),
		Position = UDim2.new(0, 0, 0, 0),
		Parent = screenGui,
		Transparency = 0.2,
	})
	topBar.BackgroundColor3 = Theme.Colors.Background

	local gameTitle = UIKit.createLabel({
		Name = "GameTitle",
		Text = "SUSPICIOUS",
		Size = UDim2.new(0, 180, 1, 0),
		Position = UDim2.new(0, 16, 0, 0),
		Parent = topBar,
		Font = Theme.Fonts.Title,
		TextSize = 22,
		Color = Theme.Colors.Primary,
	})
	gameTitle.TextXAlignment = Enum.TextXAlignment.Left

	_labels.Phase = UIKit.createLabel({
		Name = "PhaseLabel",
		Text = "LOBBY",
		Size = UDim2.new(0, 200, 1, 0),
		Position = UDim2.new(0.5, -100, 0, 0),
		Parent = topBar,
		Font = Theme.Fonts.Heading,
		TextSize = 16,
		Color = Theme.Colors.Text,
	})
	_labels.Phase.TextXAlignment = Enum.TextXAlignment.Center

	_labels.Timer = UIKit.createLabel({
		Name = "TimerLabel",
		Text = "0:00",
		Size = UDim2.new(0, 100, 1, 0),
		Position = UDim2.new(1, -116, 0, 0),
		Parent = topBar,
		Font = Theme.Fonts.Title,
		TextSize = 20,
		Color = Theme.Colors.Primary,
	})
	_labels.Timer.TextXAlignment = Enum.TextXAlignment.Right

	-- Role chip (left)
	local roleChip = UIKit.createHUDChip(screenGui, "RoleChip", 220)
	roleChip.Position = UDim2.new(0, 12, 0, 60)
	roleChip.Visible = false
	_labels.Role = UIKit.createLabel({
		Text = "",
		Parent = roleChip,
		Font = Theme.Fonts.Heading,
		TextSize = 14,
	})
	roleChip.Name = "RoleChip"

	-- Tokens chip
	local tokenChip = UIKit.createHUDChip(screenGui, "TokenChip", 180)
	tokenChip.Position = UDim2.new(0, 12, 0, 102)
	tokenChip.Visible = false
	_labels.Tokens = UIKit.createLabel({
		Text = "",
		Parent = tokenChip,
		Color = Theme.Colors.Danger,
		Font = Theme.Fonts.Body,
		TextSize = 13,
	})

	-- Coins chip
	local coinChip = UIKit.createHUDChip(screenGui, "CoinChip", 140)
	coinChip.Position = UDim2.new(0, 12, 0, 144)
	_labels.Coins = UIKit.createLabel({
		Text = "🪙 0",
		Parent = coinChip,
		Color = Theme.Colors.Primary,
		Font = Theme.Fonts.Heading,
		TextSize = 14,
	})

	-- Level chip
	local levelChip = UIKit.createHUDChip(screenGui, "LevelChip", 120)
	levelChip.Position = UDim2.new(0, 160, 0, 144)
	_labels.Level = UIKit.createLabel({
		Text = "Lv. 1",
		Parent = levelChip,
		Color = Theme.Colors.Accent,
		Font = Theme.Fonts.Heading,
		TextSize = 14,
	})

	-- Mission panel (right)
	local missionPanel = UIKit.createPanel({
		Name = "MissionPanel",
		Size = UDim2.new(0, 300, 0, 220),
		Position = UDim2.new(1, -312, 0, 60),
		Parent = screenGui,
	})
	missionPanel.Visible = false

	UIKit.createLabel({
		Text = "🔒 SECRET MISSIONS",
		Size = UDim2.new(1, -16, 0, 28),
		Position = UDim2.new(0, 8, 0, 4),
		Parent = missionPanel,
		Font = Theme.Fonts.Heading,
		TextSize = 14,
		Color = Theme.Colors.Primary,
	})

	local missionList = Instance.new("ScrollingFrame")
	missionList.Name = "MissionList"
	missionList.Size = UDim2.new(1, -16, 1, -36)
	missionList.Position = UDim2.new(0, 8, 0, 32)
	missionList.BackgroundTransparency = 1
	missionList.ScrollBarThickness = 3
	missionList.ScrollBarImageColor3 = Theme.Colors.Primary
	missionList.Parent = missionPanel

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.Parent = missionList

	-- Event banner
	local eventBanner = UIKit.createPanel({
		Name = "EventBanner",
		Size = UDim2.new(0, 480, 0, 44),
		Position = UDim2.new(0.5, -240, 0, 58),
		Parent = screenGui,
	})
	eventBanner.Visible = false
	eventBanner.BackgroundColor3 = Color3.fromRGB(60, 30, 90)
	_labels.Event = UIKit.createLabel({
		Text = "",
		Parent = eventBanner,
		Font = Theme.Fonts.Heading,
		TextSize = 14,
		Color = Theme.Colors.Text,
	})
	_labels.Event.TextXAlignment = Enum.TextXAlignment.Center

	-- Action bar (bottom)
	local actionBar = UIKit.createPanel({
		Name = "ActionBar",
		Size = UDim2.new(0, 420, 0, 44),
		Position = UDim2.new(0.5, -210, 1, -56),
		Parent = screenGui,
		Transparency = 0.25,
	})

	UIKit.createLabel({
		Text = "[E] Interact   [M] Meeting   [C] Shop   [Tab] Accuse",
		Size = UDim2.new(1, 0, 1, 0),
		Parent = actionBar,
		Font = Theme.Fonts.Caption,
		TextSize = 13,
		Color = Theme.Colors.TextMuted,
	}).TextXAlignment = Enum.TextXAlignment.Center
end

--- Updates phase display.
--- @param phase string
function UIController:UpdatePhase(phase: string)
	if _labels.Phase then
		_labels.Phase.Text = string.upper(phase)
	end
end

--- Updates timer display.
--- @param seconds number
function UIController:UpdateTimer(seconds: number)
	if not _labels.Timer then return end
	local mins = math.floor(math.max(0, seconds) / 60)
	local secs = math.max(0, seconds) % 60
	_labels.Timer.Text = string.format("%d:%02d", mins, secs)
end

--- Shows player role.
--- @param role string
function UIController:ShowRole(role: string)
	if not _gui then return end
	local roleChip = _gui:FindFirstChild("RoleChip")
	if roleChip then
		roleChip.Visible = true
		local color = role == Constants.Role.Agent and Theme.Colors.Agent or Theme.Colors.Civilian
		if _labels.Role then
			_labels.Role.Text = "Role: " .. role
			_labels.Role.TextColor3 = color
		end
	end

	if role == Constants.Role.Civilian then
		local tokenChip = _gui:FindFirstChild("TokenChip")
		if tokenChip then
			tokenChip.Visible = true
			if _labels.Tokens then
				_labels.Tokens.Text = "Accusations: 2 remaining"
			end
		end
	end
end

--- Updates profile display.
--- @param profile table
function UIController:UpdateProfile(profile: { any })
	if _labels.Coins then
		_labels.Coins.Text = "🪙 " .. tostring(profile.Coins or 0)
	end
	if _labels.Level then
		_labels.Level.Text = "Lv. " .. tostring(profile.Level or 1)
	end
end

--- Shows world event banner.
--- @param eventData table
function UIController:ShowEvent(eventData: { any })
	if not _gui then return end
	local banner = _gui:FindFirstChild("EventBanner")
	if banner and _labels.Event then
		_labels.Event.Text = "⚡ " .. eventData.Name .. " — " .. eventData.Description
		banner.Visible = true
	end
end

--- Hides event banner.
function UIController:HideEvent()
	if not _gui then return end
	local banner = _gui:FindFirstChild("EventBanner")
	if banner then banner.Visible = false end
end

--- Gets the ScreenGui root.
--- @return ScreenGui?
function UIController:GetGui(): ScreenGui?
	return _gui
end

function UIController:Init()
	self:CreateHUD()
end

function UIController:Start()
	RemoteRegistry.get("RoundStateChanged").OnClientEvent:Connect(function(state)
		self:UpdatePhase(state.Phase)
		self:UpdateTimer(state.TimeRemaining)
	end)

	RemoteRegistry.get("TimerUpdate").OnClientEvent:Connect(function(seconds)
		self:UpdateTimer(seconds)
	end)

	RemoteRegistry.get("RoleAssigned").OnClientEvent:Connect(function(role)
		self:ShowRole(role)
	end)

	RemoteRegistry.get("WorldEventStarted").OnClientEvent:Connect(function(eventData)
		self:ShowEvent(eventData)
	end)

	RemoteRegistry.get("WorldEventEnded").OnClientEvent:Connect(function()
		self:HideEvent()
	end)

	RemoteRegistry.get("ProfileUpdated").OnClientEvent:Connect(function(profile)
		self:UpdateProfile(profile)
	end)
end

return UIController
