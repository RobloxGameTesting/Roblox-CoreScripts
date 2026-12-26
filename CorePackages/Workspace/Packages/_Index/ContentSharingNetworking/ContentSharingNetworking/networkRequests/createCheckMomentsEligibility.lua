local parent = script.Parent.Parent
local API_URL = require(parent.API_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET("CheckMomentsEligibility", function(callback, p)
		return callback(API_URL)
			:path("content-captures-api")
			:path("v1")
			:path("check-moments-eligibility")
			:queryArgs({
				contentType = p.contentType,
				experienceId = p.experienceId,
			})
	end)
end