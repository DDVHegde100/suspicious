--[[
	MissionController — client-side mission display and progress updates.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MissionConfig = require(ReplicatedStorage.Shared.Config.MissionConfig)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local MissionController = {
	_missions = {},
}

--- Updates the mission panel UI.
function MissionController:RefreshUI()
	local player = game.Players.LocalPlayer
	local hud = player.PlayerGui:FindFirstChild("SuspiciousHUD")
	if not hud then return end

	local panel = hud:FindFirstChild("MissionPanel")
	if not panel then return end

	panel.Visible = #self._missions > 0
	local list = panel:FindFirstChild("MissionList") :: ScrollingFrame

	for _, child in list:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end

	for i, mission in self._missions do
		local def = MissionConfig.getById(mission.DefinitionId)
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, -8, 0, 40)
		label.Position = UDim2.new(0, 4, 0, (i - 1) * 42)
		label.BackgroundTransparency = 0.5
		label.BackgroundColor3 = mission.Progress >= mission.Target
			and Color3.fromRGB(40, 80, 40)
			or Color3.fromRGB(30, 30, 50)
		label.TextColor3 = Color3.fromRGB(220, 220, 220)
		label.Font = Enum.Font.Gotham
		label.TextSize = 12
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Text = string.format(
			"  %s (%d/%d)",
			def and def.Name or mission.DefinitionId,
			mission.Progress,
			mission.Target
		)
		label.Parent = list
	end

	list.CanvasSize = UDim2.new(0, 0, 0, #self._missions * 42)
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
