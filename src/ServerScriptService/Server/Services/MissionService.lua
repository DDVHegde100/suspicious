--[[
	MissionService — assigns, tracks, and validates agent secret missions.
]]

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local MissionConfig = require(game.ReplicatedStorage.Shared.Config.MissionConfig)
local RandomUtil = require(game.ReplicatedStorage.Shared.Util.RandomUtil)
local PlayerUtil = require(game.ReplicatedStorage.Shared.Util.PlayerUtil)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local MissionService = {
	Name = "MissionService",
	Dependencies = { "RoleService" },
	_activeMissions = {}, -- [userId] = { ActiveMission }
	_trackingConnections = {},
}

--- Assigns random missions to an agent.
--- @param userId number
--- @return { any }
function MissionService:AssignMissions(userId: number): { any }
	local roleService = ServiceLoader.get("RoleService") :: any
	if not roleService:IsAgent(userId) then
		return {}
	end

	local count = math.random(GameConfig.MissionsPerAgent.Min, GameConfig.MissionsPerAgent.Max)
	local allMissions = MissionConfig.getAll()
	local selected = {}
	local usedIds = {}

	for _ = 1, count do
		local available = {}
		for _, mission in allMissions do
			if not usedIds[mission.Id] then
				table.insert(available, mission)
			end
		end
		if #available == 0 then
			break
		end
		local picked = RandomUtil.weightedPick(available)
		if picked then
			usedIds[picked.Id] = true
			local activeMission = {
				Id = HttpService:GenerateGUID(false),
				DefinitionId = picked.Id,
				Progress = 0,
				Target = picked.Target or 1,
				StartedAt = os.clock(),
				ExpiresAt = picked.Duration and (os.clock() + picked.Duration) or nil,
				Metadata = {
					RequiredAction = picked.RequiredAction,
					TargetTag = picked.TargetTag,
					TargetDistrict = picked.TargetDistrict,
					Duration = picked.Duration,
				},
			}
			table.insert(selected, activeMission)
		end
	end

	self._activeMissions[userId] = selected

	local player = game.Players:GetPlayerByUserId(userId)
	if player then
		RemoteRegistry.fireClient("MissionAssigned", player, selected)
	end

	return selected
end

--- Gets active missions for a player.
--- @param userId number
--- @return { any }
function MissionService:GetMissions(userId: number): { any }
	return self._activeMissions[userId] or {}
end

--- Checks if all missions are complete for an agent.
--- @param userId number
--- @return boolean
function MissionService:AllMissionsComplete(userId: number): boolean
	local missions = self._activeMissions[userId]
	if not missions or #missions == 0 then
		return false
	end
	for _, mission in missions do
		if mission.Progress < mission.Target then
			return false
		end
	end
	return true
end

--- Updates progress on a specific mission.
--- @param userId number
--- @param missionId string
--- @param progress number
function MissionService:UpdateProgress(userId: number, missionId: string, progress: number)
	local missions = self._activeMissions[userId]
	if not missions then
		return
	end

	for _, mission in missions do
		if mission.Id == missionId then
			mission.Progress = math.min(progress, mission.Target)
			local player = game.Players:GetPlayerByUserId(userId)
			if player then
				RemoteRegistry.fireClient("MissionProgress", player, mission)
			end
			if mission.Progress >= mission.Target then
				self:_completeMission(userId, mission)
			end
			break
		end
	end
end

--- Increments progress by 1 on matching missions.
--- @param userId number
--- @param action string
--- @param context table?
function MissionService:ReportAction(userId: number, action: string, context: { any }?)
	local missions = self._activeMissions[userId]
	if not missions then
		return
	end

	for _, mission in missions do
		if mission.Progress >= mission.Target then
			continue
		end
		local meta = mission.Metadata
		if meta.RequiredAction == action then
			if self:_validateAction(mission, context) then
				self:UpdateProgress(userId, mission.Id, mission.Progress + 1)
			elseif action == "StayNear" or action == "WalkBackwards" or action == "NoJump" or action == "AvoidCCTV" then
				-- Duration-based missions handled by tracking loop
			end
		end
	end
end

function MissionService:_validateAction(mission: any, context: { any }?): boolean
	local meta = mission.Metadata
	if not context then
		return meta.RequiredAction ~= "EnterDistrict" and meta.RequiredAction ~= "TouchMultiple"
	end

	if meta.TargetDistrict and context.District then
		return meta.TargetDistrict == context.District
	end
	if meta.TargetTag and context.Tag then
		return meta.TargetTag == context.Tag
	end
	return true
end

function MissionService:_completeMission(userId: number, mission: any)
	local player = game.Players:GetPlayerByUserId(userId)
	if player then
		RemoteRegistry.fireClient("MissionCompleted", player, mission)
	end

	local progression = ServiceLoader.get("ProgressionService") :: any
	progression:IncrementStat(userId, "ObjectivesCompleted")
	progression:AddCoins(userId, GameConfig.Rewards.MissionComplete.Coins)
	progression:AddExperience(userId, GameConfig.Rewards.MissionComplete.XP)
	progression:UpdateChallengeProgress(userId, "DailyObjectives")
end

--- Starts per-player mission tracking loops.
--- @param userId number
function MissionService:StartTracking(userId: number)
	if self._trackingConnections[userId] then
		return
	end

	self._trackingConnections[userId] = task.spawn(function()
		local lastPosition = nil
		local backwardsTimer = 0
		local noJumpTimer = 0
		local stayNearTimer = 0
		local avoidCCTVTimer = 0

		while self._activeMissions[userId] do
			local player = game.Players:GetPlayerByUserId(userId)
			if not player or not player.Character then
				task.wait(1)
				continue
			end

			local root = PlayerUtil.getRootPart(player)
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if not root or not humanoid then
				task.wait(0.5)
				continue
			end

			-- Track distance
			if lastPosition then
				local dist = (root.Position - lastPosition).Magnitude
				local progression = ServiceLoader.get("ProgressionService") :: any
				progression:IncrementStat(userId, "DistanceTraveled", math.floor(dist))
			end
			lastPosition = root.Position

			for _, mission in self._activeMissions[userId] or {} do
				if mission.Progress >= mission.Target then
					continue
				end
				local action = mission.Metadata.RequiredAction

				if action == "WalkBackwards" then
					local moveDir = humanoid.MoveDirection
					local lookDir = root.CFrame.LookVector
					if moveDir.Magnitude > 0.1 and moveDir:Dot(-lookDir) > 0.5 then
						backwardsTimer += 0.5
						if backwardsTimer >= (mission.Metadata.Duration or 20) then
							self:UpdateProgress(userId, mission.Id, mission.Target)
							backwardsTimer = 0
						end
					end
				elseif action == "NoJump" then
					noJumpTimer += 0.5
					if humanoid:GetState() == Enum.HumanoidStateType.Jumping then
						noJumpTimer = 0
					elseif noJumpTimer >= (mission.Metadata.Duration or 60) then
						self:UpdateProgress(userId, mission.Id, mission.Target)
						noJumpTimer = 0
					end
				elseif action == "StayNear" and mission.Metadata.TargetTag then
					local nearTarget = false
					for _, part in CollectionService:GetTagged(mission.Metadata.TargetTag) do
						if PlayerUtil.isNearPart(player, part :: BasePart, 8) then
							nearTarget = true
							break
						end
					end
					if nearTarget then
						stayNearTimer += 0.5
						if stayNearTimer >= (mission.Metadata.Duration or 15) then
							self:UpdateProgress(userId, mission.Id, mission.Target)
							stayNearTimer = 0
						end
					else
						stayNearTimer = 0
					end
				elseif action == "FollowPlayer" then
					local following = false
					for _, other in game.Players:GetPlayers() do
						if other ~= player and PlayerUtil.getDistance(player, other) <= 8 then
							following = true
							break
						end
					end
					if following then
						self:ReportAction(userId, "FollowPlayerTick", {})
						local m = mission
						if m._followTimer == nil then m._followTimer = 0 end
						m._followTimer += 0.5
						if m._followTimer >= (mission.Metadata.Duration or 30) then
							self:UpdateProgress(userId, mission.Id, mission.Target)
							m._followTimer = 0
						end
					else
						mission._followTimer = 0
					end
				elseif action == "AvoidCCTV" then
					local securityService = ServiceLoader.get("SecurityService")
					if securityService and not (securityService :: any):IsPlayerOnCCTV(userId) then
						avoidCCTVTimer += 0.5
						if avoidCCTVTimer >= (mission.Metadata.Duration or 45) then
							self:UpdateProgress(userId, mission.Id, mission.Target)
							avoidCCTVTimer = 0
						end
					else
						avoidCCTVTimer = 0
					end
				end
			end

			task.wait(0.5)
		end
	end)
end

--- Stops tracking for a player.
--- @param userId number
function MissionService:StopTracking(userId: number)
	self._trackingConnections[userId] = nil
	self._activeMissions[userId] = nil
end

--- Clears all missions for a new round.
function MissionService:ResetAll()
	table.clear(self._activeMissions)
	table.clear(self._trackingConnections)
end

function MissionService:Init() end
function MissionService:Start() end

return MissionService
