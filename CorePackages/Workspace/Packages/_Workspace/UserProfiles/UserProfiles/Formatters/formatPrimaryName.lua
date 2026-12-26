local UserProfiles = script:FindFirstAncestor("UserProfiles")
local parent = UserProfiles.Parent

local VerifiedBadges = require(parent.VerifiedBadges)

return function(p: string, p2): string
	if p2.hasVerifiedBadge then
		return `{p}{VerifiedBadges.emoji.verified}`
	elseif p2.hasPremiumMembership then
		return `{p}{VerifiedBadges.emoji.premium}`
	end

	return p
end