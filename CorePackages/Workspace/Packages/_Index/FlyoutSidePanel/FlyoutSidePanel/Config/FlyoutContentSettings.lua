local FlyoutSidePanel = script:FindFirstAncestor("FlyoutSidePanel")
local parent = FlyoutSidePanel.Parent
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local AppPage = require(parent.RobloxAppEnums).AppPage
local FlyoutSidePanelIXP = require(parent.SharedExperimentDefinition).FlyoutSidePanelIXP
local Constants = require(script.Parent.Parent.Constants)
local FAVORITES_URI = Constants.FAVORITES_URI
local CONTINUE_PLAYING_URI = Constants.CONTINUE_PLAYING_URI
local SharedFlags = require(parent.SharedFlags)
local GetFStringPlatformEventUrl = SharedFlags.GetFStringPlatformEventUrl

local defineFastString = game:DefineFastString(
	"FlyoutMomentsPlaceURI",
	"roblox://experiences/start?placeId=119524072047648"
)

local appUri = game:DefineFastString("FlyoutLearnPlaceURI", "roblox://experiences/start?placeId=92498145666402")

local FFlagEnableArgus = SharedFlags.FFlagEnableArgus
local FFlagEnableBlackbird = SharedFlags.FFlagEnableBlackbird
local FFlagEnableBlackbirdOnFlyoutMenu = SharedFlags.FFlagEnableBlackbirdOnFlyoutMenu
local FFlagEnableGroupSidebarSdui = SharedFlags.FFlagEnableGroupSidebarSdui
local FFlagFlyoutSidePanelTradesEntry = require(script.Parent.Parent.Flags.FFlagFlyoutSidePanelTradesEntry)
local FFlagFlyoutFilterWebViewsAndBrowserLinks = SharedFlags.FFlagFlyoutFilterWebViewsAndBrowserLinks
local FFlagEnableLuaCommunityList = SharedFlags.FFlagEnableLuaCommunityList
local FFlagFlyoutResolveItemContextOnActivation = require(FlyoutSidePanel.Flags.FFlagFlyoutResolveItemContextOnActivation)
local FFlagEnableChartsInFlyout = SharedFlags.FFlagEnableChartsInFlyout
local FFlagUserLibrary = SharedFlags.FFlagUserLibrary
local FFlagRenameMessagesToInbox = SharedFlags.FFlagRenameMessagesToInbox
local CommunityListRouting = require(parent.Groups).CommunityListRouting

local itemType = {
	Favorites = "Favorites",
	ContinuePlaying = "ContinuePlaying",
	Inventory = "Inventory",
	Connections = "Connections",
	Communities = "Communities",
	Messages = "Messages",
	Settings = "Settings",
	AdjustScreen = "AdjustScreen",
	HelpAndSafety = "HelpAndSafety",
	Moments = "Moments",
	Charts = "Charts",
	UserLibrary = "UserLibrary",
	Learn = "Learn",
	CreateGames = "CreateGames",
	Premium = "Premium",
	GiftCards = "GiftCards",
	Redeem = "Redeem",
	Trades = "Trades",
	Events = "Events",
	RobuxPill = "RobuxPill",
	QuickSignin = "QuickSignin",
	ReportLogs = "ReportLogs",
	Profile = "Profile",
	Terms = "Terms",
	Privacy = "Privacy",
}

local eventNameMappings = {
	[itemType.Premium] = "BuildersClub",
	[itemType.Connections] = "Friends",
	[itemType.Moments] = "RM",
	[itemType.Communities] = "Groups",
	[itemType.HelpAndSafety] = "SafetySupport",
	[itemType.Events] = "TheHunt",
	[itemType.QuickSignin] = "Login Code",
}

local itemTextKey = {
	[itemType.Favorites] = "Feature.Catalog.Label.Favorites",
	[itemType.ContinuePlaying] = "Feature.FlyoutSidePanel.Action.ContinuePlaying",
	[itemType.Inventory] = "CommonUI.Features.Label.Inventory",
	[itemType.Connections] = "CommonUI.Features.Label.Friends",
	[itemType.Communities] = "CommonUI.Features.Label.Groups",
	[itemType.Messages] = FFlagRenameMessagesToInbox and "CommonUI.Features.Label.Inbox"
		or "CommonUI.Features.Label.Messages",

	[itemType.Settings] = "CommonUI.Features.Label.Settings",
	[itemType.AdjustScreen] = "CommonUI.Features.Label.AdjustScreen",
	[itemType.HelpAndSafety] = "CommonUI.Features.Label.HelpAndSafety",
	[itemType.Moments] = "CommonUI.Features.Label.RM",
	[itemType.Charts] = "CommonUI.Features.Label.Charts",
	[itemType.UserLibrary] = "Feature.UserLibrary.Label.Library",
	[itemType.Learn] = "CommonUI.Features.Label.Learn",
	[itemType.CreateGames] = "CommonUI.Features.Label.CreateGames",
	[itemType.Premium] = "CommonUI.Features.Label.Premium",
	[itemType.GiftCards] = "CommonUI.Features.Label.GiftCards",
	[itemType.Redeem] = "CommonUI.Features.Label.Redeem",
	[itemType.Trades] = "CommonUI.Features.Label.Trades",
	[itemType.Events] = "CommonUI.Features.Label.TheHunt",
	[itemType.Terms] = "CommonUI.Features.Label.Terms",
	[itemType.Privacy] = "CommonUI.Features.Label.Privacy",
}

local destinationType = {
	WebView = "WebView",
	WebLink = "WebLink",
	AppPage = "AppPage",
	GameSortDeeplink = "GameSortDeeplink",
	PlaceLaunch = "PlaceLaunch",
}

local function getCommunitiesContext()
	if CommunityListRouting.getShouldUseLuaCommunityList() then
		return {
			appPage = AppPage.Groups,
			destinationType = destinationType.AppPage,

			extraProps = if FFlagEnableGroupSidebarSdui then { enterFrom = "flyout_menu" } else nil,
		}
	end
	return { url = UrlBuilder.static.groups(), destinationType = destinationType.WebView }
end

local function getResolvedItemContext(p) -- 1 equivalent call inferred from this helper
	return if FFlagFlyoutResolveItemContextOnActivation and p.getContext then p.getContext() else p.context
end

local function getDestinationType(p) -- 2 equivalent calls inferred from this helper
	local resolvedItemContext = getResolvedItemContext(p) -- inferred equivalent call
	return if resolvedItemContext then resolvedItemContext.destinationType else nil
end

local function itemRequiresWebView(p, flag: boolean?): boolean
	local destinationType2 = getDestinationType(p) -- inferred equivalent call
	return destinationType2 == destinationType.WebView or destinationType2 == destinationType.WebLink and not flag
end

local function itemIsGameSortDeeplink(p): boolean
	return getDestinationType(p) == destinationType.GameSortDeeplink -- inferred equivalent call
end

local v = FFlagEnableLuaCommunityList and FFlagFlyoutResolveItemContextOnActivation

local itemInfo = {
	[itemType.Favorites] = {
		itemType = itemType.Favorites,
		textKey = itemTextKey[itemType.Favorites],
		icon = BuilderIcons.Icon.Bookmark,
		context = {
			appUri = FAVORITES_URI,
			destinationType = destinationType.GameSortDeeplink,
		},
	},
	[itemType.ContinuePlaying] = {
		itemType = itemType.ContinuePlaying,
		textKey = itemTextKey[itemType.ContinuePlaying],
		icon = BuilderIcons.Icon.ClockSpinReverse,
		context = {
			appUri = CONTINUE_PLAYING_URI,
			destinationType = destinationType.GameSortDeeplink,
		},
	},
	[itemType.Inventory] = {
		itemType = itemType.Inventory,
		textKey = itemTextKey[itemType.Inventory],
		icon = BuilderIcons.Icon.Backpack,
		context = {
			urlGenerator = function(userId)
				return userId and UrlBuilder.user.inventory({ userId = userId }) or nil
			end,
			destinationType = destinationType.WebView,
		},
	},
	[itemType.Connections] = {
		itemType = itemType.Connections,
		textKey = itemTextKey[itemType.Connections],
		icon = BuilderIcons.Icon.TwoPeople,
		context = {
			appPage = AppPage.CoHubMyConnections,
			destinationType = destinationType.AppPage,
		},
	},
	[itemType.Communities] = {
		itemType = itemType.Communities,
		textKey = itemTextKey[itemType.Communities],
		icon = BuilderIcons.Icon.ThreePeople,
		context = if v then nil else { url = UrlBuilder.static.groups(), destinationType = destinationType.WebView },
		getContext = if v then getCommunitiesContext else nil,
	},
	[itemType.Messages] = {
		itemType = itemType.Messages,
		textKey = itemTextKey[itemType.Messages],
		icon = BuilderIcons.Icon.Envelope,
		context = {
			url = UrlBuilder.static.messages(),
			destinationType = destinationType.WebView,
		},
	},
	[itemType.Settings] = {
		itemType = itemType.Settings,
		textKey = itemTextKey[itemType.Settings],
		icon = BuilderIcons.Icon.Gear,
		context = {
			appPage = AppPage.Settings,
			destinationType = destinationType.AppPage,
		},
	},
	[itemType.AdjustScreen] = {
		itemType = itemType.AdjustScreen,
		textKey = itemTextKey[itemType.AdjustScreen],
		icon = BuilderIcons.Icon.SquareDualArrowsToCorner,
		context = {
			appPage = AppPage.AdjustScreen,
			destinationType = destinationType.AppPage,
		},
	},
	[itemType.HelpAndSafety] = {
		itemType = itemType.HelpAndSafety,
		textKey = itemTextKey[itemType.HelpAndSafety],
		icon = BuilderIcons.Icon.ShieldLock,
		context = {
			appPage = AppPage.SafetySupport,
			destinationType = destinationType.AppPage,
		},
	},
	[itemType.Moments] = {
		itemType = itemType.Moments,
		textKey = itemTextKey[itemType.Moments],
		icon = BuilderIcons.Icon.Moments,
		context = if FFlagEnableArgus
			then { appPage = AppPage.Moments, destinationType = destinationType.AppPage }
			else { appUri = defineFastString, destinationType = destinationType.PlaceLaunch },
	},
	[itemType.Charts] = {
		itemType = itemType.Charts,
		textKey = itemTextKey[itemType.Charts],
		icon = BuilderIcons.Icon.ChartThreeVerticalBars,
		context = {
			appPage = if FFlagEnableChartsInFlyout and FlyoutSidePanelIXP.isChartsInFlyoutEnabled()
				then AppPage.Games
				else nil,

			destinationType = destinationType.AppPage,
		},
	},
	[itemType.UserLibrary] = {
		itemType = itemType.UserLibrary,
		textKey = itemTextKey[itemType.UserLibrary],
		icon = BuilderIcons.Icon.Bookmark,
		context = {
			appPage = if FFlagUserLibrary then AppPage.UserLibrary else nil,
			destinationType = destinationType.AppPage,
		},
	},
	[itemType.Learn] = {
		itemType = itemType.Learn,
		textKey = itemTextKey[itemType.Learn],
		icon = BuilderIcons.Icon.PersonGraduate,
		context = {
			appUri = appUri,
			destinationType = destinationType.PlaceLaunch,
		},
	},
	[itemType.CreateGames] = {
		itemType = itemType.CreateGames,
		textKey = itemTextKey[itemType.CreateGames],
		icon = BuilderIcons.Icon.Studio,
		context = {
			urlGenerator = function(callback)
				return callback({ utm_content = "side_panel" })
			end,
			destinationType =
				if FFlagFlyoutFilterWebViewsAndBrowserLinks then destinationType.WebLink else destinationType.WebView,
		},
	},
	[itemType.Premium] = {
		itemType = itemType.Premium,
		textKey = itemTextKey[itemType.Premium],
		icon = BuilderIcons.Icon.Premium,
		context = {
			appPage = AppPage.BuildersClub,
			destinationType = destinationType.WebView,
		},
	},
	[itemType.GiftCards] = {
		itemType = itemType.GiftCards,
		textKey = itemTextKey[itemType.GiftCards],
		icon = BuilderIcons.Icon.GiftCard,
		context = {
			urlGenerator = function(p)
				return UrlBuilder.static.giftCards(p)
			end,
			destinationType =
				if FFlagFlyoutFilterWebViewsAndBrowserLinks then destinationType.WebLink else destinationType.WebView,
		},
	},
	[itemType.Redeem] = {
		itemType = itemType.Redeem,
		textKey = itemTextKey[itemType.Redeem],
		icon = BuilderIcons.Icon.Wallet,
		context = {
			url = UrlBuilder.static.redeem(),
			destinationType = destinationType.WebView,
		},
	},
	[itemType.Trades] = if FFlagFlyoutSidePanelTradesEntry
		then {
			itemType = itemType.Trades,
			textKey = itemTextKey[itemType.Trades],
			icon = BuilderIcons.Icon.HandTwoArrowsHorizontal,
			context = {
				url = UrlBuilder.static.trades(),
				destinationType = destinationType.WebView,
			},
		}
		else nil,

	[itemType.Events] = {
		itemType = itemType.Events,
		textKey = itemTextKey[itemType.Events],
		icon = BuilderIcons.Icon.CalendarStar,
		context = {
			url = if GetFStringPlatformEventUrl() ~= ""
				then UrlBuilder.fromString(GetFStringPlatformEventUrl())()
				else UrlBuilder.static.help(),
			destinationType = destinationType.WebView,
		},
	},
	[itemType.Terms] = {
		itemType = itemType.Terms,
		textKey = itemTextKey[itemType.Terms],
		context = {
			urlGenerator = function(_, p)
				local v
				if p then
					v = p.getTermsOfUseLink()
				end
				if v == nil or v == "" then
					v = UrlBuilder.static.about.terms({ useGameQQUrls = true })
				end
				return v
			end,
			destinationType =
				if FFlagFlyoutFilterWebViewsAndBrowserLinks then destinationType.WebLink else destinationType.WebView,
		},
	},
	[itemType.Privacy] = {
		itemType = itemType.Privacy,
		textKey = itemTextKey[itemType.Privacy],
		context = {
			urlGenerator = function(_, p)
				local v
				if p then
					v = p.getPrivacyPolicyLink()
				end
				if v == nil or v == "" then
					v = UrlBuilder.static.about.privacy({ useGameQQUrls = true })
				end
				return v
			end,
			destinationType =
				if FFlagFlyoutFilterWebViewsAndBrowserLinks then destinationType.WebLink else destinationType.WebView,
		},
	},
}

if FFlagEnableBlackbird and FFlagEnableBlackbirdOnFlyoutMenu then
	itemType.Blackbird = "Blackbird"
	eventNameMappings[itemType.Blackbird] = "Blackbird"

	itemTextKey[itemType.Blackbird] = "CommonUI.Features.Label.X"
	itemInfo[itemType.Blackbird] = {
		itemType = itemType.Blackbird,
		textKey = itemTextKey[itemType.Blackbird],
		icon = Foundation.Enums.IconName.RobloxPlus,
		context = {
			appPage = AppPage.Blackbird,
			destinationType = destinationType.WebView,
		},
	}
end

local FlyoutContentSettings = {}

FlyoutContentSettings.ItemType = itemType
FlyoutContentSettings.ItemTextKey = itemTextKey
FlyoutContentSettings.ItemInfo = itemInfo
FlyoutContentSettings.EventNameMappings = eventNameMappings
FlyoutContentSettings.MomentsExperienceUri = defineFastString
FlyoutContentSettings.DestinationType = destinationType
FlyoutContentSettings.itemRequiresWebView = itemRequiresWebView
FlyoutContentSettings.itemIsGameSortDeeplink = itemIsGameSortDeeplink

return FlyoutContentSettings