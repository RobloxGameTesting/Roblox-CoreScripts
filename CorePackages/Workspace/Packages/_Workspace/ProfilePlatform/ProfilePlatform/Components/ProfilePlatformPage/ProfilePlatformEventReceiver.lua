local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local RoactServiceTags = require(parent.RoactServiceTags)
local AppNotificationService = RoactServiceTags.AppNotificationService

local convertPresenceEnum = require(ProfilePlatform.Utils.convertPresenceEnum)
local Presence = require(ProfilePlatform.Rodux.Presence)
local PresenceType = Presence.Enums.PresenceType
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local refreshProfilePlatformUserInfo = require(ProfilePlatform.Networking.refreshProfilePlatformUserInfo)
local refreshProfilePlatformActionInfo = require(ProfilePlatform.Networking.refreshProfilePlatformActionInfo)
local useActionsComponentRequest = require(ProfilePlatform.Hooks.useActionsComponentRequest)

local FFlagProfilePlatformRefreshActionsRespectPolicies = require(ProfilePlatform.Flags.FFlagProfilePlatformRefreshActionsRespectPolicies)
local RealtimeDelivery = require(parent.RealtimeDelivery)
local RobloxEventReceiver = RealtimeDelivery.RobloxEventReceiver
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local RoactUtils = require(parent.RoactUtils)
local useLocalUserId = RobloxAppHooks.useLocalUserId
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useRoactService = RobloxAppHooks.useRoactService
local Enums = require(ProfilePlatform.Common.Enums)
local useGetPresenceByUserId = require(parent.FriendsCommon).Hooks.useGetPresenceByUserId

local v = { skipFetch = true }

local function ProfilePlatformEventReceiver()
	local profileWrapperContext = useProfileWrapperContext()
	local roactService = useRoactService(AppNotificationService)
	local robloxEventReceiver = React.useMemo(function()
		return RobloxEventReceiver.new(roactService)
	end, { roactService })
	local dispatch = useDispatch()
	local localUserId = useLocalUserId()
	local profileId = profileWrapperContext.profileId
	local profileType = profileWrapperContext.profileType

	local actionsComponentRequest =
		if FFlagProfilePlatformRefreshActionsRespectPolicies then useActionsComponentRequest() else nil

	local getPresenceByUserId = useGetPresenceByUserId(profileId, v)
	local current = convertPresenceEnum(
		if getPresenceByUserId then getPresenceByUserId.userPresenceType else PresenceType.Offline,
		if getPresenceByUserId and getPresenceByUserId.universeId ~= "" then tonumber(getPresenceByUserId.universeId) else nil
	)
	local ref = React.useRef(current)
	React.useEffect(function()
		if profileType ~= Enums.ProfileTypes.User then
			return
		end

		if ref.current ~= current then
			if ref.current == Enums.PresenceTypes.InGame or current == Enums.PresenceTypes.InGame then
				dispatch(refreshProfilePlatformActionInfo(profileId, actionsComponentRequest))
			end

			ref.current = current
		end
	end, {
		current,
		dispatch,
		profileId,
		profileType,
		if FFlagProfilePlatformRefreshActionsRespectPolicies then actionsComponentRequest else nil,
	})

	React.useEffect(function()
		if profileType ~= Enums.ProfileTypes.User then
			return
		end

		local result = robloxEventReceiver:observeEvent("UserProfileNotifications", function(userProfileNotifications)
			local vieweeUserId = tostring(userProfileNotifications.VieweeUserId)
			local kind = userProfileNotifications.Type

			if
				profileId == vieweeUserId
				and (
					kind == Enums.NameTypes.DisplayName
					or kind == Enums.NameTypes.Alias
					or kind == Enums.NameTypes.Username
				)
			then
				dispatch(refreshProfilePlatformUserInfo(vieweeUserId))
			end
		end)

		return function()
			result:disconnect()
		end
	end, {
		robloxEventReceiver,
		dispatch,
		profileId,
		profileType,
	})

	React.useEffect(function()
		if profileType ~= Enums.ProfileTypes.User then
			return
		end

		local result = robloxEventReceiver:observeEvent("FriendshipNotifications", function(friendshipNotifications)
			local userId
			if tostring(localUserId) == tostring(friendshipNotifications.EventArgs.UserId1) then
				userId = tostring(friendshipNotifications.EventArgs.UserId2)
			else
				userId = tostring(friendshipNotifications.EventArgs.UserId1)
			end

			if profileId == userId then
				dispatch(refreshProfilePlatformActionInfo(profileId, actionsComponentRequest))
			end
		end)

		return function()
			result:disconnect()
		end
	end, {
		robloxEventReceiver,
		dispatch,
		profileId,
		localUserId,
		profileType,
		if FFlagProfilePlatformRefreshActionsRespectPolicies then actionsComponentRequest else nil,
	})
	React.useEffect(function()
		if profileType ~= Enums.ProfileTypes.User then
			return
		end

		local result = robloxEventReceiver:observeEvent(
			"TrustedConnectionNotifications",
			function(trustedConnectionNotifications)
				local v
				if tostring(localUserId) == tostring(trustedConnectionNotifications.Actor) then
					v = tostring(trustedConnectionNotifications.Target)
				else
					v = tostring(trustedConnectionNotifications.Actor)
				end

				if profileId == v then
					dispatch(refreshProfilePlatformActionInfo(profileId, actionsComponentRequest))
				end
			end
		)

		return function()
			result:disconnect()
		end
	end, {
		robloxEventReceiver,
		dispatch,
		profileId,
		localUserId,
		profileType,
		if FFlagProfilePlatformRefreshActionsRespectPolicies then actionsComponentRequest else nil,
	})
end

return ProfilePlatformEventReceiver