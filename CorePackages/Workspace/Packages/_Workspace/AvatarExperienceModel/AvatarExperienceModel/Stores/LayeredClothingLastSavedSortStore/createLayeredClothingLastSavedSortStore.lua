local AvatarExperienceModel = script:FindFirstAncestor("AvatarExperienceModel")
local parent = AvatarExperienceModel.Parent

local Signals = require(parent.Signals)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createEmptyLastSavedSort() -- 1 equivalent call inferred from this helper
	return {}
end

local function createLayeredClothingLastSavedSortStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(createEmptyLastSavedSort)

	local function setLastSavedSort(lastSavedSort)
		fn(lastSavedSort)
	end

	local function reset()
		fn(createEmptyLastSavedSort()) -- inferred equivalent call
	end

	return {
		getLastSavedSort = sessionScopedSignal,
		setLastSavedSort = setLastSavedSort,
		reset = reset,
	}
end

return createLayeredClothingLastSavedSortStore