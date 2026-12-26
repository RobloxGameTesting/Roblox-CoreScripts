local parent = script.Parent
local parent2 = parent.Parent

local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)
local Lumberyak = require(parent2.Lumberyak)
local httpRequest = LuaSocialLibrariesDeps.httpRequest
local ShareLinksNetworking = require(parent2.ShareLinksNetworking)
local ShareLinksRodux = require(parent2.ShareLinksRodux)
local VirtualizedList = require(parent2.VirtualizedList)
local UrlBuilder = require(parent2.UrlBuilder)

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local logger = Lumberyak.Logger.new(nil, "ContactImporter")
local result = logger:new("ContactImporter Networking")
local maxRetryCount = game:DefineFastInt("ContactImporterHttpRetryCount", 3)

local networkImpl = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,
	postRequestFunction = function(p, p2)
		result:debug(
			"Returned: {}",
			string.format(
				"[ requestMethod = %q, url = %q, statusCode = %s, body = %s ]",
				p2.requestMethod,
				p2.url,
				p.StatusCode,
				p.Body
			)
		)
	end,
	maxRetryCount = maxRetryCount,
})

local RODUX_KEY = require(parent.Common.Constants).RODUX_KEY

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking

local roduxNetworking = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})

local roduxContacts = require(parent2.ContactsRodux).config({
	keyPath = RODUX_KEY .. ".Contacts",
})

local RoactAppExperiment = require(parent2.RoactAppExperiment)

local UIBlox = require(parent2.UIBlox)

return {
	SocialLuaAnalytics = SocialLuaAnalytics,
	Dash = require(parent2.Dash),
	UIBlox = UIBlox,
	Roact = require(parent2.Roact),
	RoactNavigation = require(parent2.RoactNavigation),
	Rodux = require(parent2.Rodux),
	ReactRoblox = require(parent2.ReactRoblox),
	RoactRodux = require(parent2.RoactRodux),
	LocalizationProvider = require(parent2.Localization).LocalizationProvider,
	withLocalization = require(parent2.Localization).withLocalization,
	Url = require(parent2.Http).Url,
	t = require(parent2.t),
	Promise = require(parent2.Promise),
	llama = LuaSocialLibrariesDeps.llama,
	memoize = require(parent2.AppCommonLib).memoize,
	RoduxNetworking = roduxNetworking,
	enumerate = require(parent2.enumerate),
	IXPService = game:GetService("IXPService"),

	ShareLinksNetworking = ShareLinksNetworking.config({ roduxNetworking = roduxNetworking }),
	SocialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({}),
	SocialModalsCommon = require(parent2.SocialModalsCommon),
	NetworkingContacts = require(parent2.ContactsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	NetworkingFriends = require(parent2.FriendsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	NetworkingUserSettings = LuaSocialLibrariesDeps.NetworkingUserSettings.config({
		roduxNetworking = roduxNetworking,
	}),
	NetworkingAccountInformation = LuaSocialLibrariesDeps.NetworkingAccountInformation.config({
		roduxNetworking = roduxNetworking,
	}),
	NetworkingAccountSettings = LuaSocialLibrariesDeps.NetworkingAccountSettings.config({
		roduxNetworking = roduxNetworking,
	}),
	UrlBuilder = UrlBuilder.UrlBuilder,

	ContactsProtocol = require(parent2.ContactsProtocol).ContactsProtocol,
	SMSProtocol = require(parent2.SMSProtocol).SMSProtocol,

	PermissionsProtocol = require(parent2.PermissionsProtocol).PermissionsProtocol,
	RoduxContacts = roduxContacts,
	RoduxUserPermissions = LuaSocialLibrariesDeps.RoduxUserPermissions.config({
		keyPath = RODUX_KEY .. ".UserPermissions",
	}),
	ShareLinksRodux = ShareLinksRodux.config({
		keyPath = RODUX_KEY .. ".ShareLinks",
	}),
	AppStorageService = game:GetService("AppStorageService"),
	UserInputService = game:GetService("UserInputService"),
	ThrottleUserId = require(parent2.AppCommonLib).ThrottleUserId,
	getFStringSocialFriendsLayer = require(parent2.SharedFlags).getFStringSocialFriendsLayer,
	FFlagFontFaceSocialFriends = require(parent2.SharedFlags).FFlagFontFaceSocialFriends,
	Players = game:GetService("Players"),
	React = require(parent2.React),
	FlatList = VirtualizedList.FlatList,
	SectionList = VirtualizedList.SectionList,
	useSelector = require(parent2.RoactUtils).Hooks.RoactRodux.useSelector,
	useDispatch = require(parent2.RoactUtils).Hooks.RoactRodux.useDispatch,
	usePrevious = require(parent2.RoactUtils).Hooks.usePrevious,
	useNavigation = require(parent2.Navigation).useNavigation,
	useLocalization = require(parent2.Localization).Hooks.useLocalization,
	useStyle = UIBlox.Core.Style.useStyle,
	useUserExperiment = RoactAppExperiment.useUserExperiment,
	useEffectOnce = require(parent2.RoactUtils).Hooks.useEffectOnce,
	DiscoverabilityOverlay = require(parent2.DiscoverabilityModal).DiscoverabilityOverlay,
	DiscoverabilityAnalytics = require(parent2.DiscoverabilityModal).Analytics,
	RoactExperimentProvider = RoactAppExperiment.Provider,
	UniversalAppPolicy = require(parent2.UniversalAppPolicy).UniversalAppPolicy,

	AmpUpsell = require(parent2.AmpUpsell),
	Foundation = require(parent2.Foundation),
}