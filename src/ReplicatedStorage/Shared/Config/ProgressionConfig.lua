--[[
	Progression, achievements, challenges, and level curve configuration.
]]

local ProgressionConfig = {}

ProgressionConfig.LevelCurve = {
	BaseXP = 500,
	Multiplier = 1.15,
	MaxLevel = 100,
}

--- Calculates XP required to reach a given level.
--- @param level number
--- @return number
function ProgressionConfig.getXPForLevel(level: number): number
	local curve = ProgressionConfig.LevelCurve
	return math.floor(curve.BaseXP * (curve.Multiplier ^ (level - 1)))
end

--- Calculates total cumulative XP to reach a level.
--- @param level number
--- @return number
function ProgressionConfig.getTotalXPForLevel(level: number): number
	local total = 0
	for i = 1, level - 1 do
		total += ProgressionConfig.getXPForLevel(i)
	end
	return total
end

ProgressionConfig.Titles = {
	{ Id = "newcomer", Name = "Newcomer", RequiredLevel = 1 },
	{ Id = "detective", Name = "Detective", RequiredLevel = 10 },
	{ Id = "investigator", Name = "Investigator", RequiredLevel = 25 },
	{ Id = "master_sleuth", Name = "Master Sleuth", RequiredLevel = 50 },
	{ Id = "shadow_agent", Name = "Shadow Agent", RequiredLevel = 15, Secret = true },
	{ Id = "legend", Name = "Legend", RequiredLevel = 100 },
}

ProgressionConfig.Achievements = {
	{
		Id = "first_win",
		Name = "First Victory",
		Description = "Win your first round.",
		Icon = "rbxassetid://0",
		Target = 1,
		StatKey = "Wins",
		RewardCoins = 100,
		RewardXP = 200,
	},
	{
		Id = "sharp_eye",
		Name = "Sharp Eye",
		Description = "Make 10 correct accusations.",
		Icon = "rbxassetid://0",
		Target = 10,
		StatKey = "CorrectAccusations",
		RewardCoins = 150,
		RewardXP = 300,
	},
	{
		Id = "mission_master",
		Name = "Mission Master",
		Description = "Complete 50 agent objectives.",
		Icon = "rbxassetid://0",
		Target = 50,
		StatKey = "ObjectivesCompleted",
		RewardCoins = 200,
		RewardXP = 400,
	},
	{
		Id = "marathon",
		Name = "Marathon Runner",
		Description = "Travel 10,000 studs in a single round.",
		Icon = "rbxassetid://0",
		Target = 10000,
		StatKey = "SingleRoundDistance",
		RewardCoins = 75,
		RewardXP = 150,
	},
	{
		Id = "meeting_caller",
		Name = "Emergency Caller",
		Description = "Call 25 emergency meetings.",
		Icon = "rbxassetid://0",
		Target = 25,
		StatKey = "MeetingsCalled",
		RewardCoins = 100,
		RewardXP = 200,
	},
	{
		Id = "mvp_star",
		Name = "MVP Star",
		Description = "Earn 10 MVP awards.",
		Icon = "rbxassetid://0",
		Target = 10,
		StatKey = "MVPAwards",
		RewardCoins = 250,
		RewardXP = 500,
	},
}

ProgressionConfig.DailyChallengeTemplates = {
	{
		Id = "daily_win",
		Name = "Daily Victory",
		Description = "Win 1 round today.",
		Target = 1,
		StatKey = "DailyWins",
		RewardCoins = 50,
		RewardXP = 100,
	},
	{
		Id = "daily_accuse",
		Name = "Accuse",
		Description = "Make 2 accusations today.",
		Target = 2,
		StatKey = "DailyAccusations",
		RewardCoins = 30,
		RewardXP = 60,
	},
	{
		Id = "daily_missions",
		Name = "Objective Runner",
		Description = "Complete 3 agent objectives today.",
		Target = 3,
		StatKey = "DailyObjectives",
		RewardCoins = 40,
		RewardXP = 80,
	},
	{
		Id = "daily_side",
		Name = "Busy Bee",
		Description = "Complete 5 side activities today.",
		Target = 5,
		StatKey = "DailySideActivities",
		RewardCoins = 25,
		RewardXP = 50,
	},
	{
		Id = "daily_meeting",
		Name = "Town Hall",
		Description = "Participate in 2 meetings today.",
		Target = 2,
		StatKey = "DailyMeetings",
		RewardCoins = 35,
		RewardXP = 70,
	},
}

ProgressionConfig.WeeklyChallengeTemplates = {
	{
		Id = "weekly_wins",
		Name = "Weekly Champion",
		Description = "Win 5 rounds this week.",
		Target = 5,
		StatKey = "WeeklyWins",
		RewardCoins = 200,
		RewardXP = 400,
	},
	{
		Id = "weekly_correct",
		Name = "Accurate Accuser",
		Description = "Make 5 correct accusations this week.",
		Target = 5,
		StatKey = "WeeklyCorrectAccusations",
		RewardCoins = 150,
		RewardXP = 300,
	},
}

ProgressionConfig.Season = {
	CurrentSeasonId = "Season1_Spring",
	Name = "Spring Surveillance",
	DurationDays = 60,
	Tiers = 50,
	PremiumProductId = 0, -- Set in Studio
}

return ProgressionConfig
