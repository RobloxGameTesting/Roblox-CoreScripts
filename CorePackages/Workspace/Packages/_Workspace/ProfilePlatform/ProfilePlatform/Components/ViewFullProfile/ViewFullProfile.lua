local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local RoactUtils = require(parent.RoactUtils)
local AppPage = require(parent.RobloxAppEnums).AppPage
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local NavigationRodux = require(parent.NavigationRodux)
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local NavigateDownToViewUserProfile = NavigationRodux.Thunks.NavigateDownToViewUserProfile
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local UrlBase = require(parent.UrlBuilder).UrlBase

local Constants = require(ProfilePlatform.Common.Constants)
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local Button = UIBlox.App.Button.Button
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local Enums = require(ProfilePlatform.Common.Enums)

local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local makeViewGroupPage = require(ProfilePlatform.Utils.makeViewGroupPage)
local openViewGroupPage = require(ProfilePlatform.Utils.openViewGroupPage)
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableGroupOverviewPane = SharedFlags.FFlagEnableGroupOverviewPane
local FFlagEnableGroupSidebarSdui = SharedFlags.FFlagEnableGroupSidebarSdui
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

function ViewFullProfile(props)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.ViewFullProfile) or {}
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId
	local profileType = profileWrapperContext.profileType
	local profileAnalyticsContext = useProfileAnalyticsContext()

	local dispatch = useDispatch()
	local localization = useLocalization({
		viewFullProfileLabel = TextKeys.ViewFullProfile,
		viewCommunityLabel = TextKeys.ViewCommunity,
	})
	local text = React.useMemo(function()
		if profileType == Enums.ProfileTypes.User then
			return localization.viewFullProfileLabel
		end

		if profileType == Enums.ProfileTypes.Community then
			if profileJsonComponent.type == Enums.ViewFullProfileTypes.Profile then
				return localization.viewFullProfileLabel
			end

			if profileJsonComponent.type == Enums.ViewFullProfileTypes.Community then
				return localization.viewCommunityLabel
			end
		end

		return localization.viewFullProfileLabel
	end, {
		localization,
		if FFlagEnableGroupOverviewPane then profileType else nil,
		if FFlagEnableGroupOverviewPane then profileJsonComponent.type else nil,
	})

	local onActivated = React.useCallback(function()
		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ViewPlayerProfileButton, {
			absolutePosition = profileWrapperContext.sourceInfo.homepageCarouselAbsolutePosition,
			isHomePageCarousel = profileWrapperContext.sourceInfo.source == Enums.Sources.HomepageFriendsCarousel,
			source = profileWrapperContext.sourceInfo.source,
			isRecommendation = profileWrapperContext.sourceInfo.isRecommendation,
			recommendationContextType = profileWrapperContext.sourceInfo.recommendationContextType,
			recommendationRank = profileWrapperContext.sourceInfo.recommendationRank,
			recommendationSessionId = profileWrapperContext.sourceInfo.recommendationSessionId,
		})

		if profileType == Enums.ProfileTypes.User then
			dispatch(NavigateDownToViewUserProfile(profileId))
		elseif profileType == Enums.ProfileTypes.Community then
			local viewGroupPage
			if profileJsonComponent.type == Enums.ViewFullProfileTypes.Profile then
				viewGroupPage = {
					name = AppPage.GenericWebPage,
					detail = UrlBuilder.new({
						base = UrlBase.WWW,
						path = `profiles/{profileId}`,
					})(),
					extraProps = { titleKey = TextKeys.Profile },
				}
			else
				viewGroupPage = makeViewGroupPage(
					profileId,
					nil,
					if FFlagEnableGroupSidebarSdui then profileWrapperContext.sourceInfo.source else nil
				)
			end

			if FFlagEnableGroupSidebarSdui then
				openViewGroupPage(viewGroupPage, dispatch)
			elseif FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(viewGroupPage))
			else
				dispatch(NavigateDown(viewGroupPage))
			end
		end
	end, {
		dispatch,
		profileId,
		profileAnalyticsContext,
		profileWrapperContext,
		if FFlagEnableGroupOverviewPane then profileType else nil,
		if FFlagEnableGroupOverviewPane then profileJsonComponent.type else nil,
	})

	return React.createElement(HorizontalPageMargin, {
		size = UDim2.fromScale(1, 0),
		backgroundTransparency = 1,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
	}, {
		ViewFullProfileFrame = React.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = props.layoutOrder,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, Constants.ADDITIONAL_PADDING),
			}),
			ViewFullProfile = React.createElement(Button, {
				buttonType = ButtonType.Secondary,
				size = UDim2.new(1, 0, 0, Constants.CTA_BUTTON_HEIGHT),
				onActivated = onActivated,
				text = text,
			}),
		}),
	})
end

return ViewFullProfile