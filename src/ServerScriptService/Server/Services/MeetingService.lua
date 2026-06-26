--[[
	MeetingService — emergency meetings, discussion, and voting.
]]

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local MeetingService = {
	Name = "MeetingService",
	Dependencies = { "RoleService", "ProgressionService" },
	_votes = {},
	_meetingActive = false,
	_callerId = nil,
}

--- Calls an emergency meeting.
--- @param caller Player
--- @param roundState table
--- @param playerStates { [number]: any }
--- @return boolean
function MeetingService:CallMeeting(caller: Player, roundState: { any }, playerStates: { [number]: any }): boolean
	if self._meetingActive then
		return false
	end
	if roundState.MeetingsUsed >= GameConfig.MeetingsPerRound then
		return false
	end

	local callerState = playerStates[caller.UserId]
	if not callerState or not callerState.IsAlive then
		return false
	end

	self._meetingActive = true
	self._callerId = caller.UserId
	self._votes = {}
	roundState.MeetingsUsed += 1

	local progression = ServiceLoader.get("ProgressionService") :: any
	progression:IncrementStat(caller.UserId, "MeetingsCalled")
	progression:UpdateChallengeProgress(caller.UserId, "DailyMeetings")

	RemoteRegistry.fireAllClients("MeetingCalled", {
		CallerId = caller.UserId,
		Duration = GameConfig.MeetingDuration,
		VotingDuration = GameConfig.VotingDuration,
	})

	task.delay(GameConfig.MeetingDuration, function()
		self:_startVoting(roundState, playerStates)
	end)

	return true
end

function MeetingService:_startVoting(roundState: { any }, playerStates: { [number]: any })
	RemoteRegistry.fireAllClients("RoundStateChanged", {
		Phase = Constants.Phase.Voting,
		TimeRemaining = GameConfig.VotingDuration,
	})

	task.delay(GameConfig.VotingDuration, function()
		self:_tallyVotes(roundState, playerStates)
	end)
end

--- Records a vote from a player.
--- @param voter Player
--- @param targetUserId number
--- @param playerStates { [number]: any }
function MeetingService:SubmitVote(voter: Player, targetUserId: number, playerStates: { [number]: any })
	if not self._meetingActive then
		return
	end
	local voterState = playerStates[voter.UserId]
	if not voterState or not voterState.IsAlive then
		return
	end
	if self._votes[voter.UserId] then
		return
	end

	self._votes[voter.UserId] = targetUserId
	voterState.VotesCast += 1
end

function MeetingService:_tallyVotes(roundState: { any }, playerStates: { [number]: any })
	local voteCounts: { [number]: number } = {}
	for _, targetId in self._votes do
		voteCounts[targetId] = (voteCounts[targetId] or 0) + 1
	end

	local maxVotes = 0
	local ejectedId = nil
	for targetId, count in voteCounts do
		if count > maxVotes then
			maxVotes = count
			ejectedId = targetId
		end
	end

	local wasAgent = false
	if ejectedId then
		local roleService = ServiceLoader.get("RoleService") :: any
		wasAgent = roleService:IsAgent(ejectedId)
		local targetState = playerStates[ejectedId]
		if targetState then
			targetState.IsAlive = false
		end
	end

	local result = {
		EjectedPlayerId = ejectedId,
		WasAgent = wasAgent,
		VoteCounts = voteCounts,
	}

	RemoteRegistry.fireAllClients("MeetingResults", result)

	self._meetingActive = false
	self._votes = {}

	local gameService = ServiceLoader.get("GameService") :: any
	if gameService then
		gameService:CheckWinCondition()
		task.delay(3, function()
			gameService:ResumeFromMeeting()
		end)
	end
end

function MeetingService:Init()
	RemoteRegistry.onServerEvent("RequestMeeting", function(player)
		local gameService = ServiceLoader.get("GameService") :: any
		if gameService and gameService._roundState then
			self:CallMeeting(player, gameService._roundState, gameService._playerStates)
		end
	end)

	RemoteRegistry.onServerEvent("RequestVote", function(player, targetUserId)
		local gameService = ServiceLoader.get("GameService") :: any
		if gameService and gameService._playerStates then
			self:SubmitVote(player, targetUserId, gameService._playerStates)
		end
	end)
end

function MeetingService:Start() end

return MeetingService
