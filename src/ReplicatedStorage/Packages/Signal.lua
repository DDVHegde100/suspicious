--[[
	Lightweight signal/event implementation for in-process pub/sub.
]]

local Signal = {}
Signal.__index = Signal

export type Connection = {
	Disconnect: (self: Connection) -> (),
}

export type Signal<T...> = {
	Fire: (self: Signal<T...>, T...) -> (),
	Connect: (self: Signal<T...>, callback: (T...) -> ()) -> Connection,
	Wait: (self: Signal<T...>) -> T...,
	Destroy: (self: Signal<T...>) -> (),
}

--- Creates a new Signal instance.
--- @return Signal<...any>
function Signal.new()
	local self = setmetatable({
		_connections = {},
		_waiting = {},
	}, Signal)
	return self
end

--- Fires the signal with the given arguments.
--- @param ... any
function Signal:Fire(...)
	for _, connection in self._connections do
		if connection.Connected then
			task.spawn(connection.Callback, ...)
		end
	end
	for _, thread in self._waiting do
		task.spawn(thread, ...)
	end
	table.clear(self._waiting)
end

--- Connects a callback to this signal.
--- @param callback fun(...: any): nil
--- @return Connection
function Signal:Connect(callback: (...any) -> ())
	local connection = {
		Connected = true,
		Callback = callback,
		Signal = self,
	}
	function connection.Disconnect(conn: Connection)
		conn.Connected = false
		local connections = conn.Signal._connections
		local index = table.find(connections, conn)
		if index then
			table.remove(connections, index)
		end
	end
	table.insert(self._connections, connection)
	return connection
end

--- Yields until the signal fires once.
--- @return ...any
function Signal:Wait(): ...any
	local thread = coroutine.running()
	table.insert(self._waiting, thread)
	return coroutine.yield()
end

--- Disconnects all listeners.
function Signal:Destroy()
	table.clear(self._connections)
	table.clear(self._waiting)
end

return Signal
