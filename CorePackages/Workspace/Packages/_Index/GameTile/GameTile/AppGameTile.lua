local ContentProvider = game:GetService("ContentProvider")
local GameTile = script:FindFirstAncestor("GameTile")
local GridTileIconTextFooter = require(GameTile.Footer.GridTileIconTextFooter)
local GridTileFriendFooter = require(GameTile.Footer.GridTileFriendFooter).GridTileFriendFooter
local GridTileTextFooter = require(GameTile.Footer.GridTileTextFooter)
local GameStats = require(GameTile.Footer.GameStats)
local GridTileSponsoredFooter = require(GameTile.Footer.GridTileSponsoredFooter)
local RatingWithGenreFooter = require(GameTile.Footer.RatingWithGenreFooter)
local GameTileThumbnailBadges = require(GameTile.Overlays.GameTileThumbnailBadges)
local GameTileIarcRatingIcon = require(GameTile.Overlays.GameTileIarcRatingIcon)
local resolveIarcRatingIcon = require(GameTile.Overlays.resolveIarcRatingIcon)
local sortFriendsByPresenceAndRecencyFactory = require(GameTile.sortFriendsByPresenceAndRecencyFactory)
local OpenCentralOverlayForPlacesList = require(GameTile.OpenCentralOverlayForPlacesList)
local GameTileView = require(GameTile.GameTileView)
local AppExperienceActionRow = require(GameTile.AppExperienceActionRow)
local GameTileConstants = require(GameTile.GameTileConstants)
local OpenSponsoredTooltip = require(GameTile.OpenSponsoredTooltip)
local GameTileTypes = require(GameTile.GameTileTypes)
local useIsHoveredTile = require(GameTile.useIsHoveredTile)
local HoverTileCoordinator = require(GameTile.HoverTileCoordinator)
local getGameTileLayoutData = require(GameTile.getGameTileLayoutData)
local GameTileViewConfig = require(GameTile.GameTileViewConfig)
local useHasInGameFriends = require(GameTile.useHasInGameFriends)
local useInGameUserIds = require(GameTile.useInGameUserIds)

local useValidTileBadges = require(GameTile.Overlays.useValidTileBadges)
local GameTileVideoThumbnail = require(GameTile.GameTileVideoThumbnail)
local VideoEndReason = require(GameTile.Video.Analytics.VideoEndReason)
local GameVideoPlaybackDetector = require(GameTile.Video.GameVideoPlaybackDetector)
local useHasVideoThumbnailSelector = require(GameTile.Video.useHasVideoThumbnailSelector)
local getLayoutDataVideo = require(GameTile.getLayoutDataVideo)
local formatExperienceIcon = require(GameTile.formatExperienceIcon)
local formatExperienceThumbnail = require(GameTile.formatExperienceThumbnail)
local HiddenTileContent = require(GameTile.HiddenGameTile.HiddenTileContent)
local ItemLayoutDataParsingUtils = require(GameTile.ItemLayoutDataParsingUtils)

local parent = GameTile.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local AppBlox = require(parent.AppBlox)
local React = require(parent.React)
local None = React.None
local Roact = require(parent.Roact)
local RoactRodux = require(parent.RoactRodux)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local RoactServices = require(parent.RoactServices).RoactServices
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local VideoUtils = require(parent.VideoUtils)
local t = require(parent.t)
local UIBlox = require(parent.UIBlox)
local SharedFlags = require(parent.SharedFlags)
local FFlagLuaAppGameTileNotInterestedDirectAction = SharedFlags.FFlagLuaAppGameTileNotInterestedDirectAction
local FFlagSignalsNavP3fGameDetails = SharedFlags.FFlagSignalsNavP3fGameDetails

local withStyle = UIBlox.Style.withStyle
local Images = UIBlox.App.ImageSet.Images
local AspectRatioModeEnum = UIBlox.App.Tile.AspectRatioModeEnum
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local useUiModeInfo = require(parent.RobloxAppHooks).useUiModeInfo
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local UiMode = require(parent.RobloxAppEnums).UiMode
local memoize = require(parent.AppCommonLib).memoize
local IntervalPerformanceTracker = require(parent.IntervalPerformanceTracker).IntervalPerformanceTracker
local GameInfosReducer = require(parent.GameInfosRodux).GameInfosReducer
local toLegacyGameInfoModel = require(parent.GameInfosRodux).toLegacyGameInfoModel
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
require(parent.DataHydration)
local GameHydrationReact = require(parent.GameHydrationReact)
local useTokens = require(parent.Foundation).Hooks.useTokens
local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local useOverflowMenuOpen = AppBlox.useOverflowMenuOpen
local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameTileOverflowMenuAction = DiscoveryAnalytics.Events.gameTileOverflowMenuAction
local sponsoredGamesRecordClick = DiscoveryAnalytics.Requests.sponsoredGamesRecordClick

local Responsive = require(parent.Responsive)
local usePreferredInput = Responsive.usePreferredInput
local useTagAsViewportAutoplayCandidate = VideoUtils.useTagAsViewportAutoplayCandidate

local AppLaunchTracker = require(parent.AppLaunchTracker)
local DiscoveryAppLaunchTracker = AppLaunchTracker.DiscoveryAppLaunchTracker

local GetFFlagEnableNavigationPerformanceIntervals = require(parent.SharedFlags).GetFFlagEnableNavigationPerformanceIntervals
local FFlagLuaAppMigrateGameTileHoverFixes = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileHoverFixes

local FFlagLuaAppMigrateGameTileFixConsoleMetadataText = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileFixConsoleMetadataText

local FFlagLuaAppUnifyPlayButtonTile = require(parent.SharedFlags).FFlagLuaAppUnifyPlayButtonTile
local FFlagLuaAppEdpMediaGalleryVideoPreview = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryVideoPreview
local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppGameDetailsAttributionFix = require(parent.SharedFlags).FFlagLuaAppGameDetailsAttributionFix

local FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix = require(parent.SharedFlags).FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix
local FFlagGameTileMigrateOffLegacyPresence = require(parent.SharedFlags).FFlagGameTileMigrateOffLegacyPresence

local useGetOnlineFriendsByUniverseId = if FFlagGameTileMigrateOffLegacyPresence
	then require(parent.FriendsHydrationReact).useGetOnlineFriendsByUniverseId
	else nil

local FFlagLuaAppEnableReportExperience = require(parent.SharedFlags).FFlagLuaAppEnableReportExperience
local FFlagLuaAppNarrowTileHideRating = require(parent.SharedFlags).FFlagLuaAppNarrowTileHideRating
local FFlagLuaAppNarrowTileHidePlayerCount = require(parent.SharedFlags).FFlagLuaAppNarrowTileHidePlayerCount
local FIntLuaAppGameTileVideoDwellTimeInSec = require(parent.SharedFlags).FIntLuaAppGameTileVideoDwellTimeInSec
local FIntLuaAppGameTileVideoVisiblePercent = require(parent.SharedFlags).FIntLuaAppGameTileVideoVisiblePercent
local FFlagLuaAppTileVideoCandidateOnly = require(parent.SharedFlags).FFlagLuaAppTileVideoCandidateOnly
local FFlagLuaAppOneByTwoHoverIdleAutoplay = require(parent.SharedFlags).FFlagLuaAppOneByTwoHoverIdleAutoplay
local FFlagLuaAppVideoTileDisableActivation = require(parent.SharedFlags).FFlagLuaAppVideoTileDisableActivation
local FFlagLuaAppFixHiddenTileVideoCleanup = require(parent.SharedFlags).FFlagLuaAppFixHiddenTileVideoCleanup

local FFlagLuaAppUsePrevalidatedVideoGamePlayability = require(parent.SharedFlags).FFlagLuaAppUsePrevalidatedVideoGamePlayability
local FFlagLuaAppContinueSortInstantPlay = require(parent.SharedFlags).FFlagLuaAppContinueSortInstantPlay

local FFlagLuaAppGameTileExtractGameDetailsCallback = require(parent.SharedFlags).FFlagLuaAppGameTileExtractGameDetailsCallback
local InstantPlayLauncher = require(GameTile.InstantPlayLauncher)
local InstantPlayButton = require(GameTile.InstantPlayButton)
local FFlagLuaAppGenreRatingFooter = require(parent.SharedFlags).FFlagLuaAppGenreRatingFooter

local FFlagLuaAppGameTileSelectionVideoPlayback = require(parent.SharedFlags).FFlagLuaAppGameTileSelectionVideoPlayback

local FFlagLuaAppSuppressVideoDetectorDuringScroll = require(parent.SharedFlags).FFlagLuaAppSuppressVideoDetectorDuringScroll
local FFlagLuaAppHomeThumbnailPrefetch = require(parent.SharedFlags).FFlagLuaAppHomeThumbnailPrefetch
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback

local FFlagLuaAppNonSduiStandardTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiStandardTileIarcRatingIcon

local FFlagLuaAppNonSduiStandardTileSuppressAgeRatingText = require(GameTile.Flags.FFlagLuaAppNonSduiStandardTileSuppressAgeRatingText)
local defineFastInt = game:DefineFastInt("StandardTileIarcFullIconHeight", 68)
local defineFastInt2 = game:DefineFastInt("StandardTileIarcMinimizedIconHeight", 40)
local defineFastInt3 = game:DefineFastInt("StandardTileIarcMobileFullIconHeight", 52)

local defineFastInt4 = game:DefineFastInt("StandardTileIarcMobileMinimizedIconHeight", 34)

local resolveGameTileThumbnailUri =
	if FFlagLuaAppHomeThumbnailPrefetch then require(GameTile.resolveGameTileThumbnailUri) else nil

local VideoPlaybackCoordinator = require(parent.VideoUtils).VideoPlaybackCoordinator

local GameTileContextualActions = require(GameTile.GameTileContextualActions)
local GameTileOverflowMenu = require(GameTile.GameTileOverflowMenu)
local getAvailableGameTileOverflowMenuItems = require(GameTile.getAvailableGameTileOverflowMenuItems)

local v = {}

game:DefineFastInt("LuaAppGameTileHoverDelayMs", 130)

local function getHoverDelay() -- 1 equivalent call inferred from this helper
	return game:GetFastInt("LuaAppGameTileHoverDelayMs") / 1000
end

local v2 = if FFlagLuaAppContinueSortInstantPlay
	then {
		Treatment1 = "SDUI.InstantPlay.Treatment1",
		Treatment2 = "SDUI.InstantPlay.Treatment2",
		Treatment3 = "SDUI.InstantPlay.Treatment3",
	}
	else nil

local v3 = if FFlagLuaAppContinueSortInstantPlay
	then {
		[v2.Treatment1] = true,
		[v2.Treatment2] = true,
		[v2.Treatment3] = true,
	}
	else nil

local v4 = if FFlagLuaAppContinueSortInstantPlay
	then table.freeze({
		isActive = false,
		isTreatment1 = false,
		isTreatment2 = false,
		isTreatment3 = false,
	})
	else nil

local fn = if FFlagLuaAppContinueSortInstantPlay
	then function(flag: boolean?, key: string?)
		local flag2 = flag == true and key ~= nil and v3[key] == true

		if not flag2 then
			return v4
		end

		return {
			isActive = true,
			isTreatment1 = key == v2.Treatment1,
			isTreatment2 = key == v2.Treatment2,
			isTreatment3 = key == v2.Treatment3,
		}
	end
	else nil

local AppGameTile = Roact.PureComponent:extend("AppGameTile")

AppGameTile.validateProps = t.strictInterface({
	entry = t.table,
	reportGameDetailOpened = t.callback,

	reportExperienceLaunched = t.optional(t.callback),
	Size = t.optional(t.union(t.UDim2, t.table)),
	ZIndex = t.optional(t.number),
	useHoverTile = t.optional(t.boolean),
	hasBackground = t.boolean,
	useGridTile = t.boolean,
	playerCountStyle = t.optional(t.string),
	isSponsoredFooterAllowed = t.optional(t.boolean),
	isSponsoredRatingFooterAllowed = t.optional(t.boolean),
	useExperienceTileMetadata = t.boolean,
	hideGameStats = t.optional(t.boolean),
	gameTileLayoutType = t.optional(t.string),
	topicId = t.optional(t.string),
	playButtonStyle = t.optional(t.string),
	onGuiStateChanged = t.optional(t.callback),
	isDisabled = t.optional(t.boolean),
	onActivated = t.optional(t.callback),
	onSelectionGained = if FFlagLuaAppGameTileSelectionVideoPlayback then t.callback else t.optional(t.callback),
	onSelectionLost = if FFlagLuaAppGameTileSelectionVideoPlayback then t.callback else t.optional(t.callback),
	friendFooterEnabled = t.optional(t.boolean),
	index = t.optional(t.number),
	layoutOrder = t.optional(t.number),
	source = t.optional(t.string),
	referralSource = t.optional(t.string),
	onPeekViewClosed = t.optional(t.callback),
	rowNum = t.optional(t.number),
	showFriendActivity = t.boolean,
	contentTextLineCount = t.optional(t.number),
	metadataTextLineCount = t.optional(t.number),
	thumbnailAspectRatioOverride = t.optional(t.string),
	impressionsTag = t.optional(t.string),
	launchExperienceEventContext = t.optional(t.string),
	navigateToGameDetails = t.callback,
	isContained = t.optional(t.boolean),
	hideTitle = t.optional(t.boolean),
	hideMetadata = t.optional(t.boolean),
	textSizeOffset = t.optional(t.number),
	foundationTokens = t.optional(t.table),
	videoAnalytics = t.optional(t.table),
	hasPrevalidatedVideoGamePlayability =
		if FFlagLuaAppUsePrevalidatedVideoGamePlayability then t.optional(t.boolean) else nil,

	videoPlaybackContext = t.optional(t.table),
	SelectionOrder = t.optional(t.number),
	enableExplicitFeedback = t.optional(t.boolean),
	setGameHidden = t.optional(t.callback),
	appPage = t.optional(t.string),
	isHidden = t.optional(t.boolean),
	isNarrowScreenXSmall = t.optional(t.boolean),

	sponsoredUserCohort = t.optional(t.string),
	enableSponsoredFeedback = t.optional(t.boolean),
	availableMenuItems = t.optional(t.table),
	enableReportAd = t.optional(t.boolean),
	enableReportExperience = if FFlagLuaAppEnableReportExperience then t.optional(t.boolean) else nil,
	compactMetadataFormat = t.optional(t.boolean),
	hideRating = if FFlagLuaAppNarrowTileHideRating then t.optional(t.boolean) else nil,
	hidePlayerCount = if FFlagLuaAppNarrowTileHidePlayerCount then t.optional(t.boolean) else nil,

	game = t.optional(t.table),
	universeId = t.string,
	navigationUniverseId = t.optional(t.string),
	name = t.optional(t.string),
	friendActivityTitle = t.optional(t.string),
	friendVisitedString = t.optional(t.string),
	imageThumbnail = t.string,
	wideThumbnail = t.optional(t.string),
	videoThumbnail = t.optional(t.string),
	videoAccessContext = if FFlagLuaAppHomeMomentVideoFallback then t.optional(t.string) else nil,
	friendVisits = t.table,
	hidePlayButton = t.boolean,
	footerLayoutData = t.optional(t.table),

	openContextualMenu = t.callback,
	openSponsoredTooltip = t.callback,

	networking = t.callback,

	hoverRef = t.table,
	isHoverSupported = t.optional(t.boolean),
	isHovered = t.optional(t.boolean),
	gameIconUrl = t.optional(t.string),
	isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback then t.boolean else nil,
	isVideoPlaying = t.boolean,
	tileBadges = t.optional(t.table),
	users = t.optional(t.table),
	inGameUsersByGame = t.optional(t.table),
	hasInGameFriends = t.boolean,
	inGameUserIds = if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then t.table else nil,
	badgeOverride = t.optional(t.table),
	forceHideAgeRatings = t.optional(t.boolean),
	onGameTileActivated = if FFlagLuaAppGameDetailsAttributionFix then t.optional(t.callback) else nil,
	recordSponsoredGameClick = if FFlagLuaAppGameDetailsAttributionFix then t.optional(t.callback) else nil,
	overflowMenuOpen = t.optional(t.boolean),
	hoverKey = t.optional(t.string),
	triggerFeedback = t.callback,
	videoPlaybackDetector = t.optional(t.table),
	enableInstantPlay = if FFlagLuaAppContinueSortInstantPlay then t.optional(t.boolean) else nil,
	instantPlayTreatment = if FFlagLuaAppContinueSortInstantPlay then t.optional(t.string) else nil,
	isTouchPreferredInput = if FFlagLuaAppContinueSortInstantPlay then t.optional(t.boolean) else nil,
	isHoldToPlayEnabled = if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then t.optional(t.boolean) else nil,
	isCompact = if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then t.optional(t.boolean) else nil,
})

local Narrow = GameTileTypes.GameTileLayoutType.Narrow
AppGameTile.defaultProps = {
	useHoverTile = false,
	hasBackground = false,
	useExperienceTileMetadata = false,
	useGridTile = false,
	thumbnailAspectRatioOverride = AspectRatioModeEnum.Square,
	gameTileLayoutType = Narrow,
	contentTextLineCount = GameTileConstants.TileTextLines[Narrow].titleTextLines,
	hideGameStats = false,
}

function AppGameTile:init()
	if DiscoveryAppLaunchTracker.isEnabled() and DiscoveryAppLaunchTracker.default then
		DiscoveryAppLaunchTracker.default:trackTileInit()
	end

	self.state = {
		isHovered = false,
		canDisplayFriendFooter = false,
		isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback then nil else false,
		instantPlayRequested = if FFlagLuaAppContinueSortInstantPlay then false else nil,
	}

	self.gameInfoSubscription = GameHydrationReact.subscribeGameInfo({
		universeId = self.props.entry.universeId,
		onChange = function(p)
			self:setState({
				gameInfo = p.gameInfo or None,
				storeVotes = p.votes or None,
			})
		end,
	})

	function self.onMenuOpenChanged(flag: boolean, availableMenuItems: string?)
		local v = {
			universeId = self.props.universeId,
			sortId = self.props.topicId,
			actionType = flag and "GameTileOverflowMenuClosed" or "GameTileOverflowMenuOpened",
			availableMenuItems = availableMenuItems,
		}

		gameTileOverflowMenuAction(v, self.props.appPage or "Unknown")
	end

	function self.onTouchLongPress()
		if next(self.props.availableMenuItems) ~= nil then
			if self.props.triggerFeedback and not self.props.overflowMenuOpen then
				local v = {
					universeId = self.props.universeId,
					sortId = self.props.topicId,
				}

				self.props.triggerFeedback("TileLongPress", "Press", self.props.appPage or "Unknown", v)
			end
			getOverflowMenuSignalStore().openMenu(self.props.hoverKey)
			local keys = {}
			for key, _ in self.props.availableMenuItems do
				table.insert(keys, key)
			end

			self.onMenuOpenChanged(false, table.concat(keys, ","))
		end
	end

	if FFlagLuaAppContinueSortInstantPlay then
		self.reportExperienceLaunched = function(...)
			if FFlagLuaAppGameDetailsAttributionFix then
				self.props.recordSponsoredGameClick()
			else
				self.recordSponsoredGameClick()
			end

			if self.props.isHovered then
				HoverTileCoordinator.default:reset()
			end

			if self.props.reportExperienceLaunched then
				self.props.reportExperienceLaunched(...)
			end

			if self.props.videoPlaybackContext and self.props.videoPlaybackContext.videoPlaybackCoordinator then
				self.props.videoPlaybackContext.videoPlaybackCoordinator:reset(
					VideoEndReason.ExperienceLaunched,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			else
				VideoPlaybackCoordinator.default:reset(
					VideoEndReason.ExperienceLaunched,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			end
		end
	else
		self.reportExperienceLaunched = nil
	end

	if FFlagLuaAppContinueSortInstantPlay then
		self.reportExperienceLaunchedFromInstantPlay = function(p: string?)
			self.reportExperienceLaunched(
				self.props.entry,
				self.props.referralSource,
				"ExperienceTile",
				DiscoveryAnalytics.Constants.Context.InstantPlay,
				self.props.index,
				p
			)
		end
	else
		self.reportExperienceLaunchedFromInstantPlay = nil
	end

	if FFlagLuaAppContinueSortInstantPlay then
		self.reportExperienceLaunchedFromActionBar = self.reportExperienceLaunched
	else
		self.reportExperienceLaunchedFromActionBar = function(...)
			if FFlagLuaAppGameDetailsAttributionFix then
				self.props.recordSponsoredGameClick()
			else
				self.recordSponsoredGameClick()
			end

			if self.props.isHovered then
				HoverTileCoordinator.default:reset()
			end

			if self.props.reportExperienceLaunched then
				self.props.reportExperienceLaunched(...)
			end

			if self.props.videoPlaybackContext and self.props.videoPlaybackContext.videoPlaybackCoordinator then
				self.props.videoPlaybackContext.videoPlaybackCoordinator:reset(
					VideoEndReason.ExperienceLaunched,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			else
				VideoPlaybackCoordinator.default:reset(
					VideoEndReason.ExperienceLaunched,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			end
		end
	end

	function self.renderAppExperienceActionRow(_)
		return Roact.createElement(AppExperienceActionRow, {
			universeId = self.props.navigationUniverseId,
			referralSource = self.props.referralSource,
			launchSource = "ExperienceTile",
			reportExperienceLaunched = self.reportExperienceLaunchedFromActionBar,
			openGameDetails = if FFlagLuaAppGameTileExtractGameDetailsCallback then self.onGameDetailsActivated
				elseif FFlagLuaAppGameDetailsAttributionFix then function()
					self.props.onGameTileActivated(self.isMounted)
				end
				else self.onActivated,
			entry = self.props.entry,
			launchExperienceEventContext = self.props.launchExperienceEventContext,
			horizontalPadding = if self.props.useGridTile then 0 else nil,
			index = self.props.index,
			isUnifiedGameTileEnabled = if FFlagLuaAppUnifyPlayButtonTile then true else nil,
			placeIdOverride = self.props.entry.placeIdOverride,
			launchDataOverride = self.props.entry.launchDataOverride,
		})
	end

	if FFlagLuaAppContinueSortInstantPlay then
		self.onInstantPlayActivated = function()
			if fn(self.props.enableInstantPlay, self.props.instantPlayTreatment).isActive then
				self:setState({ instantPlayRequested = true })
			end
		end
	else
		self.onInstantPlayActivated = nil
	end

	if FFlagLuaAppContinueSortInstantPlay then
		self.onInstantPlayAttemptCompleted = function()
			self:setState({ instantPlayRequested = false })
		end
	else
		self.onInstantPlayAttemptCompleted = nil
	end

	function self.onHoverChanged(isHovered)
		if isHovered and self.props.triggerFeedback then
			self.props.triggerFeedback("Default", "Hover")
		end

		self:setState({ isHovered = isHovered })
	end

	self.gameTileRef = Roact.createRef()

	function self.getTilePosition()
		if self.gameTileRef.current then
			return self.gameTileRef.current.AbsolutePosition
		end
		return nil
	end

	function self.getTileSize()
		if self.gameTileRef.current then
			return self.gameTileRef.current.AbsoluteSize
		end
		return nil
	end

	if FFlagLuaAppGameDetailsAttributionFix then
		self.recordSponsoredGameClick = nil
	else
		self.recordSponsoredGameClick = function()
			local networking = self.props.networking
			local entry = self.props.entry
			local isSponsored = entry.isSponsored
			if isSponsored then
				sponsoredGamesRecordClick(networking, entry.adId)
			end
		end
	end

	if FFlagLuaAppGameDetailsAttributionFix then
		self.onActivated = nil
	else
		self.onActivated = function()
			if self.props.isHovered then
				HoverTileCoordinator.default:reset()
			end

			if self.props.videoPlaybackContext and self.props.videoPlaybackContext.videoPlaybackCoordinator then
				self.props.videoPlaybackContext.videoPlaybackCoordinator:reset(
					VideoEndReason.TileClicked,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			else
				VideoPlaybackCoordinator.default:reset(
					VideoEndReason.TileClicked,
					nil,
					self.props.navigationUniverseId,
					nil
				)
			end

			if self.isMounted then
				if self.props.onActivated then
					self.props.onActivated()
				end
				local navigationUniverseId = self.props.navigationUniverseId
				local v = {
					source = self.props.source,
					index = self.props.index,
					referralSource = self.props.referralSource,
					onPeekViewClosed = self.props.onPeekViewClosed,
					placeIdOverride = self.props.entry.placeIdOverride,
					experienceJoinData = {
						launchData =
							if self.props.entry.launchDataOverride then self.props.entry.launchDataOverride else nil,

						tileType = self.props.entry.tileType or GameCollectionItemTypes.GameCollectionItemType.GameTile,
						nativeAdData = self.props.entry.adId,
					},
				}

				if GetFFlagEnableNavigationPerformanceIntervals() then
					IntervalPerformanceTracker:startTracking("AppGameTile_to_GameDetail", 2)
				end
				self.props.navigateToGameDetails(navigationUniverseId, v)

				local index = self.props.index
				local reportGameDetailOpened = self.props.reportGameDetailOpened
				reportGameDetailOpened(index, navigationUniverseId)

				self.recordSponsoredGameClick()
			end
		end
	end

	if FFlagLuaAppGameDetailsAttributionFix then
		self.onGameDetailsActivated = function()
			self.props.onGameTileActivated(self.isMounted)
		end
	else
		self.onGameDetailsActivated = self.onActivated
	end

	function self.onFriendFooterActivated()
		if self.isMounted then
			local gameInfo = self.state.gameInfo
			local Game = self.props.game or (if gameInfo then toLegacyGameInfoModel(gameInfo) else nil)
			local tileSize = self.getTileSize()
			self.props.openContextualMenu(Game, tileSize, self.getTilePosition())
		end
	end

	function self.onActivateSponsoredTooltip()
		if self.isMounted then
			self.props.openSponsoredTooltip(Responsive.GetInputModeStore(false).getLastInputType(false))
		end
	end

	function self.loadWideThumbnail()
		local wideThumbnail = self.props.wideThumbnail
		if wideThumbnail ~= nil then
			task.spawn(function()
				ContentProvider:PreloadAsync({ wideThumbnail })
			end)
		end
	end

	function self.getVisitedFriends()
		local visitedFriends = {}

		local friendVisits = self.props.friendVisits
		for i = 1, #friendVisits do
			local friendVisit = friendVisits[i]
			local userId = tostring(friendVisit.userId)
			if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
				table.insert(visitedFriends, userId)
			elseif self.props.users and self.props.users[userId] then
				local user = self.props.users[userId]
				table.insert(visitedFriends, {
					userId = userId,
					displayName = user.displayName,
				})
			end
		end

		return visitedFriends
	end

	self.getSortedFriends = memoize(function(dict, items)
		if not dict or not items then
			return {}
		end

		local result = {}
		for _, item in pairs(items) do
			local entry = dict[item]
			if entry and entry.isFriend then
				table.insert(result, {
					userId = entry.id,
					displayName = entry.displayName,
				})
			end
		end

		local comparator = sortFriendsByPresenceAndRecencyFactory("displayName")
		table.sort(result, comparator)

		return result
	end)

	function self.onSelectionGained()
		if not FFlagLuaAppGameTileSelectionVideoPlayback then
			self:setState({ isSelected = true })
		end

		if self.props.onSelectionGained or FFlagLuaAppGameTileSelectionVideoPlayback then
			self.props.onSelectionGained(self.props.entry, self.props.index, self.props.navigationUniverseId)
		end
	end
	function self.onSelectionLost()
		if not FFlagLuaAppGameTileSelectionVideoPlayback then
			self:setState({ isSelected = false })
		end

		if self.props.onSelectionLost or FFlagLuaAppGameTileSelectionVideoPlayback then
			self.props.onSelectionLost()
		end
	end
end

local function getTextLiteralForTextFooter(footerLayoutData) -- 1 equivalent call inferred from this helper
	if footerLayoutData == nil then
		return nil
	end
	if footerLayoutData.type ~= "TextLabel" then
		return nil
	end
	local text = footerLayoutData.text
	if text == nil then
		return nil
	end
	return text.textLiteral
end

local fn2
if FFlagLuaAppGenreRatingFooter then
	fn2 = function(footerLayoutData)
		if footerLayoutData == nil then
			return nil
		end
		if footerLayoutData.type ~= "RatingWithGenre" then
			return nil
		end
		local genre = footerLayoutData.genre
		if genre == nil then
			return nil
		end
		return genre.textLiteral
	end
end

function AppGameTile:renderGridTilesFooter(hasIarcRatingIcon: boolean?)
	local v
	if FFlagLuaAppContinueSortInstantPlay then
		v = fn(self.props.enableInstantPlay, self.props.instantPlayTreatment)
	end

	if FFlagLuaAppContinueSortInstantPlay and (v.isTreatment2 or v.isTreatment3) then
		return React.createElement(InstantPlayButton, {
			onActivated = self.onInstantPlayActivated,
			showIcon = v.isTreatment2,
			showText = v.isTreatment3,
		})
	end

	local useHoverTile = self.props.useHoverTile or self.props.useExperienceTileMetadata

	local friendFooterEnabled = self.props.friendFooterEnabled
	local hasInGameFriends = self.props.hasInGameFriends
	local inGameUserIds = if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then self.props.inGameUserIds else nil

	local users = self.props.users
	local inGameUsersByGame = self.props.inGameUsersByGame

	local sortedFriends
	if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
		sortedFriends = nil
	else
		sortedFriends = self.getSortedFriends(users, inGameUsersByGame)
	end
	local v5 = friendFooterEnabled
	if v5 then
		if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
			v5 = inGameUserIds and #inGameUserIds > 0
		else
			v5 = hasInGameFriends
		end
	end
	local hasFriendVisits = self.props.friendVisits and #self.props.friendVisits > 0

	local text = getTextLiteralForTextFooter(self.props.footerLayoutData) -- inferred equivalent call
	local genreText
	if FFlagLuaAppGenreRatingFooter then
		genreText = fn2(self.props.footerLayoutData)
	end

	local flag = false
	local gameAgeDisplayName

	if
		not (
			self.props.hidePlayButton
			or self.props.forceHideAgeRatings
			or FFlagLuaAppNonSduiStandardTileSuppressAgeRatingText and hasIarcRatingIcon
		)
	then
		local gameInfo = self.state.gameInfo
		local gameMinimumAge = gameInfo and gameInfo.gameMinimumAge or 0
		local gameAgeDisplayName2 = gameInfo and gameInfo.gameAgeDisplayName or ""
		gameAgeDisplayName = if gameMinimumAge ~= 0 and gameAgeDisplayName2 ~= "" then gameAgeDisplayName2 else nil
	end

	if
		(
			self.props.isHovered
			or (if FFlagLuaAppGameTileSelectionVideoPlayback then self.props.isSelected else self.state.isSelected)
		)
		and gameAgeDisplayName
		and not self.props.hidePlayButton
	then
		text = gameAgeDisplayName
		flag = true
	end

	local flag2 = text ~= nil
	local v6
	if FFlagLuaAppGenreRatingFooter then
		v6 = genreText ~= nil
	end

	local entry = self.props.entry
	local isShowSponsoredLabel = entry.isSponsored
		and (
			entry.isShowSponsoredLabel
			or self.props.isSponsoredFooterAllowed
			or self.props.isSponsoredRatingFooterAllowed
		)

	if
		FFlagLuaAppMigrateGameTileFixConsoleMetadataText
		and self.props.gameTileLayoutType == GameTileTypes.GameTileLayoutType.Narrow
		and self.props.useExperienceTileMetadata
		and (isShowSponsoredLabel or flag2 or FFlagLuaAppGenreRatingFooter and v6)
		or self.props.compactMetadataFormat
	then
		useHoverTile = false
	end

	local storeVotes = self.state.storeVotes
	local upVotes = if storeVotes then storeVotes.upVotes else 0
	local downVotes = if storeVotes then storeVotes.downVotes else 0

	local gameStatsElement = Roact.createElement(GameStats, {
		stats = {
			totalUpVotes = upVotes,
			totalDownVotes = downVotes,
			playerCount = if self.props.playerCountStyle == GameTileConstants.PlayerCountStyleValues.Footer
				then self.props.entry.playerCount
				else nil,
		},

		isGridTile = self.props.useGridTile,
		hideGameStats = self.props.hideGameStats,
		useLargerFont = useHoverTile,
		isUnifiedGameTile = true,
		gameTileLayoutType = self.props.gameTileLayoutType,
		compactMetadataFormat = self.props.compactMetadataFormat,
		hideRating = if FFlagLuaAppNarrowTileHideRating then self.props.hideRating else nil,
		hidePlayerCount = if FFlagLuaAppNarrowTileHidePlayerCount then self.props.hidePlayerCount else nil,
	})

	if self.props.hideMetadata then
		if self.props.isHovered then
			if isShowSponsoredLabel then
				return React.createElement(GridTileSponsoredFooter, {
					useLargerFont = useHoverTile,
					onActivateSponsoredTooltip = self.onActivateSponsoredTooltip,
					isUnifiedGameTile = true,
					gameTileLayoutType = self.props.gameTileLayoutType,
					isNarrowScreenXSmall = self.props.isNarrowScreenXSmall,
					enableSponsoredFeedback = self.props.enableSponsoredFeedback,
					isSponsoredRatingFooterAllowed = self.props.isSponsoredRatingFooterAllowed,
					gameStatsElement = gameStatsElement,
				})
			end
			if flag then
				return React.createElement(GridTileTextFooter, {
					text = text,
					useLargerFont = useHoverTile,
					isUnifiedGameTile = true,
				})
			end
		end

		return nil
	end

	if isShowSponsoredLabel then
		return (React.createElement(GridTileSponsoredFooter, {
			useLargerFont = useHoverTile,
			onActivateSponsoredTooltip = self.onActivateSponsoredTooltip,
			isUnifiedGameTile = true,
			gameTileLayoutType = self.props.gameTileLayoutType,
			isNarrowScreenXSmall = self.props.isNarrowScreenXSmall,
			enableSponsoredFeedback = self.props.enableSponsoredFeedback,
			isSponsoredRatingFooterAllowed = self.props.isSponsoredRatingFooterAllowed,
			gameStatsElement = gameStatsElement,
		}))
	elseif FFlagLuaAppGenreRatingFooter and v6 and not flag then
		return (React.createElement(RatingWithGenreFooter, {
			useLargerFont = useHoverTile,
			totalUpVotes = upVotes,
			totalDownVotes = downVotes,
			genreText = genreText,
			isUnifiedGameTile = true,
		}))
	elseif flag2 then
		return (React.createElement(GridTileTextFooter, {
			text = text,
			useLargerFont = useHoverTile,
			isUnifiedGameTile = true,
		}))
	elseif v5 then
		return if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix
			then Roact.createElement(GridTileFriendFooter, {
				showOnlineBorder = false,
				useLargerFont = useHoverTile,
				friendUserIds = inGameUserIds,
				onFriendFooterActivated = self.onFriendFooterActivated,
			})
			else Roact.createElement(GridTileFriendFooter, {
				showOnlineBorder = false,
				friends = sortedFriends,
				useLargerFont = useHoverTile,
			})
	elseif self.props.friendVisitedString then
		return (Roact.createElement(GridTileIconTextFooter, {
			icon = Images["icons/menu/recent"],
			text = self.props.friendVisitedString,

			iconSize = if useHoverTile then 32 else 24,
			useLargerFont = useHoverTile,
		}))
	elseif hasFriendVisits then
		return if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix
			then Roact.createElement(GridTileFriendFooter, {
				showOnlineBorder = false,
				friendUserIds = self.getVisitedFriends(),
				useLargerFont = useHoverTile,
			})
			else Roact.createElement(GridTileFriendFooter, {
				showOnlineBorder = false,
				friends = self.getVisitedFriends(),
				useLargerFont = useHoverTile,
			})
	end
	return gameStatsElement
end

function AppGameTile:renderContent(reducedMotion, p, foundationTokens)
	local size = self.props.Size or UDim2.fromScale(1, 1)
	local imageThumbnail = self.props.imageThumbnail
	local onGameTileActivated = self.props.onGameTileActivated

	local v
	if FFlagLuaAppContinueSortInstantPlay then
		v = fn(self.props.enableInstantPlay, self.props.instantPlayTreatment)
	end

	local hasIarcRatingIcon
	if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then
		hasIarcRatingIcon = not self.props.isHidden
			and (
				not (not self.props.isHovered or self.props.hidePlayButton)
				or (if FFlagLuaAppGameTileSelectionVideoPlayback then self.props.isSelected else self.state.isSelected)
					and self.props.isHoldToPlayEnabled == true
			)
			and resolveIarcRatingIcon(self.state.gameInfo) ~= nil
	end

	local v5 = (
		self.props.playerCountStyle == GameTileConstants.PlayerCountStyleValues.Always
		or self.props.isHovered and self.props.playerCountStyle == GameTileConstants.PlayerCountStyleValues.Hover
	)
		and not hasIarcRatingIcon

	local imageAspectRatio = GameTileViewConfig.getImageAspectRatio(self.props.gameTileLayoutType)

	local hasIarcRatingIcon2
	if FFlagLuaAppNonSduiStandardTileSuppressAgeRatingText then
		hasIarcRatingIcon2 = hasIarcRatingIcon
	end

	local gridTilesFooter = self:renderGridTilesFooter(hasIarcRatingIcon2)
	local name
	if self.props.hideTitle then
		name = nil
	else
		name = self.props.name or self.state.gameInfo and self.state.gameInfo.name or ""
	end

	local socialFeaturePill
	if v5 then
		socialFeaturePill = React.createElement(GameStats, {
			stats = {
				playerCount = self.props.entry.playerCount,
				displayConcurrentUsersPill = true,
			},
		})
	end

	local playButtonHeight = GameTileViewConfig.getElementSizes(
		p.Tokens,
		self.props.textSizeOffset,
		self.props.contentTextLineCount,
		self.props.foundationTokens,
		true
	).playButtonHeight

	local thumbnailComponent = if self.props.isHidden
		then React.createElement(HiddenTileContent, {
			appPage = self.props.appPage,
			collectionId = self.props.topicId,
			setGameHidden = self.props.setGameHidden,
			universeId = self.props.universeId,
			parentRef = self.props.hoverRef,
			isSponsored = self.props.entry.isSponsored,
		})
		elseif self.props.videoThumbnail then React.createElement(GameTileVideoThumbnail, {
			video = self.props.videoThumbnail,
			accessContext = if FFlagLuaAppHomeMomentVideoFallback then self.props.videoAccessContext else nil,
			image = imageThumbnail,
			playing = self.props.isVideoPlaying,
			looped = true,
			Size = UDim2.fromScale(1, 1),
			isTileContained = self.props.isContained,
			cornerRadius = p.Tokens.Size.Size_200,
			ZIndex = -2,
			onActivated = if FFlagLuaAppVideoTileDisableActivation then nil
				elseif FFlagLuaAppContinueSortInstantPlay and v.isTreatment1
				then self.onInstantPlayActivated
				elseif FFlagLuaAppEdpMediaGalleryFullScreen
				then (if FFlagLuaAppGameTileExtractGameDetailsCallback then self.onGameDetailsActivated elseif FFlagLuaAppGameDetailsAttributionFix then function()
					onGameTileActivated(self.isMounted)
				end else self.onActivated)
				else nil,

			itemIndex = self.props.index,
			videoAnalytics = self.props.videoAnalytics,
			universeId = self.props.universeId,
			videoPlaybackCoordinator = if self.props.videoPlaybackContext
				then self.props.videoPlaybackContext.videoPlaybackCoordinator
				else nil,
		})
		else nil

	local existing
	if self.props.tileBadges then
		existing = Roact.createFragment({
			SocialFeaturePill = socialFeaturePill,
			Badge = React.createElement(GameTileThumbnailBadges, {
				tileBadgesByPosition = self.props.tileBadges,
			}),
		})
	else
		existing = socialFeaturePill
	end

	if hasIarcRatingIcon then
		local scale = foundationTokens.Config.UI.Scale

		local fullIconHeight = (if self.props.isCompact then defineFastInt3 else defineFastInt) * scale

		local minimizedIconHeight = (if self.props.isCompact then defineFastInt4 else defineFastInt2) * scale

		local joined
		if self.props.tileBadges then
			joined = Cryo.Dictionary.join(self.props.tileBadges, {
				[GameTileConstants.TileBadgePositionValues.ImageBottomRight] = Cryo.None,
			})
		end

		existing = Roact.createFragment({
			SocialFeaturePill = socialFeaturePill,
			Badge = if joined and next(joined) ~= nil
				then React.createElement(GameTileThumbnailBadges, { tileBadgesByPosition = joined })
				else nil,

			IarcRatingIcon = React.createElement(GameTileIarcRatingIcon, {
				gameInfo = self.state.gameInfo,
				fullIconHeight = fullIconHeight,
				minimizedIconHeight = minimizedIconHeight,
			}),
		})
	end

	if FFlagLuaAppContinueSortInstantPlay and v.isTreatment1 and not self.props.isHidden then
		local playOverlay = React.createElement(Foundation.View, {
			tag = "align-x-center align-y-center anchor-bottom-left size-600-600 radius-medium",
			backgroundStyle = foundationTokens.Color.Extended.Black.Black_70,
			Position = UDim2.new(0, foundationTokens.Padding.XSmall, 1, -foundationTokens.Padding.XSmall),
		}, {
			Icon = React.createElement(Foundation.Icon, {
				name = Foundation.Enums.IconName.PlaySmall,
				size = Foundation.Enums.IconSize.Small,
				style = foundationTokens.Color.Extended.White.White_100,
			}),
		})

		if existing then
			existing = Roact.createFragment({
				Existing = existing,
				PlayOverlay = playOverlay,
			})
		else
			existing = playOverlay
		end
	end

	local flag = false
	local isHidden = self.props.isHidden
	local overflowMenu

	if next(self.props.availableMenuItems) ~= nil then
		local flag2 = false

		if not self.props.isHovered and not self.props.overflowMenuOpen then
			local isSelected
			if FFlagLuaAppGameTileSelectionVideoPlayback then
				isSelected = self.props.isSelected
			else
				isSelected = self.state.isSelected
			end
			if not isSelected then
				flag2 = true
			end
		end
		if not flag2 and not isHidden then
			overflowMenu = React.createElement(
				if FFlagLuaAppGameTileNotInterestedDirectAction then GameTileContextualActions else GameTileOverflowMenu,
				{
					isHovered = self.props.isHovered,
					isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback
						then self.props.isSelected
						else self.state.isSelected,
					universeId = self.props.universeId,
					placeId = self.props.entry.placeId,
					collectionId = self.props.topicId,
					appPage = self.props.appPage,
					setGameHidden = self.props.setGameHidden,
					menuKey = self.props.hoverKey,
					menuOpen = self.props.overflowMenuOpen,
					onMenuOpenChanged = self.onMenuOpenChanged,
					parentRef = self.props.hoverRef,
					isSponsored = self.props.entry.isSponsored,
					payerName = self.props.entry.payerName,
					sponsoredUserCohort = self.props.sponsoredUserCohort,
					adId = self.props.entry.adId,
					availableMenuItems = self.props.availableMenuItems,
					onGameDetailsActivated =
						if FFlagLuaAppContinueSortInstantPlay and v.isActive then self.onGameDetailsActivated else nil,
				}
			)

			flag = true
		end
	end

	if not flag then
		overflowMenu = nil
	end

	return React.createElement("Frame", {
		Size = size,
		ZIndex = self.props.ZIndex,
		BackgroundTransparency = 1,
		LayoutOrder = self.props.layoutOrder,
		ref = self.gameTileRef,
	}, {
		Tile = React.createElement(GameTileView, {
			SelectionOrder = self.props.SelectionOrder,
			Selectable = not isHidden,
			hoverPadding = if not FFlagLuaAppMigrateGameTileHoverFixes and not self.props.useGridTile
				then p.Tokens.Size.Size_200
				else nil,

			numLinesForTitle = self.props.contentTextLineCount,
			numLinesForMetadata = self.props.metadataTextLineCount,
			imageAspectRatio = imageAspectRatio,
			isContained = self.props.isContained,
			containmentSidePadding = GameTileViewConfig.getContainmentSidePadding(
				p.Tokens,
				self.props.gameTileLayoutType,
				self.props.foundationTokens
			),
			Size = UDim2.fromScale(1, 1),
			image = imageThumbnail,
			thumbnailComponent = thumbnailComponent,
			title = if isHidden then nil else name,
			isDisabled = if isHidden then true else self.props.isDisabled,
			onActivated = if FFlagLuaAppContinueSortInstantPlay and v.isTreatment1 and not isHidden
				then self.onInstantPlayActivated
				elseif FFlagLuaAppGameTileExtractGameDetailsCallback
				then (if not isHidden then self.onGameDetailsActivated else self.onActivated)
				elseif FFlagLuaAppGameDetailsAttributionFix and not isHidden then function()
					onGameTileActivated(self.isMounted)
				end
				else self.onActivated,
			onGuiStateChanged = self.props.onGuiStateChanged,
			onSelectionGained = self.onSelectionGained,
			onSelectionLost = self.onSelectionLost,
			onTouchLongPress = if not isHidden then self.onTouchLongPress else nil,
			onMetadataActivated = if FFlagLuaAppContinueSortInstantPlay and v.isTreatment1 and not isHidden
				then self.onGameDetailsActivated
				else nil,

			reducedMotion = reducedMotion,
			isHovered = not isHidden and self.props.isHovered,
			forwardRef = self.props.hoverRef,
			hidePlayButton = if isHidden then true else self.props.hidePlayButton,
			hoverActionRow = if not (self.props.hidePlayButton or isHidden or FFlagLuaAppContinueSortInstantPlay and v.isActive)
				then React.createElement(AppExperienceActionRow, {
					universeId = self.props.navigationUniverseId,
					referralSource = self.props.referralSource,
					launchSource = "ExperienceTile",
					reportExperienceLaunched = self.reportExperienceLaunchedFromActionBar,
					openGameDetails = if FFlagLuaAppGameTileExtractGameDetailsCallback
						then self.onGameDetailsActivated
						elseif FFlagLuaAppGameDetailsAttributionFix then function()
							onGameTileActivated(self.isMounted)
						end
						else self.onActivated,
					entry = self.props.entry,
					launchExperienceEventContext = self.props.launchExperienceEventContext,
					fetchDelayInSeconds = getHoverDelay(), -- inferred equivalent call
					index = self.props.index,
					horizontalPadding = 0,
					verticalPadding = 0,
					height = playButtonHeight,
					showButtonText = imageAspectRatio > 1,
					isUnifiedGameTileEnabled = if FFlagLuaAppUnifyPlayButtonTile then true else nil,
					placeIdOverride = self.props.entry.placeIdOverride,
					launchDataOverride = self.props.entry.launchDataOverride,
				})
				else nil,

			thumbnailOverlay = if isHidden then nil else existing,
			overflowMenu = overflowMenu,
			footerMetadata = if isHidden then nil else gridTilesFooter,
			isUnifiedGameTile = true,
			textSizeOffset = self.props.textSizeOffset,
			hideMetadata = self.props.hideMetadata,
			isTouchPreferredInput = if FFlagLuaAppContinueSortInstantPlay then self.props.isTouchPreferredInput else nil,
		}),

		VideoPlaybackDetector = self.props.videoPlaybackDetector,
		InstantPlayLauncher = if FFlagLuaAppContinueSortInstantPlay and v.isActive and self.state.instantPlayRequested
			then React.createElement(InstantPlayLauncher, {
				universeId = self.props.navigationUniverseId,
				referralSource = self.props.referralSource,
				eventContext = DiscoveryAnalytics.Constants.Context.InstantPlay,
				launchSource = "ExperienceTile",
				launchData = self.props.entry.launchDataOverride,
				placeId = self.props.entry.placeIdOverride,
				reportExperienceLaunched = self.reportExperienceLaunchedFromInstantPlay,
				openGameDetails = self.onGameDetailsActivated,
				onLaunchAttemptCompleted = self.onInstantPlayAttemptCompleted,
			})
			else nil,
	})
end

function AppGameTile:render()
	if DiscoveryAppLaunchTracker.isEnabled() and DiscoveryAppLaunchTracker.default then
		DiscoveryAppLaunchTracker.default:trackTileRender()
	end

	if self.props.game == nil then
		return nil
	end

	return withStyle(function(p)
		local reducedMotion = p.Settings.ReducedMotion
		return self:renderContent(reducedMotion, p, self.props.foundationTokens)
	end)
end

function AppGameTile:didMount()
	self.isMounted = true
	ImpressionsTagUtility.AddTag(self.gameTileRef, self.props.impressionsTag, self.props.index)

	if not self.props.useGridTile and self.props.friendFooterEnabled and self.props.hasInGameFriends then
		self:setState({ canDisplayFriendFooter = true })
	end

	if self.props.useGridTile then
		self.loadWideThumbnail()
	end
end

function AppGameTile:willUnmount()
	self.isMounted = false
	ImpressionsTagUtility.RemoveTag(self.gameTileRef, self.props.impressionsTag, self.props.index)
	self.gameInfoSubscription.dispose()
end

function AppGameTile:didUpdate(data)
	self.gameInfoSubscription.update(self.props.entry.universeId)

	if data.impressionsTag ~= self.props.impressionsTag or data.index ~= self.props.index then
		ImpressionsTagUtility.RemoveTag(self.gameTileRef, data.impressionsTag, data.index)
		ImpressionsTagUtility.AddTag(self.gameTileRef, self.props.impressionsTag, self.props.index)
	end

	if self.props.useGridTile and data.universeId ~= self.props.universeId then
		self.loadWideThumbnail()
	end

	if
		not self.props.useGridTile
		and (
			data.friendFooterEnabled ~= self.props.friendFooterEnabled
			or data.hasInGameFriends ~= self.props.hasInGameFriends
		)
		and self.props.friendFooterEnabled
		and self.props.hasInGameFriends
	then
		self:setState({ canDisplayFriendFooter = true })
	end
end

AppGameTile = RoactRodux.connect(function(p, data)
	local universeId = data.entry.universeId

	local universeId2
	if not FFlagLuaAppGameDetailsAttributionFix then
		if
			data.entry.navigationUniverseId
			and data.entry.navigationUniverseId ~= ""
			and data.entry.navigationUniverseId ~= "0"
		then
			universeId2 = data.entry.navigationUniverseId
		else
			universeId2 = data.entry.universeId
		end
	end

	local Game = p.Personalization[GameInfosReducer.key][universeId]

	local friendActivityTitle = Game and Game.friendActivityTitle or nil

	local hidePlayButton
	if data.gameTileLayoutType == "Event" then
		hidePlayButton = data.playButtonStyle ~= GameTileConstants.PlayButtonStyleValues.Enabled
	else
		hidePlayButton = data.gameTileLayoutType == "Wide"
			and data.playButtonStyle == GameTileConstants.PlayButtonStyleValues.Disabled
	end

	local gameTileLayoutData = getGameTileLayoutData(Game, data.topicId)

	local wideThumbnail
	local gameIconUrl = data.gameIconUrl
	local imageThumbnail

	if FFlagLuaAppHomeThumbnailPrefetch then
		local function resolveThumbnail(useGridTile: boolean) -- 2 equivalent calls inferred from this helper
			return resolveGameTileThumbnailUri({
				iconUrl = gameIconUrl,
				universeId = universeId,
				placeId = data.entry.placeId,
				useGridTile = useGridTile,
				perEntryWideAssetId = data.entry.primaryWideImageAssetId,
				game = Game,
				topicId = data.topicId,
			})
		end

		imageThumbnail = resolveThumbnail(data.useGridTile == true) -- inferred equivalent call
		wideThumbnail = if data.useGridTile then imageThumbnail else resolveThumbnail(true) -- inferred equivalent call
	else
		local wideImageAssetId
		if data.entry.primaryWideImageAssetId then
			wideImageAssetId = data.entry.primaryWideImageAssetId
		else
			wideImageAssetId = ItemLayoutDataParsingUtils.getWideImageAssetId(gameTileLayoutData)
		end
		local v5 = wideImageAssetId or Game and Game.primaryWideAssetId or nil
		wideThumbnail = formatExperienceThumbnail(v5, data.entry.placeId)

		imageThumbnail = if data.useGridTile then wideThumbnail else formatExperienceIcon(gameIconUrl, universeId)
	end

	local assetId
	local accessContext
	if FFlagLuaAppHomeMomentVideoFallback then
		local layoutDataVideo = getLayoutDataVideo(gameTileLayoutData, data.entry.primaryWideVideoAssetId)
		assetId = layoutDataVideo and layoutDataVideo.assetId
		accessContext = layoutDataVideo and layoutDataVideo.accessContext
	elseif data.entry.primaryWideVideoAssetId then
		assetId = data.entry.primaryWideVideoAssetId
	else
		assetId = gameTileLayoutData
			and gameTileLayoutData.primaryMediaAsset
			and gameTileLayoutData.primaryMediaAsset.wideVideoAssetId
	end

	local videoThumbnail = if assetId then `rbxassetid://{assetId}` else nil

	local friendVisits = Game and Game.friendVisits or v
	local friendVisitedString = if Game and Game.friendVisitedString ~= "" then Game.friendVisitedString else nil

	local footer = gameTileLayoutData and gameTileLayoutData.footer or nil

	return {
		game = Game,
		universeId = universeId,
		navigationUniverseId = if not FFlagLuaAppGameDetailsAttributionFix then universeId2 else nil,
		name = gameTileLayoutData and gameTileLayoutData.title,
		imageThumbnail = imageThumbnail,
		wideThumbnail = wideThumbnail,
		videoThumbnail = videoThumbnail,
		videoAccessContext = if FFlagLuaAppHomeMomentVideoFallback then accessContext else nil,
		friendActivityTitle = friendActivityTitle,
		friendVisits = friendVisits,
		friendVisitedString = friendVisitedString,
		hidePlayButton = hidePlayButton,
		footerLayoutData = footer,
	}
end, function(callback)
	return {
		openContextualMenu = function(Game, tileSize, tilePosition)
			callback(OpenCentralOverlayForPlacesList(Game, tileSize, tilePosition))
		end,
		openSponsoredTooltip = function(lastInputType)
			return callback(OpenSponsoredTooltip(lastInputType))
		end,
	}
end)(AppGameTile)

if not FFlagLuaAppGameDetailsAttributionFix then
	AppGameTile = RoactServices.connect({ networking = RoactNetworking })(AppGameTile)
end

local function fn3(props)
	local ref = React.useRef(nil)
	local foundationTokens = useTokens()

	local breakpointXOrSmaller
	if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then
		breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
	end

	local useHoverTile = props.useHoverTile

	local gameIconUrl = GameHydrationReact.useGameIcon(props.entry.universeId)

	local text = `{props.impressionsTag or ""}_{props.index or "0"}_{props.gameTileLayoutType or "Narrow"}`
	if props.impressionsTag == nil or props.index == nil then
		useHoverTile = false
	end
	local isHovered = useIsHoveredTile(ref, text, useHoverTile)

	local uiModeInfo = useUiModeInfo()
	local isTenFoot = uiModeInfo.uiMode == UiMode.TenFoot
	local useHoverTile2 = if isTenFoot then true else props.useHoverTile

	local useExperienceTileMetadata
	if props.useExperienceTileMetadata ~= nil then
		useExperienceTileMetadata = props.useExperienceTileMetadata
	else
		useExperienceTileMetadata = isTenFoot
	end

	local tileBadges = useValidTileBadges(props.entry.universeId, props.topicId, props.badgeOverride)

	local result = useSelector(function(p)
		return p.LocalUserId
	end)

	local users
	if not FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
		users = useSelector(function(p)
			return p.Users
		end)
	end

	local inGameUsersByGame = useSelector(function(p)
		return p.InGameUsersByGame[props.entry.universeId]
	end)

	local hasInGameFriends = useHasInGameFriends(result, users, inGameUsersByGame)

	local getOnlineFriendsByUniverseId =
		if FFlagGameTileMigrateOffLegacyPresence then useGetOnlineFriendsByUniverseId(props.entry.universeId) else nil

	local v = if FFlagGameTileMigrateOffLegacyPresence
		then React.useMemo(function()
			return Cryo.List.map(getOnlineFriendsByUniverseId or {}, function(getOnlineFriend)
				return getOnlineFriend.id
			end)
		end, { getOnlineFriendsByUniverseId })
		else nil

	local v5
	if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then
		v5 = if FFlagGameTileMigrateOffLegacyPresence then v else useInGameUserIds(result, inGameUsersByGame)
	end

	local isVideoPlaying, setIsVideoPlaying = React.useState(false)

	local state
	local callback
	local callback2
	if FFlagLuaAppGameTileSelectionVideoPlayback then
		local setState
		state, setState = React.useState(false)

		callback = React.useCallback(function(p, p2, p3)
			setState(true)

			if props.onSelectionGained then
				props.onSelectionGained(p, p2, p3)
			end
		end, { props.onSelectionGained })

		callback2 = React.useCallback(function()
			setState(false)

			if props.onSelectionLost then
				props.onSelectionLost()
			end
		end, { props.onSelectionLost })
	end

	local disablePlayback = props.videoPlaybackContext ~= nil and props.videoPlaybackContext.disablePlayback == true

	local disableDetectors = FFlagLuaAppSuppressVideoDetectorDuringScroll
		and props.videoPlaybackContext ~= nil
		and props.videoPlaybackContext.disableDetectors == true
	React.useEffect(function()
		if FFlagLuaAppFixHiddenTileVideoCleanup and props.isHidden or disablePlayback then
			setIsVideoPlaying(false)
		end
	end, {
		props.isHidden,
		disablePlayback,
	})

	local roactService
	local universeId
	local callback3
	local callback4

	if FFlagLuaAppGameDetailsAttributionFix then
		roactService = useRoactService(RoactNetworking)

		if
			props.entry.navigationUniverseId
			and props.entry.navigationUniverseId ~= ""
			and props.entry.navigationUniverseId ~= "0"
		then
			universeId = props.entry.navigationUniverseId
		else
			universeId = props.entry.universeId
		end

		callback4 = React.useCallback(function()
			local entry = props.entry
			local isSponsored = entry.isSponsored
			if isSponsored then
				sponsoredGamesRecordClick(roactService, entry.adId)
			end
		end, { roactService, props.entry.isSponsored, props.entry.adId })

		callback3 = React.useCallback(
			function(flag)
				if props.isHovered then
					HoverTileCoordinator.default:reset()
				end

				if props.videoPlaybackContext and props.videoPlaybackContext.videoPlaybackCoordinator then
					props.videoPlaybackContext.videoPlaybackCoordinator:reset(
						VideoEndReason.TileClicked,
						nil,
						universeId,
						nil
					)
				else
					VideoPlaybackCoordinator.default:reset(VideoEndReason.TileClicked, nil, universeId, nil)
				end

				if flag then
					if props.onActivated then
						props.onActivated()
					end

					local v = {
						source = props.source,
						index = props.index,
						referralSource = props.referralSource,
						onPeekViewClosed = props.onPeekViewClosed,
						placeIdOverride = props.entry.placeIdOverride,
						experienceJoinData = {
							launchData = if props.entry.launchDataOverride then props.entry.launchDataOverride else nil,
							tileType = props.entry.tileType or GameCollectionItemTypes.GameCollectionItemType.GameTile,
							nativeAdData = props.entry.adId,
						},
					}

					if GetFFlagEnableNavigationPerformanceIntervals() then
						IntervalPerformanceTracker:startTracking("AppGameTile_to_GameDetail", 2)
					end
					props.navigateToGameDetails(universeId, v)

					props.reportGameDetailOpened(props.index, universeId)

					callback4()
				end
			end,
			{
				props.isHovered,
				props.index,
				props.videoAnalytics,
				props.onActivated,
				props.source,
				props.referralSource,
				props.onPeekViewClosed,
				props.navigateToGameDetails,
				props.reportGameDetailOpened,
				universeId,
				callback4,
				props.entry.placeIdOverride,
				props.entry.launchDataOverride,
				if props.videoPlaybackContext then props.videoPlaybackContext.videoPlaybackCoordinator else nil,
			}
		)
	end

	local overflowMenuOpen = useOverflowMenuOpen(text)
	local triggerFeedback = useTriggerFeedback()

	local v6 =
		if FFlagLuaAppContinueSortInstantPlay then fn(props.enableInstantPlay, props.instantPlayTreatment) else nil

	local availableGameTileOverflowMenuItems = React.useMemo(
		function()
			return getAvailableGameTileOverflowMenuItems({
				isSponsored = props.entry.isSponsored,
				enableExplicitFeedback = props.enableExplicitFeedback,
				enableSponsoredFeedback = props.enableSponsoredFeedback,
				enableReportAd = props.enableReportAd,
				enableGameDetails = if FFlagLuaAppContinueSortInstantPlay then v6.isTreatment1 else nil,
				enableReportExperience = if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
			})
		end,
		{
			props.entry.isSponsored,
			props.enableExplicitFeedback,
			props.enableSponsoredFeedback,
			props.enableReportAd,
			if FFlagLuaAppContinueSortInstantPlay then v6.isTreatment1 else nil,
			if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
		}
	)

	local hasVideoThumbnailSelector = useHasVideoThumbnailSelector(props.entry.universeId, props.topicId)

	local hasPrimaryWideVideoAssetId = props.entry.primaryWideVideoAssetId ~= nil or hasVideoThumbnailSelector

	useTagAsViewportAutoplayCandidate(
		ref,
		props.videoPlaybackContext,
		if FFlagLuaAppTileVideoCandidateOnly then hasPrimaryWideVideoAssetId else nil,
		if FFlagLuaAppFixHiddenTileVideoCleanup then props.isHidden else nil,
		nil,
		nil,
		nil,
		if FFlagLuaAppOneByTwoHoverIdleAutoplay and hasPrimaryWideVideoAssetId then {
			videoKey = text,
			isUserIntentModeAutoplayCandidate = false,
		} else nil
	)

	local preferredInput
	if not FFlagLuaAppGameTileSelectionVideoPlayback then
		preferredInput = if FFlagLuaAppEdpMediaGalleryVideoPreview then usePreferredInput() else nil
	end

	local videoPlaybackDetector
	if
		hasPrimaryWideVideoAssetId
		and not (
			props.isHidden
			or FFlagLuaAppSuppressVideoDetectorDuringScroll and disableDetectors
			or disablePlayback
		)
	then
		videoPlaybackDetector = React.createElement(GameVideoPlaybackDetector, {
			videoKey = text,
			itemIndex = props.index,
			universeId = props.entry.universeId,
			tileRef = ref,
			isHoverSupported = useHoverTile,
			isHovered = isHovered,
			isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback then state else nil,
			autoplay = if FFlagLuaAppGameTileSelectionVideoPlayback then nil
				elseif FFlagLuaAppEdpMediaGalleryVideoPreview then preferredInput == Responsive.Input.Touch
				else nil,

			onPlaybackChange = setIsVideoPlaying,
			videoAnalytics = props.videoAnalytics,
			videoDwellTimeInSec = FIntLuaAppGameTileVideoDwellTimeInSec,
			videoVisiblePercent = FIntLuaAppGameTileVideoVisiblePercent,
			hasPrevalidatedVideoGamePlayability = if FFlagLuaAppUsePrevalidatedVideoGamePlayability
				then props.hasPrevalidatedVideoGamePlayability
				else nil,

			pageContext = props.appPage,
			videoPlaybackContext = props.videoPlaybackContext,
		})
	end

	local element = React.createElement(
		AppGameTile,
		Cryo.Dictionary.join(props, {
			useExperienceTileMetadata = useExperienceTileMetadata,
			hasBackground = useHoverTile2,
			gameIconUrl = gameIconUrl,
			hoverRef = ref,
			isHoverSupported = useHoverTile,
			isHovered = isHovered,
			isSelected = if FFlagLuaAppGameTileSelectionVideoPlayback then state else nil,
			isVideoPlaying = isVideoPlaying,
			tileBadges = tileBadges,
			foundationTokens = foundationTokens,
			users = users,
			inGameUsersByGame = inGameUsersByGame,
			hasInGameFriends = hasInGameFriends,
			inGameUserIds = if FFlagLuaAppMigrateGameTileActiveFriendsHydrationFix then v5 else nil,
			networking = if FFlagLuaAppGameDetailsAttributionFix then roactService else nil,
			navigationUniverseId = if FFlagLuaAppGameDetailsAttributionFix then universeId else nil,
			onGameTileActivated = if FFlagLuaAppGameDetailsAttributionFix then callback3 else nil,
			recordSponsoredGameClick = if FFlagLuaAppGameDetailsAttributionFix then callback4 else nil,
			overflowMenuOpen = overflowMenuOpen,
			hoverKey = text,
			triggerFeedback = triggerFeedback,
			availableMenuItems = availableGameTileOverflowMenuItems,
			onSelectionGained = if FFlagLuaAppGameTileSelectionVideoPlayback then callback else props.onSelectionGained,
			onSelectionLost = if FFlagLuaAppGameTileSelectionVideoPlayback then callback2 else props.onSelectionLost,
			videoPlaybackDetector = videoPlaybackDetector,
			isCompact = if FFlagLuaAppNonSduiStandardTileIarcRatingIcon then breakpointXOrSmaller else nil,
		})
	)

	return element
end

return if FFlagSignalsNavP3fGameDetails then React.memo(fn3) else fn3