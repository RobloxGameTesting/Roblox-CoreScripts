local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local AppStorageService = game:GetService("AppStorageService")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local RobloxAppHooks = require(parent.RobloxAppHooks)
local useLocalUserId = RobloxAppHooks.useLocalUserId

local RoactUtils = require(parent.RoactUtils)
local useEffectOnce = RoactUtils.Hooks.useEffectOnce
local Cryo = require(parent.Cryo)

local DataHydration = require(parent.DataHydration)
local useSignalState = require(parent.SignalsReact).useSignalState
local Signals = require(parent.Signals)

local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local SocialIdentity = require(ProfilePlatform.Components.UserProfileHeader.SocialIdentity)
local FFlagEnableBlackbirdCheck = require(parent.SharedFlags).FFlagEnableBlackbirdCheck
local UserProfiles = require(parent.UserProfiles)
local useIsRobloxSubscriber = UserProfiles.Hooks.useIsRobloxSubscriber

local trustedConnectionsStore = DataHydration.TrustedConnections.TrustedConnectionsStore.get()

local function SocialIdentityContainer(p)
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId
	local localUserId = useLocalUserId()
	local isLocalUser = profileId == localUserId
	local text = isLocalUser and "NamesDisplayNameTooltipImpressionCount" or "NamesProfileTooltip"
	local item = tonumber(AppStorageService:GetItem(text)) or 0
	local ref = React.useRef(item)

	local callback = React.useCallback(function(value: number)
		AppStorageService:SetItem(text, tostring(value or 0))
		AppStorageService:Flush()
	end)

	local dismissTooltip = React.useCallback(function()
		ref.current = 3
		callback(3)
	end)

	useEffectOnce(function()
		if ref.current then
			callback(ref.current + 1)
		end
	end, false)

	local isRobloxSubscriber
	if FFlagEnableBlackbirdCheck then
		isRobloxSubscriber = useIsRobloxSubscriber(profileId or nil)
	end

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			if profileId and profileId ~= "" then
				return (trustedConnectionsStore.getIsTrustedConnection(profileId).data(p))
			end
			return nil
		end)
	end, { profileId })
	local isTrustedConnection = useSignalState(computed)

	return React.createElement(
		SocialIdentity,
		(Cryo.Dictionary.union(p, {
			isLocalUser = isLocalUser,
			isTooltipActive = false,
			dismissTooltip = dismissTooltip,
			isTrustedConnection = isTrustedConnection,
			isRobloxSubscriber = if FFlagEnableBlackbirdCheck then isRobloxSubscriber else nil,
		}))
	)
end
return SocialIdentityContainer