local parent = script.Parent
local Action = require(parent.Action)

return function(value)
	local v = if type(value) == "string" then value else value.Name

	return {
		Succeeded = Action(v .. "_Succeeded", function(ids, responseBody, namedIds, p, additionalData)
			return {
				ids = ids,
				responseBody = responseBody,
				namedIds = namedIds,
				postBody = p and p.postBody or nil,
				queryArgs = p and p.queryArgs,
				additionalData = additionalData,
			}
		end),
		Failed = Action(v .. "_Failed", function(ids, err, namedIds, p, additionalData)
			return {
				ids = ids,
				error = err,
				namedIds = namedIds,
				postBody = p and p.postBody or nil,
				queryArgs = p and p.queryArgs or nil,
				additionalData = additionalData,
			}
		end),
	}
end