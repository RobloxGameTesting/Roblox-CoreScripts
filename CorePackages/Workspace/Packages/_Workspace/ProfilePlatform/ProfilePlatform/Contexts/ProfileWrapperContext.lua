local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)
local Enums = require(ProfilePlatform.Common.Enums)
local CurrencyTransfers = require(parent.CurrencyTransfers)
local FFlagProfilePlatformEnableStore = require(parent.SharedFlags).FFlagProfilePlatformEnableStore

local FFlagEnablePlatformProfileContextualMenuOption = require(parent.SharedFlags).FFlagEnablePlatformProfileContextualMenuOption
local FFlagAddIEMProfilePage = require(parent.SharedFlags).FFlagAddIEMProfilePage

local FFlagProfilePlatformEnableEditAppearanceMenu = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableEditAppearanceMenu)

local FFlagProfilePlatformEditBackgroundMenuItem = require(ProfilePlatform.Flags.FFlagProfilePlatformEditBackgroundMenuItem)

local FFlagProfilePlatformEnableCurrencyTransfer = require(parent.SharedFlags).FFlagProfilePlatformEnableCurrencyTransfer

return React.createContext({
	profileId = "TEST_ID",
	profilePlatformId = FFlagEnablePlatformProfileContextualMenuOption and "TEST_PLATFORM_ID" or nil,

	profileType = Enums.ProfileTypes.User,

	navigateTo = {
		qRCodePage = function() end,
		previousView = function() end,
		itemDetails = function() end,
		itemOrBundleDetails = if FFlagProfilePlatformEnableStore then function() end else nil,
		preparePurchaseItem = function() end,
		shopForMoreEmotes = function() end,
		promptR15Upgrade = function() end,
		catalogSearch = if FFlagProfilePlatformEnableStore then function() end else nil,
		inspectAvatar = if FFlagAddIEMProfilePage then function() end else nil,
		editEmotes = if FFlagProfilePlatformEnableEditAppearanceMenu then function() end else nil,
		switchAvatar = if FFlagProfilePlatformEnableEditAppearanceMenu then function() end else nil,
		editBackground = if FFlagProfilePlatformEnableEditAppearanceMenu and FFlagProfilePlatformEditBackgroundMenuItem
			then function() end
			else nil,

		editAvatar = function() end,
		editUsername = function() end,
		openLeaveRobloxAlertUIBlox = function() end,
		closeLeaveRobloxAlert = function() end,
		navigateToTransfer = if FFlagProfilePlatformEnableCurrencyTransfer then function() end else nil,
	},
	externalAnalytics = { catalogAnalytics = {} },
	sourceInfo = {
		isRecommendation = false,
		source = "TEST_SOURCE",
		contextualInfoType = "TEST_CONTEXTUAL_INFO_TYPE",
		contextualOverride = {},
		friendshipOriginSourceType = "TEST_FRIENDSHIP_ORIGIN_SOURCE_TYPE",
	},
})