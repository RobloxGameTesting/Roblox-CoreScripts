local SponsoredTiles = script:FindFirstAncestor("SponsoredTiles")
local parent = SponsoredTiles.Parent
local GameTile = require(parent.GameTile)

local formatExperienceThumbnail = GameTile.formatExperienceThumbnail
local useIsHoveredTile = GameTile.useIsHoveredTile
local useNavigateToGameDetails = GameTile.useNavigateToGameDetails
local GameTileThumbnailBadges = GameTile.GameTileThumbnailBadges
local getAvailableGameTileOverflowMenuItems = GameTile.getAvailableGameTileOverflowMenuItems
local SpanTileOverflowMenu = require(SponsoredTiles.SpanTileOverflowMenu.SpanTileOverflowMenu)
local TwoByOneTileTelemetry = require(parent.SponsoredTilesTelemetry).TwoByOneTileTelemetry
local types = require(SponsoredTiles.types)
local SponsoredFootnoteLabel = require(SponsoredTiles.SponsoredFootnoteLabel)
local HiddenTileContent = GameTile.HiddenTileContent
local HoverTileCoordinator = GameTile.HoverTileCoordinator

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local ButtonSize = Foundation.Enums.ButtonSize
local useTokens = Foundation.Hooks.useTokens
local Image = Foundation.Image
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local Responsive = require(parent.Responsive)
local AppBlox = require(parent.AppBlox)
local getOverflowMenuSignalStore = AppBlox.getOverflowMenuSignalStore
local useOverflowMenuOpen = AppBlox.useOverflowMenuOpen
local useTriggerFeedback = require(parent.InteractionFeedback).useTriggerFeedback
local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local Style = require(parent.Style)
local GetTextSize = Style.GetTextSize
local GamePlayButton = require(parent.GamePlayButton)

local PlayButton = GamePlayButton.PlayButton
local useOnPlayButtonCallback = require(parent.GamePlayButton).useOnPlayButtonCallback
local usePlayButtonState = require(parent.GamePlayButton).usePlayButtonState
local useLocalization = require(parent.Localization).Hooks.useLocalization
local RobloxAppHooks = require(parent.RobloxAppHooks)
local useRoactService = RobloxAppHooks.useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactNetworking = RoactServiceTags.RoactNetworking
local AppSessionService = RoactServiceTags.AppSessionService
local RobloxAppSessionization = require(parent.RobloxAppSessionization)
local SetGamePlaySession = RobloxAppSessionization.SetGamePlaySession
local SessionType = RobloxAppSessionization.SessionType
local SharedFlags = require(parent.SharedFlags)
local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sponsoredGamesRecordClick = DiscoveryAnalytics.Requests.sponsoredGamesRecordClick
local DiscoveryTypes = require(parent.DiscoveryTypes)
local GameCollectionItemTypes = DiscoveryTypes.GameCollectionItemTypes
local useValidTileBadges = GameTile.useValidTileBadges
local VideoUtils = require(parent.VideoUtils)
local useTagAsViewportAutoplayCandidate = VideoUtils.useTagAsViewportAutoplayCandidate
local SponsoredAdViewability = require(parent.SponsoredAdViewability)
local useTagAsSponsoredAdViewabilityCandidate = SponsoredAdViewability.useTagAsSponsoredAdViewabilityCandidate
local OmniRecommendationsContentType = DiscoveryTypes.OmniRecommendationsContentType
local SponsoredTilesTelemetry = require(parent.SponsoredTilesTelemetry)
local openAdClickoutUrl = require(SponsoredTiles.openAdClickoutUrl)
local useNavigation = require(parent.Navigation).useNavigation
local AppPage = require(parent.RobloxAppEnums).AppPage

local FFlagLuaAppSponsoredTileBadgeContentPadding = require(SponsoredTiles.Flags.FFlagLuaAppSponsoredTileBadgeContentPadding)
local FFlagLuaAppAdClickoutEvent = require(SponsoredTiles.Flags.FFlagLuaAppAdClickoutEvent)

local maxWidth = game:DefineFastInt("LuaAppTwoByOneTileSmallScreenBreakpoint", 600)

local defineFastInt = game:DefineFastInt("LuaAppTwoByOneTileLogoHeightPercentLandscape", 20)

local defineFastInt2 = game:DefineFastInt("LuaAppTwoByOneTileLogoHeightPercentSquare", 36)

local defineFastInt3 = game:DefineFastInt("LuaAppTwoByOneTileGradientStartOpacityPercent", 30)

local defineFastInt4 = game:DefineFastInt("LuaAppTwoByOneTileGradientEndOpacityPercent", 100)
local defineFastInt5 = game:DefineFastInt("LuaAppTwoByOneTileGradientWidthPercent", 50)
local FFlagLuaAppHomePageFirstImageLoadObserver = SharedFlags.FFlagLuaAppHomePageFirstImageLoadObserver
local FFlagLuaAppFeatureTileHapticsFix = SharedFlags.FFlagLuaAppFeatureTileHapticsFix
local FFlagLuaAppTileVideoCandidateOnly = SharedFlags.FFlagLuaAppTileVideoCandidateOnly
local FFlagLuaAppHomeThumbnailPrefetch = SharedFlags.FFlagLuaAppHomeThumbnailPrefetch
local FFlagLuaAppSduiSponsoredTwoByOneTile = SharedFlags.FFlagLuaAppSduiSponsoredTwoByOneTile
local FFlagLuaAppEnableReportExperience = SharedFlags.FFlagLuaAppEnableReportExperience
local FFlagLuaAppSponsoredTileFootnoteText = SharedFlags.FFlagLuaAppSponsoredTileFootnoteText
local FFlagLuaAppEnableFlexibleFeatureTileVariants = SharedFlags.FFlagLuaAppEnableFlexibleFeatureTileVariants
local FFlagLuaAppAdClickoutDeeplink = SharedFlags.FFlagLuaAppAdClickoutDeeplink

local resolveGameTileThumbnailUri =
	if FFlagLuaAppHomeThumbnailPrefetch then GameTile.resolveGameTileThumbnailUri else nil
local text = FFlagLuaAppFeatureTileHapticsFix and "TileLongPress" or "TwoByOneTileLongPress"
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

local v = defineFastInt / 100
local v2 = defineFastInt2 / 100
local value = defineFastInt3 / 100
local value2 = defineFastInt4 / 100
local v3 = defineFastInt5 / 100

local _ = {
	JoinGame = "JoinGame",
	OpenEdp = "OpenEdp",
}

local _ = {
	StandardLight = "StandardLight",
	OverMedia = "OverMedia",
}

local defaults = {
	Default = {
		ctaStyle = nil,
		onCtaActivation = "JoinGame",
		onTileActivation = "OpenEdp",
	},
	Variant1 = {
		ctaStyle = nil,
		onCtaActivation = nil,
		onTileActivation = "JoinGame",
	},
	Variant2 = {
		ctaStyle = "StandardLight",
		onCtaActivation = "OpenEdp",
		onTileActivation = "JoinGame",
	},
	Variant3 = {
		ctaStyle = "OverMedia",
		onCtaActivation = "OpenEdp",
		onTileActivation = "JoinGame",
	},
}

local function TwoByOneTile(props)
	local navigateToGameDetails = useNavigateToGameDetails()
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppSessionService)

	local localization = useLocalization({
		sponsoredText = "Feature.GamePage.Label.Sponsored",
		joinButtonText = "Common.VisitGame.Label.Play",
	})

	local isAdLink = if FFlagLuaAppEnableFlexibleFeatureTileVariants
		then props.contentType == OmniRecommendationsContentType.AdLink
		else nil

	local clickoutUrl = if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink and props.clickoutUrl ~= "" and props.ctaText ~= nil and props.ctaText ~= ""
		then props.clickoutUrl
		else nil

	local navigation = if FFlagLuaAppEnableFlexibleFeatureTileVariants then useNavigation() else nil

	local text2 = if props.ctaText then props.ctaText else localization.joinButtonText

	local default = defaults[props.tileVariant] or defaults.Default

	local v4
	if FFlagLuaAppEnableFlexibleFeatureTileVariants then
		v4 = props.ctaText ~= nil and props.ctaText ~= "" and (not isAdLink or clickoutUrl ~= nil)
	else
		v4 = default.onCtaActivation == "OpenEdp"
	end

	local tokens = useTokens()
	local udim = UDim.new(0, tokens.Radius.Medium)

	local responsive = Responsive.useResponsive({
		{ Key = "Smaller", maxWidth = maxWidth },
	})
	local isSmaller = responsive == "Smaller"
	local offset, offset2, v5, v6, v7, small, buttonSize, size_, v8

	if isSmaller then
		offset = tokens.Padding.Medium
		offset2 = tokens.Padding.Medium
		v5 = tokens.Typography.TitleLarge
		v6 = tokens.Typography.BodySmall
		v7 = tokens.Typography.CaptionSmall
		small = tokens.Gap.XXSmall
		buttonSize = ButtonSize.Small
		size_ = tokens.Size.Size_800
		v8 = tokens.Typography.TitleSmall
	else
		offset = tokens.Padding.Large
		offset2 = tokens.Padding.Large
		v5 = tokens.Typography.HeadingMedium
		v6 = tokens.Typography.BodyMedium
		v7 = tokens.Typography.CaptionMedium
		small = tokens.Gap.XSmall
		buttonSize = ButtonSize.Medium
		size_ = tokens.Size.Size_1000
		v8 = tokens.Typography.TitleMedium
	end

	local v9 = tokens.Padding.Large * 4

	local udim_2 = React.useMemo(
		function(): UDim
			local textSize = GetTextSize(
				text2,
				v8.FontSize,
				v8.Font,
				Vector2.new(math.huge, math.huge)
			)
			return UDim.new(0, textSize.X + v9)
		end,
		{
			text2,
			v8,
			v9,
		}
	)

	local color3
	if FFlagLuaAppEnableFlexibleFeatureTileVariants or default.ctaStyle == "StandardLight" then
		color3 = tokens.Color.Extended.White.White_20.Color3
	else
		color3 = tokens.LightMode.ActionOverMedia.Background.Color3
	end

	local transparency
	if FFlagLuaAppEnableFlexibleFeatureTileVariants or default.ctaStyle == "StandardLight" then
		transparency = tokens.Color.Extended.White.White_20.Transparency
	else
		transparency = tokens.LightMode.ActionOverMedia.Background.Transparency
	end

	local logoAspectRatio = tonumber(props.logoAspectRatio)
	local aspectRatio = if logoAspectRatio and logoAspectRatio > 0 then logoAspectRatio else 1
	local yScale = if aspectRatio == 3 then v else v2

	local universeId = if FFlagLuaAppEnableFlexibleFeatureTileVariants
		then props.universeId == "0" and "" or props.universeId or ""
		else props.universeId
	local placeId = props.placeId

	local tileBadgesByPosition = useValidTileBadges(universeId, props.topicId, props.badgeOverride)

	local hoverKey = props.hoverKey
	local isSelected, setIsSelected = React.useState(false)
	local ref = React.useRef(nil)
	local triggerFeedback = useTriggerFeedback()
	local overflowMenuOpen = useOverflowMenuOpen(hoverKey)

	local isHovered = useIsHoveredTile(ref, hoverKey, true)

	local ref2 = React.useRef(false)

	local callback = React.useCallback(
		function()
			if
				props.isSponsored
				and props.adId
				and (not FFlagLuaAppSduiSponsoredTwoByOneTile or not props.disableSponsoredClickRecording)
			then
				sponsoredGamesRecordClick(roactService, props.adId)
			end
		end,
		{
			roactService,
			props.isSponsored,
			props.adId,
			if FFlagLuaAppSduiSponsoredTwoByOneTile then props.disableSponsoredClickRecording else nil,
		}
	)

	local callback2 = React.useCallback(function()
		ref2.current = false
	end, {})

	local callback3 = React.useCallback(
		function()
			if FFlagLuaAppSduiSponsoredTwoByOneTile and props.onOpenGameDetails then
				props.onOpenGameDetails()
			else
				local v = {
					index = props.index,
					placeIdOverride = props.placeIdOverride,
					experienceJoinData = {
						launchData = if props.launchDataOverride then props.launchDataOverride else nil,
						tileType = GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
						nativeAdData = props.adId,
					},
				}

				navigateToGameDetails(universeId, v)

				if not FFlagLuaAppSduiSponsoredTwoByOneTile then
					TwoByOneTileTelemetry.logTwoByOneTileViewGameDetailsActivated()
				end

				if props.reportGameDetailOpened then
					props.reportGameDetailOpened(props.index, universeId)
				end
			end

			if FFlagLuaAppSduiSponsoredTwoByOneTile then
				TwoByOneTileTelemetry.logTwoByOneTileViewGameDetailsActivated()
			end
		end,
		{
			navigateToGameDetails,
			universeId,
			props.index,
			props.placeIdOverride,
			props.launchDataOverride,
			props.reportGameDetailOpened,
			props.adId,
			if FFlagLuaAppSduiSponsoredTwoByOneTile then props.onOpenGameDetails else nil,
		}
	)

	local callback4 = React.useCallback(
		function()
			setIsSelected(true)
			if props.onSelectionGained then
				props.onSelectionGained()
			end
		end,
		{ props.onSelectionGained }
	)

	local callback5 = React.useCallback(
		function()
			setIsSelected(false)
			if props.onSelectionLost then
				props.onSelectionLost()
			end
		end,
		{ props.onSelectionLost }
	)

	local isSponsored = props.isSponsored
	local availableGameTileOverflowMenuItems = React.useMemo(
		function()
			return getAvailableGameTileOverflowMenuItems({
				isSponsored = isSponsored,
				enableSponsoredFeedback = props.enableSponsoredFeedback,
				enableReportAd = props.enableReportAd,
				enableReportExperience = if FFlagLuaAppEnableReportExperience
					then (if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink then nil else props.enableReportExperience)
					else nil,

				enableExplicitFeedback = if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink
					then nil
					else props.enableExplicitFeedback,
			})
		end,
		{
			isSponsored,
			props.enableSponsoredFeedback,
			props.enableReportAd,
			if FFlagLuaAppEnableReportExperience then props.enableReportExperience else nil,
			props.enableExplicitFeedback,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then isAdLink else nil,
		}
	)

	local callback6 = React.useCallback(
		function()
			local current = ref2.current
			ref2.current = true
			if FFlagLuaAppSduiSponsoredTwoByOneTile and current == false and props.onTouchLongPress then
				props.onTouchLongPress()
			elseif current == false and next(availableGameTileOverflowMenuItems) ~= nil then
				if triggerFeedback and not overflowMenuOpen then
					local v = {
						universeId = universeId,
						sortId = props.topicId,
					}

					triggerFeedback(text, "Press", props.appPage or "Unknown", v)
				end
				getOverflowMenuSignalStore().openMenu(hoverKey)
			end
		end,
		{
			hoverKey,
			props.appPage,
			props.topicId,
			triggerFeedback,
			availableGameTileOverflowMenuItems,
			overflowMenuOpen,
			universeId,
			if FFlagLuaAppSduiSponsoredTwoByOneTile then props.onTouchLongPress else nil,
		}
	)

	local reportExperienceLaunched = React.useCallback(
		function(p: string?)
			if roactService2 then
				SetGamePlaySession(roactService2, SessionType.StructuralIdentifier.GamePlayFromHoverTile, true)
			end

			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			if props.reportExperienceLaunched then
				local v = {
					placeId = placeId,
					universeId = universeId,
					adId = props.adId,
					tileType = GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
					placeIdOverride = props.placeIdOverride,
					launchDataOverride = props.launchDataOverride,
				}
				props.reportExperienceLaunched(
					v,
					props.appPage,
					GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
					GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
					props.index,
					p
				)
			end
		end,
		{
			roactService2,
			props.reportExperienceLaunched,
			placeId,
			universeId,
			props.appPage,
			props.index,
			props.adId,
			props.placeIdOverride,
			props.launchDataOverride,
			isHovered,
		}
	)

	local playButtonState = usePlayButtonState(roactService, universeId)

	local onPlayButtonCallback = useOnPlayButtonCallback(
		universeId,
		props.appPage,
		"TwoByOneTile",
		nil,
		"TwoByOneTile",
		{
			launchData = props.launchDataOverride,
			tileType = GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
			nativeAdData = props.adId,
		},
		if props.placeIdOverride then props.placeIdOverride else props.placeId
	)

	local onActivated = React.useCallback(function()
		TwoByOneTileTelemetry.logTwoByOneTileGameJoinInitiated()
		TwoByOneTileTelemetry.logTwoByOneTileCtaActivated()
		callback()
	end, { callback })

	local callback7 = React.useCallback(function()
		TwoByOneTileTelemetry.logTwoByOneTileCtaActivated()
		callback()
		callback3()
	end, { callback, callback3 })
	local callback8 = React.useCallback(
		function()
			TwoByOneTileTelemetry.logTwoByOneTileGameJoinInitiated()

			onPlayButtonCallback(
				if FFlagLuaAppEnableFlexibleFeatureTileVariants then playButtonState.secondaryPlayButtonState or playButtonState.playButtonState else playButtonState.playButtonState,
				reportExperienceLaunched
			)
		end,
		{
			onPlayButtonCallback,
			playButtonState.playButtonState,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then playButtonState.secondaryPlayButtonState else nil,
			reportExperienceLaunched,
		}
	)

	local fn = if FFlagLuaAppEnableFlexibleFeatureTileVariants
		then React.useCallback(
			function(detail: string)
				if props.isSponsored and props.adId then
					sponsoredGamesRecordClick(roactService, props.adId)
				end
				if FFlagLuaAppAdClickoutEvent and props.adId ~= nil and props.adId ~= "" then
					SponsoredTilesTelemetry.Events.adClickout(
						props.adId,
						GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
						detail
					)
				end
				if FFlagLuaAppAdClickoutDeeplink then
					openAdClickoutUrl(navigation, detail)
				else
					navigation.navigate(AppPage.GenericWebPage, {
						detail = detail,
						extraProps = { showDomainAsTitle = true },
					})
				end
			end,
			{
				navigation,
				roactService,
				props.isSponsored,
				props.adId,
			}
		)
		else nil

	local v10 = if FFlagLuaAppEnableFlexibleFeatureTileVariants
		then React.useCallback(function()
			TwoByOneTileTelemetry.logTwoByOneTileCtaActivated()
			fn(clickoutUrl)
		end, { clickoutUrl, fn })
		else nil

	local callback9 = React.useCallback(
		function()
			if ref2.current then
				ref2.current = false
				return
			end

			if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink and clickoutUrl == nil then
				return
			end

			if isHovered then
				HoverTileCoordinator.default:reset()
			end

			if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink then
				TwoByOneTileTelemetry.logTwoByOneTileActivated()
				fn(clickoutUrl)
				return
			end

			TwoByOneTileTelemetry.logTwoByOneTileActivated()
			callback()

			if FFlagLuaAppEnableFlexibleFeatureTileVariants then
				callback8()
			elseif default.onTileActivation == "OpenEdp" then
				callback3()
			elseif default.onTileActivation == "JoinGame" then
				callback8()
			end
		end,
		{
			isHovered,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then nil else default.onTileActivation,
			callback3,
			callback8,
			callback,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then isAdLink else nil,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then clickoutUrl else nil,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then fn else nil,
		}
	)

	local image
	if FFlagLuaAppHomeThumbnailPrefetch then
		image = resolveGameTileThumbnailUri({
			placeId = placeId,
			useGridTile = true,
			isEmphasized = true,
			perEntryWideAssetId = props.wideAssetId,
			topicId = props.topicId,
		})
	else
		image = formatExperienceThumbnail(
			props.wideAssetId,
			if FFlagLuaAppEnableFlexibleFeatureTileVariants then placeId or "" else placeId,
			true
		)
	end

	local ageRatingLabel = props.ageRatingLabel

	local ref3 = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref3, props.impressionsTag, props.index)
		return function()
			ImpressionsTagUtility.RemoveTag(ref3, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	useTagAsViewportAutoplayCandidate(
		ref3,
		props.videoPlaybackContext,
		if FFlagLuaAppTileVideoCandidateOnly then false else nil
	)

	local v11
	if props.isSponsored and props.adId ~= nil and not props.isHidden then
		v11 = {
			encryptedAdTrackingData = props.adId,
			tileType = GameCollectionItemTypes.GameCollectionItemType.TwoByOneTile,
			mediaType = "image",
		}
	end
	useTagAsSponsoredAdViewabilityCandidate(ref3, v11)

	if props.isHidden then
		return React.createElement("Frame", {
			Size = if FFlagLuaAppSduiSponsoredTwoByOneTile then props.rootSize else nil,
			LayoutOrder = props.layoutOrder,
			ZIndex = props.zIndex,
			BackgroundTransparency = 1,
			ref = ref3,
		}, {
			TwoByOneTileContainer = React.createElement("TextButton", {
				Size = props.size or UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ref = ref,
				Selectable = false,
				SelectionOrder = props.SelectionOrder,
			}, {
				HiddenTileContent = if FFlagLuaAppSduiSponsoredTwoByOneTile and props.renderHiddenState
					then props.renderHiddenState(ref)
					else React.createElement(HiddenTileContent, {
						appPage = props.appPage,
						collectionId = props.topicId,
						setGameHidden = props.setGameHidden,
						universeId = universeId,
						parentRef = ref,
						isSponsored = isSponsored,
					}),
			}),
		})
	end

	local footnoteText = props.footnoteText
	local flag = ageRatingLabel ~= nil
		and ageRatingLabel ~= ""
		and not (FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink)
	local flag2 = footnoteText ~= nil and footnoteText ~= ""
	local captionSmall = tokens.Typography.CaptionSmall
	local mutedColor3 = tokens.DarkMode.Content.Muted.Color3
	local fontFace = normalizeFontFace(captionSmall.Font)

	return React.createElement("Frame", {
		Size = if FFlagLuaAppSduiSponsoredTwoByOneTile then props.rootSize else nil,
		LayoutOrder = props.layoutOrder,
		ZIndex = props.zIndex,
		BackgroundTransparency = 1,
		ref = ref3,
	}, {
		TwoByOneTileContainer = React.createElement("TextButton", {
			Size = props.size or UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ref = ref,
			SelectionOrder = props.SelectionOrder,
			[React.Event.TouchLongPress] = callback6,
			[React.Event.Activated] = callback9,
			[React.Event.SelectionGained] = callback4,
			[React.Event.SelectionLost] = callback5,
			[React.Change.GuiState] = callback2,
		}, {
			BackgroundImage = React.createElement("ImageLabel", {
				[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver and "observed-image" or nil,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				Image = image,
				ScaleType = Enum.ScaleType.Crop,
				ZIndex = 0,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),
			}),

			GradientOverlayLeft = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(v3, 0, 1, 0),
				BackgroundColor3 = white,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),

				UIGradientLeft = React.createElement("UIGradient", {
					Rotation = 0,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, value),
						NumberSequenceKeypoint.new(1, value2),
					}),
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, black),
						ColorSequenceKeypoint.new(1, black),
					}),
				}),
			}),

			GradientOverlayBottom = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, v3, 0),
				BackgroundColor3 = white,
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				ZIndex = 1,
			}, {
				UICorner = React.createElement("UICorner", { CornerRadius = udim }),

				UIGradientBottom = React.createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, value2),
						NumberSequenceKeypoint.new(1, value),
					}),
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, black),
						ColorSequenceKeypoint.new(1, black),
					}),
				}),
			}),

			TileBadge = tileBadgesByPosition and React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 2,
			}, {
				Badge = React.createElement(GameTileThumbnailBadges, {
					tileBadgesByPosition = tileBadgesByPosition,
					padding = if FFlagLuaAppSponsoredTileBadgeContentPadding then offset else nil,
				}),
			}),

			ContentOverlay = React.createElement("Frame", {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = 3,
			}, {
				UIPadding = React.createElement("UIPadding", {
					PaddingLeft = UDim.new(0, offset),
					PaddingRight = UDim.new(0, offset),
					PaddingTop = UDim.new(0, offset2),
					PaddingBottom = UDim.new(0, offset2),
				}),

				Logo = props.logoImageAssetId and React.createElement(Image, {
					Position = UDim2.new(1, 0, 0, 0),
					AnchorPoint = Vector2.new(1, 0),
					Image = "rbxassetid://" .. tostring(props.logoImageAssetId),
					Size = UDim2.new(1, 0, yScale, 0),
					aspectRatio = aspectRatio,
				}),

				HeaderFrame = React.createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					Position = UDim2.new(0, 0, 0.47, 0),
					AnchorPoint = Vector2.new(0, 0.5),
					BackgroundTransparency = 1,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, small),
					}),

					Headline = React.createElement("TextLabel", {
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Text = props.headline or "",
						FontFace = normalizeFontFace(v5.Font),
						TextSize = v5.FontSize,
						TextColor3 = white,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						TextWrapped = true,
					}),

					Subtitle = React.createElement("TextLabel", {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Text = props.subtitle or "",
						FontFace = normalizeFontFace(v6.Font),
						TextSize = v6.FontSize,
						TextColor3 = white,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						TextWrapped = true,
					}),
				}),

				JoinButtonContainer = not FFlagLuaAppEnableFlexibleFeatureTileVariants
					and default.onCtaActivation == "JoinGame"
					and React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.XY,
						BackgroundTransparency = 1,
						Position = UDim2.new(0, 0, 1, 0),
						AnchorPoint = Vector2.new(0, 1),
					}, {
						JoinButton = React.createElement(PlayButton, {
							universeId = universeId,
							placeId = if props.placeIdOverride then props.placeIdOverride else placeId,
							referralSource = props.appPage,
							eventContext = "TwoByOneTile",
							launchSource = "TwoByOneTile",
							playableText = text2,
							hidePlayableIcon = true,
							buttonSize = buttonSize,
							width = udim_2,
							preferSecondaryPlayButton = true,
							onActivated = onActivated,
							reportExperienceLaunched = reportExperienceLaunched,
							experienceJoinData =
								if props.launchDataOverride then { launchData = props.launchDataOverride } else nil,
						}),
					}),

				ViewGameDetailsButton = v4 and React.createElement(
					"TextButton",
					{
						Size = UDim2.new(udim_2.Scale, udim_2.Offset, 0, size_),
						Position = UDim2.new(0, 0, 1, 0),
						AnchorPoint = Vector2.new(0, 1),
						BackgroundColor3 = color3,
						BackgroundTransparency = transparency,
						Text = text2,
						TextColor3 = tokens.LightMode.ActionOverMedia.Foreground.Color3,
						FontFace = normalizeFontFace(v8.Font),
						TextSize = v8.FontSize,
						[React.Event.Activated] =
							if FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink then v10 else callback7,
					},
					{
						UICorner = React.createElement("UICorner", {
							CornerRadius = UDim.new(0, tokens.Radius.Medium),
						}),
					}
				),

				BottomRightLabelStack = if FFlagLuaAppSponsoredTileFootnoteText and (flag or flag2)
					then React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = UDim2.new(
							1 - udim_2.Scale,
							-udim_2.Offset - tokens.Gap.XSmall,
							0,
							0
						),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, 0, 1, 0),
					}, {
						UIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Right,
							SortOrder = Enum.SortOrder.LayoutOrder,
						}),
						MaturityLabel = if flag
							then React.createElement("TextLabel", {
								AutomaticSize = Enum.AutomaticSize.X,
								Size = UDim2.new(0, 0, 0, tokens.Size.Size_400),
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								Text = ageRatingLabel,
								TextSize = captionSmall.FontSize,
								FontFace = Font.new(fontFace.Family, Enum.FontWeight.Regular, fontFace.Style),
								TextColor3 = mutedColor3,
								TextXAlignment = Enum.TextXAlignment.Right,
								TextTruncate = Enum.TextTruncate.SplitWord,
							})
							else nil,

						FootnoteLabel = if flag2
							then React.createElement(SponsoredFootnoteLabel, {
								text = footnoteText,
								layoutOrder = 2,
								textXAlignment = Enum.TextXAlignment.Right,
								maxWidth = tokens.Size.Size_2500 * 3,
							})
							else nil,
					})
					else nil,

				BottomRightLabel = if not (FFlagLuaAppSponsoredTileFootnoteText or FFlagLuaAppEnableFlexibleFeatureTileVariants and isAdLink)
					then React.createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 0, v7.FontSize * v7.LineHeight),
						BackgroundTransparency = 1,
						Text = ageRatingLabel,
						TextSize = v7.FontSize,
						FontFace = normalizeFontFace(v7.Font),
						TextColor3 = tokens.Color.Extended.Gray.Gray_400.Color3,
						TextXAlignment = Enum.TextXAlignment.Right,
						TextTruncate = Enum.TextTruncate.SplitWord,
						AnchorPoint = Vector2.new(1, 1),
						Position = UDim2.new(1, 0, 1, 0),
					})
					else nil,
			}),

			OverflowMenu = if FFlagLuaAppSduiSponsoredTwoByOneTile and props.renderOverflowMenu
				then props.renderOverflowMenu({
					isHovered = isHovered,
					isSelected = isSelected,
					menuKey = hoverKey,
					parentRef = ref,
				})
				else React.createElement(SpanTileOverflowMenu, {
					hoverKey = hoverKey,
					parentRef = ref,
					zIndex = 4,
					universeId = universeId,
					placeId = placeId,
					adId = props.adId,
					payerName = props.payerName,
					sponsoredUserCohort = props.sponsoredUserCohort,
					appPage = props.appPage,
					topicId = props.topicId,
					isSponsored = props.isSponsored,
					contentType = if FFlagLuaAppEnableFlexibleFeatureTileVariants then props.contentType else nil,
					setGameHidden = props.setGameHidden or function() end,
					isHovered = isHovered,
					isSelected = isSelected,
					availableMenuItems = availableGameTileOverflowMenuItems,
				}),
		}),
	})
end

return TwoByOneTile