local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigationProps = require(parent.RobloxAppNavigation).useNavigationProps
local getProfilePlatform = require(ProfilePlatform.Networking.getProfilePlatform)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local getAvailableCommunityComponents = require(ProfilePlatform.Hooks.getAvailableCommunityComponents)

local CommunityVerificationModal = require(script.Parent.CommunityVerificationModal)

local function useCommunityVerificationModalRouteViewModel()
	local dispatch = useDispatch()
	local profileWrapperContext = useProfileWrapperContext()
	local profileType = profileWrapperContext.profileType
	local profileId = profileWrapperContext.profileId

	local navigationProps = useNavigationProps(function(_, p)
		return { disabledReason = p.disabledReason }
	end)

	local onClose = React.useCallback(function()
		dispatch(getProfilePlatform.API({
			profileType = profileType,
			profileId = profileId,
			components = getAvailableCommunityComponents(),
			includeComponentOrdering = true,
		}))
	end, { dispatch, profileType, profileId })

	return {
		disabledReason = navigationProps.disabledReason,
		onClose = onClose,
	}
end

return useCommunityVerificationModalRouteViewModel