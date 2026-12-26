local getUserProfileFromId = require(script.Parent.getUserProfileFromId)

return function(a, b)
	local userProfile = getUserProfileFromId(a, b)

	return userProfile.platformProfileId
end