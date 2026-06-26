--[[
	MissionController — styled mission panel for Agents.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MissionConfig = require(ReplicatedStorage.Shared.Config.MissionConfig)
local Theme = require(ReplicatedStorage.Shared.UI.Theme)
local UIKit = require(ReplicatedStorage.Shared.UI.UIKit)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local MissionController = {
	_missions = {},
}

--- Updates the mission panel UI.
function MissionController:RefreshUI()
	local hud = game.Players.LocalPlayer.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not hud then return end

	local panel = hud:FindFirstChild("MissionPanel")
	if not panel then return end

	panel.Visible = #self._missions > 0
	local list = panel:FindFirstChild("MissionList") :: ScrollingFrame

	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	for _, mission in self._missions do
		local def = MissionConfig.getById(mission.DefinitionId)
		local complete = mission.Progress >= mission.Target

		local card = UIKit.createPanel({
			Name = mission.Id,
			Size = UDim2.new(1, -4, 0, 48),
			Parent = list,
		})
		card.BackgroundColor3 = complete and Color3.fromRGB(25, 55, 35) or Theme.Colors.BackgroundLight

		UIKit.createLabel({
			Text = def and def.Name or mission.DefinitionId,
			Size = UDim2.new(1, -8, 0, 20),
			Position = UDim2.new(0, 6, 0, 4),
			Parent = card,
			Font = Theme.Fonts.Heading,
			TextSize = 12,
			Color = complete and Theme.Colors.Success or Theme.Colors.Text,
		})

		UIKit.createLabel({
			Text = string.format("%d / %d  %s", mission.Progress, mission.Target, complete and "✓" or ""),
			Size = UDim2.new(1, -8, 0, 16),
			Position = UDim2.new(0, 6, 0, 26),
			Parent = card,
			TextSize = 11,
			Color = Theme.Colors.TextMuted,
		})
	end

	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		list.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 8)
	end
end

function MissionController:Init() end

function MissionController:Start()
	RemoteRegistry.get("MissionAssigned").OnClientEvent:Connect(function(missions)
		self._missions = missions
		self:RefreshUI()
	end)

	RemoteRegistry.get("MissionProgress").OnClientEvent:Connect(function(mission)
		for i, m in self._missions do
			if m.Id == mission.Id then
				self._missions[i] = mission
				break
			end
		end
		self:RefreshUI()
	end)

	RemoteRegistry.get("MissionCompleted").OnClientEvent:Connect(function(mission)
		for i, m in self._missions do
			if m.Id == mission.Id then
				self._missions[i] = mission
				break
			end
		end
		self:RefreshUI()
	end)
end

return MissionController
