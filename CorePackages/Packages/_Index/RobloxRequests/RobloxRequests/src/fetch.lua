local parent = script.Parent.Parent
local parent2 = parent.Parent

local Promise = require(parent2.Promise)

function createFetch(callback)
	local function fetch(p, state)
		if state == nil then
			state = {}
		end

		local method = state.method or "GET"
		state.method = nil
		state.data = state.body
		state.body = nil
		return callback(method, p, state):andThen(function(state)
			local text = state.text
			function state.text()
				return Promise.resolve(text)
			end
			state.status = state.code
			return state
		end)
	end
	return fetch
end

return createFetch