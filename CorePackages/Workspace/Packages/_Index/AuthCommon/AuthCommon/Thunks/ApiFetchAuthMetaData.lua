local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local Promise = require(parent.Promise)
local GetAuthMetaData = require(AuthCommon.Http.Requests.GetAuthMetaData)

return function(p)
	return GetAuthMetaData(p):andThen(function(p)
		if p and p.responseBody then
			return Promise.resolve(p.responseBody)
		end
		return Promise.reject()
	end, function(err)
		return Promise.reject({ err.StatusCode })
	end)
end