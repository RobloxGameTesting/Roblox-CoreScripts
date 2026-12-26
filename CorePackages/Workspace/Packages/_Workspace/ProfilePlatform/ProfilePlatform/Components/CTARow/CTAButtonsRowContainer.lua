local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin

local CTAButtonsRow = require(ProfilePlatform.Components.CTARow.CTAButtonsRow)
local useMapJsonToButtonList = require(ProfilePlatform.Components.CTARow.useMapJsonToButtonList)
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local useIsMeTab = require(ProfilePlatform.Hooks.useIsMeTab)
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local EventNames = require(ProfilePlatform.Analytics.EventNames)
local SocialStopwatch = require(parent.SocialStopwatch)
local LoadingStagesExtension = require(ProfilePlatform.Analytics.LoadingStagesExtension)
local useEffectOnMount = require(parent.RoactUtils).Hooks.useEffectOnMount
local FFlagAXEnableProfileTab = require(parent.SharedFlags).FFlagAXEnableProfileTab

local function CTAButtonRowContainer(props)
	local profileWrapperContext = useProfileWrapperContext()
	local profileId = profileWrapperContext.profileId
	local buttonList = useMapJsonToButtonList(profileId)
	local isMeTab = if FFlagAXEnableProfileTab then useIsMeTab() else nil
	local profileAnalyticsContext = useProfileAnalyticsContext()
	useEffectOnMount(function()
		local result = SocialStopwatch.Stopwatch.get(SocialStopwatch.Events.ProfileOpened)

		profileAnalyticsContext.fireAnalyticsEvent(EventNames.ProfileLoadingStage, {
			statValue = if result then result.timeElapsed else nil,
			status = LoadingStagesExtension.CTALoaded,
			isProfilePlatform = true,
		})
	end)

	if FFlagAXEnableProfileTab and isMeTab then
		return React.createElement(CTAButtonsRow, {
			buttonList = buttonList,
			layoutOrder = props.layoutOrder,
		})
	end

	return React.createElement(HorizontalPageMargin, {
		size = UDim2.new(1, 0, 0, 0),
		backgroundTransparency = 1,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
	}, {
		Content = React.createElement(CTAButtonsRow, {
			buttonList = buttonList,
			layoutOrder = 1,
		}),
	})
end

return CTAButtonRowContainer