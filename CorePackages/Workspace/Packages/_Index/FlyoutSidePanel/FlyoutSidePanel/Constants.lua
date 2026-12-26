local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent

local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP

local FFlagEnableChartsInFlyout = require(parent.SharedFlags).FFlagEnableChartsInFlyout
local FFlagUserLibrary = require(parent.SharedFlags).FFlagUserLibrary

return {
	FLYOUT_SIDE_PANEL_WIDTH = 351,
	FLYOUT_SIDE_PADDING = 42,
	FAVORITES_URI = "roblox://navigation/experience_sort?sortId=Favorites",
	CONTINUE_PLAYING_URI = "roblox://navigation/experience_sort?sortId=Continue",
	SORT_ID_FAVORITES = "100000001",
	SORT_ID_CONTINUE_PLAYING = "100000003",
	ROBLOX_LOGO_ASPECT_RATIO = 47 / 9,
	MAX_SHOWN_STATUS_INDICATOR_COUNT = 99,
	FLYOUT_DEFAULT_POLICY = {
		MyLibrary = {
			FFlagUserLibrary and "UserLibrary" or "Favorites",
			"ContinuePlaying",
			FFlagEnableChartsInFlyout and FlyoutSidePanelIXP.isChartsInFlyoutEnabled() and "Charts" or nil,

			"Connections",
			"Communities",
			"Inventory",
			"Trades",
			"Messages",
			"Blackbird",
			"Premium",
			"GiftCards",
			"Redeem",
			"Settings",
			"AdjustScreen",
			"HelpAndSafety",
		},
		AdditionalNavigation = { "Events", "Moments", "Learn", "CreateGames" },
	},
}