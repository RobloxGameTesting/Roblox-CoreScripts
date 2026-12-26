local GameCollections = script:FindFirstAncestor("GameCollections")
local parent = GameCollections.Parent

local React = require(parent.React)

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local GameTile = require(parent.GameTile)
local GameTileConstants = GameTile.GameTileConstants
local GameTileLayoutType = GameTile.GameTileTypes.GameTileLayoutType
local AppGameTile = GameTile.AppGameTile
local getTileBadgeByPositionConfigFromEntry = GameTile.getTileBadgeByPositionConfigFromEntry
local useTriggerGameTileFeedbackCallbacks = require(GameCollections.useTriggerGameTileFeedbackCallbacks)
local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback
local SeeAllTile = require(GameCollections.SeeAllTile)
local useNavigateToGameDetails = require(parent.GameTile).useNavigateToGameDetails
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local HoldToPlay = require(parent.HoldToPlay)
local VideoUtils = require(parent.VideoUtils)

local FFlagLuaAppContinueSortInstantPlay = require(parent.SharedFlags).FFlagLuaAppContinueSortInstantPlay
local FFlagLuaAppEnableReportExperience = require(parent.SharedFlags).FFlagLuaAppEnableReportExperience
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local FFlagLuaAppUsePrevalidatedVideoGamePlayability = require(parent.SharedFlags).FFlagLuaAppUsePrevalidatedVideoGamePlayability

local FFlagLuaAppSduiGameTileInteractionFeedback = require(parent.SharedFlags).FFlagLuaAppSduiGameTileInteractionFeedback

local FFlagLuaAppNonSduiStandardTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiStandardTileIarcRatingIcon

local GameCollectionItemType = GameCollectionItemTypes.GameCollectionItemType

local function useRenderGameCollectionItem(
	playerCountStyle,
	isSponsoredFooterAllowed: boolean?,
	gameTileLayoutType,
	friendFooterEnabled: boolean?,
	showFriendActivity: boolean?,
	impressionsTag: string,
	flag: boolean?,
	reportGameDetailOpened,
	reportExperienceLaunched,
	launchExperienceEventContext: string?,
	referralSource: string?,
	source: string?,
	onActivated,
	topicId: string?,
	p: number?,
	hideGameStats: boolean?,
	playButtonStyle: string?,
	isContained: boolean?,
	hideTitle: boolean?,
	hideMetadata: boolean?,
	onSelectionGained,
	onSelectionLost,
	callback,
	textSizeOffset: number?,
	contentTextLineCount: number?,
	useExperienceTileMetadata: boolean?,
	forceHideAgeRatings: boolean?,
	videoAnalytics,
	onPeekViewClosed,
	p2: number?,
	enableExplicitFeedback: boolean?,
	byUniverseId,
	setGameHidden,
	appPage: string?,
	sponsoredUserCohort: string?,
	enableSponsoredFeedback: boolean?,
	enableReportAd: boolean?,
	flag2: boolean?,
	maxItemIndex: number?,
	isSponsoredRatingFooterAllowed: boolean?,
	_: string?,
	_: boolean?,
	_: boolean?,
	compactMetadataFormat: boolean?,
	flag3: boolean?,
	flag4: boolean?,
	videoPlaybackContext,
	flag5: boolean?,
	flag6: boolean?,
	p3: string?
)
	local preferredInput = usePreferredInput()
	local navigateToGameDetails = useNavigateToGameDetails()
	local triggerFeedback = if FFlagLuaAppSduiGameTileInteractionFeedback then useTriggerFeedback() else nil

	local onGuiStateChanged, onActivated2 = useTriggerGameTileFeedbackCallbacks(if FFlagLuaAppSduiGameTileInteractionFeedback then triggerFeedback else nil)

	local isPointer = flag and preferredInput == Responsive.Input.Pointer

	local isTouch = if FFlagLuaAppContinueSortInstantPlay then preferredInput == Responsive.Input.Touch else nil

	local isWide = gameTileLayoutType == "Wide" or gameTileLayoutType == "Event"

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)
	local isNarrowScreenXSmall = useBreakpointXOrSmaller(Responsive.Keys.XSmall)

	local flag7 = FFlagLuaAppNarrowTileHideRating and flag3 or FFlagLuaAppNarrowTileHidePlayerCount and flag4
	local v = breakpointXOrSmaller and textSizeOffset > 0 and not flag7

	local metadataTextLines = if v
		then GameTileConstants.TileTextLines[gameTileLayoutType or GameTileLayoutType.Narrow].largeMetadataTextLines
		else GameTileConstants.TileTextLines[gameTileLayoutType or GameTileLayoutType.Narrow].metadataTextLines

	local callback2 = React.useCallback(
		function(entry, layoutOrder: number, p4, rowNum: number?)
			if p and layoutOrder == p and onActivated then
				return React.createElement(SeeAllTile, {
					onActivated = onActivated,
					size = p4,
					layoutOrder = layoutOrder,
				}), GameCollectionItemType.SeeAllTile
			end

			local isDisabled
			if callback then
				isDisabled = callback(layoutOrder)
			end

			local isHidden = byUniverseId and byUniverseId[entry.universeId]
			local selectionOrder = if p2 then p2 + layoutOrder else nil

			if entry.customRenderFunction then
				return entry.customRenderFunction({
					item = entry,
					index = layoutOrder,
					itemSize = p4,
					rowNum = rowNum,
					zIndex = -layoutOrder,
					maxItemIndex = maxItemIndex,
					SelectionOrder = selectionOrder,
					isDisabled = isDisabled,
					onSelectionGained = onSelectionGained,
					onSelectionLost = onSelectionLost,
					topicId = topicId,
					source = source,
					referralSource = referralSource,
					playerCountStyle = playerCountStyle,
					hideGameStats = hideGameStats,
					gameTileLayoutType = gameTileLayoutType,
					hoverTileEnabled = isPointer,
					isContained = isContained,
					reportGameDetailOpened = reportGameDetailOpened,
					reportExperienceLaunched = reportExperienceLaunched,
					launchExperienceEventContext = launchExperienceEventContext,
					onPeekViewClosed = onPeekViewClosed,
					navigateToGameDetails = navigateToGameDetails,
					impressionsTag = impressionsTag,
					textSizeOffset = textSizeOffset,
					appPage = appPage,
					setGameHidden = setGameHidden,
					isHidden = isHidden,
					sponsoredUserCohort = sponsoredUserCohort,
					enableSponsoredFeedback = enableSponsoredFeedback,
					enableReportAd = enableReportAd,
					enableReportExperience = if FFlagLuaAppEnableReportExperience then flag2 else nil,
					enableExplicitFeedback = enableExplicitFeedback,
					videoPlaybackContext = videoPlaybackContext,
					videoAnalytics = if FFlagLuaAppEnableNxMRoduxApportioning then videoAnalytics else nil,
				})
			end

			local tileBadge = getTileBadgeByPositionConfigFromEntry(entry)

			return React.createElement(AppGameTile, {
				Size = p4,
				entry = entry,
				layoutOrder = layoutOrder,
				ZIndex = -layoutOrder,
				reportGameDetailOpened = reportGameDetailOpened,
				reportExperienceLaunched = reportExperienceLaunched,
				index = layoutOrder,
				friendFooterEnabled = friendFooterEnabled,
				showFriendActivity = showFriendActivity,
				impressionsTag = impressionsTag,
				useGridTile = isWide,
				playerCountStyle = playerCountStyle,
				isSponsoredFooterAllowed = isSponsoredFooterAllowed,
				gameTileLayoutType = gameTileLayoutType,
				useHoverTile = isPointer,
				topicId = topicId,
				launchExperienceEventContext = launchExperienceEventContext,
				referralSource = referralSource,
				source = source,
				rowNum = rowNum,
				navigateToGameDetails = navigateToGameDetails,
				hideGameStats = hideGameStats,
				playButtonStyle = playButtonStyle,
				isContained = isContained,
				hideTitle = hideTitle,
				hideMetadata = hideMetadata,
				onGuiStateChanged = onGuiStateChanged,
				onActivated = onActivated2,
				isDisabled = isDisabled,
				onSelectionGained = onSelectionGained,
				onSelectionLost = onSelectionLost,
				isHoldToPlayEnabled =
					if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then onSelectionGained ~= nil else nil,

				textSizeOffset = textSizeOffset,
				contentTextLineCount = contentTextLineCount,
				metadataTextLineCount = metadataTextLines,
				useExperienceTileMetadata = useExperienceTileMetadata,
				forceHideAgeRatings = forceHideAgeRatings,
				videoAnalytics = videoAnalytics,
				onPeekViewClosed = onPeekViewClosed,
				SelectionOrder = selectionOrder,
				enableExplicitFeedback = enableExplicitFeedback,
				setGameHidden = setGameHidden,
				appPage = appPage,
				isHidden = isHidden,
				isNarrowScreenXSmall = isNarrowScreenXSmall,
				sponsoredUserCohort = sponsoredUserCohort,
				enableSponsoredFeedback = enableSponsoredFeedback,
				enableReportAd = enableReportAd,
				enableReportExperience = if FFlagLuaAppEnableReportExperience then flag2 else nil,
				isSponsoredRatingFooterAllowed = isSponsoredRatingFooterAllowed,
				badgeOverride = tileBadge,
				compactMetadataFormat = compactMetadataFormat,
				hideRating = if FFlagLuaAppNarrowTileHideRating then flag3 else nil,
				hidePlayerCount = if FFlagLuaAppNarrowTileHidePlayerCount then flag4 else nil,
				hasPrevalidatedVideoGamePlayability =
					if FFlagLuaAppUsePrevalidatedVideoGamePlayability then flag5 else nil,

				videoPlaybackContext = videoPlaybackContext,
				enableInstantPlay = if FFlagLuaAppContinueSortInstantPlay then flag6 else nil,
				instantPlayTreatment = if FFlagLuaAppContinueSortInstantPlay then p3 else nil,
				isTouchPreferredInput = if FFlagLuaAppContinueSortInstantPlay then isTouch else nil,
			}), GameCollectionItemType.GameTile
		end,
		{
			isWide,
			friendFooterEnabled,
			hideGameStats,
			showFriendActivity,
			impressionsTag,
			playerCountStyle,
			isSponsoredFooterAllowed,
			gameTileLayoutType,
			topicId,
			reportGameDetailOpened,
			reportExperienceLaunched,
			onActivated,
			launchExperienceEventContext,
			source,
			referralSource,
			p,
			isPointer,
			playButtonStyle,
			isContained,
			hideTitle,
			hideMetadata,
			textSizeOffset,
			onGuiStateChanged,
			onActivated2,
			onSelectionGained,
			onSelectionLost,
			callback,
			contentTextLineCount,
			useExperienceTileMetadata,
			forceHideAgeRatings,
			videoAnalytics,
			onPeekViewClosed,
			p2,
			metadataTextLines,
			enableExplicitFeedback,
			byUniverseId,
			setGameHidden,
			appPage,
			isNarrowScreenXSmall,
			sponsoredUserCohort,
			enableSponsoredFeedback,
			enableReportAd,
			if FFlagLuaAppEnableReportExperience then flag2 else nil,
			navigateToGameDetails,
			isSponsoredRatingFooterAllowed,
			compactMetadataFormat,
			if FFlagLuaAppNarrowTileHideRating then flag3 else nil,
			if FFlagLuaAppNarrowTileHidePlayerCount then flag4 else nil,
			if FFlagLuaAppUsePrevalidatedVideoGamePlayability then flag5 else nil,
			videoPlaybackContext,
			if FFlagLuaAppContinueSortInstantPlay then flag6 else nil,
			if FFlagLuaAppContinueSortInstantPlay then p3 else nil,
			if FFlagLuaAppContinueSortInstantPlay then isTouch else nil,
		}
	)
	return callback2
end

return useRenderGameCollectionItem