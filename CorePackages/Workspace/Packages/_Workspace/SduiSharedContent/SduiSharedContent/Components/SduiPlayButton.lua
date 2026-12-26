local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local GamePlayButton = require(parent.GamePlayButton)
local PlayButton = GamePlayButton.PlayButton

local SduiCoreSystem = require(parent.SduiCoreSystem)
local executeAction = SduiCoreSystem.executeAction
local findAnalyticsField = SduiCoreSystem.findAnalyticsField
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local useSduiReportExperienceLaunched = require(SduiSharedContent.Components.useSduiReportExperienceLaunched)
local getSduiFocusActivationStore = require(parent.SduiSharedUtilities).getSduiFocusActivationStore
local AppPage = require(parent.RobloxAppEnums).AppPage
local FFlagLuaAppLaunchWhenLoadingEdp = require(parent.SharedFlags).FFlagLuaAppLaunchWhenLoadingEdp
local FFlagEnableGameJoinEarlyAccess = require(parent.SharedFlags).FFlagEnableGameJoinEarlyAccess

local FFlagLuaAppPlayButtonShowedMaturityRating = require(parent.SharedFlags).FFlagLuaAppPlayButtonShowedMaturityRating
local FFlagLuaAppSduiGameTileLaunchData = require(parent.SharedFlags).FFlagLuaAppSduiGameTileLaunchData

local function SduiPlayButton(props)
	local analyticsContext = props.analyticsContext

	local callback = React.useCallback(
		function()
			local actionHandlerConfig = getSduiActionHandlerRegistry().getActionHandlerConfig(SduiActionType.OpenGameDetails)
			if actionHandlerConfig and actionHandlerConfig.handler then
				actionHandlerConfig.handler(
					if FFlagLuaAppSduiGameTileLaunchData and props.openGameDetailsActionParams then {
						actionType = SduiActionType.OpenGameDetails,
						actionParams = props.openGameDetailsActionParams,
					} else nil,
					props.analyticsContext,
					props.sduiContext
				)
			end
		end,
		{
			props.sduiContext,
			props.analyticsContext,
			if FFlagLuaAppSduiGameTileLaunchData then props.openGameDetailsActionParams else nil,
		}
	)

	local placeId = props.placeId or props.rootPlaceId
	local rootPlaceId = props.rootPlaceId or placeId
	local universeId = props.universeId
	local analyticsField = findAnalyticsField("eventContext", analyticsContext.analyticsData, "ExperienceTile")
	local analyticsField2 = findAnalyticsField("referralSource", analyticsContext.analyticsData)

	local launchData = if props.experienceJoinData then props.experienceJoinData.launchData else nil
	local reportExperienceLaunched = useSduiReportExperienceLaunched(
		props.sduiContext,
		props.analyticsContext,
		universeId,
		placeId,
		rootPlaceId,
		props.appliedFilters,
		launchData
	)

	local onActivated = React.useCallback(
		function()
			if props.onActivatedEffect then
				props.onActivatedEffect()
			end

			local v = { actionType = SduiActionType.PlayButtonClick }

			executeAction(v, analyticsContext, props.sduiContext)
		end,
		{
			analyticsContext,
			props.sduiContext,
			props.onActivatedEffect,
		}
	)

	local onRegisterActivation = React.useCallback(function(callback)
		local tag = props.tag
		if tag == nil then
			return function() end
		end
		return getSduiFocusActivationStore().register(tag, callback)
	end, { props.tag })

	local anchorPoint = props.anchorPoint
	local layoutOrder = props.layoutOrder
	local position = props.position

	local analyticsField3 = findAnalyticsField("launchSource", analyticsContext.analyticsData)

	local fetchDelayInSeconds = props.fetchDelayInSeconds or 0.1

	local isExperienceDetail = FFlagEnableGameJoinEarlyAccess
		and (props.sduiContext.appPage == AppPage.ExperienceDetail or props.sduiContext.appPage == AppPage.GameDetail)

	return React.createElement(
		PlayButton,
		Cryo.Dictionary.join(props, {
			AnchorPoint = anchorPoint,
			LayoutOrder = layoutOrder,
			Position = position,
			tag = props.tag,
			expandWidthForSecondaryPlayButton = props.expandWidthForSecondaryPlayButton,
			preferSecondaryPlayButton = props.preferSecondaryPlayButton,
			onRegisterActivation = onRegisterActivation,
			fetchDelayInSeconds = fetchDelayInSeconds,
			universeId = props.universeId,
			placeId = props.placeId,
			useUIBloxButton = props.enableUiBloxButton,
			reportExperienceLaunched = reportExperienceLaunched,
			onPurchaseRequiredCallback = if props.openGameDetailsOnPurchaseRequired then callback else nil,
			onActivated = onActivated,
			referralSource = analyticsField2,
			eventContext = analyticsField,
			launchSource = analyticsField3,
			launchWhenLoading = if FFlagLuaAppLaunchWhenLoadingEdp then props.launchWhenLoading else nil,
			launchOnReleaseAfterUnmount = props.launchOnReleaseAfterUnmount,
			enableEarlyAccessPlusTooltip = if FFlagEnableGameJoinEarlyAccess and isExperienceDetail then true else nil,

			enableEarlyAccessState = if FFlagEnableGameJoinEarlyAccess and props.enableEarlyAccessState ~= nil
				then props.enableEarlyAccessState
				elseif FFlagEnableGameJoinEarlyAccess and isExperienceDetail then true
				else nil,

			hasShownCompleteIarcRating =
				if FFlagLuaAppPlayButtonShowedMaturityRating then props.hasShownCompleteIarcRating else Cryo.None,
		})
	)
end

return React.memo(SduiPlayButton)