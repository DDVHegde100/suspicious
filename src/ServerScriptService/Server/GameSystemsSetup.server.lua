--[[
	GameSystemsSetup — tags CCTV cameras and security rooms from Workspace/GameSystems.
]]

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Constants = require(game.ReplicatedStorage.Shared.Constants)

local gameSystems = Workspace:WaitForChild("GameSystems", 10)
if not gameSystems then
	return
end

local cctvFolder = gameSystems:FindFirstChild("CCTVCameras")
if cctvFolder then
	for _, camera in cctvFolder:GetDescendants() do
		if camera:IsA("BasePart") then
			CollectionService:AddTag(camera, Constants.Tags.CCTVCamera)
		end
	end
end

local securityRoom = gameSystems:FindFirstChild("SecurityRoom")
if securityRoom then
	CollectionService:AddTag(securityRoom, Constants.Tags.SecurityRoom)
end

local meetingTable = gameSystems:FindFirstChild("MeetingTable")
if meetingTable and meetingTable:IsA("BasePart") then
	CollectionService:AddTag(meetingTable, Constants.Tags.MeetingTable)
end

print("[GameSystemsSetup] Tags applied.")
