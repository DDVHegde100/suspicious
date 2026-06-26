--[[
	Centralized remote event registry.
	Creates and caches RemoteEvents/RemoteFunctions at runtime.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Constants = require(script.Parent.Parent.Constants)

local RemoteRegistry = {}
RemoteRegistry._remotes = {}
RemoteRegistry._folder = nil

--- Initializes the remote folder and creates all remotes.
--- Should be called once on server startup; clients wait for folder.
function RemoteRegistry.init()
	if RemoteRegistry._folder then
		return
	end

	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Remotes"
		folder.Parent = ReplicatedStorage
	end
	RemoteRegistry._folder = folder

	for _, remoteName in Constants.RemoteNames do
		if not folder:FindFirstChild(remoteName) then
			local remote = Instance.new("RemoteEvent")
			remote.Name = remoteName
			remote.Parent = folder
		end
		RemoteRegistry._remotes[remoteName] = folder:WaitForChild(remoteName)
	end
end

--- Gets a remote event by name. Waits on client if not yet available.
--- @param name string
--- @return RemoteEvent
function RemoteRegistry.get(name: string): RemoteEvent
	if RemoteRegistry._remotes[name] then
		return RemoteRegistry._remotes[name]
	end

	local folder = ReplicatedStorage:WaitForChild("Remotes", 30)
	if not folder then
		error("[RemoteRegistry] Remotes folder not found")
	end

	local remote = folder:WaitForChild(name, 30)
	if not remote then
		error("[RemoteRegistry] Remote not found: " .. name)
	end

	RemoteRegistry._remotes[name] = remote
	return remote
end

--- Fires a remote to a specific player.
--- @param name string
--- @param player Player
--- @param ... any
function RemoteRegistry.fireClient(name: string, player: Player, ...: any)
	local remote = RemoteRegistry.get(name)
	remote:FireClient(player, ...)
end

--- Fires a remote to all players.
--- @param name string
--- @param ... any
function RemoteRegistry.fireAllClients(name: string, ...: any)
	local remote = RemoteRegistry.get(name)
	remote:FireAllClients(...)
end

--- Connects a server-side listener to a remote.
--- @param name string
--- @param callback fun(player: Player, ...: any): nil
--- @return RBXScriptConnection
function RemoteRegistry.onServerEvent(name: string, callback: (Player, ...any) -> ()): RBXScriptConnection
	local remote = RemoteRegistry.get(name)
	return remote.OnServerEvent:Connect(callback)
end

return RemoteRegistry
