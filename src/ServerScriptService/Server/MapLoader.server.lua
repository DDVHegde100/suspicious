--[[
	MapLoader — server script that auto-registers all map modules on startup.
	Place map module Models under Workspace/Map/Modules/.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local MapModule = require(ReplicatedStorage.Shared.Map.MapModule)

local mapFolder = Workspace:WaitForChild("Map", 10)
if not mapFolder then
	warn("[MapLoader] Workspace/Map not found — create it in Studio.")
	return
end

local modulesFolder = mapFolder:FindFirstChild("Modules")
if modulesFolder then
	for _, child in modulesFolder:GetChildren() do
		if child:IsA("Model") then
			MapModule.register(child)
		end
	end

	modulesFolder.ChildAdded:Connect(function(child)
		if child:IsA("Model") then
			MapModule.register(child)
		end
	end)
end

print("[MapLoader] Map modules loaded.")
