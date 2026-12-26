local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)

local UserModel = dependencies.UserModel

local byPresence = {
	[UserModel.PresenceType.IN_GAME] = 3,
	[UserModel.PresenceType.ONLINE] = 2,
	[UserModel.PresenceType.IN_STUDIO] = 1,
	[UserModel.PresenceType.OFFLINE] = 0,
}

return function(options, options2): boolean
	options = options or {}
	options2 = options2 or {}

	local presence = options.presence
	local presence2 = options2.presence

	if presence and presence2 and byPresence[presence] ~= byPresence[presence2] then
		return byPresence[presence] > byPresence[presence2]
	end

	return options.displayName < options2.displayName
end