--[[
	RoleService — assigns Agent and Civilian roles at round start.
]]

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RandomUtil = require(game.ReplicatedStorage.Shared.Util.RandomUtil)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)

local RoleService = {
	Name = "RoleService",
	_agentIds = {},
	_playerRoles = {},
}

--- Determines agent count for a given player count.
--- @param playerCount number
--- @return number
function RoleService.getAgentCount(playerCount: number): number
	return GameConfig.AgentCountByPlayerCount[playerCount] or 1
end

--- Assigns roles to all players in the round.
--- @param players { Player }
--- @return { [number]: string }
function RoleService:AssignRoles(players: { Player }): { [number]: string }
	self._agentIds = {}
	self._playerRoles = {}

	local agentCount = RoleService.getAgentCount(#players)
	local shuffled = RandomUtil.shuffle(table.clone(players))

	for i, player in shuffled do
		if i <= agentCount then
			self._playerRoles[player.UserId] = Constants.Role.Agent
			table.insert(self._agentIds, player.UserId)
		else
			self._playerRoles[player.UserId] = Constants.Role.Civilian
		end
	end

	return self._playerRoles
end

--- Notifies each player of their role (Agents see other Agents).
--- @param players { Player }
function RoleService:NotifyRoles(players: { Player })
	for _, player in players do
		local role = self._playerRoles[player.UserId]
		local agentTeammates = {}
		if role == Constants.Role.Agent then
			for _, agentId in self._agentIds do
				if agentId ~= player.UserId then
					table.insert(agentTeammates, agentId)
				end
			end
		end
		RemoteRegistry.fireClient("RoleAssigned", player, role, agentTeammates)
	end
end

--- Gets the role of a player.
--- @param userId number
--- @return string?
function RoleService:GetRole(userId: number): string?
	return self._playerRoles[userId]
end

--- Gets all agent user ids.
--- @return { number }
function RoleService:GetAgentIds(): { number }
	return self._agentIds
end

--- Checks if a player is an agent.
--- @param userId number
--- @return boolean
function RoleService:IsAgent(userId: number): boolean
	return self._playerRoles[userId] == Constants.Role.Agent
end

--- Gets count of living agents.
--- @param playerStates { [number]: any }
--- @return number
function RoleService:GetLivingAgentCount(playerStates: { [number]: any }): number
	local count = 0
	for _, agentId in self._agentIds do
		local state = playerStates[agentId]
		if state and state.IsAlive then
			count += 1
		end
	end
	return count
end

function RoleService:Init() end
function RoleService:Start() end

return RoleService
