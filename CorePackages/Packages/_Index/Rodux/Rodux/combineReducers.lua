-- 1 of 1 functions is the same as in Rodux 3.3.2 (Roblox/rodux, Apache-2.0) and takes its names from there

local function combineReducers(map)
	return function(state, action)
		if state == nil then
			state = {}
		end

		local newState = {}

		for key, reducer in pairs(map) do
			newState[key] = reducer(state[key], action)
		end

		return newState
	end
end

return combineReducers