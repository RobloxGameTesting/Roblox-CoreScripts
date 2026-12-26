local PYMKCarousel = script:FindFirstAncestor("PYMKCarousel")
local parent = PYMKCarousel.Parent

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)

local Lumberyak = require(parent.Lumberyak)
local httpRequest = LuaSocialLibrariesDeps.httpRequest

local defineFastFlag = game:DefineFastFlag("MigratePymkCarouselHttpRequestToRequestInternal", false)
local challengeRequestWrapper = require(parent.GenericChallenges).Middleware.ChallengeRequestWrapper
local defineFastFlag2 = game:DefineFastFlag("EnablePymkCarouselChallengeInterceptor", false)

local logger = Lumberyak.Logger.new(nil, "PYMKCarousel")
local result = logger:new("PYMKCarousel Networking")
local maxRetryCount = game:DefineFastInt("PYMKCarouselHttpRetryCount", 3)
local config = httpRequest.config({
	requestFunction = function(p, p2, p3)
		result:info("Fetching: {}", string.format("[ requestMethod = %q, url = %q ]", p2, p))
		if defineFastFlag then
			return httpRequest.requestFunctions.RequestInternal(p, p2, p3)
		end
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

local RODUX_KEY = require(PYMKCarousel.Common.Constants).RODUX_KEY

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking

local roduxNetworking = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = if defineFastFlag2 then challengeRequestWrapper(config) else config,
})

return {
	SocialLuaAnalytics = SocialLuaAnalytics,
	UIBlox = require(parent.UIBlox),
	Roact = require(parent.Roact),
	React = require(parent.React),
	Rodux = require(parent.Rodux),
	RoactRodux = require(parent.RoactRodux),
	Result = require(parent.Result),
	llama = LuaSocialLibrariesDeps.llama,
	Dash = require(parent.Dash),
	RoduxNetworking = roduxNetworking,
	RoduxFriends = require(parent.FriendsRodux).config({
		keyPath = RODUX_KEY .. ".Friends",
	}),
	RoduxUsers = LuaSocialLibrariesDeps.RoduxUsers.config({
		keyPath = RODUX_KEY .. ".Users",
	}),
	NetworkingFriendsEnums = require(parent.FriendsNetworking).Enums,
	NetworkingFriends = require(parent.FriendsNetworking).config({
		roduxNetworking = roduxNetworking,
	}),
	RoduxAnalytics = SocialLuaAnalytics.Analytics.RoduxAnalytics.config({
		keyPath = RODUX_KEY .. ".Analytics",
	}),
	Players = game:GetService("Players"),
	convertActions = require(parent.SocialReducerAdaptors).convertActions,
	usersActionAdaptor = require(parent.SocialReducerAdaptors).usersActionAdaptor,
	friendsActionAdaptor = require(parent.SocialReducerAdaptors).friendsActionAdaptor,
	SocialCommon = require(parent.SocialCommon),
	SocialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({}),
	Hooks = {
		useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector,
		useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch,
		useLocalization = require(parent.Localization).Hooks.useLocalization,
		dependencyArray = require(parent.RoactUtils).Hooks.dependencyArray,
	},
	LocalizationProvider = require(parent.Localization).LocalizationProvider,
	enumerate = require(parent.enumerate),
	getFFlagPYMKAddFriendsEntry = require(parent.SharedFlags).getFFlagPYMKAddFriendsEntry,
}