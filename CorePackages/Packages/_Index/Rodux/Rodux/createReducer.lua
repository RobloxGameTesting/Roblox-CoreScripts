-- 1 of 1 functions is the same as in Rodux 3.3.2 (Roblox/rodux, Apache-2.0) and takes its names from there

return function(initialState, handlers)
	return function(state, action)
		if state == nil then
			state = initialState
		end

		local handler = handlers[action.type]

		if handler then
			return handler(state, action)
		end

		return state
	end
end