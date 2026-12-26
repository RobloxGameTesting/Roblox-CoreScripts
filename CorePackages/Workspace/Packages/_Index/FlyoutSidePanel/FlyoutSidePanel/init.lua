local parent = script.Parent
local createLazyComponent = require(parent.RoactUtils).Components.createLazyComponent
local SharedFlags = require(parent.SharedFlags)
local FFlagSendLogOutClickTelemetry = SharedFlags.FFlagSendLogOutClickTelemetry
local FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled = SharedFlags.FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled
local FFlagRenameMessagesToInboxIxpEnabled = SharedFlags.FFlagRenameMessagesToInboxIxpEnabled

local FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore = SharedFlags.FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore

return {
	Components = {
		FlyoutSidePanelComponent = createLazyComponent(function()
			return require(script.Components.FlyoutSidePanelComponent)
		end),
		FlyoutProfileCard = createLazyComponent(function()
			return require(script.Components.FlyoutProfileCard)
		end),
		FlyoutLeftHeader = require(script.Components.FlyoutLeftHeader),
		FlyoutHamburgerButton = require(script.Components.FlyoutHamburgerButton),
	},
	Utils = {
		shouldShowLeftHeader = require(script.Utils.shouldShowLeftHeader),
		sendMoreLegacyAndFlyoutItemClickEvent = if FFlagSendLogOutClickTelemetry
			then require(script.Analytics.FlyoutAnalytics).sendMoreLegacyAndFlyoutItemClickEvent
			else nil,

		logCTAChangeMorePageFlyoutButtonTextExposure = if FFlagCTAChangeMorePageFlyoutButtonTextIxpEnabled
			then require(script.Utils.logCTAChangeMorePageFlyoutButtonTextExposure)
			else nil,

		logRenameMessagesToInboxExposure =
			if FFlagRenameMessagesToInboxIxpEnabled then require(script.Utils.logRenameMessagesToInboxExposure) else nil,
	},

	Hooks = {
		useOpenFlyoutSidePanel = require(script.Hooks.useOpenFlyoutSidePanel),
		useFriendRequestsBadgeCount = if FFlagLuaAppFriendRequestBadgeUseFriendsRequestsStore
			then require(script.Hooks.useFriendRequestsBadgeCount)
			else nil,
	},

	FlyoutScrollAwayControl = require(script.FlyoutScrollAwayControl),
	["jest.config"] = script["jest.config"],
}