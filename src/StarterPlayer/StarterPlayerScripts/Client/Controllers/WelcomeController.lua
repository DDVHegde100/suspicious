--[[
	WelcomeController — first-join instructions panel (informal, lowercase copy).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI.UIKit)

local WelcomeController = {}

local INSTRUCTIONS = [[hey — welcome to suspicious

this is a social deduction game. 8–12 players drop into a city. a few of you are secret agents with weird missions (stand under trees, walk backwards, ring bells). everyone else is a civilian trying to figure out who the agents are. accuse wrong and agents get rewarded. accuse right and you win points.

controls: [e] interact · [m] emergency meeting · [tab] accuse someone · [c] cosmetic shop

to install & test locally: clone the repo, run "rojo serve", connect roblox studio via the rojo plugin, hit play. if you're solo testing, test mode is on (1 player lobbies). check README.md in the project folder for the full setup guide.

have fun being suspicious :) ]]

function WelcomeController:Show()
	local player = game.Players.LocalPlayer
	local gui = player.PlayerGui:FindFirstChild("SuspiciousWelcome")
	if gui then return end

	local screen = Instance.new("ScreenGui")
	screen.Name = "SuspiciousWelcome"
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.DisplayOrder = 100
	screen.Parent = player.PlayerGui

	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.fromRGB(8, 10, 16)
	overlay.BackgroundTransparency = 0.25
	overlay.BorderSizePixel = 0
	overlay.Parent = screen

	local panel = UIKit.createPanel({
		Name = "Panel",
		Size = UDim2.new(0, 520, 0, 440),
		Position = UDim2.new(0.5, -260, 0.5, -220),
		Parent = screen,
	})
	panel.BackgroundColor3 = Theme.Colors.Background

	UIKit.createLabel({
		Text = "suspicious",
		Size = UDim2.new(1, -32, 0, 40),
		Position = UDim2.new(0, 16, 0, 12),
		Parent = panel,
		Font = Theme.Fonts.Title,
		TextSize = 28,
		Color = Theme.Colors.Primary,
	})

	UIKit.createLabel({
		Text = "how to play + install notes",
		Size = UDim2.new(1, -32, 0, 20),
		Position = UDim2.new(0, 16, 0, 48),
		Parent = panel,
		TextSize = 12,
		Color = Theme.Colors.TextMuted,
	})

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, -32, 1, -110)
	scroll.Position = UDim2.new(0, 16, 0, 76)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 4
	scroll.ScrollBarImageColor3 = Theme.Colors.Primary
	scroll.CanvasSize = UDim2.new(0, 0, 0, 320)
	scroll.Parent = panel

	local body = UIKit.createLabel({
		Text = INSTRUCTIONS,
		Size = UDim2.new(1, -8, 0, 300),
		Parent = scroll,
		Font = Theme.Fonts.Caption,
		TextSize = 14,
		Color = Theme.Colors.Text,
	})
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextWrapped = true

	UIKit.createButton({
		Text = "got it, let's go",
		Size = UDim2.new(0, 200, 0, 40),
		Position = UDim2.new(0.5, -100, 1, -52),
		Parent = panel,
		Color = Theme.Colors.Primary,
		OnClick = function()
			screen:Destroy()
		end,
	})
end

function WelcomeController:Init() end

function WelcomeController:Start()
	task.delay(1, function()
		self:Show()
	end)
end

return WelcomeController
