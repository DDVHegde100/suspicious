--[[
	MapService — monitors district boundaries and interactable triggers.
	Works with CollectionService tags placed by designers in Studio.
]]

local CollectionService = game:GetService("CollectionService")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local PlayerUtil = require(game.ReplicatedStorage.Shared.Util.PlayerUtil)
local ServiceLoader = require(script.Parent.Parent.ServiceLoader)

local MapService = {
	Name = "MapService",
	Dependencies = { "MissionService", "SideActivityService" },
	_playerDistricts = {},
	_monitorThread = nil,
}

--- Gets the district a player is currently in.
--- @param userId number
--- @return string?
function MapService:GetPlayerDistrict(userId: number): string?
	return self._playerDistricts[userId]
end

--- Starts district boundary monitoring.
function MapService:StartMonitoring()
	self:StopMonitoring()
	self._monitorThread = task.spawn(function()
		while true do
			for _, player in game.Players:GetPlayers() do
				self:_updatePlayerDistrict(player)
			end
			task.wait(0.5)
		end
	end)
end

function MapService:_updatePlayerDistrict(player: Player)
	local root = PlayerUtil.getRootPart(player)
	if not root then
		return
	end

	local previousDistrict = self._playerDistricts[player.UserId]

	for _, zone in CollectionService:GetTagged(Constants.Tags.District) do
		if zone:IsA("BasePart") then
			local region = zone :: BasePart
			local localPos = region.CFrame:PointToObjectSpace(root.Position)
			local halfSize = region.Size / 2
			if math.abs(localPos.X) <= halfSize.X
				and math.abs(localPos.Y) <= halfSize.Y
				and math.abs(localPos.Z) <= halfSize.Z
			then
				local districtName = zone:GetAttribute("DistrictName") or zone.Name
				if districtName ~= previousDistrict then
					self._playerDistricts[player.UserId] = districtName
					local missionService = ServiceLoader.get("MissionService") :: any
					missionService:ReportAction(player.UserId, "EnterDistrict", { District = districtName })
				end
				return
			end
		end
	end
end

--- Stops monitoring.
function MapService:StopMonitoring()
	if self._monitorThread then
		task.cancel(self._monitorThread)
		self._monitorThread = nil
	end
	table.clear(self._playerDistricts)
end

function MapService:Init() end

function MapService:Start()
	self:StartMonitoring()
end

return MapService
