--[[
	WorldEventService — dynamic world events every 60–90 seconds.
]]

local Lighting = game:GetService("Lighting")

local Constants = require(game.ReplicatedStorage.Shared.Constants)
local EventConfig = require(game.ReplicatedStorage.Shared.Config.EventConfig)
local GameConfig = require(game.ReplicatedStorage.Shared.Config.GameConfig)
local RandomUtil = require(game.ReplicatedStorage.Shared.Util.RandomUtil)
local RemoteRegistry = require(game.ReplicatedStorage.Shared.Network.RemoteRegistry)

local WorldEventService = {
	Name = "WorldEventService",
	_activeEvent = nil,
	_eventThread = nil,
	_originalLighting = {},
}

--- Starts the world event loop for a round.
function WorldEventService:StartEventLoop()
	self:StopEventLoop()

	self._eventThread = task.spawn(function()
		while true do
			local interval = RandomUtil.range(GameConfig.WorldEvents.MinInterval, GameConfig.WorldEvents.MaxInterval)
			task.wait(interval)
			self:TriggerRandomEvent()
		end
	end)
end

--- Stops the event loop.
function WorldEventService:StopEventLoop()
	if self._eventThread then
		task.cancel(self._eventThread)
		self._eventThread = nil
	end
	if self._activeEvent then
		self:EndCurrentEvent()
	end
end

--- Triggers a random world event.
function WorldEventService:TriggerRandomEvent()
	if self._activeEvent then
		self:EndCurrentEvent()
	end

	local events = EventConfig.getAll()
	local event = RandomUtil.pickRandom(events)
	if not event then
		return
	end

	self._activeEvent = event
	self:_applyEffects(event)

	RemoteRegistry.fireAllClients("WorldEventStarted", {
		Id = event.Id,
		Name = event.Name,
		Description = event.Description,
		Duration = event.Duration,
	})

	local gameService = require(script.Parent.Parent.ServiceLoader).get("GameService")
	if gameService then
		(gameService :: any)._roundState.ActiveEventId = event.Id
	end

	task.delay(event.Duration, function()
		if self._activeEvent and self._activeEvent.Id == event.Id then
			self:EndCurrentEvent()
		end
	end)
end

--- Ends the currently active event.
function WorldEventService:EndCurrentEvent()
	if not self._activeEvent then
		return
	end

	self:_revertEffects(self._activeEvent)
	RemoteRegistry.fireAllClients("WorldEventEnded", { Id = self._activeEvent.Id })
	self._activeEvent = nil

	local gameService = require(script.Parent.Parent.ServiceLoader).get("GameService")
	if gameService then
		(gameService :: any)._roundState.ActiveEventId = nil
	end
end

--- Gets the currently active event id.
--- @return string?
function WorldEventService:GetActiveEventId(): string?
	return self._activeEvent and self._activeEvent.Id or nil
end

function WorldEventService:_applyEffects(event: { any })
	local effects = event.Effects
	if effects.LightingDim then
		self._originalLighting.Brightness = Lighting.Brightness
		Lighting.Brightness = effects.LightingDim
	end
	if effects.DisableCCTV then
		local securityService = require(script.Parent.Parent.ServiceLoader).get("SecurityService")
		if securityService then
			(securityService :: any):SetCCTVEnabled(false)
		end
	end
end

function WorldEventService:_revertEffects(event: { any })
	local effects = event.Effects
	if effects.LightingDim and self._originalLighting.Brightness then
		Lighting.Brightness = self._originalLighting.Brightness
	end
	if effects.DisableCCTV then
		local securityService = require(script.Parent.Parent.ServiceLoader).get("SecurityService")
		if securityService then
			(securityService :: any):SetCCTVEnabled(true)
		end
	end
end

function WorldEventService:Init() end
function WorldEventService:Start() end

return WorldEventService
