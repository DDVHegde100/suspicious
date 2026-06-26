--[[
	SideActivityService — harmless decoy activities for all players.
]]

local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local SideActivityConfig = require(game.ReplicatedStorage.Shared.Config.SideActivityConfig)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local SideActivityService = {
	Name = "SideActivityService",
	Dependencies = { "ProgressionService" },
	_cooldowns = {}, -- [userId_activityId] = timestamp
}

--- Attempts to complete a side activity for a player.
--- @param player Player
--- @param activityId string
--- @return boolean
function SideActivityService:CompleteActivity(player: Player, activityId: string): boolean
	local definition = SideActivityConfig.getById(activityId)
	if not definition then
		return false
	end

	local cooldownKey = player.UserId .. "_" .. activityId
	if self._cooldowns[cooldownKey] and os.clock() - self._cooldowns[cooldownKey] < definition.Cooldown then
		return false
	end

	self._cooldowns[cooldownKey] = os.clock()

	local progression = ServiceLoader.get("ProgressionService") :: any
	progression:AddCoins(player.UserId, definition.CoinReward)
	progression:AddExperience(player.UserId, GameConfig.Rewards.SideActivity.XP)
	progression:UpdateChallengeProgress(player.UserId, "DailySideActivities")

	RemoteRegistry.fireClient("SideActivityCompleted", player, {
		ActivityId = activityId,
		CoinReward = definition.CoinReward,
	})

	return true
end

--- Gets available side activities (all players see the same list).
--- @return table
function SideActivityService:GetAvailableActivities()
	return SideActivityConfig.getAll()
end

function SideActivityService:Init()
	RemoteRegistry.onServerEvent("RequestSideActivity", function(player, activityId)
		self:CompleteActivity(player, activityId)
	end)
end

function SideActivityService:Start() end

return SideActivityService
