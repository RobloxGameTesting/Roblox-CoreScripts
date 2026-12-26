local parent = script.Parent
local parent2 = parent.Parent

local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)
local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)

local React = require(parent2.React)

local Lumberyak = require(parent2.Lumberyak)
local logger = Lumberyak.Logger.new(nil, "FriendsLanding")
local result = logger:new("FriendsLanding Networking")
local maxRetryCount = game:DefineFastInt("FriendsLandingHttpRetryCount", 3)
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local LocalizationService = game:GetService("LocalizationService")
local TextService = game:GetService("TextService")
local Otter = require(parent2.Otter)
local getFStringSocialAddFriendsPageLayer = require(parent2.SharedFlags).getFStringSocialAddFriendsPageLayer
local getFStringSocialFriendsLandingLayer = require(parent2.SharedFlags).getFStringSocialFriendsLandingLayer
local getFStringSocialFriendsLayer = require(parent2.SharedFlags).getFStringSocialFriendsLayer
local challengeRequestWrapper = require(parent2.GenericChallenges).Middleware.ChallengeRequestWrapper

local defineFastFlag = game:DefineFastFlag("EnableFriendsLandingChallengeInterceptor", false)

local httpRequest = LuaSocialLibrariesDeps.httpRequest
local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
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

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local roduxNetworking = RoduxNetworking.config({
	keyPath = "FriendsLanding.NetworkStatus",
	networkImpl = if defineFastFlag then challengeRequestWrapper(config) else config,
})

local RoduxPresence = LuaSocialLibrariesDeps.RoduxPresence

local ContactImporter = require(parent2.ContactImporter)

local socialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({})

return {
	Promise = require(parent2.Promise),
	llama = LuaSocialLibrariesDeps.llama,
	Roact = require(parent2.Roact),
	Rodux = require(parent2.Rodux),
	React = require(parent2.React),
	RoactNavigation = require(parent2.RoactNavigation),
	RoactRodux = require(parent2.RoactRodux),
	RoactAppExperiment = require(parent2.RoactAppExperiment),
	Logger = logger,
	Text = require(parent2.AppCommonLib).Text,
	t = require(parent2.t),
	UIBlox = require(parent2.UIBlox),
	withLocalization = require(parent2.Localization).withLocalization,
	memoize = require(parent2.AppCommonLib).memoize,
	enumerate = require(parent2.enumerate),
	LocalizationProvider = require(parent2.Localization).LocalizationProvider,
	Url = require(parent2.Http).Url,
	Lumberyak = require(parent2.Lumberyak),
	FormFactor = require(parent2.FormFactor).Enums.FormFactor,
	SocialLibraries = socialLibraries,
	SocialLuaAnalytics = SocialLuaAnalytics,
	ProfileQRCode = require(parent2.ProfileQRCode),
	SocialCommon = require(parent2.SocialCommon),
	ReactFocusNavigation = require(parent2.ReactFocusNavigation),
	FocusNavigationUtils = require(parent2.FocusNavigationUtils),
	InputHandlers = require(parent2.InputHandlers),
	BuilderIcons = require(parent2.BuilderIcons),
	Foundation = require(parent2.Foundation),

	UniversalAppPolicy = require(parent2.UniversalAppPolicy).UniversalAppPolicy,
	tutils = require(parent2.tutils),
	AnalyticsService = require(parent2.Analytics).Analytics.new(game:GetService("RbxAnalyticsService")),
	RoduxNetworking = roduxNetworking,
	RoduxFriends = require(parent2.FriendsRodux).config({ keyPath = "FriendsLanding.Friends" }),
	Dash = require(parent2.Dash),
	RoduxPresence = RoduxPresence.config({ keyPath = "FriendsLanding.Presence" }),
	CoreGui = CoreGui,
	Players = Players,
	LocalizationService = LocalizationService,
	TextService = TextService,
	NetworkingFriendsEnums = require(parent2.FriendsNetworking).Enums,
	FriendsNetworking = require(parent2.FriendsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	Otter = Otter,
	CollisionMatchers = LuaSocialLibrariesDeps.CollisionMatchers,
	getFStringSocialAddFriendsPageLayer = getFStringSocialAddFriendsPageLayer,
	getFStringSocialFriendsLandingLayer = getFStringSocialFriendsLandingLayer,
	getFStringSocialFriendsLayer = getFStringSocialFriendsLayer,
	FindFriendsModal = ContactImporter.FindFriendsModal,
	ContactsList = ContactImporter.ContactsList,
	ContactsRevokedAccessDialog = ContactImporter.ContactsRevokedAccessDialog,
	updateOptedInUsers = require(parent2.SocialModalsCommon).Utils.updateOptedInUsers,
	fetchOSPermissionsForContacts = require(parent2.ContactImporter).Utils.fetchOSPermissionsForContacts,
	PermissionsProtocol = require(parent2.PermissionsProtocol).PermissionsProtocol,
	AppStorageService = game:GetService("AppStorageService"),
	ContactImporterConstants = require(parent2.ContactImporter).Constants,
	ShowContactImporterParams = ContactImporter.ShowContactImporterParams,
	DiscoverabilityOverlay = require(parent2.DiscoverabilityModal).DiscoverabilityOverlay,
	DiscoverabilityAnalytics = require(parent2.DiscoverabilityModal).Analytics,

	Hooks = { useLocalization = require(parent2.Localization).Hooks.useLocalization },

	getRbxthumbWithTypeSizeAndOptions = require(parent2.UserLib).Utils.getRbxthumbWithTypeSizeAndOptions,
	UserLibConstants = require(parent2.UserLib).Utils.Constants,
	useFocusGuiObject = require(parent2.ReactFocusNavigation).useFocusGuiObject,
	AppHeaderBar = require(parent2.AppHeaderBar),
	GetFFlagFixConnectTabSearchBarHeight = require(parent2.SharedFlags).GetFFlagFixConnectTabSearchBarHeight,
}