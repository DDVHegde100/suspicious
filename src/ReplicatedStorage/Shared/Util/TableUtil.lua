--[[
	Table utility helpers.
]]

local TableUtil = {}

--- Deep copies a table (handles nested tables, not userdata/instances).
--- @param original table
--- @return table
function TableUtil.deepCopy(original: { any }): { any }
	local copy = {}
	for key, value in original do
		if type(value) == "table" then
			copy[key] = TableUtil.deepCopy(value)
		else
			copy[key] = value
		end
	end
	return copy
end

--- Merges source into target (shallow).
--- @param target table
--- @param source table
--- @return table
function TableUtil.merge(target: { any }, source: { any }): { any }
	for key, value in source do
		target[key] = value
	end
	return target
end

--- Returns keys of a dictionary as an array.
--- @param dict { [any]: any }
--- @return { any }
function TableUtil.keys(dict: { [any]: any }): { any }
	local result = {}
	for key in dict do
		table.insert(result, key)
	end
	return result
end

--- Returns values of a dictionary as an array.
--- @param dict { [any]: any }
--- @return { any }
function TableUtil.values(dict: { [any]: any }): { any }
	local result = {}
	for _, value in dict do
		table.insert(result, value)
	end
	return result
end

--- Counts entries in a dictionary.
--- @param dict { [any]: any }
--- @return number
function TableUtil.count(dict: { [any]: any }): number
	local count = 0
	for _ in dict do
		count += 1
	end
	return count
end

return TableUtil
