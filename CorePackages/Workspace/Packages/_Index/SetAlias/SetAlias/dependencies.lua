local parent = script.Parent
local parent2 = parent.Parent
local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)
local RODUX_KEY = require(parent.Common.Constants).RODUX_KEY

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local Lumberyak = require(parent2.Lumberyak)
local httpRequest = LuaSocialLibrariesDeps.httpRequest

local logger = Lumberyak.Logger.new(nil, RODUX_KEY)
local result = logger:new(RODUX_KEY .. " Networking")
local maxRetryCount = game:DefineFastInt("SetAliasHttpRetryCount", 3)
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

local roduxNetworking = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)

return {
	AppStorageService = game:GetService("AppStorageService"),
	Analytics = require(parent2.Analytics),
	SocialLuaAnalytics = SocialLuaAnalytics,
	Dash = require(parent2.Dash),
	UIBlox = require(parent2.UIBlox),
	Roact = require(parent2.Roact),
	RoactRodux = require(parent2.RoactRodux),
	RoactNavigation = require(parent2.RoactNavigation),
	Rodux = require(parent2.Rodux),
	React = require(parent2.React),
	ContactsProtocol = require(parent2.ContactsProtocol).ContactsProtocol,
	Promise = require(parent2.Promise),
	enumerate = require(parent2.enumerate),
	UserProfiles = require(parent2.UserProfiles),
	RoactFitComponents = LuaSocialLibrariesDeps.RoactFitComponents,
	RoduxNetworking = roduxNetworking,
	NetworkingAliases = LuaSocialLibrariesDeps.NetworkingAliases.config({
		roduxNetworking = roduxNetworking,
	}),
	RoduxAliases = LuaSocialLibrariesDeps.RoduxAliases.config({
		keyPath = RODUX_KEY .. ".Aliases",
	}),

	SocialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({}),
	LocalizationProvider = require(parent2.Localization).LocalizationProvider,

	Hooks = {
		useEffectOnMount = require(parent2.RoactUtils).Hooks.useEffectOnMount,
		useLocalization = require(parent2.Localization).Hooks.useLocalization,
		useSelector = require(parent2.RoactUtils).Hooks.RoactRodux.useSelector,
		useDispatch = require(parent2.RoactUtils).Hooks.RoactRodux.useDispatch,
		useLocalUserId = require(parent2.RobloxAppHooks).useLocalUserId,
	},
	Foundation = require(parent2.Foundation),
}