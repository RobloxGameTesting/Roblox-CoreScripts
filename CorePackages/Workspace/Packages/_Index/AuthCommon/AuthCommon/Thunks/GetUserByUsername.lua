local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent

local Promise = require(parent.Promise)
local PostGetUserByUsername = require(AuthCommon.Http.Requests.PostGetUserByUsername)

return function(p, p2: string)
	return function()
		return PostGetUserByUsername(p, p2):andThen(function(p)
			if p and p.responseBody then
				local data = p.responseBody.data
				if data == nil or #data == 0 then
					return Promise.reject()
				end
				local entry = data[1]
				return Promise.resolve(entry)
			end
			return Promise.reject()
		end)
	end
end