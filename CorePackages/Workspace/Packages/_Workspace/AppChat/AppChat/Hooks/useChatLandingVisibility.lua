local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SharedFlags = require(parent.SharedFlags)
local GetFFlagEnableAppChatInExperience = SharedFlags.GetFFlagEnableAppChatInExperience

local useAppPolicy = require(AppChat.Hooks.useAppPolicy)
local useIsChatEnabled = require(AppChat.Hooks.useIsChatEnabled)
local useIsInExperience = require(AppChat.Hooks.useIsInExperience)
local getFFlagHideNotificationIconForVR = require(AppChat.Flags.getFFlagHideNotificationIconForVR)
local FFlagAppChatRemoveNotifications = SharedFlags.FFlagAppChatRemoveNotifications

local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector

local function useChatLandingVisibility()
	local showSearchRow = useIsInExperience()
	local isChatEnabled = useIsChatEnabled()

	local appPolicy = useAppPolicy(function(p)
		return p.getChatHeaderSearch()
	end)
	local appPolicy2 = useAppPolicy(function(p)
		return p.getChatHeaderCreateChatGroup()
	end)
	local appPolicy3 = useAppPolicy(function(p)
		return p.getChatHeaderNotifications() and (not getFFlagHideNotificationIconForVR() or p.getWebViewSupport())
	end)

	local notificationCount = useSelector(function(p)
		local notificationBadgeCounts = p.NotificationBadgeCounts
		return notificationBadgeCounts and notificationBadgeCounts.TopBarNotificationIcon or 0
	end)

	local topBarShowSearch = appPolicy and not showSearchRow and isChatEnabled

	local topBarShowNotifications = not showSearchRow and appPolicy3 and not FFlagAppChatRemoveNotifications
	return {
		topBarShowSearch = topBarShowSearch,
		topBarShowCreateChatGroup = appPolicy2 and isChatEnabled,

		topBarShowNotifications = topBarShowNotifications,
		topBarShowSnoozeNotifications = showSearchRow and GetFFlagEnableAppChatInExperience(),
		showSearchRow = showSearchRow,
		notificationCount = notificationCount,
	}
end

return useChatLandingVisibility