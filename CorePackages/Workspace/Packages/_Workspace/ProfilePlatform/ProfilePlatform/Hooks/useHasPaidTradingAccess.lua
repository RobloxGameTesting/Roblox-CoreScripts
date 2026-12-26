local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local UserProfiles = require(parent.UserProfiles)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableBlackbirdCheck = SharedFlags.FFlagEnableBlackbirdCheck

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)

local function useHasPaidTradingAccess(key: string?)
	local isRobloxSubscriber = useIsRobloxSubscriber(key)
	local result = useSelector(function(p): boolean
		if not key then
			return false
		end
		local users = p.Users
		local user = users and users[key]
		if user then
			return user.membership == Enum.MembershipType.Premium
		end
		return false
	end)

	local profileWrapperContext = useProfileWrapperContext()
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.UserProfileHeader)
	local isPremium = tostring(profileWrapperContext.profileId) == tostring(key)
		and profileJsonComponent.isPremium == true

	local v = FFlagEnableBlackbirdCheck and isRobloxSubscriber
	return result or isPremium or v
end

return useHasPaidTradingAccess