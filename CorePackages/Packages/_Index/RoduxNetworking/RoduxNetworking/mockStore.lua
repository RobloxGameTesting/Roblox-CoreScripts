return {
	config = function(options)
		local options2 = options or {}

		local state = options2.state or {}
		return {
			dispatch = options2.dispatch or function(p, callback)
				if type(callback) == "function" then
					callback(p)
				end
			end,

			getState = function()
				return state
			end,

			setState = function(_, state2)
				state = state2
			end,
		}
	end,
}