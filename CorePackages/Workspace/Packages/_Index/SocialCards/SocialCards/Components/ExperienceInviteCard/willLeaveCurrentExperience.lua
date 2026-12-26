local parent = script:FindFirstAncestor("SocialCards").Parent

local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies

local function willLeaveCurrentExperience(): boolean
	return game.GameId > 0 and not isSubjectToDesktopPolicies()
end

return willLeaveCurrentExperience