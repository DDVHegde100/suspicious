--[[
	Core gameplay configuration.
	Separated from implementation so designers can tune balance without touching service code.
]]

local Constants = require(script.Parent.Constants)

local GameConfig = {}

-- Lobby & matchmaking
GameConfig.TestMode = true -- set false before live publish; allows 1-player test lobbies
GameConfig.MinPlayers = 8
GameConfig.MaxPlayers = 12
GameConfig.LobbyCountdown = 15
GameConfig.IntermissionDuration = 10

--- Returns effective minimum players (1 in test mode).
--- @return number
function GameConfig.getMinPlayers(): number
	if GameConfig.TestMode then
		return 1
	end
	return GameConfig.MinPlayers
end

--- Returns lobby countdown duration.
--- @return number
function GameConfig.getLobbyCountdown(): number
	if GameConfig.TestMode then
		return 5
	end
	return GameConfig.LobbyCountdown
end

-- Round timing
GameConfig.RoundDuration = 480 -- 8 minutes
GameConfig.StartingGracePeriod = 10
GameConfig.MeetingDuration = 60
GameConfig.VotingDuration = 30
GameConfig.ResultsDuration = 8

-- Agent assignment by lobby size
GameConfig.AgentCountByPlayerCount = {
	[8] = 1,
	[9] = 1,
	[10] = 2,
	[11] = 2,
	[12] = 3,
}

-- Missions per agent
GameConfig.MissionsPerAgent = {
	Min = 3,
	Max = 5,
}

-- Civilian accusation limits
GameConfig.AccusationsPerRound = 2
GameConfig.AccusationCooldown = 30 -- seconds between accusations

-- Emergency meetings
GameConfig.MeetingsPerRound = 2
GameConfig.MeetingCooldown = 120

-- Rewards
GameConfig.Rewards = {
	CorrectAccusation = { Coins = 50, XP = 100 },
	IncorrectAccusation = { AgentCoins = 25, AgentXP = 50 },
	AgentWin = { Coins = 75, XP = 150 },
	CivilianWin = { Coins = 60, XP = 120 },
	MVPBonus = { Coins = 100, XP = 200 },
	MissionComplete = { Coins = 10, XP = 25 },
	SideActivity = { Coins = 5, XP = 5 },
}

-- Suspicion & security
GameConfig.Suspicion = {
	BaseDecayRate = 0.5, -- per second when not suspicious
	CCTVMultiplier = 2.0,
	GuardSightMultiplier = 1.5,
	MaxSuspicion = 100,
	AlertThreshold = 60,
	InvestigationThreshold = 80,
}

-- World events
GameConfig.WorldEvents = {
	MinInterval = 60,
	MaxInterval = 90,
}

-- Progression
GameConfig.Progression = {
	BaseXPPerLevel = 500,
	LevelMultiplier = 1.15,
	MaxLevel = 100,
	DailyChallengeCount = 3,
	WeeklyChallengeCount = 2,
}

-- Side activities
GameConfig.SideActivityCooldown = 45

-- Map spawn
GameConfig.DefaultSpawnDistrict = Constants.District.Plaza

return GameConfig
