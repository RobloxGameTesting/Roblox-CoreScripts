local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local SocialLibraries = require(AppChat.SocialLibraries)

local User = SocialLibraries.User
local getUserDisplayName = User.getUserDisplayName

local getThumbnailsForUserIds = require(script.Parent.getThumbnailsForUserIds)

return function(p, p2, p3)
	return Cryo.Dictionary.join(p2, {
		isLocalUser = p.LocalUserId == p2.id,
		displayName = if p3 then p3.names.combinedName else getUserDisplayName(p, p2),
		thumbnail = getThumbnailsForUserIds({ p2.id })[1],
	})
end