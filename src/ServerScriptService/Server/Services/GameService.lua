--[[
	GameService — central round orchestrator.
	Manages lobby, round flow, win conditions, and phase transitions.
]]

local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local PlayerUtil = require(game.ReplicatedStorage.Shared.Util.PlayerUtil)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local GameService = {
	Name = "GameService",
	Dependencies = {
		"DataService",
		"RoleService",
		"MissionService",
		"AccusationService",
		"SideActivityService",
		"WorldEventService",
		"SecurityService",
		"ProgressionService",
	},
	_roundState = nil,
	_playerStates = {},
	_timerThread = nil,
	_roundNumber = 0,
}

--- Gets the current round state (read-only copy).
--- @return table?
function GameService:GetRoundState()
	return self._roundState
end

--- Gets player round states.
--- @return table
function GameService:GetPlayerStates()
	return self._playerStates
end

function GameService:Init()
	self._roundState = self:_createRoundState()
end

function GameService:Start()
	self:_runLobbyLoop()
end

function GameService:_createRoundState()
	return {
		Phase = Constants.Phase.Lobby,
		RoundNumber = 0,
		TimeRemaining = 0,
		AgentCount = 0,
		AgentsRemaining = 0,
		CiviliansRemaining = 0,
		MeetingsRemaining = GameConfig.MeetingsPerRound,
		MeetingsUsed = 0,
		ActiveEventId = nil,
		Winner = nil,
	}
end

function GameService:_runLobbyLoop()
	task.spawn(function()
		while true do
			self._roundState.Phase = Constants.Phase.Lobby
			self:_broadcastState()

			-- Wait for minimum players
			while #Players:GetPlayers() < GameConfig.getMinPlayers() do
				task.wait(2)
			end

			-- Countdown
			for i = GameConfig.getLobbyCountdown(), 1, -1 do
				self._roundState.TimeRemaining = i
				self:_broadcastState()
				if #Players:GetPlayers() < GameConfig.getMinPlayers() then
					break
				end
				task.wait(1)
			end

			if #Players:GetPlayers() >= GameConfig.getMinPlayers() then
				self:StartRound()
			end
		end
	end)
end

--- Starts a new round.
function GameService:StartRound()
	self._roundNumber += 1
	self._roundState = self:_createRoundState()
	self._roundState.RoundNumber = self._roundNumber
	self._playerStates = {}

	local players = Players:GetPlayers()
	local capped = {}
	for i = 1, math.min(#players, GameConfig.MaxPlayers) do
		table.insert(capped, players[i])
	end
	players = capped

	-- Assign roles
	local roleService = ServiceLoader.get("RoleService") :: any
	local roles = roleService:AssignRoles(players)
	roleService:NotifyRoles(players)

	local agentCount = 0
	for _, role in roles do
		if role == Constants.Role.Agent then
			agentCount += 1
		end
	end

	self._roundState.AgentCount = agentCount
	self._roundState.AgentsRemaining = agentCount
	self._roundState.CiviliansRemaining = #players - agentCount
	self._roundState.Phase = Constants.Phase.Starting
	self._roundState.TimeRemaining = GameConfig.StartingGracePeriod
	self:_broadcastState()

	-- Initialize player states
	for _, player in players do
		self._playerStates[player.UserId] = {
			Role = roles[player.UserId],
			IsAlive = true,
			AccusationsRemaining = GameConfig.AccusationsPerRound,
			Missions = {},
			SideActivitiesCompleted = 0,
			SuspicionLevel = 0,
			VotesCast = 0,
		}
	end

	-- Assign missions to agents
	local missionService = ServiceLoader.get("MissionService") :: any
	missionService:ResetAll()
	for _, player in players do
		if roles[player.UserId] == Constants.Role.Agent then
			missionService:AssignMissions(player.UserId)
			missionService:StartTracking(player.UserId)
		end
	end

	-- Start security and world events
	local securityService = ServiceLoader.get("SecurityService") :: any
	securityService:ResetAll()
	securityService:StartMonitoring()

	local worldEventService = ServiceLoader.get("WorldEventService") :: any
	worldEventService:StartEventLoop()

	-- Grace period then active
	task.wait(GameConfig.StartingGracePeriod)

	self._roundState.Phase = Constants.Phase.Active
	self._roundState.TimeRemaining = GameConfig.RoundDuration
	self:_broadcastState()
	self:_runRoundTimer()
end

function GameService:_runRoundTimer()
	if self._timerThread then
		task.cancel(self._timerThread)
	end

	self._timerThread = task.spawn(function()
		while self._roundState.TimeRemaining > 0 and self._roundState.Phase == Constants.Phase.Active do
			task.wait(1)
			self._roundState.TimeRemaining -= 1
			RemoteRegistry.fireAllClients("TimerUpdate", self._roundState.TimeRemaining)
		end

		if self._roundState.Phase == Constants.Phase.Active then
			self:EndRound("Agents")
		end
	end)
end

--- Checks win conditions after eliminations or mission completion.
function GameService:CheckWinCondition()
	local roleService = ServiceLoader.get("RoleService") :: any
	local missionService = ServiceLoader.get("MissionService") :: any

	local agentsAlive = roleService:GetLivingAgentCount(self._playerStates)
	local civiliansAlive = 0
	for userId, state in self._playerStates do
		if state.IsAlive and state.Role == Constants.Role.Civilian then
			civiliansAlive += 1
		end
	end

	self._roundState.AgentsRemaining = agentsAlive
	self._roundState.CiviliansRemaining = civiliansAlive

	-- All agents eliminated
	if agentsAlive == 0 then
		self:EndRound("Civilians")
		return
	end

	-- All agents completed missions
	local allComplete = true
	for _, agentId in roleService:GetAgentIds() do
		local state = self._playerStates[agentId]
		if state and state.IsAlive and not missionService:AllMissionsComplete(agentId) then
			allComplete = false
			break
		end
	end
	if allComplete and agentsAlive > 0 then
		self:EndRound("Agents")
		return
	end

	-- Too few civilians
	if civiliansAlive <= agentsAlive then
		self:EndRound("Agents")
	end
end

--- Resumes active phase after a meeting.
function GameService:ResumeFromMeeting()
	if self._roundState.Winner then
		return
	end
	self._roundState.Phase = Constants.Phase.Active
	self:_broadcastState()
	self:CheckWinCondition()
end

--- Ends the round with a winner.
--- @param winner "Agents" | "Civilians"
function GameService:EndRound(winner: string)
	if self._roundState.Winner then
		return
	end

	self._roundState.Winner = winner
	self._roundState.Phase = Constants.Phase.Results
	self:_broadcastState()

	-- Stop subsystems
	local worldEventService = ServiceLoader.get("WorldEventService") :: any
	worldEventService:StopEventLoop()

	local securityService = ServiceLoader.get("SecurityService") :: any
	securityService:StopMonitoring()

	local missionService = ServiceLoader.get("MissionService") :: any
	for userId in self._playerStates do
		missionService:StopTracking(userId)
	end

	-- Distribute rewards
	self:_distributeRewards(winner)

	task.wait(GameConfig.ResultsDuration)

	self._roundState.Phase = Constants.Phase.Intermission
	self._roundState.TimeRemaining = GameConfig.IntermissionDuration
	self:_broadcastState()

	task.wait(GameConfig.IntermissionDuration)
end

function GameService:_distributeRewards(winner: string)
	local progression = ServiceLoader.get("ProgressionService") :: any
	local roleService = ServiceLoader.get("RoleService") :: any
	local rewards = GameConfig.Rewards

	for userId, state in self._playerStates do
		progression:IncrementStat(userId, "GamesPlayed")

		local isAgent = roleService:IsAgent(userId)
		local won = (winner == "Agents" and isAgent) or (winner == "Civilians" and not isAgent)

		if won then
			progression:IncrementStat(userId, "Wins")
			local winReward = isAgent and rewards.AgentWin or rewards.CivilianWin
			progression:AddCoins(userId, winReward.Coins)
			progression:AddExperience(userId, winReward.XP)
			progression:UpdateChallengeProgress(userId, "DailyWins")
		else
			progression:IncrementStat(userId, "Losses")
		end
	end
end

function GameService:_broadcastState()
	RemoteRegistry.fireAllClients("RoundStateChanged", self._roundState)
end

return GameService
