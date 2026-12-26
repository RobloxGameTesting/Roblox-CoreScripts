local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local FFlagBuildExperienceMonetizationNativeUI = require(BuildExperience.Flags.FFlagBuildExperienceMonetizationNativeUI)
local FFlagBuildCheckGamePermissions = require(BuildExperience.Flags.FFlagBuildCheckGamePermissions)
local FFlagBuildExperienceConfigurationRowTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceConfigurationRowTelemetry)

local GameConfigurationContent = require(BuildExperience.Components.GameConfigurations.GameConfigurationContent.GameConfigurationContent)

local PublishConfigurationContentContainer = require(BuildExperience.Components.PublishConfigurationContent.PublishConfigurationContentContainer)
local OverflowMenuPageShell = require(script.Parent.OverflowMenuPageShell)
local PublishFooter = require(BuildExperience.Components.GameConfigurations.PublishFooter.PublishFooter)
local PublishLatestPreviewCard = require(BuildExperience.Components.GameConfigurations.PublishPreviewCard.PublishLatestPreviewCard)
local PublishPreviewCard = require(BuildExperience.Components.GameConfigurations.PublishPreviewCard.PublishPreviewCard)
local PublishStatus = require(BuildExperience.Chat.PublishStatus)

local View = Foundation.View

local scrollPerformanceIntervalNames = {
	publish = "LuaApp_Build_Publish_Scroll",
	settings = "LuaApp_Build_Settings_Scroll",
}

local function getPublishPreview(isPublishLatest: boolean) -- 1 equivalent call inferred from this helper
	return if isPublishLatest then PublishLatestPreviewCard else PublishPreviewCard
end

local function PublishPreview(props)
	local localization = useLocalization({ loading = LocalizationStrings.BUILD_MENU_LOADING })
	local publishStatus = PublishStatus.usePublishStatus(props.target)
	local publishPreview = getPublishPreview(publishStatus.isPublishLatest) -- inferred equivalent call
	local target = props.target

	return React.createElement(publishPreview, {
		target = {
			universeId = target.universeId,
			placeId = target.placeId,
			experienceName = target.experienceName or localization.loading,
			creatorName = target.creatorName,
			gameIcon = target.gameIcon,
		},
		isCreatorVerified = target.isCreatorVerified,
		layoutOrder = 1,
	})
end

local function BuildOverflowMenuPageComponent(props)
	local localization = useLocalization({
		loading = LocalizationStrings.BUILD_MENU_LOADING,
		publish = LocalizationStrings.BUILD_MENU_PUBLISH,
		settings = LocalizationStrings.BUILD_MENU_SETTINGS,
	})
	local testId = props.testId or `BuildOverflowMenuPage.{props.page}`
	local experienceName = props.target.experienceName or localization.loading
	local leadingContent
	if props.page == "publish" then
		leadingContent = React.createElement(PublishPreview, { target = props.target })
	end

	local gameConfigurationContent
	if props.page == "publish" then
		gameConfigurationContent = React.createElement(PublishConfigurationContentContainer, {
			universeId = props.target.universeId,
			placeId = if FFlagBuildExperienceConfigurationRowTelemetry then props.target.placeId else nil,
			sessionId = if FFlagBuildExperienceConfigurationRowTelemetry then props.target.sessionId else nil,
			onOpenTitleDescriptionPage = props.onOpenTitleDescriptionPage,
			onOpenMediaSelectionPage = props.onOpenMediaSelectionPage,
			onOpenVersionTitleDescriptionPage = props.onOpenVersionTitleDescriptionPage,
			onOpenVersionHistory = props.onOpenVersionHistory,
			isNewGame = if FFlagBuildCheckGamePermissions then props.target.isNewGameTarget else nil,
			layoutOrder = 2,
		})
	else
		gameConfigurationContent = React.createElement(GameConfigurationContent, {
			universeId = props.target.universeId,
			placeId = props.target.placeId,
			sessionId = if FFlagBuildExperienceConfigurationRowTelemetry then props.target.sessionId else nil,
			experienceName = experienceName,
			onOpenAudiencePage = props.onOpenAudiencePage,
			onOpenTitleDescriptionPage = props.onOpenTitleDescriptionPage,
			onOpenMediaSelectionPage = props.onOpenMediaSelectionPage,
			onOpenMonetizationPage =
				if FFlagBuildExperienceMonetizationNativeUI then props.onOpenMonetizationPage else nil,

			onOpenPlaytestPicker = props.onOpenPlaytestPicker,
			onOpenPlaytestManagement = props.onOpenPlaytestManagement,
			isNewGame = if FFlagBuildCheckGamePermissions then props.target.isNewGameTarget else nil,
		})
	end

	local content
	if leadingContent then
		content = React.createElement(
			View,
			{ tag = "col gap-large size-full-0 auto-y" },
			{
				LeadingContent = leadingContent,
				GameConfigurationContent = gameConfigurationContent,
			}
		)
	else
		content = gameConfigurationContent
	end

	return React.createElement(OverflowMenuPageShell, {
		title = if props.page == "publish" then localization.publish else localization.settings,
		testId = testId,
		onClose = props.onClose,
		content = content,
		scrollPerformanceIntervalName = scrollPerformanceIntervalNames[props.page],
		footer = if props.page == "publish"
			then React.createElement(PublishFooter, {
				target = {
					universeId = props.target.universeId,
					placeId = props.target.placeId,
					sessionId = props.target.sessionId,
					isNewGameTarget = if FFlagBuildCheckGamePermissions then props.target.isNewGameTarget else nil,
				},
				testId = testId,
				showPreviewButton = props.showPreviewButton,
			})
			else nil,
	})
end

return BuildOverflowMenuPageComponent