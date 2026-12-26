local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local AppCommonLib = require(parent.AppCommonLib)
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Enums = SocialLuaAnalytics.Analytics.Enums
local SubPages = Enums.SubPages
local initializeProfileAnalytics = require(ProfilePlatform.Analytics.initializeProfileAnalytics)
local ProfileAnalyticsContext = require(ProfilePlatform.Contexts.ProfileAnalyticsContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local ProfileScrollContextProvider = require(ProfilePlatform.Contexts.ProfileScrollContext.ProfileScrollContextProvider)
local HttpService = game:GetService("HttpService")
local FFlagProfilePlatformEnableImpressions = require(parent.SharedFlags).FFlagProfilePlatformEnableImpressions

local ProfilePlatformNavigator = require(script.Parent.ProfilePlatformNavigator)

local function fn(props)
	local ref = if FFlagProfilePlatformEnableImpressions then nil else React.createRef()
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId

	local signal = if FFlagProfilePlatformEnableImpressions then AppCommonLib.Signal.new() else nil

	local value = React.useMemo(function()
		if not FFlagProfilePlatformEnableImpressions and ref.current == nil then
			ref.current = HttpService:GenerateGUID(false)
		end
		local result = initializeProfileAnalytics()
		result.updateInfoForAllEvents({
			profileSessionId = if FFlagProfilePlatformEnableImpressions then profileWrapperContext.profileSessionId
				elseif profileWrapperContext.sessionIdOverride then profileWrapperContext.sessionIdOverride
				else ref.current,
			profileId = profileId,
			profileType = profileWrapperContext.profileType,
			subpage = SubPages.PeekView,
		})
		if FFlagProfilePlatformEnableImpressions then
			return (Cryo.Dictionary.join(result, { scrollViewPositionChangedSignal = signal }))
		end
		return result
	end, { profileId, profileWrapperContext.sessionIdOverride })

	return React.createElement(ProfileAnalyticsContext.Provider, { value = value }, {
		React.createElement(ProfileScrollContextProvider, nil, { React.createElement(ProfilePlatformNavigator, props) }),
	})
end

local ProfilePlatformNavigatorWithProviders = React.PureComponent:extend("ProfilePlatformNavigatorWithProviders")

function ProfilePlatformNavigatorWithProviders:render()
	return React.createElement(fn, self.props)
end

ProfilePlatformNavigatorWithProviders.router = ProfilePlatformNavigator.router

return ProfilePlatformNavigatorWithProviders