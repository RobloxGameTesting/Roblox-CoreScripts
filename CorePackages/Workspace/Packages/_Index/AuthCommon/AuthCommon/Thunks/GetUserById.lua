local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)
local GetUserByIdRequest = require(AuthCommon.Http.Requests.GetUserByIdRequest)

return function(p, p2: string)
	return GetUserByIdRequest(p, p2):andThen(function(p)
		if p and p.responseBody then
			local responseBody = p.responseBody
			if responseBody == nil then
				return Promise.reject()
			end
			return Promise.resolve(responseBody)
		end
		return Promise.reject()
	end)
end