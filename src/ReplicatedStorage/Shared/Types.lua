--[[
	Shared Luau type definitions for Suspicious.
	These types document the data contracts between systems.
]]

export type Role = "Civilian" | "Agent" | "Spectator"

export type RoundPhase =
	"Lobby"
	| "Starting"
	| "Active"
	| "Meeting"
	| "Voting"
	| "Results"
	| "Intermission"

export type MissionCategory = "Movement" | "Interaction" | "Social" | "Environmental" | "Timed"

export type MissionDefinition = {
	Id: string,
	Name: string,
	Description: string,
	Category: MissionCategory,
	Difficulty: number,
	Weight: number,
	Duration: number?,
	TargetTag: string?,
	TargetDistrict: string?,
	RequiredAction: string?,
	MinPlayers: number?,
}

export type ActiveMission = {
	Id: string,
	DefinitionId: string,
	Progress: number,
	Target: number,
	StartedAt: number,
	ExpiresAt: number?,
	Metadata: { [string]: any }?,
}

export type SideActivityDefinition = {
	Id: string,
	Name: string,
	Description: string,
	CoinReward: number,
	TargetTag: string,
	Cooldown: number,
}

export type WorldEventDefinition = {
	Id: string,
	Name: string,
	Description: string,
	Duration: number,
	MinInterval: number,
	MaxInterval: number,
	Effects: { [string]: any },
}

export type PlayerRoundState = {
	Role: Role,
	IsAlive: boolean,
	AccusationsRemaining: number,
	Missions: { ActiveMission },
	SideActivitiesCompleted: number,
	SuspicionLevel: number,
	VotesCast: number,
}

export type RoundState = {
	Phase: RoundPhase,
	RoundNumber: number,
	TimeRemaining: number,
	AgentCount: number,
	AgentsRemaining: number,
	CiviliansRemaining: number,
	MeetingsRemaining: number,
	MeetingsUsed: number,
	ActiveEventId: string?,
	Winner: "Agents" | "Civilians" | nil,
}

export type PlayerStatistics = {
	Wins: number,
	Losses: number,
	GamesPlayed: number,
	AccusationsMade: number,
	CorrectAccusations: number,
	IncorrectAccusations: number,
	ObjectivesCompleted: number,
	DistanceTraveled: number,
	MeetingsCalled: number,
	TimePlayed: number,
	MVPAwards: number,
	FavoriteMissionType: string?,
	RoleWins: { [Role]: number },
	CategoryCompletions: { [MissionCategory]: number },
}

export type Achievement = {
	Id: string,
	Name: string,
	Description: string,
	Icon: string,
	UnlockedAt: number?,
	Progress: number,
	Target: number,
}

export type Challenge = {
	Id: string,
	Name: string,
	Description: string,
	Type: "Daily" | "Weekly",
	Progress: number,
	Target: number,
	RewardCoins: number,
	RewardXP: number,
	ExpiresAt: number,
	Completed: boolean,
}

export type CosmeticItem = {
	Id: string,
	Name: string,
	Category: string,
	Rarity: string,
	AssetId: number?,
	Price: number?,
	GamepassId: number?,
	BattlePassTier: number?,
	Season: string?,
}

export type PlayerProfile = {
	UserId: number,
	Level: number,
	Experience: number,
	Coins: number,
	Title: string,
	UnlockedTitles: { string },
	EquippedCosmetics: { [string]: string },
	OwnedCosmetics: { string },
	Achievements: { [string]: Achievement },
	Statistics: PlayerStatistics,
	DailyChallenges: { Challenge },
	WeeklyChallenges: { Challenge },
	SeasonProgress: {
		SeasonId: string,
		Tier: number,
		XP: number,
		Premium: boolean,
	},
	Trophies: { string },
	LastLogin: number,
	CreatedAt: number,
}

export type AccusationResult = {
	AccuserId: number,
	TargetId: number,
	Success: boolean,
	TargetRole: Role?,
	RewardCoins: number,
	RewardXP: number,
}

export type MeetingVoteResult = {
	EjectedPlayerId: number?,
	WasAgent: boolean?,
	VoteCounts: { [number]: number },
}

return nil
