--[[
	AccusationController — Tab to open player list and submit accusations.
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI.UIKit)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local AccusationController = {
	_open = false,
	_role = nil,
}

function AccusationController:Toggle()
	self._open = not self._open
	local panel = self:_getPanel()
	if panel then
		panel.Visible = self._open
		if self._open then
			self:RefreshPlayerList()
		end
	end
end

function AccusationController:_getPanel(): Frame?
	local hud = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SuspiciousHUD")
	return hud and hud:FindFirstChild("AccusationPanel") :: Frame?
end

function AccusationController:BuildPanel()
	local hud = game.Players.LocalPlayer.PlayerGui:WaitForChild("SuspiciousHUD", 10)
	if not hud or hud:FindFirstChild("AccusationPanel") then return end

	local panel = UIKit.createPanel({
		Name = "AccusationPanel",
		Size = UDim2.new(0, 280, 0, 320),
		Position = UDim2.new(0.5, -140, 0.5, -160),
		Parent = hud,
	})
	panel.Visible = false
	panel.ZIndex = 10

	UIKit.createLabel({
		Text = "🎯 ACCUSE A PLAYER",
		Size = UDim2.new(1, -16, 0, 32),
		Position = UDim2.new(0, 8, 0, 8),
		Parent = panel,
		Font = Theme.Fonts.Heading,
		TextSize = 16,
		Color = Theme.Colors.Danger,
	})

	UIKit.createButton({
		Text = "✕",
		Size = UDim2.new(0, 28, 0, 28),
		Position = UDim2.new(1, -36, 0, 8),
		Parent = panel,
		Color = Theme.Colors.Danger,
		OnClick = function() self:Toggle() end,
	})

	local list = Instance.new("ScrollingFrame")
	list.Name = "PlayerList"
	list.Size = UDim2.new(1, -16, 1, -52)
	list.Position = UDim2.new(0, 8, 0, 44)
	list.BackgroundTransparency = 1
	list.ScrollBarThickness = 3
	list.Parent = panel

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = list
end

function AccusationController:RefreshPlayerList()
	local panel = self:_getPanel()
	if not panel then return end
	local list = panel:FindFirstChild("PlayerList") :: ScrollingFrame
	if not list then return end

	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then child:Destroy() end
	end

	local localPlayer = game.Players.LocalPlayer
	for _, other in game.Players:GetPlayers() do
		if other ~= localPlayer then
			UIKit.createButton({
				Name = other.Name,
				Text = other.DisplayName,
				Size = UDim2.new(1, -4, 0, 36),
				Parent = list,
				Color = Theme.Colors.BackgroundLight,
				OnClick = function()
					RemoteRegistry.get("RequestAccusation"):FireServer(other.UserId)
					self:Toggle()
				end,
			})
		end
	end

	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
	end
end

function AccusationController:Init() end

function AccusationController:Start()
	task.defer(function()
		task.wait(0.5)
		self:BuildPanel()
	end)

	RemoteRegistry.get("RoleAssigned").OnClientEvent:Connect(function(role)
		self._role = role
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.Tab and self._role == "Civilian" then
			self:Toggle()
		end
	end)
end

return AccusationController
