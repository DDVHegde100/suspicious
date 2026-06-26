--[[
	Player and instance utility helpers.
]]

local Players = game:GetService("Players")

local PlayerUtil = {}

--- Returns alive players in the current round (excludes spectators).
--- @param playerStates { [number]: any }
--- @return { Player }
function PlayerUtil.getAlivePlayers(playerStates: { [number]: any }): { Player }
	local result = {}
	for _, player in Players:GetPlayers() do
		local state = playerStates[player.UserId]
		if state and state.IsAlive and state.Role ~= "Spectator" then
			table.insert(result, player)
		end
	end
	return result
end

--- Returns all non-spectator players.
--- @param playerStates { [number]: any }
--- @return { Player }
function PlayerUtil.getActivePlayers(playerStates: { [number]: any }): { Player }
	local result = {}
	for _, player in Players:GetPlayers() do
		local state = playerStates[player.UserId]
		if state and state.Role ~= "Spectator" then
			table.insert(result, player)
		end
	end
	return result
end

--- Finds a player by user id.
--- @param userId number
--- @return Player?
function PlayerUtil.getPlayerByUserId(userId: number): Player?
	return Players:GetPlayerByUserId(userId)
end

--- Gets the character's HumanoidRootPart safely.
--- @param player Player
--- @return BasePart?
function PlayerUtil.getRootPart(player: Player): BasePart?
	local character = player.Character
	if not character then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

--- Gets distance between two players.
--- @param playerA Player
--- @param playerB Player
--- @return number
function PlayerUtil.getDistance(playerA: Player, playerB: Player): number
	local rootA = PlayerUtil.getRootPart(playerA)
	local rootB = PlayerUtil.getRootPart(playerB)
	if not rootA or not rootB then
		return math.huge
	end
	return (rootA.Position - rootB.Position).Magnitude
end

--- Checks if a player is within range of a part.
--- @param player Player
--- @param part BasePart
--- @param range number
--- @return boolean
function PlayerUtil.isNearPart(player: Player, part: BasePart, range: number): boolean
	local root = PlayerUtil.getRootPart(player)
	if not root then
		return false
	end
	return (root.Position - part.Position).Magnitude <= range
end

return PlayerUtil
