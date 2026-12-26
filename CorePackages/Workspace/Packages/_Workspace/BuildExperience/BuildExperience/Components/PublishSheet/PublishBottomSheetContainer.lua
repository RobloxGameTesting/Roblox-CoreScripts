local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local LocalizationStrings = require(BuildExperience.LocalizationStrings)

local PublishBottomSheet = require(script.Parent.PublishBottomSheet)
local GameInfoUtils = require(BuildExperience.utils.GameInfoUtils)

local function getEnrichedTarget(target, gameInfo, loading: string)
	local gameInfo2 = if GameInfoUtils.isGameInfoReady(gameInfo) then gameInfo else nil
	local creator = if gameInfo2 then gameInfo2.creator else nil

	return {
		universeId = target.universeId,
		placeId = target.placeId or (if gameInfo2 then tonumber(gameInfo2.rootPlaceId) else nil),
		sessionId = target.sessionId,
		experienceName = GameInfoUtils.getGameInfoName(gameInfo),
		creatorName = if creator and creator.name ~= "" then creator.name else loading,
		gameIcon = target.gameIcon,
		isCreatorVerified = if creator then creator.hasVerifiedBadge == true else false,
		isNewGameTarget = target.isNewGameTarget,
	}
end

local function PublishBottomSheetContainer(props)
	local localization = useLocalization({ loading = LocalizationStrings.BUILD_MENU_LOADING })
	local loading = localization.loading
	local enrichedTarget = getEnrichedTarget(props.target, props.gameInfo, loading)

	return React.createElement(PublishBottomSheet, {
		isOpen = props.isOpen,
		target = enrichedTarget,
		onClose = props.onClose,
		onOpenTitleDescriptionPage = props.onOpenTitleDescriptionPage,
		onOpenMediaSelectionPage = props.onOpenMediaSelectionPage,
		onOpenVersionTitleDescriptionPage = props.onOpenVersionTitleDescriptionPage,
		onOpenVersionHistory = props.onOpenVersionHistory,
		showPreviewButton = props.showPreviewButton,
		testId = props.testId,
	})
end

return PublishBottomSheetContainer