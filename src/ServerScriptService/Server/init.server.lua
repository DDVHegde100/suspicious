--[[
	Server entry point — initializes remotes, registers services, and starts the game.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteRegistry = require(ReplicatedStorage.Shared.Network.RemoteRegistry)
local ServiceLoader = require(script.Parent.ServiceLoader)

-- Initialize networking first
RemoteRegistry.init()

-- Register all services
local servicesFolder = script.Parent.Services
for _, moduleScript in servicesFolder:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		local service = require(moduleScript)
		ServiceLoader.register(service)
	end
end

-- Boot
ServiceLoader.initAll()
ServiceLoader.startAll()

print("[Suspicious] Server initialized — all services running.")
