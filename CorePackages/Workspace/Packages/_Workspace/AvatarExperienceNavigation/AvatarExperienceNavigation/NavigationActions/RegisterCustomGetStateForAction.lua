local AvatarExperienceNavigation = script:FindFirstAncestor("AvatarExperienceNavigation")

local parent = AvatarExperienceNavigation.Parent
local Navigation = require(parent.Navigation)

local AvatarRootNavigationAction = require(AvatarExperienceNavigation.Enums.AvatarRootNavigationAction)
local CustomGetStateForAction = require(AvatarExperienceNavigation.Enums.CustomGetStateForAction)

local function RegisterCustomGetStateForAction(handlerId, handler)
	return {
		type = AvatarRootNavigationAction.RegisterCustomGetStateForAction,
		handlerId = handlerId,
		handler = handler,
	}
end

return RegisterCustomGetStateForAction