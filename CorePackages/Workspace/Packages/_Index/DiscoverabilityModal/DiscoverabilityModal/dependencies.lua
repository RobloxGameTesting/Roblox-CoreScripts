local parent = script.Parent
local parent2 = parent.Parent
local LuaSocialLibrariesDeps = require(parent2.LuaSocialLibrariesDeps)

local RoduxNetworking = LuaSocialLibrariesDeps.RoduxNetworking
local Lumberyak = require(parent2.Lumberyak)
local httpRequest = LuaSocialLibrariesDeps.httpRequest

local logger = Lumberyak.Logger.new(nil, "DiscoverabilityModal")
local result = logger:new("DiscoverabilityModal Networking")
local maxRetryCount = game:DefineFastInt("DiscoverabilityModalHttpRetryCount", 3)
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

local roduxNetworking = RoduxNetworking.config({
	keyPath = RODUX_KEY .. ".NetworkStatus",
	networkImpl = networkImpl,
})

local SocialLuaAnalytics = require(parent2.SocialLuaAnalytics)
local SharedFlags = require(parent2.SharedFlags)

return {
	AppStorageService = game:GetService("AppStorageService"),
	SocialLuaAnalytics = SocialLuaAnalytics,
	Dash = require(parent2.Dash),
	UIBlox = require(parent2.UIBlox),
	Foundation = require(parent2.Foundation),
	Roact = require(parent2.Roact),
	RoactRodux = require(parent2.RoactRodux),
	Rodux = require(parent2.Rodux),
	React = require(parent2.React),
	ContactsProtocol = require(parent2.ContactsProtocol).ContactsProtocol,
	Promise = require(parent2.Promise),
	enumerate = require(parent2.enumerate),
	RoactNavigation = require(parent2.RoactNavigation),
	rolloutByApplicationId = require(parent2.AppCommonLib).rolloutByApplicationId,
	RoduxNetworking = roduxNetworking,
	SocialLibraries = LuaSocialLibrariesDeps.SocialLibraries.config({}),
	SocialModalsCommon = require(parent2.SocialModalsCommon),
	PermissionsProtocol = require(parent2.PermissionsProtocol).PermissionsProtocol,
	NetworkingUserSettings = LuaSocialLibrariesDeps.NetworkingUserSettings.config({
		roduxNetworking = roduxNetworking,
	}),
	RoduxUserPermissions = LuaSocialLibrariesDeps.RoduxUserPermissions.config({
		keyPath = RODUX_KEY .. ".UserPermissions",
	}),

	LocalizationProvider = require(parent2.Localization).LocalizationProvider,

	Hooks = {
		useLocalization = require(parent2.Localization).Hooks.useLocalization,
		useNavigation = require(parent2.Navigation).useNavigation,
		useSelector = require(parent2.RoactUtils).Hooks.RoactRodux.useSelector,
		useDispatch = require(parent2.RoactUtils).Hooks.RoactRodux.useDispatch,
	},

	getFStringSocialProfileLayer = SharedFlags.getFStringSocialProfileLayer,
}