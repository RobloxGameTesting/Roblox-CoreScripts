local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")

local AvatarRootNavigationAction = require(AvatarExperienceNavigation.Enums.AvatarRootNavigationAction)
local CustomGetStateForAction = require(AvatarExperienceNavigation.Enums.CustomGetStateForAction)

local function DeregisterCustomGetStateForAction(handlerId)
	return {
		type = AvatarRootNavigationAction.DeregisterCustomGetStateForAction,
		handlerId = handlerId,
	}
end

return DeregisterCustomGetStateForAction