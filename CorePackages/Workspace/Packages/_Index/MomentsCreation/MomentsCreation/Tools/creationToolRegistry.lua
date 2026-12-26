local MomentsCreation = script:FindFirstAncestor("MomentsCreation")

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)

local function createCreationToolRegistry(items)
	local valuesByKey = {}
	local all = {}

	local function rebuildOrdered()
		all = {}
		for _, value in valuesByKey do
			table.insert(all, value)
		end
		table.sort(all, function(a, b)
			return (a.cta.order or 0) < (b.cta.order or 0)
		end)
	end

	local function register(items) -- 1 equivalent call inferred from this helper
		for _, item in items do
			valuesByKey[item.kind] = item
		end
		rebuildOrdered()
	end

	local function get(key: string)
		return valuesByKey[key]
	end

	local function getAll()
		return all
	end

	if items ~= nil then
		register(items) -- inferred equivalent call
	end

	return {
		register = register,
		get = get,
		getAll = getAll,
	}
end

return createCreationToolRegistry