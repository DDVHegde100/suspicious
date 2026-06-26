--[[
	BuildMap — server entry that generates the full production city map.
	Replaces placeholder .model.json modules with MapBuilder output.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MapBuilder = require(ReplicatedStorage.Shared.Map.MapBuilder)

-- Performance settings for large player counts
local Workspace = game:GetService("Workspace")
Workspace.StreamingEnabled = true

local map = MapBuilder.buildAll()
print("[BuildMap] City map built —", #map.Modules:GetChildren(), "districts loaded.")
