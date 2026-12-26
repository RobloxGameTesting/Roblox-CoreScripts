local parent = script:FindFirstAncestor("GraphQlShared").Parent
local Promise = require(parent.Promise)

return {
	SuccessfulRequest = function(responseBody)
		return function(_, _, _, _, _)
			local v = {
				responseCode = 200,
				responseTimeMs = 480,
				isJSONValid = true, responseBody,
			}
			v.responseBody = responseBody

			return Promise.resolve(v)
		end
	end,
}