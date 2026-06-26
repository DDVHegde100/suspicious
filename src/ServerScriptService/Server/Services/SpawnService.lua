--[[
	SpawnService — teleports players to map spawn points between rounds.
]]

local CollectionService = game:GetService("CollectionService")
local Constants = require(game.ReplicatedStorage.Shared.Constants)

local SpawnService = {
	Name = "SpawnService",
}

--- Gets all spawn point parts.
--- @return { BasePart }
function SpawnService:GetSpawnPoints(): { BasePart }
	local points = {}
	for _, part in CollectionService:GetTagged(Constants.Tags.SpawnPoint) do
		if part:IsA("BasePart") then
			table.insert(points, part)
		end
	end
	return points
end

--- Teleports a player to a random spawn point.
--- @param player Player
function SpawnService:SpawnPlayer(player: Player)
	local points = self:GetSpawnPoints()
	if #points == 0 then
		return
	end
	local point = points[math.random(1, #points)]
	local character = player.Character or player.CharacterAdded:Wait()
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.CFrame = point.CFrame + Vector3.new(0, 3, 0)
	end
end

function SpawnService:Init() end

function SpawnService:Start()
	game.Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			task.wait(0.2)
			self:SpawnPlayer(player)
		end)
	end)
	for _, player in game.Players:GetPlayers() do
		if player.Character then
			self:SpawnPlayer(player)
		end
	end
end

return SpawnService
