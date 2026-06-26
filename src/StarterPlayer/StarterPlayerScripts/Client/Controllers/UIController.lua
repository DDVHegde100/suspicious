--[[
	UIController — manages ScreenGui creation and HUD updates.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local UIController = {}
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local _hud = nil
local _roundState = nil

--- Creates the main HUD ScreenGui programmatically.
function UIController:CreateHUD()
	local existing = playerGui:FindFirstChild("SuspiciousHUD")
	if existing then
		existing:Destroy()
	end

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "SuspiciousHUD"
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screenGui.Parent = playerGui

	-- Phase label
	local phaseLabel = Instance.new("TextLabel")
	phaseLabel.Name = "PhaseLabel"
	phaseLabel.Size = UDim2.new(0, 300, 0, 40)
	phaseLabel.Position = UDim2.new(0.5, -150, 0, 10)
	phaseLabel.BackgroundTransparency = 0.3
	phaseLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	phaseLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	phaseLabel.Font = Enum.Font.GothamBold
	phaseLabel.TextSize = 18
	phaseLabel.Text = "LOBBY"
	phaseLabel.Parent = screenGui

	-- Timer label
	local timerLabel = Instance.new("TextLabel")
	timerLabel.Name = "TimerLabel"
	timerLabel.Size = UDim2.new(0, 120, 0, 40)
	timerLabel.Position = UDim2.new(0.5, -60, 0, 55)
	timerLabel.BackgroundTransparency = 0.3
	timerLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	timerLabel.TextColor3 = Color3.fromRGB(255, 200, 80)
	timerLabel.Font = Enum.Font.GothamBold
	timerLabel.TextSize = 22
	timerLabel.Text = "0:00"
	timerLabel.Parent = screenGui

	-- Role label (hidden until assigned)
	local roleLabel = Instance.new("TextLabel")
	roleLabel.Name = "RoleLabel"
	roleLabel.Size = UDim2.new(0, 250, 0, 35)
	roleLabel.Position = UDim2.new(0, 10, 0, 10)
	roleLabel.BackgroundTransparency = 0.3
	roleLabel.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
	roleLabel.TextColor3 = Color3.fromRGB(180, 180, 255)
	roleLabel.Font = Enum.Font.Gotham
	roleLabel.TextSize = 16
	roleLabel.Text = ""
	roleLabel.Visible = false
	roleLabel.Parent = screenGui

	-- Accusation tokens
	local tokenLabel = Instance.new("TextLabel")
	tokenLabel.Name = "TokenLabel"
	tokenLabel.Size = UDim2.new(0, 200, 0, 30)
	tokenLabel.Position = UDim2.new(0, 10, 0, 50)
	tokenLabel.BackgroundTransparency = 0.5
	tokenLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
	tokenLabel.Font = Enum.Font.Gotham
	tokenLabel.TextSize = 14
	tokenLabel.Text = ""
	tokenLabel.Visible = false
	tokenLabel.Parent = screenGui

	-- Mission panel (agents only)
	local missionFrame = Instance.new("Frame")
	missionFrame.Name = "MissionPanel"
	missionFrame.Size = UDim2.new(0, 280, 0, 200)
	missionFrame.Position = UDim2.new(1, -290, 0, 10)
	missionFrame.BackgroundTransparency = 0.2
	missionFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
	missionFrame.Visible = false
	missionFrame.Parent = screenGui

	local missionTitle = Instance.new("TextLabel")
	missionTitle.Name = "Title"
	missionTitle.Size = UDim2.new(1, 0, 0, 30)
	missionTitle.BackgroundTransparency = 1
	missionTitle.TextColor3 = Color3.fromRGB(255, 180, 80)
	missionTitle.Font = Enum.Font.GothamBold
	missionTitle.TextSize = 16
	missionTitle.Text = "SECRET MISSIONS"
	missionTitle.Parent = missionFrame

	local missionList = Instance.new("ScrollingFrame")
	missionList.Name = "MissionList"
	missionList.Size = UDim2.new(1, -10, 1, -35)
	missionList.Position = UDim2.new(0, 5, 0, 30)
	missionList.BackgroundTransparency = 1
	missionList.ScrollBarThickness = 4
	missionList.Parent = missionFrame

	-- Event banner
	local eventBanner = Instance.new("TextLabel")
	eventBanner.Name = "EventBanner"
	eventBanner.Size = UDim2.new(0, 400, 0, 35)
	eventBanner.Position = UDim2.new(0.5, -200, 0, 100)
	eventBanner.BackgroundTransparency = 0.2
	eventBanner.BackgroundColor3 = Color3.fromRGB(80, 40, 120)
	eventBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
	eventBanner.Font = Enum.Font.GothamBold
	eventBanner.TextSize = 16
	eventBanner.Text = ""
	eventBanner.Visible = false
	eventBanner.Parent = screenGui

	_hud = screenGui
end

--- Updates the phase display.
--- @param phase string
function UIController:UpdatePhase(phase: string)
	if not _hud then return end
	local label = _hud:FindFirstChild("PhaseLabel") :: TextLabel
	label.Text = string.upper(phase)
end

--- Updates the timer display.
--- @param seconds number
function UIController:UpdateTimer(seconds: number)
	if not _hud then return end
	local label = _hud:FindFirstChild("TimerLabel") :: TextLabel
	local mins = math.floor(seconds / 60)
	local secs = seconds % 60
	label.Text = string.format("%d:%02d", mins, secs)
end

--- Shows the player's role.
--- @param role string
function UIController:ShowRole(role: string)
	if not _hud then return end
	local label = _hud:FindFirstChild("RoleLabel") :: TextLabel
	label.Text = "Role: " .. role
	label.Visible = true

	if role == Constants.Role.Civilian then
		local tokenLabel = _hud:FindFirstChild("TokenLabel") :: TextLabel
		tokenLabel.Text = "Accusations: 2"
		tokenLabel.Visible = true
	end
end

--- Shows world event banner.
--- @param eventData table
function UIController:ShowEvent(eventData: { any })
	if not _hud then return end
	local banner = _hud:FindFirstChild("EventBanner") :: TextLabel
	banner.Text = "⚡ " .. eventData.Name .. " — " .. eventData.Description
	banner.Visible = true
end

--- Hides world event banner.
function UIController:HideEvent()
	if not _hud then return end
	local banner = _hud:FindFirstChild("EventBanner") :: TextLabel
	banner.Visible = false
end

function UIController:Init()
	self:CreateHUD()
end

function UIController:Start()
	RemoteRegistry.get("RoundStateChanged").OnClientEvent:Connect(function(state)
		_roundState = state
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
end

return UIController
