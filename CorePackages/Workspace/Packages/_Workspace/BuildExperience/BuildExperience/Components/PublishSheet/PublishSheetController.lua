local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)

local PublishBottomSheetContainer = require(script.Parent.PublishBottomSheetContainer)
local VersionHistoryContainer = require(BuildExperience.Components.VersionHistory.VersionHistoryContainer)
local BuildOverflowMenuScreens = require(BuildExperience.Components.BuildPillMenu.BuildOverflowMenuScreens)
local GameInfoUtils = require(BuildExperience.utils.GameInfoUtils)
local FFlagBuildExperiencePageImpressions = require(BuildExperience.Flags.FFlagBuildExperiencePageImpressions)
local FFlagBuildExperienceClickEventIds = require(BuildExperience.Flags.FFlagBuildExperienceClickEventIds)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)
local useBuildPageImpression = require(BuildExperience.Telemetry.useBuildPageImpression)

local Screens = BuildOverflowMenuScreens.Screens

local function resolvePlaceId(target, gameInfo) -- 1 equivalent call inferred from this helper
	if target.placeId ~= nil then
		return target.placeId
	end
	if GameInfoUtils.isGameInfoReady(gameInfo) then
		return tonumber(gameInfo.rootPlaceId)
	end
	return nil
end

local function PublishSheetController(props)
	local state, setState = React.useState(false)
	local navigateToSubPage = props.navigateToSubPage
	local onClose = props.onClose
	local target = props.target

	local gameInfo = GameInfoUtils.useGameInfo(target.universeId)
	local placeId = resolvePlaceId(target, gameInfo) -- inferred equivalent call
	local target2 = React.useMemo(
		function()
			return {
				universeId = target.universeId,
				placeId = placeId,
				sessionId = target.sessionId,
				experienceName = target.experienceName,
				gameIcon = target.gameIcon,
				isNewGameTarget = target.isNewGameTarget,
			}
		end,
		{
			target.universeId,
			placeId,
			target.sessionId,
			target.experienceName,
			target.gameIcon,
			target.isNewGameTarget,
		}
	)

	if FFlagBuildExperiencePageImpressions then
		useBuildPageImpression("publish", target2, props.isOpen)
		useBuildPageImpression("version-history", target2, state and placeId ~= nil)
	end

	local titleDescriptionReady = GameInfoUtils.isTitleDescriptionReady(gameInfo)
	local onOpenTitleDescriptionPage = React.useCallback(function()
		if not titleDescriptionReady then
			return
		end
		if not FFlagBuildPublishSheetReturnOnBack then
			onClose()
		end
		navigateToSubPage(Screens.BuildTitleDescription, target2)
	end, { onClose, navigateToSubPage, titleDescriptionReady, target2 })

	local onOpenMediaSelectionPage = React.useCallback(function()
		if not FFlagBuildPublishSheetReturnOnBack then
			onClose()
		end
		navigateToSubPage(Screens.BuildMediaSelection, target2)
	end, { onClose, navigateToSubPage, target2 })

	local onOpenVersionTitleDescriptionPage = React.useCallback(function()
		if placeId == nil then
			return
		end
		if not FFlagBuildPublishSheetReturnOnBack then
			onClose()
		end
		navigateToSubPage(Screens.BuildVersionTitleDescription, target2)
	end, { onClose, navigateToSubPage, placeId, target2 })

	local onOpenVersionHistory = React.useCallback(function()
		if placeId == nil then
			return
		end
		if not FFlagBuildPublishSheetReturnOnBack then
			onClose()
		end
		setState(true)
	end, { onClose, placeId })

	local onClose2 = React.useCallback(function()
		setState(false)
	end, {})

	local v
	if FFlagBuildPublishSheetReturnOnBack then
		v = props.isOpen and not props.isCovered and not state
	else
		v = props.isOpen
	end

	return React.createElement(React.Fragment, nil, {
		PublishSheet = if v
			then React.createElement(PublishBottomSheetContainer, {
				isOpen = true,
				target = target2,
				gameInfo = gameInfo,
				onClose = onClose,
				onOpenTitleDescriptionPage = onOpenTitleDescriptionPage,
				onOpenMediaSelectionPage = onOpenMediaSelectionPage,
				onOpenVersionTitleDescriptionPage = onOpenVersionTitleDescriptionPage,
				onOpenVersionHistory = onOpenVersionHistory,
				showPreviewButton = props.showPreviewButton,
			})
			else nil,

		VersionHistory = if state and placeId ~= nil
			then React.createElement(VersionHistoryContainer, {
				universeId = if FFlagBuildExperienceClickEventIds then target.universeId else nil,
				placeId = placeId,
				sessionId = if FFlagBuildExperienceClickEventIds then target.sessionId else nil,
				isOpen = true,
				onClose = onClose2,
				onOpenPublish = if FFlagBuildPublishSheetReturnOnBack then onClose2 else nil,
				testId = "build-publish-version-history",
			})
			else nil,
	})
end

return PublishSheetController