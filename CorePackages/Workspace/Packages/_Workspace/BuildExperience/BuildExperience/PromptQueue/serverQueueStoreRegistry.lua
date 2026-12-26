local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)

local function createServerQueueStoreRegistry()
	local valuesByKey = {}

	local function keyOf(p: number, p2: string): string -- 2 equivalent calls inferred from this helper
		return `{p}:{p2}`
	end

	return {
		acquire = function(p: number, p2: string, callback)
			local key = keyOf(p, p2) -- inferred equivalent call
			local value = valuesByKey[key]
			if value ~= nil then
				value.holders += 1
				return value
			end
			local store, extra = callback()
			local v = { key = key, store = store, extra = extra, holders = 1 }
			valuesByKey[key] = v
			return v
		end,
		release = function(state)
			state.holders -= 1
			if state.holders <= 0 and valuesByKey[state.key] == state then
				valuesByKey[state.key] = nil
				state.store.destroy()
			end
		end,
		peek = function(p: number, p2: string)
			return valuesByKey[keyOf(p, p2)] -- inferred equivalent call
		end,
		size = function()
			local count = 0
			for _ in valuesByKey do
				count += 1
			end
			return count
		end,
	}
end

return {
	createServerQueueStoreRegistry = createServerQueueStoreRegistry,
	default = createServerQueueStoreRegistry(),
}