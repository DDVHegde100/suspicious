--[[
	ProgressionService — XP, levels, coins, achievements, and challenges.
]]

local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ProgressionConfig = require(game.ReplicatedStorage.Shared.Config.ProgressionConfig)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local ProgressionService = {
	Name = "ProgressionService",
	Dependencies = { "DataService" },
}

--- Adds experience to a player and handles level-ups.
--- @param userId number
--- @param amount number
function ProgressionService:AddExperience(userId: number, amount: number)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile then
		return
	end

	profile.Experience += amount

	while profile.Level < ProgressionConfig.LevelCurve.MaxLevel do
		local required = ProgressionConfig.getXPForLevel(profile.Level)
		if profile.Experience < required then
			break
		end
		profile.Experience -= required
		profile.Level += 1
		self:_checkTitleUnlocks(profile)
	end

	self:_updateSeasonXP(profile, amount)
	RemoteRegistry.fireClient("ProfileUpdated", game.Players:GetPlayerByUserId(userId), profile)
end

--- Adds coins to a player profile.
--- @param userId number
--- @param amount number
function ProgressionService:AddCoins(userId: number, amount: number)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile then
		return
	end
	profile.Coins += amount
	RemoteRegistry.fireClient("ProfileUpdated", game.Players:GetPlayerByUserId(userId), profile)
end

--- Records a statistic increment.
--- @param userId number
--- @param statKey string
--- @param amount number?
function ProgressionService:IncrementStat(userId: number, statKey: string, amount: number?)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile then
		return
	end
	local delta = amount or 1
	if profile.Statistics[statKey] ~= nil then
		profile.Statistics[statKey] += delta
	end
	self:_checkAchievements(profile)
end

--- Unlocks an achievement for a player.
--- @param userId number
--- @param achievementId string
function ProgressionService:UnlockAchievement(userId: number, achievementId: string)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile or profile.Achievements[achievementId] then
		return
	end

	for _, def in ProgressionConfig.Achievements do
		if def.Id == achievementId then
			profile.Achievements[achievementId] = {
				Id = achievementId,
				Name = def.Name,
				Description = def.Description,
				Icon = def.Icon,
				UnlockedAt = os.time(),
				Progress = def.Target,
				Target = def.Target,
			}
			self:AddCoins(userId, def.RewardCoins)
			self:AddExperience(userId, def.RewardXP)
			local player = game.Players:GetPlayerByUserId(userId)
			if player then
				RemoteRegistry.fireClient("AchievementUnlocked", player, profile.Achievements[achievementId])
			end
			break
		end
	end
end

--- Generates daily challenges for a player.
--- @param userId number
function ProgressionService:GenerateDailyChallenges(userId: number)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile then
		return
	end

	local templates = table.clone(ProgressionConfig.DailyChallengeTemplates)
	local RandomUtil = require(game.ReplicatedStorage.Shared.Util.RandomUtil)
	RandomUtil.shuffle(templates)

	profile.DailyChallenges = {}
	local count = require(game.ReplicatedStorage.Shared.Config.GameConfig).Progression.DailyChallengeCount
	local endOfDay = os.time() + (86400 - (os.time() % 86400))

	for i = 1, math.min(count, #templates) do
		local template = templates[i]
		table.insert(profile.DailyChallenges, {
			Id = template.Id,
			Name = template.Name,
			Description = template.Description,
			Type = "Daily",
			Progress = 0,
			Target = template.Target,
			RewardCoins = template.RewardCoins,
			RewardXP = template.RewardXP,
			ExpiresAt = endOfDay,
			Completed = false,
		})
	end
end

--- Updates challenge progress.
--- @param userId number
--- @param statKey string
--- @param amount number?
function ProgressionService:UpdateChallengeProgress(userId: number, statKey: string, amount: number?)
	local dataService = ServiceLoader.get("DataService") :: any
	local profile = dataService:GetProfile(userId)
	if not profile then
		return
	end

	local delta = amount or 1
	for _, challenge in profile.DailyChallenges do
		if not challenge.Completed then
			challenge.Progress = math.min(challenge.Progress + delta, challenge.Target)
			if challenge.Progress >= challenge.Target then
				challenge.Completed = true
				self:AddCoins(userId, challenge.RewardCoins)
				self:AddExperience(userId, challenge.RewardXP)
			end
		end
	end

	for _, challenge in profile.WeeklyChallenges do
		if not challenge.Completed then
			challenge.Progress = math.min(challenge.Progress + delta, challenge.Target)
			if challenge.Progress >= challenge.Target then
				challenge.Completed = true
				self:AddCoins(userId, challenge.RewardCoins)
				self:AddExperience(userId, challenge.RewardXP)
			end
		end
	end

	local player = game.Players:GetPlayerByUserId(userId)
	if player then
		RemoteRegistry.fireClient("ChallengeProgress", player, profile.DailyChallenges, profile.WeeklyChallenges)
	end
end

function ProgressionService:_checkTitleUnlocks(profile: { any })
	for _, title in ProgressionConfig.Titles do
		if profile.Level >= title.RequiredLevel and not table.find(profile.UnlockedTitles, title.Id) then
			table.insert(profile.UnlockedTitles, title.Id)
		end
	end
end

function ProgressionService:_checkAchievements(profile: { any })
	for _, def in ProgressionConfig.Achievements do
		if not profile.Achievements[def.Id] then
			local statValue = profile.Statistics[def.StatKey] or 0
			if statValue >= def.Target then
				self:UnlockAchievement(profile.UserId, def.Id)
			end
		end
	end
end

function ProgressionService:_updateSeasonXP(profile: { any }, amount: number)
	local season = profile.SeasonProgress
	if season.SeasonId ~= ProgressionConfig.Season.CurrentSeasonId then
		season.SeasonId = ProgressionConfig.Season.CurrentSeasonId
		season.Tier = 0
		season.XP = 0
	end
	season.XP += amount
	local xpPerTier = 1000
	while season.Tier < ProgressionConfig.Season.Tiers and season.XP >= xpPerTier do
		season.XP -= xpPerTier
		season.Tier += 1
	end
end

function ProgressionService:Init() end

function ProgressionService:Start()
	local dataService = ServiceLoader.get("DataService") :: any
	game.Players.PlayerAdded:Connect(function(player)
		task.wait(1)
		local profile = dataService:GetProfile(player.UserId)
		if profile and #profile.DailyChallenges == 0 then
			self:GenerateDailyChallenges(player.UserId)
		end
		RemoteRegistry.fireClient("ProfileUpdated", player, profile)
	end)
end

return ProgressionService
