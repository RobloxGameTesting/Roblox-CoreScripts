local getUserProfileFromId = require(script.Parent.getUserProfileFromId)

return function(a, b)
	local userProfile = getUserProfileFromId(a, b)

	return if userProfile.names then userProfile.names.inExperienceCombinedName else nil
end