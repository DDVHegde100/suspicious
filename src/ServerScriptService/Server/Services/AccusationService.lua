--[[
	AccusationService — handles civilian accusations with token limits and rewards.
]]

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local AccusationService = {
	Name = "AccusationService",
	Dependencies = { "RoleService", "ProgressionService" },
	_cooldowns = {},
}

--- Processes an accusation from a civilian against a target.
--- @param accuser Player
--- @param targetUserId number
--- @param playerStates { [number]: any }
--- @return table?
function AccusationService:SubmitAccusation(accuser: Player, targetUserId: number, playerStates: { [number]: any }): { any }?
	local accuserState = playerStates[accuser.UserId]
	if not accuserState or accuserState.Role ~= Constants.Role.Civilian then
		return nil
	end
	if not accuserState.IsAlive then
		return nil
	end
	if accuserState.AccusationsRemaining <= 0 then
		return nil
	end

	local cooldownKey = accuser.UserId
	if self._cooldowns[cooldownKey] and os.clock() - self._cooldowns[cooldownKey] < GameConfig.AccusationCooldown then
		return nil
	end

	local targetState = playerStates[targetUserId]
	if not targetState or not targetState.IsAlive then
		return nil
	end

	local roleService = ServiceLoader.get("RoleService") :: any
	local progression = ServiceLoader.get("ProgressionService") :: any
	local isAgent = roleService:IsAgent(targetUserId)

	accuserState.AccusationsRemaining -= 1
	self._cooldowns[cooldownKey] = os.clock()

	local result = {
		AccuserId = accuser.UserId,
		TargetId = targetUserId,
		Success = isAgent,
		TargetRole = isAgent and Constants.Role.Agent or Constants.Role.Civilian,
		RewardCoins = 0,
		RewardXP = 0,
	}

	progression:IncrementStat(accuser.UserId, "AccusationsMade")

	if isAgent then
		targetState.IsAlive = false
		result.RewardCoins = GameConfig.Rewards.CorrectAccusation.Coins
		result.RewardXP = GameConfig.Rewards.CorrectAccusation.XP
		progression:IncrementStat(accuser.UserId, "CorrectAccusations")
		progression:AddCoins(accuser.UserId, result.RewardCoins)
		progression:AddExperience(accuser.UserId, result.RewardXP)
		progression:UpdateChallengeProgress(accuser.UserId, "DailyAccusations")
	else
		result.RewardCoins = 0
		result.RewardXP = 0
		progression:IncrementStat(accuser.UserId, "IncorrectAccusations")
		-- Reward surviving agents
		for _, agentId in roleService:GetAgentIds() do
			local agentState = playerStates[agentId]
			if agentState and agentState.IsAlive then
				progression:AddCoins(agentId, GameConfig.Rewards.IncorrectAccusation.AgentCoins)
				progression:AddExperience(agentId, GameConfig.Rewards.IncorrectAccusation.AgentXP)
			end
		end
	end

	RemoteRegistry.fireAllClients("AccusationResult", result)
	return result
end

function AccusationService:Init()
	RemoteRegistry.onServerEvent("RequestAccusation", function(player, targetUserId)
		local gameService = ServiceLoader.get("GameService") :: any
		if gameService and gameService._playerStates then
			self:SubmitAccusation(player, targetUserId, gameService._playerStates)
		end
	end)
end

function AccusationService:Start() end

return AccusationService
