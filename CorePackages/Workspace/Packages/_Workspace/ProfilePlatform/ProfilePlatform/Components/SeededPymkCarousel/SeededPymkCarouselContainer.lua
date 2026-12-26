local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local AppPage = require(parent.RobloxAppEnums).AppPage
local SocialLuaAnalytics = require(parent.SocialLuaAnalytics)
local Contexts = SocialLuaAnalytics.Analytics.Enums.Contexts

local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useProfileScrollContext = require(ProfilePlatform.Contexts.ProfileScrollContext.useProfileScrollContext)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local SeededPymkCarousel = require(script.Parent.SeededPymkCarousel)

local analyticsSurface = {
	context = Contexts.PlayerProfile,
	source = "ProfilePYMKCarousel",
}

local function SeededPymkCarouselContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local profileScrollContext = useProfileScrollContext()
	local profileSessionId = profileWrapperContext.profileSessionId

	if profileSessionId == nil then
		return nil
	end

	return React.createElement(SeededPymkCarousel, {
		profileSessionId = profileSessionId,
		seedUserId = profileWrapperContext.profileId,
		appPage = AppPage.ProfilePlatform,
		analyticsSurface = analyticsSurface,
		onRecommendationsShown = profileScrollContext.requestFullView,
		scrollViewPositionChangedSignal = profileAnalyticsContext.scrollViewPositionChangedSignal,
		layoutOrder = props.layoutOrder,
	})
end

return React.memo(SeededPymkCarouselContainer)