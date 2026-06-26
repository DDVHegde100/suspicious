--[[
	InputController — handles player input for accusations, meetings, and interactions.
]]

local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Constants = require(ReplicatedStorage.Shared.Constants)
local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)

local InputController = {
	_role = nil,
}

function InputController:Init() end

function InputController:Start()
	RemoteRegistry.get("RoleAssigned").OnClientEvent:Connect(function(role)
		self._role = role
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end

		-- M key — call emergency meeting
		if input.KeyCode == Enum.KeyCode.M then
			RemoteRegistry.get("RequestMeeting"):FireServer()
		end

		-- E key — interact with nearest tagged object
		if input.KeyCode == Enum.KeyCode.E then
			self:_tryInteract()
		end
	end)
end

--- Attempts interaction with nearest tagged interactable.
function InputController:_tryInteract()
	local CollectionService = game:GetService("CollectionService")
	local player = game.Players.LocalPlayer
	local character = player.Character
	if not character then return end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local nearest = nil
	local nearestDist = 10

	for _, part in CollectionService:GetTagged(Constants.Tags.Interactable) do
		if part:IsA("BasePart") then
			local dist = (root.Position - part.Position).Magnitude
			if dist < nearestDist then
				nearestDist = dist
				nearest = part
			end
		end
	end

	if nearest then
		local activityId = nearest:GetAttribute("SideActivityId")
		if activityId then
			RemoteRegistry.get("RequestSideActivity"):FireServer(activityId)
		end

		-- Report district entry for mission tracking (server validates)
		local district = nearest:GetAttribute("District")
		if district then
			-- Server-side mission service handles district tracking via ReportAction
		end
	end
end

return InputController
