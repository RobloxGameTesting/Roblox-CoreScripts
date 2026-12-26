local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent
local FFlagSduiReleaseSearchResultsPageState = require(parent.SharedFlags).FFlagSduiReleaseSearchResultsPageState

local function createRequestQueue()
	local valuesByKey = {}

	local count = 1

	local function push(key: string)
		if valuesByKey[key] == nil then
			valuesByKey[key] = count
			count += 1
		end
	end

	local function pop(count: number)
		local keys = {}
		for key, _ in valuesByKey do
			table.insert(keys, key)
		end
		table.sort(keys, function(a, b)
			return valuesByKey[a] < valuesByKey[b]
		end)

		if count < #keys then
			local keys2 = {}
			for i = 1, count do
				local key = keys[i]
				table.insert(keys2, key)
				valuesByKey[key] = nil
			end
			return keys2
		end
		table.clear(valuesByKey)
		return keys
	end

	local function isEmpty(): boolean
		for _, _ in valuesByKey do
			return false
		end
		return true
	end

	local function hasItem(key: string): boolean
		return valuesByKey[key] ~= nil
	end

	local function remove(key: string)
		valuesByKey[key] = nil
	end

	local function clear()
		table.clear(valuesByKey)
		count = 1
	end

	return {
		push = push,
		pop = pop,
		isEmpty = isEmpty,
		hasItem = hasItem,
		remove = if FFlagSduiReleaseSearchResultsPageState then remove else nil,
		clear = clear,
	}
end

return createRequestQueue