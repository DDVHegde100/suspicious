--[[
	Utility functions used across server and client.
]]

local RandomUtil = {}

--- Returns a random element from an array.
--- @param array { any }
--- @return any?
function RandomUtil.pickRandom<T>(array: { T }): T?
	if #array == 0 then
		return nil
	end
	return array[math.random(1, #array)]
end

--- Shuffles an array in place (Fisher-Yates).
--- @param array { any }
--- @return { any }
function RandomUtil.shuffle<T>(array: { T }): { T }
	for i = #array, 2, -1 do
		local j = math.random(1, i)
		array[i], array[j] = array[j], array[i]
	end
	return array
end

--- Weighted random selection from items with .Weight field.
--- @param items { { Weight: number } }
--- @return any?
function RandomUtil.weightedPick(items: { any })
	local totalWeight = 0
	for _, item in items do
		totalWeight += item.Weight or 1
	end
	if totalWeight <= 0 then
		return nil
	end
	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, item in items do
		cumulative += item.Weight or 1
		if roll <= cumulative then
			return item
		end
	end
	return items[#items]
end

--- Picks N unique random elements from an array.
--- @param array { any }
--- @param count number
--- @return { any }
function RandomUtil.pickMultiple<T>(array: { T }, count: number): { T }
	local copy = table.clone(array)
	RandomUtil.shuffle(copy)
	local result = {}
	for i = 1, math.min(count, #copy) do
		table.insert(result, copy[i])
	end
	return result
end

--- Returns a random float between min and max.
--- @param min number
--- @param max number
--- @return number
function RandomUtil.range(min: number, max: number): number
	return min + math.random() * (max - min)
end

return RandomUtil
