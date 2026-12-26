local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local Signals = require(parent.Signals)

local PrivatePlaytestersStoreTypes = require(script.Parent.PrivatePlaytestersStoreTypes)

local function createPlayersGetterCache()
	local dict = {}

	local function getFor(callback)
		local entry = dict[callback]
		if entry ~= nil then
			return entry
		end
		local computed = Signals.createComputed(function(p)
			return callback(p) or {}
		end)
		dict[callback] = computed
		return computed
	end

	local function clear()
		table.clear(dict)
	end

	return {
		getFor = getFor,
		clear = clear,
	}
end

return createPlayersGetterCache