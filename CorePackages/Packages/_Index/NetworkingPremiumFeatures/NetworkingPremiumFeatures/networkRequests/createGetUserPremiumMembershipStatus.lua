local PREMIUM_FEATURES_URL = require(script.Parent.Parent.PREMIUM_FEATURES_URL)

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET(
		{ Name = "GetUserPremiumMembershipStatus" },
		function(callback, p)
			return callback(PREMIUM_FEATURES_URL):path("v1"):path("users"):id(p):path("validate-membership")
		end
	)
end