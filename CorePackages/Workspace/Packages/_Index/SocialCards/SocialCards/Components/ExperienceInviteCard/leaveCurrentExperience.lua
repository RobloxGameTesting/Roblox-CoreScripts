local parent = script:FindFirstAncestor("SocialCards").Parent

local isSubjectToDesktopPolicies = require(parent.SharedFlags).isSubjectToDesktopPolicies

local function leaveCurrentExperience()
	if game.GameId > 0 and not isSubjectToDesktopPolicies() then
		game:Shutdown()
	end
end

return leaveCurrentExperience