--[[
	Minimal Promise implementation for async coordination.
	Used by services that need sequential async flows without external dependencies.
]]

local Promise = {}
Promise.__index = Promise

export type PromiseStatus = "Pending" | "Resolved" | "Rejected"

export type Promise<T> = {
	Status: PromiseStatus,
	_result: T?,
	_error: any?,
	_thenCallbacks: { (T) -> () },
	_catchCallbacks: { (any) -> () },
}

--- Creates a new pending Promise.
--- @param executor fun(resolve: (any) -> (), reject: (any) -> (): nil
--- @return Promise<any>
function Promise.new(executor: (resolve: (any) -> (), reject: (any) -> ()) -> ())
	local self = setmetatable({
		Status = "Pending" :: PromiseStatus,
		_result = nil,
		_error = nil,
		_thenCallbacks = {},
		_catchCallbacks = {},
	}, Promise)

	task.spawn(function()
		local ok, err = pcall(function()
			executor(function(value)
				self:_resolve(value)
			end, function(reason)
				self:_reject(reason)
			end)
		end)
		if not ok then
			self:_reject(err)
		end
	end)

	return self
end

--- Resolves the promise with a value.
--- @param value any
function Promise:_resolve(value: any)
	if self.Status ~= "Pending" then
		return
	end
	self.Status = "Resolved"
	self._result = value
	for _, callback in self._thenCallbacks do
		task.spawn(callback, value)
	end
end

--- Rejects the promise with a reason.
--- @param reason any
function Promise:_reject(reason: any)
	if self.Status ~= "Pending" then
		return
	end
	self.Status = "Rejected"
	self._error = reason
	for _, callback in self._catchCallbacks do
		task.spawn(callback, reason)
	end
end

--- Registers a callback for when the promise resolves.
--- @param callback fun(value: any): nil
--- @return Promise<any>
function Promise:andThen(callback: (any) -> ())
	table.insert(self._thenCallbacks, callback)
	if self.Status == "Resolved" then
		task.spawn(callback, self._result)
	end
	return self
end

--- Registers a callback for when the promise rejects.
--- @param callback fun(reason: any): nil
--- @return Promise<any>
function Promise:catch(callback: (any) -> ())
	table.insert(self._catchCallbacks, callback)
	if self.Status == "Rejected" then
		task.spawn(callback, self._error)
	end
	return self
end

--- Creates an immediately resolved Promise.
--- @param value any
--- @return Promise<any>
function Promise.resolve(value: any)
	return Promise.new(function(resolve)
		resolve(value)
	end)
end

--- Waits for all promises to resolve.
--- @param promises { Promise<any> }
--- @return Promise<{ any }>
function Promise.all(promises: { any })
	return Promise.new(function(resolve, reject)
		local results = table.create(#promises)
		local remaining = #promises
		if remaining == 0 then
			resolve(results)
			return
		end
		for index, promise in promises do
			promise:andThen(function(value)
				results[index] = value
				remaining -= 1
				if remaining == 0 then
					resolve(results)
				end
			end):catch(reject)
		end
	end)
end

return Promise
