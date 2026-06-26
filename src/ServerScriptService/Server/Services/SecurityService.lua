--[[
	SecurityService — CCTV cameras, guard patrols, and suspicion tracking.
]]

local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local PlayerUtil = require(game.ReplicatedStorage.Shared.Util.PlayerUtil)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)

local SecurityService = {
	Name = "SecurityService",
	_suspicionLevels = {}, -- [userId] = number
	_cctvEnabled = true,
	_monitorThread = nil,
}

--- Sets whether CCTV is active (e.g., during power outage).
--- @param enabled boolean
function SecurityService:SetCCTVEnabled(enabled: boolean)
	self._cctvEnabled = enabled
end

--- Gets suspicion level for a player.
--- @param userId number
--- @return number
function SecurityService:GetSuspicion(userId: number): number
	return self._suspicionLevels[userId] or 0
end

--- Adds suspicion to a player (server-authoritative).
--- @param userId number
--- @param amount number
--- @param reason string?
function SecurityService:AddSuspicion(userId: number, amount: number, reason: string?)
	local current = self._suspicionLevels[userId] or 0
	local multiplier = 1.0

	if self:IsPlayerOnCCTV(userId) then
		multiplier *= GameConfig.Suspicion.CCTVMultiplier
	end

	local newLevel = math.min(current + amount * multiplier, GameConfig.Suspicion.MaxSuspicion)
	self._suspicionLevels[userId] = newLevel

	local player = game.Players:GetPlayerByUserId(userId)
	if player then
		RemoteRegistry.fireClient("SuspicionUpdated", player, newLevel, reason)
	end

	if newLevel >= GameConfig.Suspicion.AlertThreshold then
		RemoteRegistry.fireAllClients("CCTVAlert", {
			UserId = userId,
			SuspicionLevel = newLevel,
			Reason = reason,
		})
	end
end

--- Checks if a player is visible on any CCTV camera.
--- @param userId number
--- @return boolean
function SecurityService:IsPlayerOnCCTV(userId: number): boolean
	if not self._cctvEnabled then
		return false
	end

	local player = game.Players:GetPlayerByUserId(userId)
	if not player then
		return false
	end

	for _, camera in CollectionService:GetTagged(Constants.Tags.CCTVCamera) do
		if camera:IsA("BasePart") and PlayerUtil.isNearPart(player, camera, 30) then
			return true
		end
	end
	return false
end

--- Reports a suspicious action observed by an NPC guard.
--- @param userId number
--- @param actionType string
function SecurityService:ReportSuspiciousAction(userId: number, actionType: string)
	local amounts = {
		WalkBackwards = 5,
		Loitering = 3,
		Running = 2,
		JumpingRepeatedly = 4,
		AgentBehavior = 8,
	}
	self:AddSuspicion(userId, amounts[actionType] or 3, actionType)
end

--- Starts the security monitoring loop.
function SecurityService:StartMonitoring()
	self:StopMonitoring()
	self._monitorThread = task.spawn(function()
		while true do
			for _, player in game.Players:GetPlayers() do
				local userId = player.UserId
				local current = self._suspicionLevels[userId] or 0
				if current > 0 then
					self._suspicionLevels[userId] = math.max(0, current - GameConfig.Suspicion.BaseDecayRate)
				end

				-- Check guard line-of-sight
				for _, guard in CollectionService:GetTagged(Constants.Tags.NPCGuard) do
					if guard:IsA("Model") and PlayerUtil.isNearPart(player, guard.PrimaryPart or guard:FindFirstChildWhichIsA("BasePart") :: BasePart, 20) then
						local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
						if humanoid and humanoid.MoveDirection.Magnitude > 0.8 then
							self:ReportSuspiciousAction(userId, "Running")
						end
					end
				end
			end
			task.wait(1)
		end
	end)
end

--- Stops monitoring.
function SecurityService:StopMonitoring()
	if self._monitorThread then
		task.cancel(self._monitorThread)
		self._monitorThread = nil
	end
end

--- Resets suspicion for a new round.
function SecurityService:ResetAll()
	table.clear(self._suspicionLevels)
	self._cctvEnabled = true
end

function SecurityService:Init() end
function SecurityService:Start() end

return SecurityService
