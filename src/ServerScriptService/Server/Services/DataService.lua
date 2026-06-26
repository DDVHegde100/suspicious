--[[
	DataService — persistent player profile storage via DataStore.
	Handles loading, saving, and default profile creation.
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local ProgressionConfig = require(game.ReplicatedStorage.Shared.Config.ProgressionConfig)
local TableUtil = require(game.ReplicatedStorage.Shared.Util.TableUtil)

local DataService = {
	Name = "DataService",
	_profiles = {},
	_store = nil,
}

--- Creates a default player profile.
--- @param userId number
--- @return table
function DataService.createDefaultProfile(userId: number): { any }
	local now = os.time()
	return {
		UserId = userId,
		Level = 1,
		Experience = 0,
		Coins = 0,
		Title = "newcomer",
		UnlockedTitles = { "newcomer" },
		EquippedCosmetics = {},
		OwnedCosmetics = {},
		Achievements = {},
		Statistics = {
			Wins = 0,
			Losses = 0,
			GamesPlayed = 0,
			AccusationsMade = 0,
			CorrectAccusations = 0,
			IncorrectAccusations = 0,
			ObjectivesCompleted = 0,
			DistanceTraveled = 0,
			MeetingsCalled = 0,
			TimePlayed = 0,
			MVPAwards = 0,
			FavoriteMissionType = nil,
			RoleWins = { Civilian = 0, Agent = 0, Spectator = 0 },
			CategoryCompletions = {},
		},
		DailyChallenges = {},
		WeeklyChallenges = {},
		SeasonProgress = {
			SeasonId = ProgressionConfig.Season.CurrentSeasonId,
			Tier = 0,
			XP = 0,
			Premium = false,
		},
		Trophies = {},
		LastLogin = now,
		CreatedAt = now,
	}
end

--- Initializes the DataStore connection.
function DataService:Init()
	self._store = DataStoreService:GetDataStore(Constants.DataStore.PlayerProfile)
end

--- Loads a player's profile from DataStore.
--- @param player Player
--- @return table
function DataService:LoadProfile(player: Player): { any }
	local userId = player.UserId
	local key = "player_" .. userId

	local profile = self.createDefaultProfile(userId)
	local success, data = pcall(function()
		return self._store:GetAsync(key)
	end)

	if success and data then
		profile = TableUtil.merge(profile, data)
		profile.UserId = userId
	end

	profile.LastLogin = os.time()
	self._profiles[userId] = profile
	return profile
end

--- Gets a cached profile (must be loaded first).
--- @param userId number
--- @return table?
function DataService:GetProfile(userId: number): { any }?
	return self._profiles[userId]
end

--- Saves a player's profile to DataStore.
--- @param userId number
--- @return boolean
function DataService:SaveProfile(userId: number): boolean
	local profile = self._profiles[userId]
	if not profile then
		return false
	end

	local key = "player_" .. userId
	local success = pcall(function()
		self._store:SetAsync(key, profile)
	end)
	return success
end

--- Saves all loaded profiles (called on shutdown).
function DataService:SaveAll()
	for userId in self._profiles do
		self:SaveProfile(userId)
	end
end

function DataService:Start()
	Players.PlayerAdded:Connect(function(player)
		self:LoadProfile(player)
	end)

	for _, player in Players:GetPlayers() do
		task.spawn(function()
			self:LoadProfile(player)
		end)
	end

	Players.PlayerRemoving:Connect(function(player)
		self:SaveProfile(player.UserId)
		self._profiles[player.UserId] = nil
	end)

	game:BindToClose(function()
		self:SaveAll()
	end)

	-- Auto-save every 5 minutes
	task.spawn(function()
		while true do
			task.wait(300)
			self:SaveAll()
		end
	end)
end

return DataService
