local GameTile = script:FindFirstAncestor("GameTile")
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local GameTileView = require(GameTile.GameTileView)
local getGameTileLayoutData = require(GameTile.getGameTileLayoutData)
local GameTileTypes = require(GameTile.GameTileTypes)
local formatExperienceThumbnail = require(GameTile.formatExperienceThumbnail)
local GameStats = require(GameTile.Footer.GameStats)
local GameTileConstants = require(GameTile.GameTileConstants)
local GameTileViewConfig = require(GameTile.GameTileViewConfig)
local CreatorNameMetadata = require(GameTile.Footer.CreatorNameMetadata)
local AppExperienceActionRow = require(GameTile.AppExperienceActionRow)
local useIsHoveredTile = require(GameTile.useIsHoveredTile)
local GridTileTextFooter = require(GameTile.Footer.GridTileTextFooter)
local ItemLayoutDataParsingUtils = require(GameTile.ItemLayoutDataParsingUtils)
local HoverTileCoordinator = require(GameTile.HoverTileCoordinator)
local getTileBadgeByPositionConfigFromEntry = require(GameTile.getTileBadgeByPositionConfigFromEntry)

local parent = GameTile.Parent
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local React = require(parent.React)
local Responsive = require(parent.Responsive)
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local GameInfosReducer = require(parent.GameInfosRodux).GameInfosReducer
local GameHydrationReact = require(parent.GameHydrationReact)
local apiFetchGameDetails = require(parent.GameDetailRodux).GameDetails.ApiFetchGameDetails
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local useTokens = require(parent.Foundation).Hooks.useTokens
local Style = require(parent.Style)
local useDesignTokens = Style.useDesignTokens
local IsVRAppBuild = require(parent.AppCommonLib).IsVRAppBuild
local sponsoredGamesRecordClick = require(parent.DiscoveryAnalytics).Requests.sponsoredGamesRecordClick
local VideoUtils = require(parent.VideoUtils)
local useTagAsViewportAutoplayCandidate = VideoUtils.useTagAsViewportAutoplayCandidate

local GameTileThumbnailBadges = require(GameTile.Overlays.GameTileThumbnailBadges)
local GameTileIarcRatingIcon = require(GameTile.Overlays.GameTileIarcRatingIcon)
local resolveIarcRatingIcon = require(GameTile.Overlays.resolveIarcRatingIcon)

local FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon = require(parent.SharedFlags).FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon
local defineFastInt = game:DefineFastInt("EmphasisTileIarcFullIconHeight", 68)
local defineFastInt2 = game:DefineFastInt("EmphasisTileIarcMinimizedIconHeight", 40)
local defineFastInt3 = game:DefineFastInt("EmphasisTileIarcMobileFullIconHeight", 52)

local defineFastInt4 = game:DefineFastInt("EmphasisTileIarcMobileMinimizedIconHeight", 34)
local FFlagLuaAppTileVideoCandidateOnly = require(parent.SharedFlags).FFlagLuaAppTileVideoCandidateOnly
local FFlagLuaAppHomeThumbnailPrefetch = require(parent.SharedFlags).FFlagLuaAppHomeThumbnailPrefetch

local resolveGameTileThumbnailUri =
	if FFlagLuaAppHomeThumbnailPrefetch then require(GameTile.resolveGameTileThumbnailUri) else nil

local function EmphasisGameTile(props)
	local designTokens = useDesignTokens()
	local tokens = useTokens()

	local breakpointXOrSmaller
	if FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon then
		breakpointXOrSmaller = Responsive.useBreakpointXOrSmaller(Responsive.Keys.Small)
	else
		breakpointXOrSmaller = false
	end

	local universeId = props.entry.universeId

	local Game = useSelector(function(p)
		return p.Personalization[GameInfosReducer.key][universeId]
	end)

	local gameInfo = GameHydrationReact.useGameInfo(universeId)
	local gameVotes = GameHydrationReact.useGameVotes(universeId)
	local result = useSelector(function(p)
		return p.GameDetails[universeId]
	end)

	local roactService = useRoactService(RoactNetworking)
	local dispatch = useDispatch()
	React.useEffect(function()
		if result then
			return
		end

		dispatch(apiFetchGameDetails.Fetch(roactService, { universeId }))
	end, { result, universeId, roactService, dispatch })

	local gameTileLayoutData = getGameTileLayoutData(Game, props.topicId)

	local gameTileLayoutType = props.gameTileLayoutType or "Narrow"
	local isWide = gameTileLayoutType == "Wide" or gameTileLayoutType == "Event"

	local iconUrl = GameHydrationReact.useLargeGameIcon(universeId) or ""

	local image

	if FFlagLuaAppHomeThumbnailPrefetch then
		image = resolveGameTileThumbnailUri({
			iconUrl = iconUrl,
			universeId = universeId,
			placeId = props.entry.placeId,
			useGridTile = isWide,
			isEmphasized = true,
			perEntryWideAssetId = props.entry.primaryWideImageAssetId,
			game = Game,
			topicId = props.topicId,
		})
	else
		local wideImageAssetId
		if props.entry.primaryWideImageAssetId then
			wideImageAssetId = props.entry.primaryWideImageAssetId
		else
			wideImageAssetId = ItemLayoutDataParsingUtils.getWideImageAssetId(gameTileLayoutData)
		end
		local v = wideImageAssetId or Game and Game.primaryWideAssetId or nil
		local formattedExperienceThumbnail = formatExperienceThumbnail(v, props.entry.placeId, true)
		image = if isWide then formattedExperienceThumbnail else iconUrl
	end

	local imageAspectRatio = GameTileViewConfig.getImageAspectRatio(gameTileLayoutType)

	local title = gameTileLayoutData and gameTileLayoutData.title or gameInfo and gameInfo.name or ""

	local hasImpressionsTag = not IsVRAppBuild() and props.useHoverTile and props.impressionsTag ~= nil or false
	local ref = React.useRef(nil)
	local text = `{props.impressionsTag or ""}_{props.index}_{gameTileLayoutType}`
	local isHovered = useIsHoveredTile(ref, text, hasImpressionsTag)

	local callback = React.useCallback(
		function()
			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			local v = {
				source = props.source,
				index = props.index,
				referralSource = props.referralSource,
				onPeekViewClosed = props.onPeekViewClosed,
				experienceJoinData = {
					tileType = props.entry.tileType or GameCollectionItemTypes.GameCollectionItemType.EmphasisTile,
					nativeAdData = props.entry.adId,
				},
			}

			props.navigateToGameDetails(universeId, v)

			props.reportGameDetailOpened(props.index, universeId)

			local isSponsored = props.entry.isSponsored
			if isSponsored then
				sponsoredGamesRecordClick(roactService, props.entry.adId)
			end
		end,
		{
			universeId,
			props.source,
			props.onPeekViewClosed,
			props.entry.isSponsored,
			props.entry.adId,
			props.reportGameDetailOpened,
			roactService,
			props.navigateToGameDetails,
			props.referralSource,
			props.index,
			isHovered,
		}
	)

	local showDescription = props.showDescription or false

	local upVotes = gameVotes and gameVotes.upVotes or 0
	local downVotes = gameVotes and gameVotes.downVotes or 0

	local hasVerifiedBadge = result and result.creator and result.creator.hasVerifiedBadge
	local description = result and result.description or ""
	local licenseDescription = result and result.licenseDescription or nil
	local localizedFiatPrice = result and result.localizedFiatPrice or nil

	local text2 = licenseDescription or localizedFiatPrice

	local hideGameStats = props.hideGameStats or showDescription or text2 ~= nil

	local name = gameInfo and gameInfo.creator and gameInfo.creator.name
	local name2 = name ~= "" and name or result and result.creator and result.creator.name
	local linesOfText = if text2 then 2 else 3
	local numLinesForMetadata = React.useMemo(function()
		local sum = 0

		if name2 and name2 ~= "" then
			sum += 1
		end
		if showDescription then
			sum += linesOfText
		end
		if not hideGameStats then
			sum += 1
		end
		if text2 then
			sum += 1
		end

		return sum
	end, { name2, showDescription, hideGameStats, text2, linesOfText })

	local isContained = props.isContained or false

	local elementSizes = GameTileViewConfig.getElementSizes(
		designTokens,
		props.textSizeOffset,
		1,
		tokens,
		true,
		numLinesForMetadata
	)
	local playButtonHeight = elementSizes.playButtonHeight

	local reportExperienceLaunched = React.useCallback(
		function(...)
			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			if props.reportExperienceLaunched then
				props.reportExperienceLaunched(...)
			end
		end,
		{
			isHovered,
			props.reportExperienceLaunched,
		}
	)

	local element = React.useMemo(
		function()
			return React.createElement(AppExperienceActionRow, {
				universeId = universeId,
				referralSource = props.referralSource,
				launchSource = "FeaturedSearchTile",
				reportExperienceLaunched = reportExperienceLaunched,
				openGameDetails = callback,
				entry = props.entry,
				launchExperienceEventContext = props.launchExperienceEventContext,
				showButtonText = imageAspectRatio > 1,
				horizontalPadding = 0,
				verticalPadding = 0,
				height = playButtonHeight,
				index = props.index,
				isUnifiedGameTileEnabled = true,
			})
		end,
		{
			universeId,
			props.referralSource,
			reportExperienceLaunched,
			callback,
			props.entry,
			props.launchExperienceEventContext,
			playButtonHeight,
			props.index,
			imageAspectRatio,
		}
	)

	local footerMetadata = React.useMemo(
		function()
			return React.createElement(React.Fragment, {}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				ExtraMetadata = if text2
					then React.createElement(GridTileTextFooter, {
						text = text2,
						LayoutOrder = 1,
						useLargerFont = true,
						isUnifiedGameTile = true,
					})
					else nil,

				CreatorName = React.createElement(CreatorNameMetadata, {
					name = name2,
					hasVerifiedBadge = hasVerifiedBadge,
					LayoutOrder = 2,
				}),
				GameStats = React.createElement(GameStats, {
					stats = {
						totalUpVotes = upVotes,
						totalDownVotes = downVotes,
						playerCount = if props.playerCountStyle == GameTileConstants.PlayerCountStyleValues.Footer
							then props.entry.playerCount
							else nil,
					},

					isGridTile = isWide,
					hideGameStats = hideGameStats,
					gameTileLayoutType = gameTileLayoutType,
					LayoutOrder = 3,
					useLargerFont = true,
					isUnifiedGameTile = true,
				}),
				Description = if showDescription
					then React.createElement(GridTileTextFooter, {
						text = description,
						LayoutOrder = 4,
						linesOfText = linesOfText,
						useLargerFont = true,
						isUnifiedGameTile = true,
						TextYAlignment = Enum.TextYAlignment.Top,
						ClipsDescendants = true,
						TextWrapped = true,
					})
					else nil,
			})
		end,
		{
			name2,
			upVotes,
			downVotes,
			props.playerCountStyle,
			props.entry.playerCount,
			isWide,
			hideGameStats,
			gameTileLayoutType,
			showDescription,
			description,
			text2,
			hasVerifiedBadge,
			linesOfText,
		}
	)

	local state, setState = React.useState(Vector2.new(0, 0))

	local result2 = React.useMemo(
		function()
			local tileHeight = GameTileViewConfig.getTileHeight(
				designTokens,
				state.X,
				gameTileLayoutType,
				isContained,
				false,
				false,
				props.textSizeOffset,
				nil,
				1,
				numLinesForMetadata,
				tokens,
				true
			)

			return state.Y - tileHeight
		end,
		{
			designTokens,
			state,
			gameTileLayoutType,
			isContained,
			props.textSizeOffset,
			1,
			numLinesForMetadata,
			tokens,
		}
	)

	local ref2 = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref2, props.impressionsTag, props.index)
		return function()
			ImpressionsTagUtility.RemoveTag(ref2, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	useTagAsViewportAutoplayCandidate(
		ref2,
		props.videoPlaybackContext,
		if FFlagLuaAppTileVideoCandidateOnly then false else nil
	)

	local element2
	local tileBadge = getTileBadgeByPositionConfigFromEntry(props.entry)
	if tileBadge then
		element2 = React.createElement(GameTileThumbnailBadges, { tileBadgesByPosition = tileBadge })
	end

	if
		FFlagLuaAppNonSduiEmphasisTileIarcRatingIcon
		and not showDescription
		and resolveIarcRatingIcon(gameInfo) ~= nil
	then
		if tileBadge and props.entry.badgePosition == GameTileConstants.TileBadgePositionValues.ImageBottomRight then
			element2 = nil
		end

		local scale = tokens.Config.UI.Scale

		local fullIconHeight = (if breakpointXOrSmaller then defineFastInt3 else defineFastInt) * scale

		local minimizedIconHeight = (if breakpointXOrSmaller then defineFastInt4 else defineFastInt2) * scale

		local iarcRatingIcon = React.createElement(GameTileIarcRatingIcon, {
			gameInfo = gameInfo,
			fullIconHeight = fullIconHeight,
			minimizedIconHeight = minimizedIconHeight,
		})
		if element2 then
			element2 = React.createElement(React.Fragment, nil, {
				TileBadges = element2,
				IarcRatingIcon = iarcRatingIcon,
			})
		else
			element2 = iarcRatingIcon
		end
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,

		LayoutOrder = props.layoutOrder,
		ZIndex = -props.index,
	}, {
		EmphasisTileContainer = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.fromScale(0, 0),
			Size = props.size,
			BackgroundTransparency = 1,
			ref = ref2,
			[React.Change.AbsoluteSize] = function(guiObject)
				setState(guiObject.AbsoluteSize)
			end,
		}, {
			GameTileView = React.createElement(GameTileView, {
				forwardRef = ref,
				SelectionOrder = props.SelectionOrder,
				isDisabled = props.isDisabled,
				onActivated = callback,
				onSelectionGained = props.onSelectionGained,
				onSelectionLost = props.onSelectionLost,
				image = image,
				title = title,
				numLinesForTitle = 1,
				numLinesForMetadata = numLinesForMetadata,
				isHovered = isHovered,
				footerMetadata = footerMetadata,
				isUnifiedGameTile = true,
				imageAspectRatio = imageAspectRatio,
				isContained = isContained,
				extraFooterContent = if showDescription then nil else element,
				extraFooterSpace = if showDescription then nil else result2,
				hidePlayButton = true,
				reducedMotion = UserGameSettings.ReducedMotion,
				thumbnailOverlay = element2,
			}),
		}),
	})
end

return EmphasisGameTile