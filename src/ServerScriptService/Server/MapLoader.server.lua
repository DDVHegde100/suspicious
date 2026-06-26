--[[
	MapLoader — legacy hook; map is now built by BuildMap.server.lua.
	Kept for designer-placed modules added after initial build.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MapModule = require(ReplicatedStorage.Shared.Map.MapModule)

task.defer(function()
	local mapFolder = Workspace:WaitForChild("Map", 15)
	if not mapFolder then
		return
	end

	local modulesFolder = mapFolder:WaitForChild("Modules", 10)
	if not modulesFolder then
		return
	end

	modulesFolder.ChildAdded:Connect(function(child)
		if child:IsA("Model") and not child:GetAttribute("_Registered") then
			MapModule.register(child)
			child:SetAttribute("_Registered", true)
		end
	end)
end)
