local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local myRoduxNetworking = require(ProfilePlatform.Networking.myRoduxNetworking)
local parent = ProfilePlatform.Parent
local Http = require(parent.Http)
local Enums = require(ProfilePlatform.Common.Enums)

local FFlagProfilePlatformEnableLazyLoadingComponents = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableLazyLoadingComponents)
local SocialCommon = require(parent.SocialCommon)

local Component = require(ProfilePlatform.Types.Component)

local function fn(callback, data)
	return callback(Http.Url.APIS_URL .. "profile-platform-api"):path("v1"):path("profiles"):path("get"):body({
		profileType = data.profileType,
		profileId = data.profileId,
		components = data.components,
		includeComponentOrdering = data.includeComponentOrdering,
		onlyEssentialComponents =
			if FFlagProfilePlatformEnableLazyLoadingComponents then data.onlyEssentialComponents else nil,
	})
end

return myRoduxNetworking.POST("GetProfile", fn)