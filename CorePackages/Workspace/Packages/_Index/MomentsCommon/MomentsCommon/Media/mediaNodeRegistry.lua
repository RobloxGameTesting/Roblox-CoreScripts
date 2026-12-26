local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local MediaTypes = require(MomentsCommon.Media.MediaTypes)

local function createMediaNodeRegistry()
	local valuesByKey = {}

	local function register(p)
		assert(not valuesByKey[p.kind], `mediaNodeRegistry: kind "{p.kind}" already registered`)
		valuesByKey[p.kind] = p
	end

	local function getFactory(key: string)
		return valuesByKey[key]
	end

	local function create(key: string, p, p2)
		local value = valuesByKey[key]
		assert(value, `mediaNodeRegistry: no factory registered for kind "{key}"`)
		return value.create(p, p2)
	end

	local function getKinds()
		local kinds = {}
		for kind in valuesByKey do
			table.insert(kinds, kind)
		end
		table.sort(kinds)
		return kinds
	end

	return {
		register = register,
		getFactory = getFactory,
		create = create,
		getKinds = getKinds,
	}
end

return createMediaNodeRegistry