local parent = script.Parent
local parent2 = parent.Parent

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)

local httpRequest = LuaSocialLibrariesDeps.httpRequest
local Logger = require(parent2.Loggers).Logger

local logger = Logger:new("FriendsCarousel")

local result = logger:new("FriendsCarousel Networking")
local maxRetryCount = game:DefineFastInt("FriendsCarouselHttpRetryCount", 3)

local getFFlagMigrateSocialNetworking = require(parent2.SharedFlags).getFFlagMigrateSocialNetworking

local networkImpl = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		if getFFlagMigrateSocialNetworking() then
			return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end
		return httpRequest.requestFunctions.HttpRbxApi(p, p2, p3)
	end,

	postRequestFunction = function(p, p2)
		result:debug(
			"Returned: {}",
			string.format(
				"[ requestMethod = %q, url = %q, statusCode = %s ]",
				p2.requestMethod,
				p2.url,
				p.StatusCode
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

local UIBlox = require(parent2.UIBlox)

local RobloxAppHooks = require(parent2.RobloxAppHooks)

return {
	logger = logger,
	SocialLuaAnalytics = SocialLuaAnalytics,
	Promise = require(parent2.Promise),
	UIBlox = UIBlox,
	Roact = require(parent2.Roact),
	React = require(parent2.React),
	Rodux = require(parent2.Rodux),
	RoactRodux = require(parent2.RoactRodux),
	t = require(parent2.t),
	Dash = require(parent2.Dash),
	llama = LuaSocialLibrariesDeps.llama,

	SocialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({}),
	SocialCommon = require(parent2.SocialCommon),
	RoduxNetworking = roduxNetworking,
	NetworkingFriends = require(parent2.FriendsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	NetworkingAliases = LuaSocialLibrariesDeps.NetworkingAliases.config({
		roduxNetworking = roduxNetworking,
	}),
	RoduxFriends = require(parent2.FriendsRodux).config({
		keyPath = RODUX_KEY .. ".Friends",
	}),
	RoduxAnalytics = SocialLuaAnalytics.Analytics.RoduxAnalytics.config({
		keyPath = RODUX_KEY .. ".Analytics",
	}),
	convertActions = require(parent2.SocialReducerAdaptors).convertActions,
	friendsActionAdaptor = require(parent2.SocialReducerAdaptors).friendsActionAdaptor,
	Text = require(parent2.AppCommonLib).Text,
	enumerate = require(parent2.enumerate),
	RetrievalStatus = require(parent2.Http).Enum.RetrievalStatus,

	AnalyticsService = require(parent2.Analytics).Analytics.new(game:GetService("RbxAnalyticsService")),

	isSubjectToDesktopPolicies = require(parent2.SharedFlags).isSubjectToDesktopPolicies,
	isSubjectTo10ftPolicies = require(parent.isSubjectTo10ftPolicies),
}