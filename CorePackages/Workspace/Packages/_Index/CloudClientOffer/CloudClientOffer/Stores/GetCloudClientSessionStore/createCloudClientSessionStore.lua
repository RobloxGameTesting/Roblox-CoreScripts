local function createCloudClientSessionStore()
	local set = {}

	local function isPlaceRefused(key: string): boolean
		return set[key] == true
	end

	local function markPlaceRefused(key: string)
		set[key] = true
	end

	local function reset()
		table.clear(set)
	end

	return {
		isPlaceRefused = isPlaceRefused,
		markPlaceRefused = markPlaceRefused,
		reset = reset,
	}
end

return createCloudClientSessionStore