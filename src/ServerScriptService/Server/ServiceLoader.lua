--[[
	ServiceLoader — lightweight dependency injection for server services.
	Services register themselves and are initialized in dependency order.
]]

local ServiceLoader = {}
ServiceLoader._services = {}
ServiceLoader._initialized = false

export type Service = {
	Name: string,
	Init: ((self: Service) -> ())?,
	Start: ((self: Service) -> ())?,
	Dependencies: { string }?,
}

--- Registers a service module.
--- @param service Service
function ServiceLoader.register(service: Service)
	ServiceLoader._services[service.Name] = service
end

--- Initializes all registered services respecting dependencies.
function ServiceLoader.initAll()
	if ServiceLoader._initialized then
		return
	end

	local initialized = {}
	local function initService(name: string)
		if initialized[name] then
			return
		end
		local service = ServiceLoader._services[name]
		if not service then
			error("[ServiceLoader] Unknown service: " .. name)
		end
		if service.Dependencies then
			for _, dep in service.Dependencies do
				initService(dep)
			end
		end
		if service.Init then
			service:Init()
		end
		initialized[name] = true
	end

	for name in ServiceLoader._services do
		initService(name)
	end
	ServiceLoader._initialized = true
end

--- Starts all registered services (after init).
function ServiceLoader.startAll()
	for _, service in ServiceLoader._services do
		if service.Start then
			task.spawn(function()
				service:Start()
			end)
		end
	end
end

--- Gets a registered service by name.
--- @param name string
--- @return Service?
function ServiceLoader.get(name: string): Service?
	return ServiceLoader._services[name]
end

return ServiceLoader
